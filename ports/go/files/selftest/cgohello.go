// The same first program with C code: cgo, linked by qcc.
package main

/*
#include <sys/utsname.h>
#include <string.h>
#include <unistd.h>

static int sysname(char *buf, int n) {
	struct utsname u;
	if (uname(&u) != 0) return -1;
	strncpy(buf, u.sysname, n - 1);
	buf[n - 1] = 0;
	return 0;
}
static int twice(int (*f)(int), int v) { return f(f(v)); }
int goAddOne(int);
static int callGo(int v) { return twice(goAddOne, v); }
*/
import "C"

import (
	"fmt"
	"os"
	"runtime"
)

//export goAddOne
func goAddOne(v C.int) C.int { return v + 1 }

func main() {
	var buf [64]C.char
	if C.sysname(&buf[0], C.int(len(buf))) != 0 {
		fmt.Println("FAIL uname")
		os.Exit(1)
	}
	if got := C.callGo(40); got != 42 {
		fmt.Println("FAIL C calling Go:", got)
		os.Exit(1)
	}
	if int(C.getpid()) != os.Getpid() {
		fmt.Println("FAIL getpid")
		os.Exit(1)
	}
	fmt.Printf("hello from C and %s/%s: uname %s, C called Go twice\n", runtime.GOOS, runtime.GOARCH, C.GoString(&buf[0]))
	fmt.Println("PASS")
}
