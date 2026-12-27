#!/bin/sh
# Builds the Windows console NetHack (tty interface, sys/windows) with
# upstream's sys/windows/GNUmakefile in MSYS2: UCRT64 with gcc for x64,
# CLANGARM64 with clang for ARM64 (CC=clang). No NetHackW (the GUI), no
# curses, Lua linked in, the data in one nhdat file. Leaves the game and
# its files in out-win/, with the program named nethack.exe for av.
#   CC=gcc sh asciiverse/build-windows.sh       (in an MSYS2 shell)
# Saves, bones and the record go to the per-user folders upstream's
# Windows port already uses (PORTABLE_DEVICE_PATHS in sysconf.template).
set -eu
cd "$(dirname "$0")/.."
cc=${CC:-gcc}
case $cc in clang*) cxx=clang++ ;; *) cxx=g++ ;; esac

# the version digits upstream's GNUmakefile uses for nhdat<NHV>
nhv=$(sed -n 's/^NETHACK_VERSION="\([0-9.]*\)".*/\1/p' sys/windows/GNUmakefile | tr -d .)
cp sys/windows/GNUmakefile* src
(cd src && make INTERNET_AVAILABLE=N GIT_AVAILABLE=N SKIP_NETHACKW=Y USE_LUADLL=N \
  DEBUGINFO=N "cc=$cc -c" "cxx=$cxx -c" "ld=$cc" rc=windres NHV="$nhv" binary)

rm -rf out-win && mkdir out-win
cp -R binary/. out-win/
mv out-win/NetHack.exe out-win/nethack.exe
ls -l out-win
