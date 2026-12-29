# gnat-cross 14.3.0

> GNAT Ada cross compiler (GCC 14.3.0) for QNX SDP 8.0, aarch64le and x86_64 targets (build-machine tool)

**🛠 Build-machine tool** — runs on the Linux build machine, not on a QNX target; there is no target package (`qnxbuild` reports it as not applicable).

| | |
|---|---|
| Upstream | https://ftp.gnu.org/gnu/gcc/gcc-14.3.0/gcc-14.3.0.tar.xz |
| SHA-256 | `e0dc77297625631ac8e50fa92fffefe899a4eb702592da5c32ef04e2293aca3a` |
| QNX patches | 10 |

gnat-cross: GNAT (the GCC Ada compiler) 14.3.0 as a cross compiler for QNX SDP 8.0, aarch64le and x86_64 targets, running on Linux x86_64. A build-machine tool (a hosttools/ tarball), not a target package: qnxbuild never builds it for a target.

GCC carries the QNX Ada run-time since GCC 8 but no 64-bit QNX compiler target; patches 0001/0002 (aarch64) and 0006/0007 (x86_64) add them, with the specs and predefined macros of the SDP's own gcc 12.2, 0009 uses QNX's <stddef.h>, 0010 the POSIX code of three C files, and 0003-0005 and 0008 fit the Ada run-time to QNX 8 (64-bit struct layouts, alternate signal stack, x86_64 units). Programs link libgnat/libgnarl statically by default; -bargs -shared uses the shared ones (packaged as gnat-runtime) and QNX's own libgcc_s.so.1; add gnatmake -R so that no RPATH into the toolchain is written into the program.

Install (Linux x86_64 with a QNX SDP 8.0; the programs need glibc 2.38 or newer and libgmp, libmpfr, libmpc, libzstd, which come with any GCC of the distribution): take the release file gnat-qnx-14.3.0-r2-linux-x86_64.tar.xz of this component, check its SHA-256, unpack it where it should live, then point it at your SDP and use it:

```bash
tar xJf gnat-qnx-14.3.0-r2-linux-x86_64.tar.xz -C <dir>
<dir>/gnat-qnx/setup.sh <SDP root>     # no argument: $QNX_SDP_ROOT
export PATH=<dir>/gnat-qnx/bin:$PATH
aarch64-unknown-nto-qnx8.0.0-gnatmake hello.adb    # or x86_64-pc-nto-qnx8.0.0-gnatmake
aarch64-unknown-nto-qnx8.0.0-gnatmake -R hello.adb -bargs -shared   # shared run-time (gnat-runtime)
```

setup.sh links the SDP binutils (as, ld, ...) into the toolchain and makes the SDP's target/qnx each target's sysroot; run it again when the SDP moves. Build it yourself (a clean Ubuntu 24.04 container, as root; GNAT 14 comes from apt):

```bash
files/build-gnat.sh gcc-14.3.0.tar.xz patches/ <SDP root> <out-dir>
# -> <out-dir>/gnat-qnx-14.3.0-r2-linux-x86_64.tar.xz (prefix gnat-qnx/, stripped, both targets)
```

The gnat-runtime build unpacks this file into hosttools/gnat-qnx when it is in dist/.

## QNX patches

10 patch(es) in [`patches/`](patches/), applied in order:

**[`0001-gcc-aarch64-nto-target.patch`](patches/0001-gcc-aarch64-nto-target.patch)** — Why: upstream GCC has no compiler target for aarch64 QNX Neutrino (config.gcc

> knows only i[34567]86-*-nto-qnx*), although gcc/ada/Makefile.rtl has carried the
> AArch64 QNX Ada run-time since GCC 8. This adds aarch64*-*-nto-qnx* with the
> specs, predefined macros and <stdint.h> types of the QNX SDP 8.0 compiler
> (gcc 12.2 -dumpspecs / -dM -E), so objects mix with SDP-built C code. The SDP
> $QNX_TARGET paths become sysroot paths (<sysroot>/aarch64le/{lib,usr/lib}).
> fixincludes is skipped for nto-qnx, as in the SDP compiler (it has no
> include-fixed): its size_t fix of the QNX <unistd.h> breaks the header.
> __PRAGMA_PACK_PUSH_POP__ is predefined as by the SDP compiler: without it the
> QNX headers select #pragma pack(8) and ucontext_t's uc_mcontext moves from
> offset 48 to 40 (Ada's signal trampoline then read the wrong registers and
> exceptions from hardware signals were not caught).
> The unwinder is linked statically (libgcc_eh) unless -shared-libgcc is given,
> as by the SDP x86_64 compiler: the default spec of a shared-libgcc GCC adds
> libgcc_s only --as-needed, which leaves libgnat.a's _Unwind_* references
> undefined, and static Ada programs then need no libgcc_s at all.

