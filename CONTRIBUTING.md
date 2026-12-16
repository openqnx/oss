# Contributing

Reports and fixes are welcome: a port that fails to build or run, a wrong result on a
QNX target, a missing dependency, a new upstream release.

## Reporting a problem

Open an issue with the "Port problem" form. Say

- which port and which version (`apk info <name>` on the target, or the release it
  came from), the SDP version and the architecture,
- what you ran, what happened and what you expected,
- where the expected result comes from, when it is not obvious: a standard or RFC, the
  upstream documentation or upstream's own tests, or the same run on another system
  (name the system and the version of the software).

Each port is tested on QNX targets before it is published. A test can be wrong too:
if a published port misbehaves in a way those tests should have caught, say so -- it
is a finding about the test as much as about the port.

## Sending a fix

Open a pull request against `main` that changes the port (`ports/<name>/`: the recipe,
a patch, its files) or the documentation, with the same information.

- **Sign off every commit** (`git commit -s`). The `Signed-off-by:` line states that
  you wrote the change or have the right to submit it, and that you provide it under
  this repository's license (Apache-2.0, see [LICENSE](LICENSE)), as the
  [Developer Certificate of Origin 1.1](https://developercertificate.org/) says.
  A pull request without it cannot be taken.
- Keep one fix per pull request.
- Every patch to upstream source starts with the reason it is needed.
- If QNX gives a different result than other systems, that difference is a finding:
  describe it, do not hide it.

## What happens next

1. The fix is checked like our own changes: a clean build for x86_64 and aarch64, and
   runs on QNX targets of both architectures, before and after the change.
2. This repository is a filtered copy of the one the ports are built in, so a pull
   request is not merged with the button. The change is applied there, with you named
   in a `Co-authored-by:` line and your sign-off kept, and arrives here with the next
   publish, together with the rebuilt package.
3. The issue or pull request is closed with the commit that carries the change, or
   with the reason it was not taken.

Issues and pull requests are read on Mondays, Wednesdays and Fridays.
