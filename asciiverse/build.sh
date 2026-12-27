#!/bin/sh
# Builds NetHack, tty and curses in one binary, tty the default. Linux: run
# inside alpine:3.22 for a fully static binary; macOS: run on the runner,
# with CC_ARCH set to x86_64 or arm64.
#   docker run --rm -v "$PWD":/src -w /src alpine:3.22 sh asciiverse/build.sh
# Lua, which NetHack 5 runs its levels and dungeon in, is linked in
# statically from the copy upstream ships in nhlua/.
# Leaves the game in out/: nethack, nhdat, sysconf, license and symbols,
# which is what an install holds (asciiverse/hints, asciiverse/avpaths.c).
set -eu
cd "$(dirname "$0")/.."
if [ -f /etc/alpine-release ]; then
  apk add --no-cache build-base linux-headers ncurses-dev ncurses-static zlib-dev zlib-static >/dev/null
  lflags="-static"
  curseslib="-lncursesw"
else
  lflags=""
  curseslib="-lncurses"
fi
cc="cc${CC_ARCH:+ -arch $CC_ARCH}"

sh sys/unix/setup.sh asciiverse/hints >/dev/null
# objects carry the compiler and its target, so start clean every time
make clean >/dev/null 2>&1 || true
rm -f nhlua/lua/src/*.a nhlua/lua/src/*.o
mk="make CC=\"$cc\" LFLAGS=\"$lflags\" CURSESLIB=\"$curseslib\" GITINFO=0"
eval "$mk nethack" >/dev/null
eval "$mk bogusmon data engrave epitaph oracles options quest.lua rumors spec_levs check-dlb" >/dev/null
strip src/nethack

rm -rf out && mkdir out
cp src/nethack dat/nhdat dat/license dat/symbols sys/unix/sysconf out/
chmod 0755 out/nethack && chmod 0644 out/nhdat out/license out/symbols out/sysconf
