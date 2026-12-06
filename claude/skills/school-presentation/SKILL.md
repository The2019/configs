---
name: school-presentation
description: Build a complete school presentation package on any topic (chemistry, law/Recht, biology, history, technology …) for an HTL / secondary-school class talk - a German or English handout (Ausarbeitung), a spoken presentation script for one or two speakers, 16:9 slides in Typst, printable A5 keyword cards (Stichwortkarten) per speaker, a PowerPoint backup, a source list with checked links and an AI declaration (KI-Deklaration). Use this skill whenever the user wants to prepare a Referat, Präsentation, Handout, Ausarbeitung, Vortrag, talking script, Stichwortzettel or slides for school or university, mentions an assignment sheet (Angabe) with rules like "30 min, max. 20 Folien, 10 Seiten Handout", or asks to continue, restyle or rebuild any part of such a package, even if they only name one piece (e.g. "make me A5 cards" or "write the script for slide 5").
---

# School presentation package

This skill captures a workflow that was refined over a full project with many rounds of student feedback. It produces five things that must always agree with each other:

| Piece | Source (edit this) | Output |
|---|---|---|
| Handout / Ausarbeitung | `md/handout.md` | `pdfs/Handout_<Topic>.pdf` |
| Talking script | `md/presentation_script.md` | `pdfs/Presentation_Script_<Topic>.pdf` |
| Slides (16:9) | `md/presentation.typ` | `pdfs/Presentation_<Topic>.pdf` |
| A5 keyword cards, one PDF per speaker | `md/keyword_cards_a5.typ` | `pdfs/Keyword_Cards_A5_<Name>.pdf` |
| PowerPoint backup (slide pictures + script as notes) | built from the two above | `pdfs/Presentation_<Topic>.pptx` |

Everything the user edits lives in `md/`, everything generated lives in `pdfs/`, and **one command rebuilds all of it**: `.venv/bin/python -I src/build.py`. Students lose track fast when files are spread over several folders, so keep this layout.

## Step 0 – Read the assignment and set up

1. **Find and read the assignment sheet (Angabe)** before writing anything. Extract: language of talk and handout, talk length, maximum number of slides, handout length (and whether the source list counts), required source format, AI-declaration rules, number of speakers, the required topic points (e.g. "Struktur, Entdeckung, Herstellung …"). Quote these rules back to the user in a short list – they are the grading criteria. If the user shows last year's work (handout, script, slides), read it too: it shows the expected level and style, and the user will expect a similar look.
2. **Ask only what you cannot find**: speakers' full names and class, who talks which part, the date, whether a previous-year example exists. A one-line question is fine; do not interview.
3. **Set up the project** by copying the templates from this skill:
   ```bash
   SK=~/.claude/skills/school-presentation
   mkdir -p md md/figures pdfs src
   cp $SK/assets/presentation_template.typ md/presentation.typ
   cp $SK/assets/keyword_cards_a5_template.typ md/keyword_cards_a5.typ
   cp $SK/assets/script_template.md md/presentation_script.md
   cp $SK/assets/handout_template.md md/handout.md
   cp $SK/scripts/build.py src/build.py
   cp $SK/scripts/render_pdf.js src/render_pdf.js      # macOS: PDF pages -> PNG for checking
   ```
   Then edit the `CONFIG` block at the top of `src/build.py` (topic slug, file names, speakers, which card numbers belong to which speaker).
   Placeholders are `«…»` in the Typst files and `[…]` in the Markdown files. Never write `<…>` as a placeholder: Typst reads it as a label and Markdown as an HTML tag, and the build fails.
4. **Python environment**: `uv venv .venv` then `uv pip install --python .venv/bin/python "typst>=0.15" python-pptx` (add `matplotlib` if you draw charts). The Markdown→PDF step uses the Typst packages `@preview/cmarker` and `@preview/mitex`, which Typst downloads on first use; the Homebrew `typst` CLI may be too old for cmarker, so always compile through the Python `typst` package. Installing packages downloads files – say what you install and get the user's OK first.

## Step 1 – Research and facts

- **Only use facts you actually read in a source in this project**, and keep a list of where each fact came from (author/organisation, year, link). Students get graded on correctness, and the teacher checks numbers.
- **Check every link before it goes into a source list** (web search or fetch). Never invent a URL, DOI or author. If a fact cannot be confirmed, leave it out or say it is uncertain.
- When you find an error later (e.g. "8 samples in 2025" was really "8 samples in 2021–2025"), **fix it in every piece at once**: handout, script, slides, cards. Grep for the old value.
- When the user says something is wrong, check it before changing it. If the original was correct (e.g. a compound or law that really exists), explain why in plain words and improve the wording instead of breaking the content.
- Mark own calculations as such in the handout ("eigene Rechnung") but keep them short.

## Step 2 – Order of work

Build in this order, and let the user check each piece before the next depends on it:

1. **Handout** (it is the deepest text and the base for everything else) → details in `references/handout.md`.
2. **Script** (what is said, slide by slide) → section below.
3. **Slides** – only after the user has checked the script; slides are *built from the script*, not the other way round → `references/slides.md`.
4. **A5 cards** – keywords from the script, in the script's order.
5. **PowerPoint backup** and the final full build.

After every change: rebuild, **render the changed pages to PNG and look at them** (`osascript -l JavaScript src/render_pdf.js "$PWD/pdfs/X.pdf" /tmp/png`), then report what changed. Students notice overlapping text, orphan words ("km²" alone on a line) and things running off the page immediately.

## The talking script

Format per slide (Markdown, simple, English or the talk language):

