#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
out=$(mktemp -d "${TMPDIR:-/tmp}/zyclab-touying.XXXXXXXX")
trap 'rm -rf "$out"' EXIT

compile() {
  typst compile --root . "$@"
}

page_count() {
  prefix=$1
  expected=$2
  actual=$(find "$out" -name "$prefix-*.svg" | wc -l | tr -d ' ')
  if [ "$actual" -ne "$expected" ]; then
    echo "$prefix: expected $expected pages, found $actual" >&2
    exit 1
  fi
}

has_color() {
  grep -Fq "fill=\"$2\"" "$out/$1.svg" || {
    echo "$1: expected to render $2" >&2
    exit 1
  }
}

lacks_color() {
  test -f "$out/$1.svg"
  if grep -Fq "fill=\"$2\"" "$out/$1.svg"; then
    echo "$1: unexpected $2" >&2
    exit 1
  fi
}

reject() {
  if compile - "$out/invalid.pdf" >"$out/diagnostic" 2>&1; then
    echo "Expected compilation to fail with: $1" >&2
    exit 1
  fi
  grep -Fq "$1" "$out/diagnostic" || { cat "$out/diagnostic" >&2; exit 1; }
}

compile --deps "$out/minimal-deps.json" examples/minimal.typ "$out/minimal.pdf"
if grep -Eiq '"lit-manage/|/preview/calmly[^/]*/' "$out/minimal-deps.json"; then
  echo 'The minimal example must be independent of lit-manage and Calmly.' >&2
  exit 1
fi
compile examples/journal-club.typ "$out/journal-club.pdf"
compile --input dark=1 --input ratio=4-3 examples/journal-club.typ "$out/journal-dark.pdf"
compile examples/progress.typ "$out/progress.pdf"
compile --input notes=true examples/progress.typ "$out/progress-notes.pdf"
compile examples/progress.typ "$out/progress-normal-{p}.svg"
compile --input handout=1 examples/progress.typ "$out/progress-print-{p}.svg"
page_count progress-normal 7
page_count progress-print 6

# Full-opacity colored markers distinguish visible reveals from merely
# generating the expected animation pages.
compile tests/reveals.typ "$out/reveal-{p}.svg"
compile --input handout=1 tests/reveals.typ "$out/handout-{p}.svg"
page_count reveal 6
page_count handout 3
lacks_color reveal-1 '#c72045'
has_color reveal-2 '#c72045'
lacks_color reveal-3 '#395ac7'
has_color reveal-4 '#395ac7'
has_color reveal-5 '#a62563'
lacks_color reveal-5 '#927819'
lacks_color reveal-5 '#136a32'
lacks_color reveal-6 '#a62563'
has_color reveal-6 '#927819'
has_color reveal-6 '#136a32'
has_color handout-1 '#c72045'
has_color handout-2 '#395ac7'
has_color handout-3 '#927819'
has_color handout-3 '#136a32'
lacks_color handout-3 '#a62563'

compile tests/layout.typ "$out/layout-{p}.svg"
compile --input dark=1 --input ratio=16-9 tests/layout.typ "$out/dark-layout-{p}.svg"
page_count layout 8
page_count dark-layout 8
has_color layout-3 '#f7e7f6'
lacks_color layout-4 '#f7e7f6'
lacks_color layout-1 '#6f1a34'
for side in top bottom left right; do
  compile --input "notes=$side" --pages 1 tests/layout.typ "$out/notes-$side.svg"
  has_color "notes-$side" '#6f1a34'
done

# A long real-world title, metadata and extra content must all stay on the cover.
for ratio in 16-9 4-3; do
  compile --input "ratio=$ratio" tests/cover.typ "$out/cover-$ratio-{p}.svg"
  page_count "cover-$ratio" 1
  has_color "cover-$ratio-1" '#b32852'
  has_color "cover-$ratio-1" '#4c678a'
  has_color "cover-$ratio-1" '#5637af'
done
compile --input graphic=true tests/cover.typ "$out/graphic-cover-{p}.svg"
page_count graphic-cover 1
has_color graphic-cover-1 '#488e73'
has_color graphic-cover-1 '#4c678a'
has_color graphic-cover-1 '#5637af'
lacks_color graphic-cover-1 '#b32852'

# Pagination is intentional here, even with nonbreakable ordinary slides.
compile tests/references.typ "$out/references-{p}.svg"
page_count references 4

compile - "$out/overflow.pdf" 2>"$out/diagnostic" <<'TYP'
#import "lib.typ": slides, zyclab-theme
#import "@preview/touying:0.8.1": config-common
#show: zyclab-theme.with()
#slides.body(config: config-common(breakable: false))[
  #rect(width: 80pt, height: 750pt)
]
TYP
grep -Fq 'detecting slide content overflow' "$out/diagnostic" || {
  cat "$out/diagnostic" >&2
  exit 1
}

reject 'Footer source does not fit' <<'TYP'
#import "lib.typ": slides, zyclab-theme
#show: zyclab-theme.with()
#slides.body(source: [One \ Two \ Three \ Four \ Five])[Body]
TYP

reject 'Title slide content does not fit' <<'TYP'
#import "lib.typ": slides, zyclab-theme
#show: zyclab-theme.with()
#slides.title(extra: rect(width: 80pt, height: 750pt))
TYP

reject 'unresolved import' <<'TYP'
#import "lib.typ": title-slide
TYP

reject 'unresolved import' <<'TYP'
#import "lib.typ": panel
TYP

reject 'Panel height must be auto or a positive length' <<'TYP'
#import "lib.typ": components
#components.panel([Image], height: 0pt)
TYP

reject 'must be a (term, description) pair' <<'TYP'
#import "lib.typ": components
#components.definitions(([Term],))
TYP

echo 'Examples, reveals, handout, layouts, covers, notes, references and diagnostics passed.'
