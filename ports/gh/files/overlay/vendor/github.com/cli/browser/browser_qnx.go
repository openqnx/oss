package browser

import (
	"errors"
	"os/exec"
)

// openBrowser uses xdg-open (package xdg-utils), as on the other desktops.
func openBrowser(url string) error {
	path, err := exec.LookPath("xdg-open")
	if err != nil {
		if errors.Is(err, exec.ErrNotFound) {
			return &exec.Error{Name: "xdg-open", Err: exec.ErrNotFound}
		}
		return err
	}
	return runCmd(path, url)
}
