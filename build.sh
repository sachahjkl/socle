#!/usr/bin/env bash
# Shortcut: ./build.sh [debug|release] is socletool build.
# Every other step: ./build/socletool <command> (help lists them).
cd "$(dirname "$0")" && mkdir -p build && formula build --emit-obj --collection trame=ext/gui_toolkit/src --collection vendor=ext/gui_toolkit/vendor tools/socletool -o build/socletool.o && cc -no-pie build/socletool.o -lm -ldl -lpthread -o build/socletool && rm -f build/socletool.o && exec ./build/socletool build "$@"
