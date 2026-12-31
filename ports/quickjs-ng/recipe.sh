VERSION=0.19.0; GIT=https://github.com/quickjs-ng/quickjs.git; REF=v0.19.0
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=ON -DQJS_BUILD_EXAMPLES=OFF )
# -z stack-size: the engine lets a script use 1 MB of stack before it throws
# "Maximum call stack size exceeded", but QNX gives the main thread of a program
# 512 KB unless its stack note says otherwise: deep recursion in a script run by
# qjs ended in SIGSEGV. 8 MiB, Linux's default; -z noexecstack because the
# stack-size header would otherwise come out executable. (A program of yours that
# links the library: do the same, or lower the limit with JS_SetMaxStackSize().)
CMAKE_ARGS_EXTRA+=( "-DCMAKE_C_STANDARD_LIBRARIES=-lsocket -lm -leventfd -lepoll -lsignalfd -ltimerfd -lfsnotify -Wl,-z,stack-size=8388608 -Wl,-z,noexecstack" )
