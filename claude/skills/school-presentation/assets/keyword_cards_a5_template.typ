// Keyword cards (Stichwortkarten): one A5 page (landscape) per slide, one PDF per speaker.
// Card numbers 1..SPLIT belong to speaker 1, the rest to speaker 2 (set SPLIT below and in src/build.py).
// Build everything:  .venv/bin/python -I src/build.py
// Rules: keyword lines in the same order as the paragraphs of the script; 4–7 lines; a long slide gets
// two cards with the same number; the last card of speaker 1 ends with the hand-over.
#let speaker1 = "«Name 1»"
#let speaker2 = "«Name 2»"
#let SPLIT = 11

#let ink = rgb("#1c1f23")
#let mute = rgb("#6c7278")
#let hair = rgb("#c9cdd1")
// same group colours as the slides
#let colors = (ga: rgb("#4a5d7a"), gb: rgb("#b8730a"), gc: rgb("#1a7a78"), all: ink)

#set document(title: "Keyword cards A5")
#set page(paper: "a5", flipped: true, margin: (x: 14mm, top: 12mm, bottom: 10mm))
#set text(font: ("Helvetica Neue", "Helvetica", "Arial"), size: 21pt, fill: ink, lang: "en", hyphenate: false)
#set par(leading: 0.5em, spacing: 0.6em)
#set list(marker: text(fill: mute)[–], body-indent: 9pt, spacing: 1.0em)

// chemical formulas if needed: ch("H2O")
#let ch(s) = {
  let parts = s.split("^")
  { show regex("\d+"): it => sub(it, size: 0.68em, baseline: 0.22em); parts.at(0) }
  for p in parts.slice(1) { super(p, size: 0.68em, baseline: -0.42em) }
}

// (slide number, title, time, colour key, keyword lines)
#let cards = (
  (1, [Title], [0:00–0:15], "all", (
    [good morning],
    [*we*: «Name 1» + «Name 2»],
    [topic: «topic in a few words»],
  )),
  (2, [What we will talk about], [0:15–0:45], "all", (
    [our plan: *«n» points*],
    [#speaker1: «parts»],
    [#speaker2: «parts»],
    [every part: «A» → «B» → «C»],
  )),
  (3, [«Slide title»], [0:45–2:00], "ga", (
    [*«A»*: «fact», «fact» → «consequence»],
    [«year» «person»: «what happened»],
    [*«B»*: «fact»],
    [*«C»*: «fact»],
    [«common pattern»],
  )),
  (SPLIT, [«Last slide of speaker 1»], [14:00–15:30], "gc", (
    [«keyword»],
    [«keyword»],
    [*hand over to #speaker2*],
  )),
)

// Which cards to print: "1" = speaker 1, "2" = speaker 2, "all" = everything (set by src/build.py).
#let part = sys.inputs.at("part", default: "all")
#let wanted(n) = part == "all" or (part == "1" and n <= SPLIT) or (part == "2" and n > SPLIT)

#for (n, title, time, col, keys) in cards.filter(c => wanted(c.at(0))) {
  page({
    grid(columns: (auto, 1fr), column-gutter: 10pt, align: (left + horizon, left + horizon),
      text(size: 30pt, weight: "bold", fill: colors.at(col), str(n)), text(size: 18pt, weight: "bold", title))
    v(2mm)
    line(length: 100%, stroke: 0.6pt + hair)
    v(3mm)
    // 21 pt; a card with a lot of text shrinks (down to 16 pt) so it stays on one page
    context {
      let w = 210mm - 28mm               // A5 landscape minus side margins
      let avail = 148mm - 22mm - 62pt    // minus top/bottom margins and the title line
      let fits(sz) = measure(block(width: w, { set text(size: sz); list(..keys) })).height <= avail
      let sz = (21pt, 20pt, 19pt, 18pt, 17pt, 16pt).find(fits)
      set text(size: if sz == none { 16pt } else { sz })
      list(..keys)
    }
  })
}