Touches: `gcc/config.gcc`, `gcc/config/aarch64/aarch64-nto.h`, `fixincludes/mkfixinc.sh`

**[`0002-libgcc-aarch64-nto.patch`](patches/0002-libgcc-aarch64-nto.patch)** — Why: libgcc needs a config.host entry for the new target (crtbegin/crtend

> only: crti.o/crtn.o come from the QNX C library), and the unwinder must find
> .eh_frame_hdr through dl_iterate_phdr like the SDP compiler does (its
> crtbegin.o registers no frames). QNX declares dl_iterate_phdr and struct
> dl_phdr_info in <sys/link.h> and has no ElfW macro.
> The shared libgcc has no symbol versions (t-slibgcc-nto: soname only, no
> version script, in place of t-slibgcc-gld and t-slibgcc-elf-ver): QNX's own
> libgcc_s.so.1, which programs and the shared Ada run-time use on the target,
> has none either.

Touches: `libgcc/config.host`, `libgcc/unwind-dw2-fde-dip.c`, `libgcc/crtstuff.c`, `libgcc/config/t-slibgcc-nto`

**[`0003-ada-makefile-rtl-versioned-triple.patch`](patches/0003-ada-makefile-rtl-versioned-triple.patch)** — Why: the Ada run-time selection matches target_os against %qnx, which fits

> the unversioned triple aarch64-nto-qnx but not aarch64-unknown-nto-qnx8.0.0
> (target_os = nto-qnx8.0.0), the name the SDP tools use. Without it the generic
> non-tasking defaults are used and the build fails.

Touches: `gcc/ada/Makefile.rtl`

**[`0004-ada-qnx8-64bit-struct-layouts.patch`](patches/0004-ada-qnx8-64bit-struct-layouts.patch)** — Why: three records in System.OS_Interface for QNX do not match the 64-bit

> QNX 8.0 (SDP 8.0.6) headers (checked with sizeof/offsetof from the SDP compiler):
> - struct sched_param is 48 bytes (its reserved union holds two struct
>   timespec), the record was 40: pthread_getschedparam in Write_Lock
>   (Ceiling_Locking) wrote 8 bytes past it on the stack;
> - stack_t is ss_sp, ss_size, ss_flags (the record had ss_flags second);
> - siginfo_t is 48 bytes, the record was 40.

Touches: `gcc/ada/libgnarl/s-osinte__qnx.ads`

**[`0005-ada-qnx8-alternate-signal-stack.patch`](patches/0005-ada-qnx8-alternate-signal-stack.patch)** — Why: a stack overflow in an Ada program on QNX 8 killed the process (exit

> status 160) instead of raising Storage_Error, with or without -fstack-check:
> the SIGSEGV handler cannot run on the exhausted stack. The QNX run-time had
> the alternate signal stack switched off because QNX 7 had no sigaltstack;
> QNX 8 has one (checked on the target: a handler with SA_ONSTACK runs after a
> C stack overflow). This enables it as on Linux: 32 KiB for the environment
> task (init.c), the same size reserved in every task stack (s-taprop already
> handles Alternate_Stack_Size), and the real sigaltstack call.

Touches: `gcc/ada/init.c`, `gcc/ada/libgnarl/s-osinte__qnx.adb`, `gcc/ada/libgnarl/s-osinte__qnx.ads`

