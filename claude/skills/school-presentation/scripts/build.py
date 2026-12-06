"""Build the whole presentation package into pdfs/ with one command:

    .venv/bin/python -I src/build.py

Sources (edit these, all in md/)            -> outputs (all in pdfs/)
  handout.md                                -> Handout_<TOPIC>.pdf
  presentation_script.md                    -> Presentation_Script_<TOPIC>.pdf
  presentation.typ                          -> Presentation_<TOPIC>.pdf
  keyword_cards_a5.typ (one per speaker)    -> Keyword_Cards_A5_<Name>.pdf
  presentation.typ + presentation_script.md -> Presentation_<TOPIC>.pptx  (backup: slide pictures + script as notes)

Needs: uv pip install --python .venv/bin/python "typst>=0.15" python-pptx
The Markdown step uses the Typst packages @preview/cmarker and @preview/mitex (downloaded by Typst on first use).
If src/figures.py exists, it runs first (draw charts/molecules into md/figures)."""
import os, re, shutil, subprocess, sys, tempfile
import typst

# ---------------------------------------------------------------- CONFIG: edit for each project
TOPIC = "Topic"                                    # used in the file names, e.g. "Asbest_Dioxine_PFAS" or "Recht"
DOCS = {                                           # Markdown file -> (PDF name, language of the text)
    "handout.md": (f"Handout_{TOPIC}.pdf", "de"),
    "presentation_script.md": (f"Presentation_Script_{TOPIC}.pdf", "en"),
}
SLIDES = ("presentation.typ", f"Presentation_{TOPIC}.pdf")
CARDS = ("keyword_cards_a5.typ", [("1", "Keyword_Cards_A5_Speaker1.pdf"), ("2", "Keyword_Cards_A5_Speaker2.pdf")])
PPTX = f"Presentation_{TOPIC}.pptx"                # set to None to skip the PowerPoint backup
# ----------------------------------------------------------------------------------------------

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, ".."))
MD, OUT = os.path.join(ROOT, "md"), os.path.join(ROOT, "pdfs")

# Simple, sober layout for handout and script (A4, Helvetica Neue, captions in italics = small grey)
MD_TEMPLATE = r'''#import "@preview/cmarker:0.1.10"
#import "@preview/mitex:0.2.7": mitex
#set document(title: "TITLE")
#set page(paper: "a4", margin: (x: 2.2cm, y: 2.2cm), numbering: "1")
#set text(font: ("Helvetica Neue", "Helvetica", "Arial"), size: 10.5pt, lang: "LANG")
#set par(leading: 0.62em, spacing: 1.05em, justify: false)
#show heading: set text(weight: "bold")
#show heading.where(level: 1): it => { set text(size: 19pt); it; v(-4pt); line(length: 100%, stroke: 0.5pt + luma(200)); v(4pt) }
#show heading.where(level: 2): it => { v(10pt); set text(size: 14pt); it; v(2pt) }
#show heading.where(level: 3): it => { v(6pt); set text(size: 11.5pt); it }
#show emph: set text(size: 9.5pt, fill: luma(80))
#set table(stroke: (x, y) => (bottom: 0.5pt + luma(190), top: if y == 0 { 0.5pt + luma(190) }), inset: 6pt)
#show table.cell.where(y: 0): set text(weight: "bold")
#show table: set text(size: 9.5pt)
#show table: it => block(breakable: false, it)
#show quote.where(block: true): it => block(above: 0.5em, below: 0.9em, inset: (left: 9pt, y: 3pt), stroke: (left: 1.5pt + luma(200)), text(size: 9.5pt, it.body))
#show link: set text(fill: rgb("#1f4e8c"), ligatures: false, hyphenate: false)
#show math.equation.where(block: true): set block(spacing: 1.1em)
#let img(src, alt: none, ..args) = align(center, image(src, width: if src.contains("mol_") { 45% } else { 74% }))
#cmarker.render(read("FILE"), math: mitex, scope: (image: img), smart-punctuation: false)
'''


def step(name, fn):
    print(f"- {name} ...", end=" ", flush=True)
    fn()
    print("ok")


