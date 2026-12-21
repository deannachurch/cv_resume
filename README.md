# Deanna M. Church: executive materials

Four PDFs built from one style:

| Source | Output (in `build/`) | Limit |
|---|---|---|
| `resume.tex` | `Church_Deanna_Resume.pdf` | 5 pages, selected publications |
| `cv.tex` | `Church_Deanna_CV.pdf` | none, all publications |
| `bio.tex` | `Church_Deanna_ExecutiveBio.pdf` | 1 page |
| `board.tex` | `Church_Deanna_BoardValueProposition.pdf` | 5 pages |

All US Letter. (The Hagins originals were US Legal with very small margins,
so page counts are higher here; readability came first.)

The Friggeri-style CV this repo used to hold is in `archive/friggeri/` and in
git history.

## Build

Needs MacTeX (LuaLaTeX, biber, latexmk). Fonts come from `fonts/`, so nothing
needs to be installed on the Mac.

```bash
make            # all four PDFs
make resume     # one of: resume cv bio board
make check      # build, then test: spelling, page limits, fonts embedded,
                # overfull boxes, text vs source; page images in build/pages/
make mockups    # style test page (mockups/page1.tex) for trying style changes
make clean      # remove intermediates, keep PDFs
make distclean  # remove build/
```

`make check` uses the `cvbuild` conda env (poppler, hunspell). To recreate it:

```bash
conda create -n cvbuild -c conda-forge poppler hunspell hunspell-en -y
```

The text-vs-source test reads the Hagins files from `../Hagins_updates/`.
If the repo is somewhere else, point to them:
`HAGINS_DIR=/path/to/Hagins_updates make check`.

**Spelling.** `make check` spell-checks `content/*.tex` and `facts.tex`. A
correct word it doesn't know (a name, an acronym) goes in `tools/words.txt`,
one per line.

## Where things live

| File | What to edit it for |
|---|---|
| `facts.tex` | Name, phone, email, LinkedIn, location, tagline (shared by all four) |
| `content/` | The text of each section |
| `style/` | Fonts, colors, header, headings, spacing (shared by all four) |
| `dmc_bibliography.bib` | All publications |
| `tools/check.sh` | Page limits, fonts, overfull boxes, page images |
| `tools/compare_text.py` | Text vs Hagins source; approved differences |
| `tools/spellcheck.sh`, `tools/words.txt` | Spelling and known words |
| `CHANGES.md` | Every place the PDFs differ from the Hagins source files |
| `CLAUDE.md` | Style and wording rules for future updates |

## Publications

`dmc_bibliography.bib` in this repo is the **master copy**. Do not replace
it with a fresh Paperpile export: that would undo the cleanup and remove
the resume tags.

**Adding a new paper**
1. In Paperpile, export only the new paper as BibTeX.
2. Paste the entry into `dmc_bibliography.bib`.
3. Strip its keywords (Paperpile adds MeSH terms):
   `python3 tools/bib_clean.py dmc_bibliography.bib` followed by the keys of
   **all** resume papers (see below). The script removes every `keywords`
   field and then re-adds `keywords = {resume}` to the keys you name.
4. `make cv` (and `make resume` if it is a resume paper).

**Choosing the resume papers.** Resume papers carry `keywords = {resume}`.
Currently: `Church2022-ng`, `Petti2019-hd`, `Schneider2017-rj`,
`Church2009-vw`. To change the set, edit those lines by hand, or rerun
`tools/bib_clean.py` with the new list of keys.

Your name is bolded automatically in the CV.

## Updating text

The wording came from the Hagins documents (`../Hagins_updates/`) and is
final. If you change text, change it in `content/` and note why in
`CHANGES.md`, so the documents stay consistent with each other. Then add the
change to `tools/compare_text.py` (otherwise `make check` reports it).

Text that only the full CV shows goes inside `\cvonly{...}` in the shared
`content/` files. See `CLAUDE.md` for the other markup commands.
