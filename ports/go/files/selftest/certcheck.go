// Which CA certificates does crypto/x509 trust on this system? No network.
//   certcheck gen <file>     write a new self-signed CA certificate (PEM) to <file>
//   certcheck verify <file>  check the first certificate of <file> against the
//                            system's roots; prints "trusted: <subject>" or
//                            "untrusted: <reason>"
// The validity period is checked at the certificate's own start, so the answer
// does not depend on the clock. Exit status 2 when a file cannot be used.
package main

import (
	"crypto/ecdsa"
	"crypto/elliptic"
	"crypto/rand"
	"crypto/x509"
	"crypto/x509/pkix"
	"encoding/pem"
	"errors"
	"fmt"
	"math/big"
	"os"
	"time"
)

func die(what string, err error) {
	fmt.Printf("error: %s: %v\n", what, err)
	os.Exit(2)
}

func gen(file string) {
	key, err := ecdsa.GenerateKey(elliptic.P256(), rand.Reader)
	if err != nil {
		die("key", err)
	}
	tmpl := &x509.Certificate{
		SerialNumber:          big.NewInt(1),
		Subject:               pkix.Name{CommonName: "certcheck own root"},
		NotBefore:             time.Date(2026, 1, 1, 0, 0, 0, 0, time.UTC),
		NotAfter:              time.Date(2046, 1, 1, 0, 0, 0, 0, time.UTC),
		IsCA:                  true,
		BasicConstraintsValid: true,
		KeyUsage:              x509.KeyUsageCertSign,
	}
	der, err := x509.CreateCertificate(rand.Reader, tmpl, tmpl, &key.PublicKey, key)
	if err != nil {
		die("certificate", err)
	}
	if err := os.WriteFile(file, pem.EncodeToMemory(&pem.Block{Type: "CERTIFICATE", Bytes: der}), 0o644); err != nil {
		die("write", err)
	}
	fmt.Println("generated: certcheck own root")
}

func verify(file string) {
	data, err := os.ReadFile(file)
	if err != nil {
		die("read", err)
	}
	var block *pem.Block
	for {
		block, data = pem.Decode(data)
		if block == nil {
			die(file, errors.New("no certificate"))
		}
		if block.Type == "CERTIFICATE" {
			break
		}
	}
	cert, err := x509.ParseCertificate(block.Bytes)
	if err != nil {
		die("parse", err)
	}
	_, err = cert.Verify(x509.VerifyOptions{
		CurrentTime: cert.NotBefore.Add(time.Hour),
		KeyUsages:   []x509.ExtKeyUsage{x509.ExtKeyUsageAny},
	})
	if err != nil {
		fmt.Printf("untrusted: %v\n", err)
		return
	}
	fmt.Printf("trusted: %s\n", cert.Subject)
}

func main() {
	if len(os.Args) != 3 {
		die("usage", errors.New("certcheck gen|verify <file>"))
	}
	switch os.Args[1] {
	case "gen":
		gen(os.Args[2])
	case "verify":
		verify(os.Args[2])
	default:
		die("usage", errors.New("certcheck gen|verify <file>"))
	}
}