**[`0006-gcc-x86_64-nto-target.patch`](patches/0006-gcc-x86_64-nto-target.patch)** — Why: GCC has no x86-64 QNX Neutrino compiler target either (config.gcc's

> i[34567]86-*-nto-qnx* is the 32-bit QNX 6 one). This adds x86_64-*-nto-qnx*
> with the specs, predefined macros (__X86_64__, __LITTLEENDIAN__,
> __PRAGMA_PACK_PUSH_POP__ ...) and <stdint.h> types of the QNX SDP 8.0
> x86_64-pc-nto-qnx8.0.0 compiler (gcc 12.2 -dumpspecs / -dM -E), 64-bit only;
> libraries in <sysroot>/x86_64/{lib,usr/lib}. As in the SDP compiler, the
> unwinder is linked statically (libgcc_eh) unless -shared-libgcc is given.

Touches: `gcc/config.gcc`, `gcc/config/i386/x86_64-nto.h`

**[`0007-libgcc-x86_64-nto.patch`](patches/0007-libgcc-x86_64-nto.patch)** — Why: libgcc needs a config.host entry for x86_64-*-nto-qnx*: crtbegin/crtend

> only (crti.o/crtn.o come from the QNX C library), unwind tables found through
> dl_iterate_phdr (the QNX part of unwind-dw2-fde-dip.c from patch 0002), and a
> shared libgcc for building the shared Ada run-time (the libgcc_s.so.1 that
> QNX itself ships is used at run time).
> The one crtbegin.o/crtend.o (no crtbeginS.o, as in the SDP) is linked into
> shared objects too, so on x86-64 it is compiled as PIC (i386/t-nto64);
> R_X86_64_32 relocations in it otherwise stop the libgcc_s link.

Touches: `libgcc/config.host`, `libgcc/config/i386/t-nto64`

**[`0008-ada-x86_64-qnx-runtime.patch`](patches/0008-ada-x86_64-qnx-runtime.patch)** — Why: the Ada run-time has QNX support for ARM and AArch64 only. x86-64 QNX

> uses the same POSIX/QNX units (System.OS_Interface for QNX is the same for
> both: constants and structure sizes were checked against the SDP 8.0.6 x86_64
> headers with the SDP compiler and are identical to AArch64), the x86-64
> atomic/128-bit pairs, and the x86-64 code of sigtramp-qnx.c, whose register
> offsets match QNX's X86_64_CPU_REGISTERS (rip at 0x78, rsp at 0x90).
> system-qnx-x86_64.ads is system-qnx-arm.ads, which has nothing ARM-specific.
> tracebak.c gets the x86-64 PC adjustment for QNX.

Touches: `gcc/ada/Makefile.rtl`, `gcc/ada/tracebak.c`, `gcc/ada/libgnat/system-qnx-x86_64.ads`

**[`0009-stddef-use-qnx-header.patch`](patches/0009-stddef-use-qnx-header.patch)** — Why: <sys/platform.h> of QNX defines __SIZE_T and similar macros, which GCC's own

> <stddef.h> reads as "size_t is declared already". A header that asks for one type only
> (#define __need_size_t, as gmp.h does) then gets no size_t at all after any QNX header.
> On QNX pass on to the system's <stddef.h>, as the SDP's own compiler does.

Touches: `gcc/ginclude/stddef.h`

**[`0010-ada-qnx-unix-runtime-code.patch`](patches/0010-ada-qnx-unix-runtime-code.patch)** — Why: three C files of the Ada run-time choose their POSIX code with

> "defined (__unix__)", which the QNX compilers do not define, so QNX got the
> stubs for unknown systems: GNAT.Expect could start no program (gprconfig,
> and with it gprbuild, found no compiler on the target: "Spawn failed for
> gcc -dumpmachine"), GNAT.Ctrl_C installed no handler, and
> GNAT.OS_Lib.Is_Symbolic_Link was always False. QNX has fork, select,
> waitpid, sigaction and lstat. The POSIX code is used as it is, but for SA_RESTART,
> which QNX does not have.

Touches: `gcc/ada/adaint.c`, `gcc/ada/ctrl_c.c`, `gcc/ada/expect.c`

---
<sub>Generated by <code>scripts/gen-port-docs</code> from [`recipe.sh`](recipe.sh).</sub>
