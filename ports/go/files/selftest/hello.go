// A first program: built for QNX on the build machine, run on the target.
package main

import (
	"fmt"
	"os"
	"runtime"
)

func main() {
	host, _ := os.Hostname()
	fmt.Printf("hello from %s/%s %s pid %d cpus %d host %q\n",
		runtime.GOOS, runtime.GOARCH, runtime.Version(), os.Getpid(), runtime.NumCPU(), host)
}
