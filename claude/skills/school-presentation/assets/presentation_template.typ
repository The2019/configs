// «TOPIC»: slides for the «30»-minute talk
// Build all PDFs (handout, script, these slides, A5 cards, PowerPoint backup):  .venv/bin/python -I src/build.py
// Replace every «…» and the example slides. Keep the style block and the helpers.

// ------------------------------------------------------------------ style
#let ink = rgb("#1c1f23")    // text, lines
#let mute = rgb("#6c7278")   // secondary text, axis labels
#let hair = rgb("#d4d7da")   // separators, light boxes
// one colour per topic group (rename to the topic: e.g. civil / criminal / public law)
#let ga = rgb("#4a5d7a")     // group A: slate blue
#let gb = rgb("#b8730a")     // group B: ochre
#let gc = rgb("#1a7a78")     // group C: teal
// the only font sizes used on content slides
#let fs = (title: 26pt, h: 15pt, body: 14pt, eq: 16pt, small: 12pt, big: 32pt)

#let TITLE = "«Title of the talk»"
#let FOOTER = [«Name 1» and «Name 2»  ·  «Class»  ·  «Subject»]

#set document(title: TITLE, author: ("«Name 1»", "«Name 2»"))
#set page(width: 842pt, height: 473.6pt, margin: 0pt, fill: white)
#set text(font: ("Helvetica Neue", "Helvetica", "Arial"), size: fs.body, fill: ink, lang: "en", hyphenate: false)
#set par(leading: 0.55em, spacing: 0.8em)
#set list(marker: text(fill: mute)[–], body-indent: 7pt, spacing: 0.75em)

#let X0 = 46pt            // left and right margin
#let W = 842pt - 2 * X0   // width of the content (750 pt)
#let H = 336pt            // height of the content
// a content slide: title always at the same place, no page number, no footer
#let slide(title, body) = page({
  place(top + left, dx: X0, dy: 36pt, text(size: fs.title, weight: "medium", tracking: -0.2pt, title))
  place(top + left, dx: X0, dy: 88pt, box(width: W, height: H, body))
})

