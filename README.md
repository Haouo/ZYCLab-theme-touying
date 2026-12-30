# ZYCLab Touying

A standalone Typst theme built directly on Touying 0.8.1. The light theme uses a
white canvas and the lab's mint and peach diagonal frame. The typography and
golden-ratio composition are adapted from Calmly-Touying under the notice in
[LICENSE.calmly](LICENSE.calmly).

## Compile examples

Run from the theme root with Typst 0.15.1. Touying is resolved from Typst
Universe on the first build if it is absent from the package cache. The theme
defaults to Inter with PingFang TC as the CJK fallback. Set
`fonts: ("Inter", "Noto Sans CJK TC")` on systems with that installed fallback.

```sh
typst compile --root . examples/minimal.typ examples/minimal.pdf
typst compile --root . examples/journal-club.typ examples/journal-club.pdf
typst compile --root . examples/progress.typ examples/progress.pdf
```

The minimal and progress decks can compile without the optional `lit-manage`
checkout. The journal club deck uses its Hayagriva metadata helpers. For visual
review, render examples to temporary PDFs.

```sh
out=$(mktemp -d)
typst compile --root . --input dark=1 --input ratio=4-3 examples/journal-club.typ "$out/dark.pdf"
typst compile --root . --input notes=true examples/progress.typ "$out/speaker-notes.pdf"
typst compile --root . --input handout=1 examples/progress.typ "$out/handout.pdf"
```

## Run GitHub Actions locally

Start Docker (or a Docker-compatible runtime), then run the same lint job as
GitHub Actions from the repository root:

```sh
act pull_request
```

[`.actrc`](.actrc) pins the local runner image to `act-24.04`: `act-latest`
ships a `tail` that can fail to keep the container alive under rootless Podman.
This does not change the hosted GitHub Actions runner. On Apple Silicon, add
`--container-architecture linux/amd64` only if you want to test that architecture. The
[workflow](.github/workflows/lint.yml) checks formatting and diagnostics for
tracked `.typ` files; it does not run visual layout regressions.

To run that same job before committing changes to Typst sources or their lint
inputs, enable the repository hook once per clone:

```sh
git config --local core.hooksPath .githooks
```

Stage the lint inputs before committing. The hook rejects unstaged changes to
those inputs because `act` reads the working tree, not the staged snapshot.
Commits that only change documentation do not need `act` or Docker.

## Author a deck

```typst
#import "@preview/touying:0.8.1": config-info, pause, speaker-note
#import "../lib.typ": components, slides, zyclab-theme

#show: zyclab-theme.with(
  aspect-ratio: "16-9",
  progress: true,
  config-info(title: [Cell Painting], author: [ZYCLab]),
)
#slides.title()

= Research questions
== What changes after treatment?
#components.question[Which features distinguish treated cells from controls?]
#pause
#speaker-note[Ask about batch effects.]

#slides.body(title: [Controls], source: [Lab protocol, 2026])[
  Include a vehicle control in each batch.
]
```

### Layout and components

| Function | Use |
| --- | --- |
| `zyclab-theme(..)` | Set aspect ratio, dark mode, fonts, progress and numbers. Pass Touying config dictionaries after the theme defaults. |
| `slides.body[...]` | Use `==` for heading-driven slides or set `title:` explicitly. Pass `config:`, `repeat:`, `composer:` and `setting:` through to the native slide renderer. |
| `slides.title()` | Unnumbered, left-aligned academic cover. Long titles wrap; the heading and spacing compact when needed to keep the cover on one page. |
| `slides.section[..]`, `slides.ending()` | Unnumbered divider and closing pages. A single `=` heading creates a divider. |
| `slides.figure(fig, caption: ..)` | Give one graphic the body space left after the title. The graphic shrinks proportionally and the caption wraps at the normal caption size. |
| `slides.comparison(a, b)`, `slides.equation(eq, terms: ..)` | Two equal composer columns or a centered equation with an optional definition callout. |
| `components.panel(..)`, `components.panels(..)` | Arrange scientific visuals with optional tags and captions. Set the same positive `height:` on panels in a row to give them equal height budgets. |
| `components.definitions(..)` | Format term–description pairs. |
| `components.callout[..]`, `components.finding[..]`, `components.question[..]`, `components.limitation[..]` | Add labeled callouts inside a slide. |
| `slides.references(bibliography(...))` | Flow one native bibliography across slides at caption size. |