def md_to_pdf(src, out, lang):
    path = os.path.join(MD, src)
    title = open(path, encoding="utf-8").readline().lstrip("# ").strip().replace('"', "'")
    wrapper = os.path.join(MD, "_" + src + ".typ")
    open(wrapper, "w", encoding="utf-8").write(
        MD_TEMPLATE.replace("TITLE", title).replace("LANG", lang).replace("FILE", src))
    try:
        typst.compile(wrapper, output=os.path.join(OUT, out), root=ROOT)
    finally:
        os.remove(wrapper)


def script_notes():
    """{slide number: notes} from md/presentation_script.md (speaker, time, spoken text without Markdown)."""
    path = os.path.join(MD, "presentation_script.md")
    if not os.path.exists(path):
        return {}
    notes = {}
    for block in re.split(r"(?m)^(?=## Slide \d+:)", open(path, encoding="utf-8").read()):
        m = re.match(r"## Slide (\d+): (.*)", block)
        if not m:
            continue
        time = re.search(r"\*\*\((.*?)\)\*\*", block)
        who = re.search(r"\*\*Speaker:\*\* *(.+)", block)
        body = re.sub(r"\*\*\(.*?\)\*\*|\*\*Speaker:\*\*.*", "", block.split("\n", 1)[1])
        body = re.sub(r'^"|"$', "", body.replace("**", "").replace("---", "").strip()).strip()
        head = f"Slide {m.group(1)}: {m.group(2).strip()}"
        head += f"  |  {who.group(1).strip()}" if who else ""
        head += f"  |  {time.group(1).strip()}" if time else ""
        notes[int(m.group(1))] = head + "\n\n" + re.sub(r"\n{3,}", "\n\n", body)
    return notes


def build_pptx():
    from pptx import Presentation
    from pptx.util import Emu
    tmp = tempfile.mkdtemp()
    try:
        typst.compile(os.path.join(MD, SLIDES[0]), output=os.path.join(tmp, "slide-{0p}.png"), ppi=250, root=ROOT)
        pngs = sorted(f for f in os.listdir(tmp) if f.endswith(".png"))
        notes = script_notes()
        prs = Presentation()
        prs.slide_width, prs.slide_height = Emu(12192000), Emu(6858000)        # 16:9
        for i, f in enumerate(pngs, start=1):
            s = prs.slides.add_slide(prs.slide_layouts[6])
            s.shapes.add_picture(os.path.join(tmp, f), 0, 0, prs.slide_width, prs.slide_height).name = f"Slide {i}"
            if i in notes:
                s.notes_slide.notes_text_frame.text = notes[i]
        prs.save(os.path.join(OUT, PPTX))
    finally:
        shutil.rmtree(tmp, ignore_errors=True)


def main():
    os.makedirs(OUT, exist_ok=True)
    fig = os.path.join(HERE, "figures.py")
    if os.path.exists(fig):
        step("figures", lambda: subprocess.run([sys.executable, "-I", fig], check=True, stdout=subprocess.DEVNULL))
    for src, (out, lang) in DOCS.items():
        if os.path.exists(os.path.join(MD, src)):
            step(out, lambda src=src, out=out, lang=lang: md_to_pdf(src, out, lang))
    if os.path.exists(os.path.join(MD, SLIDES[0])):
        step(SLIDES[1], lambda: typst.compile(os.path.join(MD, SLIDES[0]), output=os.path.join(OUT, SLIDES[1]), root=ROOT))
    if os.path.exists(os.path.join(MD, CARDS[0])):
        for part, out in CARDS[1]:
            step(out, lambda part=part, out=out: typst.compile(
                os.path.join(MD, CARDS[0]), output=os.path.join(OUT, out), root=ROOT, sys_inputs={"part": part}))
    if PPTX and os.path.exists(os.path.join(MD, SLIDES[0])):
        try:
            import pptx  # noqa: F401
            step(PPTX, build_pptx)
        except ImportError:
            print(f"- {PPTX} skipped (install python-pptx for the PowerPoint backup)")
    print("Everything is in pdfs/")


if __name__ == "__main__":
    main()