// ------------------------------------------------------------------ helpers (coordinates inside the content box)
#let at(x, y, body) = place(top + left, dx: x, dy: y, body)
// text block of width w, centred (or left/right aligned) at x
#let lab(x, y, body, w: 150pt, al: center, size: fs.small, fill: ink) = at(
  if al == center { x - w / 2 } else if al == right { x - w } else { x },
  y,
  box(width: w, align(al, text(size: size, fill: fill, body))),
)
#let hd(x, y, body, c: ink) = at(x, y, text(size: fs.h, weight: "medium", fill: c, body))   // sub-heading
#let seg(x1, y1, x2, y2, s: 0.8pt + ink) = at(0pt, 0pt, line(start: (x1, y1), end: (x2, y2), stroke: s))
#let sep(y) = seg(0pt, y, W, y, s: 0.5pt + hair)                                              // separator line
#let bar(x, y, w, h, c) = at(x, y, rect(width: w, height: h, fill: c, stroke: none))
#let dot(x, y, r, c) = at(x - r, y - r, circle(radius: r, fill: c, stroke: none))
#let ring(x, y, r, s) = at(x - r, y - r, circle(radius: r, fill: none, stroke: s))
#let poly(pts, s) = at(0pt, 0pt, curve(stroke: s, curve.move(pts.at(0)), ..pts.slice(1).map(p => curve.line(p))))
#let head(x, y, dir: "r", c: ink, k: 4pt) = at(0pt, 0pt, if dir == "r" {
  polygon(fill: c, (x, y), (x - 1.7 * k, y - k), (x - 1.7 * k, y + k))
} else if dir == "d" { polygon(fill: c, (x, y), (x - k, y - 1.7 * k), (x + k, y - 1.7 * k)) } else {
  polygon(fill: c, (x, y), (x + 1.7 * k, y - k), (x + 1.7 * k, y + k))
})
#let harrow(x1, x2, y, c: ink, s: 1pt) = { seg(x1, y, x2 - 4pt, y, s: s + c); head(x2, y, c: c) }
#let varrow(x, y1, y2, c: ink, s: 1pt) = { seg(x, y1, x, y2 - 4pt, s: s + c); head(x, y2, dir: "d", c: c) }
// chemical formula: digits become subscripts, ^… a superscript:  ch("H2SO4"), ch("Mg^2+")
#let ch(s) = {
  let parts = s.split("^")
  { show regex("\d+"): it => sub(it, size: 0.68em, baseline: 0.22em); parts.at(0) }
  for p in parts.slice(1) { super(p, size: 0.68em, baseline: -0.42em) }
}
// reaction / process arrow with a condition above:  A #to(cond: "600 °C") B
#let to(cond: none, w: 30pt) = context {
  let c = text(size: 9.5pt, fill: mute, cond)
  let ww = calc.max(w.pt(), measure(c).width.pt() + 12) * 1pt
  h(7pt)
  box(width: ww, height: 0.7em, {
    place(top + left, dy: 0.42em, line(length: ww - 4pt, stroke: 0.9pt + ink))
    place(top + left, dx: ww - 6.5pt, dy: 0.42em - 3.2pt, polygon(fill: ink, (6.5pt, 3.2pt), (0pt, 0pt), (0pt, 6.4pt)))
    if cond != none { place(top + center, dy: 0.42em - 14pt, box(width: ww, align(center, c))) }
  })
  h(7pt)
}
#let num(body, c: ink, size: fs.big) = text(size: size, weight: "medium", fill: c, tracking: -0.5pt, body)
#let th(body) = text(size: fs.small, fill: mute, body)
#let plain-table(cols, size: fs.body, header: true, pad: 7pt, ..cells) = {
  set text(size: size)
  table(
    columns: cols,
    inset: (x, y) => (left: 0pt, right: if x == cols.len() - 1 { 0pt } else { 12pt }, y: pad),
    stroke: (x, y) => (bottom: if y == 0 and header { 0.9pt + ink } else { 0.5pt + hair }),
    align: left + horizon,
    ..cells,
  )
}
// small arrow between two numbers:  num[0.1 #ar(ga) 0.01]
#let ar(c) = box(width: 30pt, height: 0.7em, inset: (x: 4pt), {
  place(top + left, dy: 0.38em, line(length: 19pt, stroke: 2pt + c))
  place(top + left, dx: 14pt, dy: 0.38em - 5pt, polygon(fill: c, (9pt, 5pt), (0pt, 0pt), (0pt, 10pt)))
})
// Title and thank-you slide: white like every other slide (no dark covers – the user wants one consistent look),
// big ink title and ONE large faint symbol that fits the topic
// (law: "§", chemistry: an element symbol or formula, history: a year …). Set MOTIF per project.
// Do not reuse a motif from another project (the asbestos spiral only fit the asbestos talk).
#let MOTIF = [«§»]
#let cover(big, sub) = page({
  place(top + left, dx: 560pt, dy: 30pt, box(width: 260pt, height: 420pt, align(center + horizon,
    text(size: 330pt, weight: "bold", fill: ga.transparentize(85%), MOTIF))))
  place(top + left, dx: X0, dy: 150pt, box(width: 520pt, {
    set par(leading: 0.42em)
    big
    v(-10pt)
    text(size: 18pt, fill: mute, sub)
  }))
  place(top + left, dx: X0, dy: 425pt, text(size: 11.5pt, fill: mute, FOOTER))
})

// ================================================================== 1 title
#cover(text(size: 46pt, weight: "bold", tracking: -0.9pt)[«Title line 1» \ «title line 2»], [«One-line subtitle»])

