// A net/http round trip over loopback, with goroutines, channels, timers and a
// TCP connection through the runtime's network poller. Prints one line per
// check and "PASS" at the end; exit status 1 on the first failure.
package main

import (
	"context"
	"fmt"
	"io"
	"net"
	"net/http"
	"os"
	"runtime"
	"strings"
	"sync"
	"time"
)

func fail(what string, err error) {
	fmt.Printf("FAIL %s: %v\n", what, err)
	os.Exit(1)
}

func main() {
	ln, err := net.Listen("tcp", "127.0.0.1:0")
	if err != nil {
		fail("listen", err)
	}
	mux := http.NewServeMux()
	mux.HandleFunc("/hello", func(w http.ResponseWriter, r *http.Request) {
		fmt.Fprintf(w, "hello %s from %s/%s", r.URL.Query().Get("n"), runtime.GOOS, runtime.GOARCH)
	})
	mux.HandleFunc("/echo", func(w http.ResponseWriter, r *http.Request) {
		io.Copy(w, r.Body)
	})
	// the state of every connection the server has open
	var mu sync.Mutex
	open := map[net.Conn]http.ConnState{}
	srv := &http.Server{Handler: mux, ConnState: func(c net.Conn, st http.ConnState) {
		mu.Lock()
		defer mu.Unlock()
		if st == http.StateClosed {
			delete(open, c)
		} else {
			open[c] = st
		}
	}}
	go srv.Serve(ln)
	base := "http://" + ln.Addr().String()
	fmt.Println("ok listen", ln.Addr())

	// 32 concurrent requests on separate goroutines, with a client of their own.
	// A Transport starts a dial for each request that finds no idle connection; a
	// request that then gets another request's connection leaves its dialed one in
	// the pool, and nothing is ever sent on it.
	many := &http.Client{Transport: &http.Transport{}}
	var wg sync.WaitGroup
	errs := make(chan error, 32)
	for i := 0; i < 32; i++ {
		wg.Add(1)
		go func(i int) {
			defer wg.Done()
			resp, err := many.Get(fmt.Sprintf("%s/hello?n=%d", base, i))
			if err != nil {
				errs <- err
				return
			}
			defer resp.Body.Close()
			b, _ := io.ReadAll(resp.Body)
			want := fmt.Sprintf("hello %d from qnx/%s", i, runtime.GOARCH)
			if string(b) != want {
				errs <- fmt.Errorf("got %q, want %q", b, want)
			}
		}(i)
	}
	wg.Wait()
	select {
	case err := <-errs:
		fail("concurrent GET", err)
	default:
	}
	fmt.Println("ok 32 concurrent GET")

	// a 1 MiB body there and back
	one := &http.Client{Transport: &http.Transport{}}
	big := strings.Repeat("0123456789abcdef", 65536)
	resp, err := one.Post(base+"/echo", "text/plain", strings.NewReader(big))
	if err != nil {
		fail("POST", err)
	}
	b, _ := io.ReadAll(resp.Body)
	resp.Body.Close()
	if string(b) != big {
		fail("POST echo", fmt.Errorf("%d bytes back, want %d", len(b), len(big)))
	}
	fmt.Println("ok POST echo 1 MiB")

	// a read deadline on a silent connection must expire (poller + timers)
	c, err := net.Dial("tcp", ln.Addr().String())
	if err != nil {
		fail("dial", err)
	}
	c.SetReadDeadline(time.Now().Add(200 * time.Millisecond))
	t0 := time.Now()
	_, err = c.Read(make([]byte, 1))
	ne, isNet := err.(net.Error)
	if !isNet || !ne.Timeout() {
		fail("read deadline", fmt.Errorf("error %v, want a timeout", err))
	}
	if d := time.Since(t0); d < 150*time.Millisecond || d > 5*time.Second {
		fail("read deadline", fmt.Errorf("expired after %v", d))
	}
	c.Close()
	fmt.Println("ok read deadline")

	// The first client closes its connections, used and unused: the server must see
	// the end of each of them (poller), and of the silent one above. What stays is the
	// connection of the second client, idle after a last request. The unused ones have
	// to go first: Shutdown takes a connection that never sent a request for a busy one
	// until it is 5 seconds old (net/http, closeIdleConns), on every system.
	many.CloseIdleConnections()
	resp, err = one.Get(base + "/hello?n=last")
	if err != nil {
		fail("last GET", err)
	}
	io.Copy(io.Discard, resp.Body)
	resp.Body.Close()
	for t0 := time.Now(); ; time.Sleep(5 * time.Millisecond) {
		mu.Lock()
		n, idle, states := len(open), 0, ""
		for _, st := range open {
			if st == http.StateIdle {
				idle++
			}
			states += " " + st.String()
		}
		mu.Unlock()
		if n == 1 && idle == 1 {
			break
		}
		if time.Since(t0) > 5*time.Second {
			fail("closed connections", fmt.Errorf("the server has%s, want one idle connection", states))
		}
	}
	fmt.Println("ok closed connections are gone from the server, the idle one stays")

	// Shutdown closes the idle connection, on which a goroutine waits in a read
	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()
	if err := srv.Shutdown(ctx); err != nil {
		fail("shutdown", err)
	}
	if _, err := one.Get(base + "/hello"); err == nil {
		fail("shutdown", fmt.Errorf("the server still answers"))
	}
	fmt.Println("ok shutdown")
	fmt.Println("PASS")
}
