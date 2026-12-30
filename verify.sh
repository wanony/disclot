#!/bin/sh
set -eu
umask 077
cd "$(dirname "$0")"
blood="$HOME/.blood/bin/blood"
"$blood" --version | grep '^blood 0\.0\.24 '
mkdir -p .local
"$blood" check
"$blood" lint
BLOOD_NO_VERDICT_CACHE=1 "$blood" test
"$blood" build dashboard.main -o .local/disclot
otool -L .local/disclot