// ================================================================== 2 agenda (no names here)
#slide("What we will talk about")[
  #let item(x, y, n, t) = { at(x, y, text(size: 26pt, weight: "medium", fill: mute, str(n))); at(x + 40pt, y + 5pt, text(size: 21pt, t)) }
  #item(0pt, 34pt, 1, [«Part 1»])
  #item(0pt, 84pt, 2, [«Part 2»])
  #item(0pt, 134pt, 3, [«Part 3»])
  #item(390pt, 34pt, 4, [«Part 4»])
  #item(390pt, 84pt, 5, [«Part 5»])
  #item(390pt, 134pt, 6, [«Part 6»])
  #sep(252pt)
  #at(0pt, 276pt, text(size: 17pt)[In every part: #h(8pt) #text(fill: ga, weight: "medium")[«Group A»] → #text(fill: gb, weight: "medium")[«Group B»] → #text(fill: gc, weight: "medium")[«Group C»]])
]

// ================================================================== 3 three columns (introduction / overview)
#slide("Introduction")[
  #let col(x, c, name, pic, ..lines) = {
    at(x, 0pt, box(width: 220pt, height: 104pt, align(left + horizon, pic)))
    at(x, 116pt, text(size: 20pt, weight: "medium", fill: c, name))
    at(x, 146pt, box(width: 222pt, stack(spacing: 10pt, ..lines.pos())))
  }
  // a picture: replace the ring by image("figures/«file».svg", width: 200pt)
  #col(0pt, ga, [«Group A»], box(width: 110pt, height: 104pt, ring(52pt, 52pt, 40pt, 3pt + ga)), [«fact 1»], [«fact 2»], [«fact 3»])
  #col(266pt, gb, [«Group B»], box(width: 110pt, height: 104pt, ring(52pt, 52pt, 40pt, 3pt + gb)), [«fact 1»], [«fact 2»], [«fact 3»])
  #col(532pt, gc, [«Group C»], box(width: 110pt, height: 104pt, ring(52pt, 52pt, 40pt, 3pt + gc)), [«fact 1»], [«fact 2»], [«fact 3»])
  #sep(252pt)
  #lab(0pt, 281pt, [«what they have in common»], w: 190pt, al: left, size: fs.body)
  #harrow(198pt, 246pt, 288pt)
  #lab(266pt, 281pt, [«next step»], w: 220pt, al: left, size: fs.body)
  #harrow(482pt, 520pt, 288pt)
  #lab(532pt, 281pt, [«result»], w: 220pt, al: left, size: fs.body)
]

// ================================================================== 4 process steps (all boxes the same style)
#slide("«Procedure of …»")[
  #let bw = 158pt
  #let step(i, t, body) = {
    let x = i * 197pt
    at(x, 0pt, rect(width: bw, height: 44pt, fill: ga, stroke: none, align(center + horizon, text(fill: white, size: 16pt, weight: "medium", t))))
    at(x, 56pt, box(width: bw, text(size: fs.body, body)))
    if i < 3 { harrow(x + bw + 8pt, x + 189pt, 22pt) }
  }
  #step(0, [«Step 1»], [«one short line»])
  #step(1, [«Step 2»], [«one short line»])
  #step(2, [«Step 3»], [«one short line»])
  #step(3, [«Step 4»], [«one short line»])
  #sep(150pt)
  // big numbers row
  #let big(x, n, c, t) = { at(x, 172pt, num(c: c)[#n]); at(x, 216pt, box(width: 220pt, text(size: fs.body, t))) }
  #big(0pt, [«number»], ga, [«what the number means»])
  #big(266pt, [«number»], gb, [«what the number means»])
  #big(532pt, [«number»], gc, [«what the number means»])
]

