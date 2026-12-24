#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
out=$(mktemp -d)
trap 'rm -rf "$out"' EXIT
typst compile --root . lit-manage/test.typ "$out/unit.pdf"
for file in examples/*.typ; do
  typst compile --root . "$file" "$out/$(basename "$file").pdf"
done
typst compile --root . --input dark=1 --input ratio=4-3 examples/journal-club.typ "$out/dark.pdf"
typst compile --root . --ppi 36 examples/progress.typ "$out/normal-{p}.png"
typst compile --root . --ppi 36 --input handout=1 examples/progress.typ "$out/print-{p}.png"
test "$(find "$out" -name 'normal-*.png' | wc -l)" -eq 7
test "$(find "$out" -name 'print-*.png' | wc -l)" -eq 6
echo 'Examples, dark 4:3, metadata assertions and handout page counts passed.'
