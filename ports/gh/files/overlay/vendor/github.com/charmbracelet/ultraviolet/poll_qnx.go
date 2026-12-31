package uv

import "io"

// newPollReader creates a new pollReader for the given io.Reader.
// QNX uses select(), as Solaris does (poll_solaris.go).
func newPollReader(reader io.Reader) (pollReader, error) {
	return newSelectPollReader(reader)
}