// ================================================================== 5 timeline
#slide("«History / Discovery»")[
  #let px(y) = 104pt + (y - 1900) * 4.9pt    // 1900 → 104 pt, 2030 → 741 pt (inside W = 750 pt)
  #let row(y, c, name, evs) = {
    at(0pt, y - 9pt, text(size: fs.h, weight: "medium", fill: c, name))
    seg(px(1900), y, px(2030), y, s: 1pt + c.lighten(45%))
    for (yr, t, up) in evs {
      dot(px(yr), y, 4.5pt, c)
      let w = 110pt
      if up { at(px(yr) - w / 2, y - 46pt, box(width: w, height: 38pt, align(center + bottom, text(size: fs.small)[*#yr*\ #t]))) }
      else { at(px(yr) - w / 2, y + 9pt, box(width: w, align(center, text(size: fs.small)[*#yr*\ #t]))) }
    }
  }
  #row(60pt, ga, [«Group A»], ((1920, [«event»], true), (1960, [«event»], false), (2001, [«event»], true)))
  #row(170pt, gb, [«Group B»], ((1935, [«event»], true), (1990, [«event»], false), (2020, [«event»], true)))
  #for y in (1900, 1925, 1950, 1975, 2000, 2025) { lab(px(y), 262pt, str(y), fill: mute, w: 50pt) }
  #seg(px(1900), 256pt, px(2030), 256pt, s: 0.5pt + hair)
  #at(0pt, 296pt, text(size: fs.body)[«one sentence with the key message, e.g. 1990 − 1899 = *91 years*»])
]

// ================================================================== 6 table + simple bar chart
#slide("«Comparison of …»")[
  #hd(0pt, 0pt)[«Table heading»]
  #at(0pt, 30pt, box(width: 400pt, plain-table((120pt, 1fr, 1fr),
    [], th[«column 1»], th[«column 2»],
    text(fill: ga, weight: "medium")[«A»], [«value»], [«value»],
    text(fill: gb, weight: "medium")[«B»], [«value»], [«value»],
    text(fill: gc, weight: "medium")[«C»], [«value»], [«value»])))
  #let x0 = 500pt
  #let y0 = 262pt
  #hd(x0 - 20pt, 0pt)[«Chart heading, unit»]
  #for (i, (n, v, c)) in (("«A»", 350, ga), ("«B»", 439, gb), ("«C»", 481, gc)).enumerate() {
    let x = x0 + i * 82pt
    bar(x, y0 - v * 0.43pt, 52pt, v * 0.43pt, c)
    lab(x + 26pt, y0 - v * 0.43pt - 19pt, text(weight: "medium", size: fs.body, str(v)), w: 60pt)
    lab(x + 26pt, y0 + 8pt, text(size: fs.body, n), w: 80pt)
  }
  #seg(x0 - 20pt, y0, x0 + 236pt, y0, s: 0.9pt + ink)
]

// ================================================================== 7 conclusion
#slide("Conclusion")[
  #at(0pt, 0pt, box(width: W, plain-table((110pt, 1fr, 1fr, 1fr), size: 16pt, pad: 11pt,
    [], th[«question 1»], th[«question 2»], th[«question 3»],
    text(fill: ga, weight: "medium")[«A»], [«answer»], [«answer»], [«answer»],
    text(fill: gb, weight: "medium")[«B»], [«answer»], [«answer»], [«answer»],
    text(fill: gc, weight: "medium")[«C»], [«answer»], [«answer»], [«answer»])))
  #at(0pt, 204pt, box(width: 640pt, text(size: 23pt, weight: "medium", tracking: -0.2pt)[«One closing sentence the audience should remember.»]))
]

// ================================================================== 8 thank you (same look and footer as the title)
#cover(text(size: 54pt, weight: "bold", tracking: -1pt)[Thank you], [Questions?])

// ================================================================== 9 sources (always last)
#let sources = (
  ([«Organisation (year): title»], "https://example.org/«checked-link»"),
  ([«Organisation (year): title»], "https://example.org/«checked-link»"),
)
#slide("Sources")[
  #set par(leading: 0.42em, spacing: 0pt)
  #let entry(i) = {
    let (t, u) = sources.at(i)
    block(below: 9pt, breakable: false, { text(size: 10.5pt, weight: "medium")[#(i + 1). #t]; linebreak(); text(size: 8pt, fill: mute, link(u, u)) })
  }
  #let half = calc.ceil(sources.len() / 2)
  #grid(columns: (1fr, 1fr), column-gutter: 26pt,
    { for i in range(half) { entry(i) } }, { for i in range(half, sources.len()) { entry(i) } })
]
