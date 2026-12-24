# ZYCLab Touying

A standalone theme for Touying 0.8.1. Tested with Typst 0.15.1.
The default fonts are Inter and PingFang TC. Pass fonts: ("Inter", "Noto Sans CJK TC")
on systems with a different CJK font.

## Start here

Run from this repository root.

```sh
typst compile --root . examples/minimal.typ
typst compile --root . examples/journal-club.typ
typst compile --root . --input dark=1 --input ratio=4-3 examples/journal-club.typ dark.pdf
typst compile --root . --input handout=1 examples/progress.typ handout.pdf
tests/check.sh
```

Import Touying first, then this theme. See examples/minimal.typ.
Use one heading for a section, two for an ordinary slide. Use slide(title: ...,
source: ...) for an explicit heading and a single line of attribution.
A source takes the place of the optional progress bar. Title, divider and
closing pages freeze the slide counter.

## Review map

- lib.typ exports named functions and composes Touying configs. Later configs
  are passed through. Options include dark, progress, numbers, fonts and aspect-ratio.
- theme/design.typ owns the type scale, global styles and light/dark tokens.
  theme/frame.typ draws the margin decoration in page coordinates. Adapted
  from the Calmly-Touying fork, with the upstream notice in LICENSE.calmly.
- theme/slides.typ owns two paths. slide forwards each unparsed body and the
  composer to Touying. Its setting adds a normal-flow title and the requested
  rendering after animation parsing. The cover path handles unnumbered pages.
  Comparison uses Touying's composer. No second animation or counter system.
- theme/components.typ contains ordinary Typst functions. Compose panel,
  panels, definitions and callout directly without creating a new slide type.
  Put pause between composed blocks. Supply images at the desired dimensions.
- lit-manage is an optional Git submodule. Only the journal club example and
  tests import it. It has no dependency on the theme. Its README covers the
  data contract. Both YAML entries are synthetic. The unused one checks
  that reading metadata alone does not register a reference.

## Local repositories

The relative submodule URL ../lit-manage assumes sibling origins. For trusted
local clones use git -c protocol.file.allow=always clone --recurse-submodules
with the path to the theme as source. No global protocol change is needed.
Commit changes in lit-manage first, then update the gitlink in this repository.
If moving both repositories, refresh the existing checkout's local submodule
URL with git submodule sync. Git archives omit submodule contents.

## Limits

Keep attribution to a single line. Split long bibliographies or dense panels
manually. The theme does not resize arbitrary content. The native speaker
notes panel comes from the simple theme. Dark mode affects theme elements,
not supplied plots. This repository uses relative imports during development.
