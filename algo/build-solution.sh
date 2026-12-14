#!/usr/bin/env bash
set -e

if [[ $# -ne 1 || $1 != *.cpp || ! -f $1 ]]; then
    printf 'Usage: %s path/to/solution.cpp\n' "$0" >&2
    exit 1
fi

source_file=$1
if [[ $source_file != /* ]]; then
    source_file=./$source_file
fi

sdk_path=$(xcrun --sdk macosx --show-sdk-path)
exec g++-13 -isysroot "$sdk_path" -std=c++17 -O2 -Wall \
    "$source_file" -o "${source_file%.cpp}"
