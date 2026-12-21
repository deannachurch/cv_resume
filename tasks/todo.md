# Executive materials (branch deanna-claude/exec-materials)

Four PDFs from one style: resume (≤5 letter pp), full CV, executive bio (1 p),
board value proposition (≤5 pp). Source wording: `../Hagins_updates/*.docx`
(final; only approved changes, logged in `CHANGES.md`).

## Decisions
- Ridgeline fonts/colors, no logos: Archivo headings, Public Sans body,
  Charcoal text, Iron secondary, Ash rules, accent Amethyst
- Layout "classic" (chosen 2026-12-21); side margins 0.75in; 10.5/13.5pt
- Full Hagins text, no trimming; readability over page count
  (Hagins = US Legal, 0.33in margins). Resume cap 5 letter pages.
- Tagline in Title Case Archivo Medium (spaced caps too wide for one line)
- Name "Deanna M. Church, PhD" everywhere; quiet contact line on all docs;
  tagline on resume + CV only; titles on bio and board VP only
- Footer on resume/CV: "Deanna M. Church — p. X of Y"; none on 1-pagers
- Phone (301) 233-2991; LinkedIn shown as linkedin.com/in/deanna-church
- En dashes in dates, restored "—" separators, styled (not typed) caps
- "Human Frontier Science Program" everywhere (approved wording change)
- Board VP advisory list kept as-is (subset of resume list)
- Resume pubs: `keywords={resume}`, "Title — Journal (Year)"
- CV pubs: full authors (≤15, else first 10 + … + bold me), newest first,
  reverse-numbered, Articles / Preprints
- CV = Hagins resume + old CV extras (4 talks, teaching, peer review,
  Mt. Sinai postdoc, UVA degree, thesis titles, award notes) in Hagins style
- .bib in repo is master from now on; PDFs only (no Word)

## Phase 0: setup
- [x] Branch, archive Friggeri files, drop _works.bib
- [x] Bib: strip Paperpile keywords, tag 4 resume papers
- [x] Fonts in fonts/ (static Archivo, Public Sans, OFL)
- [x] makefile, tools/check.sh, facts.tex, README, .gitignore
- [x] conda env cvbuild (poppler)
- [x] Fix ../CLAUDE.md (references/, privacy)

## Phase 1: style + mockups (STOP for choice)
- [x] style/dmcexec.sty: fonts, colors, page, header, headings, entries
- [x] Mockups of resume p.1: (a) classic (b) modern (c) margin-label
- [x] Amethyst vs Aubergine shown 
- [x] Page-size issue: Hagins = US Legal; user chose readability, no trimming
- [x] User picked classic + Amethyst; other variants removed (in git history)
- [x] Margins 0.75in; tagline one line; competencies no wrap

## Phase 2: resume
- [x] content/ from Hagins resume; resume.tex; style/dmcbib.sty
- [x] tools/compare_text.py (PDF text vs source; mutation-tested:
      changed/dropped/added/moved text all fail)
- [x] make check passes (5 pp, fonts embedded, no overfull, text ok)
- [x] Page images reviewed; fixes: orphans, stranded headings, org|location
      line (reading order), 13.5pt leading, tighter list spacing
- [x] CHANGES.md started
- [x] Pub titles: sentence case from .bib (approved)

## Phase 3: full CV
- [x] cv.tex; \cvonly{} in shared content; teaching, peer review, publications
- [x] dmcbib full mode: reverse-numbered articles, preprints, bold name,
      >15 authors -> first 10 + "…, Church DM, et al."
- [x] compare_text: CV text vs source + approved additions; all 80 .bib
      titles present; articles numbered 75..1
- [x] make check passes (CV 11 pp); page images reviewed
- [x] Bib data fixes approved + applied (lowercase A initials, Church D M in
      Altshuler2009-ph, Riggs2012 volume/number)
## Phase 4: bio + board VP
- [x] bio.tex (1 p; bio-only tighter margins), board.tex (4 pp, footer)
- [x] compare_text for both; make check passes for all four
- [x] make: parallel builds; CV waits for resume (biber can't overlap)
## Phase 5: verification, CHANGES.md, style rules in CLAUDE.md
- [x] E2E: fresh clone -> make distclean; make check: all pass
- [x] Spelling: hunspell over all PDFs; Hagins/old-CV text clean; .bib
      glitches listed for user; tools/spellcheck.sh added to make check
      (mutation-tested)
- [x] CLAUDE.md (repo) with style/wording/markup rules; pointer in ../CLAUDE.md
- [x] README final; CHANGES.md complete
- [x] .bib title/name glitches fixed (incl. Taylor, confirmed by user)
- [x] Merged to main (fast-forward) and pushed to GitHub, 2026-12-21

## Review (2026-12-21)
- Resume 5 pp, CV 11 pp, bio 1 p, board VP 4 pp; US Letter, 10.5/13.5 pt.
- make check: spelling, page limits, fonts embedded, no overfull boxes,
  text = Hagins source except CHANGES.md items, all 80 pubs, numbering.
- Surprises: Hagins files were US Legal (page caps rethought); pdftotext
  reading order forced org|location layout; biber can't run in parallel.

## Tests
- Unit: page limits, fonts embedded, no overfull boxes (tools/check.sh)
- Integration: extracted text matches source modulo approved changes
- E2E: fresh clone → `make distclean all check`; review page PNGs
