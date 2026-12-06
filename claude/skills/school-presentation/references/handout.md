# Handout (Ausarbeitung), sources and AI declaration

Template: `assets/handout_template.md`. Built to PDF by `src/build.py` (cmarker + mitex inside Typst).

## Form

- Simple Markdown, in the style of the previous year's handout if the user has one. The language is the one the assignment asks for (often German even when the talk is English).
- Title line, then names and class in bold, then a short table of contents ("Inhaltsverzeichnis") as a numbered list.
- Numbered chapters following the assignment's required points (e.g. Einleitung, Struktur, Entdeckung, Herstellung, Verwendung, Entsorgung, Abbau, Bedeutung, Zusammenfassung), then "Quellenverzeichnis" and "KI-Deklaration".
- Every figure, table and equation is numbered and has an italic caption line directly below it: `_Abbildung 3: …_`, `_Tabelle 2: …_`, `_Gleichung 5: …_`. The assignment usually requires that each figure is also explained in the text.
- Equations in LaTeX for mitex: `$$\mathrm{2\ Ca_3SiO_5 + 7\ H_2O} \xrightarrow{\text{Hydratation}} \mathrm{…}$$`. Conditions go over the arrow. Check that every equation is balanced (count atoms per element) – students get asked about it.
- Numbers in German: decimal comma, thin units with a non-breaking space (`5 µg/kg`, `§ 24a`) so a number never breaks away from its unit. In Markdown use the real NBSP character (U+00A0).
- Keep italics only for captions (the template styles `emph` as caption text); use bold for emphasis in the text.
- Tables: short cells, a column header that fits every row (if one row is not a "Stoff", rename the header or drop the row), at most ~4 columns. Tables are kept on one page.
- Start the source list on a new page if its heading would otherwise sit alone at the bottom: `<!--raw-typst #pagebreak()-->`.
- Length: as the assignment says (e.g. "10 Seiten", source list not counted). Report the page count after each build.

## Level of the content

- Simple words for students with little background; explain each technical term once.
- Show the level the class should reach: definitions, structure, a few balanced equations with conditions, small own calculations, tables of key values. Leave out what the user says is not needed (in the first project: molar masses were removed everywhere on request).
- Remove tangents that don't fit the class (e.g. links to the students' own specialisation if the user calls them unnecessary) but keep the examples.

## Citations and sources

- No "(Author, year)" in brackets in the running text. Facts stay, the source goes into the table.
- The Quellenverzeichnis is a table: `| Nr. | Quelle | Link |` with the most important websites only (10–20), each with a full link written as an autolink `<https://…>` so it is clickable over all lines of a wrapped URL in the PDF.
- Every link must be checked (web search/fetch) before it goes in. EUR-Lex laws work well as ELI links (`https://eur-lex.europa.eu/eli/reg/2019/1021/oj`); Austrian laws via RIS.
- Add a line like "Links geprüft im <Monat Jahr>".
- If the assignment also wants books ("auch Bibliotheken"), remind the user that a library source is still missing – do not invent one.

## KI-Deklaration

A small table plus the prompts:

```markdown
| Werkzeug | Version und Einstellung | Lizenz |
|---|---|---|
| Claude (Anthropic), in Claude Code | Claude <model and version>, Denkaufwand „<setting the user names>“ | proprietär, Nutzung nach den Bedingungen von Anthropic |

### Verwendete Prompts

1. <date> – <what it was for>:

   > <the real prompt, verbatim; shortened parts marked with […]>
```

- Use the model name and setting the user tells you.
- List only prompts that concern this document (handout prompts in the handout; slides/script prompts belong to the presentation).
- Recover lost prompts from `~/.claude/projects/<project-folder>/*.jsonl` (entries with `"type": "user"`, text content). Quote them exactly, typos included.
- A longer "working" version of a short prompt may be added below it, labelled as a summary ("Ausführliche Fassung: … Zusammengefasst lauten die Vorgaben so:"), never as a replacement.