Type `slides.` for layouts or `components.` for slide content to browse the
available functions in Tinymist. Import these namespaces explicitly, since
Touying also exports a module named `components`. Layouts and components are
not exported as top-level functions.

Construct images with `image(...)` at the call site so paths resolve from the
deck. A bounded panel reserves caption space first and shrinks the graphic
only when needed. Use `height: auto` for ordinary flow and to put reveal
markers inside a panel. Animate a bounded panel as a unit, or place the
graphic directly in `slides.figure` to let Touying parse the reveals before
fitting it. Supply plot colors for the chosen light or dark canvas.

### Sources, animation, notes and references

- Source and page number have separate columns. Short attributions keep their
  normal footer position. A wrapping attribution uses the available footer
  height and compact leading when needed. For more room, set
  `config: config-page(margin: (bottom: 76pt))` on that slide. For a full DOI,
  use `link(url)` or display a short linked label with `link(url)[DOI]`. Very
  long unbroken ASCII runs receive soft break opportunities, which can appear
  in copied text. The link destination stays intact.
- Use native `pause`, `only` and `uncover` in slide bodies, including inside
  callouts. For one animated function inside another, use a Touying
  `self => ...` body with `utils.only` and `utils.uncover` and set `repeat:`
  when the body does not declare its own step count.
- Touying handles `speaker-note`, `config-common(show-notes-on-second-screen: right)`
  and `config-common(handout: true)`. The other note positions are `top`,
  `bottom` and `left`. The notes view has its own page region. Standard
  audience output displays only the deck.
- Add a single `#slides.references(bibliography("bib.yaml", title: none))`.
  Typst paginates the entries inside one logical references slide. Its first
  page has the heading, and Touying includes continuation pages in the slide
  count. Typst can break a long entry across pages. Use `library(yaml(...))`
  for metadata queries and `register(key)` when a source should also enter the
  bibliography. The [lit-manage README](lit-manage/README.md) documents the
  query contract.
- Ordinary slides follow Touying's breakable default. To diagnose slides
  that must occupy exactly one page, use `config-common(breakable: false)`
  with overflow detection enabled. Break up an overfull slide before export.
  An indivisible plot, table or note may need explicit sizing or less content.

## Local submodule checkout

The relative URL `../lit-manage` in `.gitmodules` describes sibling origins.
For a local clone where the submodule origin is elsewhere, set a per-checkout
URL to a trusted repository that contains the pinned commit.

```sh
LIT_ORIGIN=/path/to/local/lit-manage
git config submodule.lit-manage.url "$LIT_ORIGIN"
git -c protocol.file.allow=always submodule update --init -- lit-manage
```

In an already initialized checkout, inspect `git -C lit-manage remote -v`
before changing any URL. A blanket `git submodule sync` will copy the sibling
URL back into local config. A portable recursive clone needs a reachable
submodule origin with the pinned commit. Git archives omit the submodule.

## Review map

1. [lib.typ](lib.typ) assembles Touying configuration and exposes the
   [slides](theme/slide-api.typ) and [components](theme/component-api.typ)
   namespaces. Function docstrings use Typst markup and Tinymist's parameter
   annotations.
2. [theme/design.typ](theme/design.typ) owns the type scale, spacing and color
   tokens. [theme/frame.typ](theme/frame.typ) draws in slide coordinates, so the
   native notes region keeps its own appearance.
3. [theme/slides.typ](theme/slides.typ) passes each original body to Touying,
   then renders the title and composed body through `setting`.
   [theme/footer.typ](theme/footer.typ) handles the attribution and counters.
4. [theme/components.typ](theme/components.typ) owns callouts, definition
   grids and figure sizing. [The lint workflow](.github/workflows/lint.yml)
   checks the Typst sources, including the examples.
