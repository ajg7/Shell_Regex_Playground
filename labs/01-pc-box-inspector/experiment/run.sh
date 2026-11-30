#!/usr/bin/env bash
set -u

tmp=$(mktemp -d)
trap 'cd / && rm -rf "$tmp"' EXIT
cd "$tmp" || exit 1
printf 'aaaa\n' > a.txt
printf 'aaaa\n' > b.txt

name="Old Rod *.txt"

echo "== 1: printf '[%s]\n' \$name (unquoted) =="
printf '[%s]\n' $name

echo "== 2: printf '[%s]\n' \"\$name\" (quoted) =="
printf '[%s]\n' "$name"

echo "== 3: ls -l | head -1 =="
ls -l | head -1

echo "== 4: printf '%s\n' fire water fire fire grass water | uniq -c =="
printf '%s\n' fire water fire fire grass water | uniq -c

echo "== 5: printf '%s\n' fire water fire fire grass water | sort | uniq -c =="
printf '%s\n' fire water fire fire grass water | sort | uniq -c
