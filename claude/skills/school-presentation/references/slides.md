# Slides: setup, design and pictures

Template: `assets/presentation_template.typ`. It contains the style block, the drawing helpers and one example of every slide type below. Copy it, then replace the example slides with real ones.

## Contents
1. Page and type
2. Colours
3. Slide order and titles
4. Slide types that work
5. Pictures and drawings
6. Things the user rejected
7. Checking

## 1. Page and type

- Page 842 × 473.6 pt (16:9), margin 0; content box starts at x = 46 pt, y = 88 pt, width 750 pt, height 336 pt. Titles sit at y = 36 pt, 26 pt medium, on every content slide at the same place.
- Font: `("Helvetica Neue", "Helvetica", "Arial")`, `hyphenate: false`.
- Type scale (use these and nothing else on content slides):

| Use | Size |
|---|---|
| Slide title | 26 pt medium |
| Sub-heading inside a slide ("What counts as a fibre?") | 15 pt medium |
| Body text, labels next to drawings | 14 pt |
| Formulas / equations | 16 pt |
| Small diagram labels (axis ticks, timeline events, chips) | 12 pt |
| Big numbers (stat callouts) | 32 pt medium, group colour |
| Table header (`th`) | 12 pt grey |

The template defines these as `fs.title`, `fs.h`, `fs.body`, `fs.eq`, `fs.small`, `fs.big`.

## 2. Colours

- `ink` #1c1f23 for text and lines, `mute` #6c7278 for secondary labels, `hair` #d4d7da for separators and light boxes.
- One colour per topic group, muted and distinct, e.g. slate blue #4a5d7a, ochre #b8730a, teal #1a7a78 (a fourth could be a muted red #a3352c). Use the group colour for the group's name, its big numbers and its drawing.
- Consistency matters more than variety: all steps of one process in the same box style (e.g. all `hair` boxes with ink text); never one black box and one coloured box next to each other unless they mean different things. Avoid a red/black mix for decoration.

## 3. Slide order and titles

1. Title slide (`cover`): **white like all other slides** (a user rejected dark title slides next to white content slides as inconsistent), big two-line title in ink, one grey subtitle, footer `Names · Class · Subject`, and **one large faint symbol that fits the topic** on the right (`MOTIF`: "§" for law, an element symbol for chemistry …). Never carry a motif over from another project – a user rejected the asbestos-fibre spiral on a law talk as "just wrong".
2. Agenda "What we will talk about": numbered parts in two columns, one line at the bottom for the order inside every part ("In every part: A → B → C"). No speaker names, no "focus: …".
3. Introduction / overview.
4. Content slides – titles plain and matching the agenda: "Structure of X", "Discovery", "Production of X", "Use of X and Y", "Disposal of …", "Degradation of …", "Health effects of …". For a law topic: "Legal basis", "Who is affected", "Rights and duties", "Procedure", "Penalties", "Case example" …
5. Conclusion (a summary table or 3 big statements plus one closing sentence).
6. Thank you (same look, motif and footer as the title slide, "Questions?" in grey).
7. Sources (last): numbered list in two balanced columns, title 10.5 pt + full link 8 pt grey, links clickable with `link(u, u)`.

The slide count includes title, agenda, thanks and sources.

## 4. Slide types that work

- **Three columns** for three groups (picture or drawing, coloured name, three short lines), with one line underneath that connects them.
- **Process steps**: equal boxes with arrows (`harrow`), one short line of text under each box.
- **Big numbers**: three columns, each a 32 pt number in the group colour and 2–3 lines of explanation.
- **Timeline**: one line per group, dots with year + 2-word label above/below alternately, year axis at the bottom, one sentence below the axis.
- **Formula / equation slides**: equation at 16 pt with the condition above the arrow (`to(cond: "600 to 800 °C")`), at most 2–3 equations per slide.
- **Table + chart**: a plain table (`plain-table`, header line in ink, hairlines between rows) next to a simple bar chart drawn with `bar`.
- **Picture slide**: `image("figures/x.svg", width: …)` on one side, 3–4 labelled points on the other.

Place things in speaking order (top → bottom, left → right). Keep about 20 pt between blocks and use `seg(0pt, y, W, y, s: 0.5pt + hair)` as a separator between the top and bottom half.

## 5. Pictures and drawings

- Prefer own drawings: Typst shapes (`at`, `bar`, `dot`, `ring`, `poly`, `harrow`, `varrow`) for schemes, machines, timelines and flow charts; matplotlib for real data charts (save SVG with `svg.fonttype: path`); RDKit for chemical structures.
- **Draw symmetric things symmetric**: a belt needs a roller at both ends, centred in the rounded ends; chains of atoms or boxes in a straight line, not tilted. For molecules, set the 2-D coordinates by hand (chain on one horizontal line, substituents straight up/down) – automatic layouts tilt long chains.
- Captions/labels: say what is shown, not how it was made. No "eigene Darstellung", "drawn with RDKit" unless the user asks.
- Foreign images (photos, scans of laws, logos) need a source entry on the sources slide; prefer to redraw.
- Molecule/figure files live in `md/figures/` so `md/presentation.typ` finds them with `image("figures/…")`.

## 6. Things the user rejected (do not do)

- Page numbers, a section/navigation bar at the bottom, "Sources: …" lines on content slides.
- Small grey explanatory notes on slides (move them into the script).
- Five different font sizes and many colours on one slide.
- Clever/marketing slide titles ("A chain wrapped in fluorine") instead of plain ones.
- Names on the agenda slide; "focus on X" statements anywhere.
- Text that overflows the slide, overlaps a drawing, or breaks a unit from its number.

## 7. Checking

After every build, render the slides (`osascript -l JavaScript src/render_pdf.js "$PWD/pdfs/Presentation_X.pdf" /tmp/png`) and look at every changed slide: overflow at the right edge (long equations!), overlaps, wrapped words, uneven columns, a box that is not centred. Fix, rebuild, look again.
