# Executive materials: rules for future updates

Four PDFs (resume, full CV, executive bio, board value proposition) built
with LuaLaTeX from one style. Audience: boards and early-stage biotech,
not academic committees. Build/maintenance how-to: README.md.

## Wording
- Text in `content/` comes from the Hagins documents (`../Hagins_updates/`)
  and is final. Never rewrite, shorten or add. If something doesn't fit or
  facts differ between documents, tell the user and let them decide.
- Every difference from the source is logged in CHANGES.md and allowed in
  `tools/compare_text.py` (SUBSTITUTIONS, skip, allowed_extra). Keep the
  three in step.
- Always "Human Frontier Science Program" (never "Human Frontiers").
- Contact details live only in `facts.tex`. Phone is (301) 233-2991.

## Style (style/dmcexec.sty, chosen 2026-12-21: "classic", Amethyst)
- US Letter. Margins 0.75 in sides, 0.65 in top, 0.85 in bottom with a
  footer (0.6 in without). The bio alone uses 0.5/0.7 in to stay on one page.
- Body: Public Sans 10.5 pt on 13.5 pt, ragged right, few hyphens. Never
  below 10.5 pt.
- Headings: Archivo. Name 24 pt SemiBold; tagline Archivo Medium 10.5 pt,
  Title Case, Iron; section heads spaced capitals in Amethyst with an Ash
  hairline; subsections Archivo 11 pt Charcoal.
- Colors (Ridgeline palette): Charcoal #1C1B1F text, Iron #55525C secondary,
  Ash #D9D7DD rules and separators, Amethyst #7B4FBF the only accent.
  No logos, photos, icons, skill bars or sidebars.
- Fonts come from `fonts/` (static Archivo, Public Sans; OFL). No system fonts.
- Footer "Deanna M. Church — p. X of Y" on multi-page documents only
  (resume, CV, board VP). Tagline on resume and CV only. Visible title on
  the bio and board VP only.
- Date ranges with en dashes (`--`); " — " separators (`---`).

## Markup (use these, don't hand-format)
- `\makeheader`: name, tagline (option `tagline`), contact line.
- `\section{Title Case}` / `\subsection{}`; `\doctitle{}` for bio/board VP.
- `\role{Title}{Dates}{Organization}{Location}`: title and dates on one
  line, "*Organization* | location" below (never right-align the location:
  it breaks text reading order).
- `\cvonly{...}`: text in shared content files that only the CV shows.
- `\subline{...}`: italic secondary line (thesis, award note).
- `\runin{Label:}`: semibold run-in label at the start of a bullet.
- Publications: `style/dmcbib.sty`. Resume = `keywords={resume}` entries,
  "Title — Journal (Year)."; CV = all, reverse-numbered, "Church DM" bold.
- New `\newif` in a .sty: declare at top level, never inside an `\if` block.

## Workflow
- Branch per piece of work (`deanna-claude/...`); commit per phase.
- After any change to shared style or content: `make check` (all four
  documents, spelling, text vs source), then look at the page images in
  `build/pages/` for bad breaks.
- .bib: master copy is in the repo; edit by hand; validate with
  `biber --tool` after scripted edits.
- `make` builds in parallel; biblatex documents must not run biber at the
  same time (the CV waits for the resume).