```markdown
## Slide 5: Structure of Asbestos

**(2:00–3:45 minutes)**

**Speaker:** Theo

"First paragraph = first keyword line on the A5 card.

Second paragraph = second keyword line. …"

---
```

- **Timing**: calibrate to a real speaking pace. A measured reference: a student talk had ~2,980 spoken words in 18 minutes ≈ **165 words per minute**. For 30 minutes aim for ~4,400–4,600 spoken words, which leaves room for pauses and pointing. Give each slide a time range; the ranges must add up exactly to the talk length.
- **Two speakers**: split by whole parts (e.g. Speaker 1: structure, discovery, production; Speaker 2: use, disposal, degradation, health). Add a "**Speaker:**" line to every slide, a hand-over sentence at the end of the first part ("That brings me to the end of my part. Liam will now continue with …") and a thank-you at the start of the second part ("Thank you, Theo."). Use "we/our" on shared slides (intro, conclusion, thanks).
- **One paragraph per card keyword line, in the same order** as the A5 card. This was the single most requested fix: when the script and the card list things in a different order, the speaker gets lost. If you change the order on one, change the other.
- **No jumping inside a slide**: if the topic has several groups (e.g. three substances, three laws), finish group 1 completely, then group 2, then group 3, then the shared conclusion. Same rule for time: tell history in chronological order.
- **Things removed from slides go into the speech.** Small explanatory notes ("EU: electron microscope by 2029 because …") do not belong on the slide; make sure each one is in the spoken text.
- No "On the slide:" lines in the final script (useful while drafting, but the user found them noise).
- Simple words, short sentences; spell out how to say numbers if helpful ("1900 (nineteen hundred)"); fix typos when you touch a slide.

## The A5 keyword cards

Template: `assets/keyword_cards_a5_template.typ`.

- **A5 landscape, one card per slide**: big slide number in the group colour, slide title, a thin line, then 4–7 keyword lines. Nothing in the top-right corner (no speaker name, no time – the user removed them).
- Keywords: short fragments with arrows and numbers (`1990 ban → *91 years*`), bold for the one thing not to forget, the hand-over as the last line of the last card of speaker 1.
- Text is 21 pt and **auto-shrinks to at most 16 pt** when a card has more text, so every card stays on one page. If a slide needs more than that (a long timeline), **split it into two cards with the same number** ("8 Discovery: asbestos", "8 Discovery: dioxins and PFAS") rather than cramming.
- **One PDF per speaker** (`sys_inputs={"part": "1"}` / `"2"`), so each prints only their own cards.
- When the user asks for "more information" on a card, take it from the script paragraph by paragraph, so card and script stay aligned.

## Slides, pictures, design

Read `references/slides.md` before building or restyling slides. The short version:

- Typst, 16:9 (842 × 473.6 pt), Helvetica Neue, white background, simple and sleek, explicitly **not "AI-looking"**: no gradients, no decorative stripes, no icons-in-circles, no emoji.
- **Few colours**: ink, one grey, a hairline grey, and **one colour per topic group** (e.g. one per substance / per area of law). The same kind of element always gets the same colour; never mix black and coloured boxes for steps of one process.
- **One type scale**: title 26 pt, slide sub-heading 15 pt medium, body 14 pt, formulas 16 pt, diagram labels 12 pt, big numbers 32 pt. No other sizes.
- **No page numbers, no section/navigation bar, no "Sources:" line on each slide.** All sources go on the last slide.
- Slide 1 title (names, class, subject in a grey footer), slide 2 agenda ("What we will talk about", numbered parts, no names), content slides with **plain titles that match the agenda parts** ("Structure of asbestos", "Disposal of dioxins and PFAS" – not clever phrases), conclusion, thank-you slide with the **same footer as the title slide**, **sources slide last**.
- **Layout follows the speaking order**: what is said first sits top/left.
- Pictures are own drawings made in Typst (shapes, arrows, timelines, process steps, tables, bar charts) or with matplotlib/RDKit; no "made with program X" or "eigene Darstellung" under pictures unless the user wants it. Foreign pictures need a source on the sources slide.
- Respect the slide limit from the assignment (title, agenda, thanks and sources count as slides). If the user's wishes push past it, say so once and let them decide.

## Handout, sources, AI declaration

Read `references/handout.md`. Key points: simple Markdown in the style of last year's handout; numbered chapters, figures, tables and equations with captions; no author-year citations in brackets in the text; a **source table with the most important websites and full clickable links** at the end; a **KI-Deklaration** with tool name, version and settings, licence and the **real prompts** used.

**Never invent the prompts.** If the user lost them, recover the real ones from the session logs (`~/.claude/projects/<project>/*.jsonl`, user messages) and quote them verbatim (shortened with […] if needed). If the user wants a "better" prompt, add a clearly labelled summary *under* the real one ("Ausführliche Fassung: …"), never instead of it – the teacher may check.

## Build and PowerPoint backup

`src/build.py` (from `scripts/build.py`) does, in order: optional figure script (`src/figures.py` if it exists) → handout and script (Markdown → PDF via cmarker) → slides → one A5 card PDF per speaker → PowerPoint backup. The PowerPoint is one 250-ppi picture per slide (looks exactly like the PDF, fonts don't matter) with the script text of that slide as speaker notes; tell the user the slide text is not editable in PowerPoint and links are only clickable in the PDF.

## Working with the user

- The user writes quickly, mixing German and English, with typos – read for intent. Follow the project's CLAUDE.md for the answer language.
- When a request is ambiguous between "the script" and "the cards" (or similar), check which file actually changed on disk (`ls -l`, `diff` against your last version) before editing.
- Keep closing messages short: what changed, where, what was checked, what is still open (e.g. "22 slides is two over the limit of 20").
- Do not commit unless asked.
