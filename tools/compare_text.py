"""Check that each PDF's text matches its Hagins source, in order.

Usage: python3 -I tools/compare_text.py build/text
(make check runs it after pdftotext has written build/text/<name>.txt)

How it works
- The source .docx is converted to text with macOS `textutil`.
- Both texts are reduced to lowercase letters and digits only, so line breaks,
  hyphenation, dashes, quotes and letterspacing don't matter.
- Every source segment (line, or tab-separated cell) must appear in the PDF,
  in source order. Missing segments fail the check.
- PDF text not covered by any source segment is listed as "extra", so
  additions and reordering are visible. Extras listed in ALLOWED_EXTRA
  (approved changes, see CHANGES.md) are not reported.
"""
import os
import re
import subprocess
import sys

# Source documents: $HAGINS_DIR, else ../Hagins_updates next to the repo
HAGINS = os.environ.get("HAGINS_DIR") or os.path.join(
    os.path.dirname(os.path.abspath(__file__)), "..", "..", "Hagins_updates")

# Approved wording changes, applied to the source before comparing (CHANGES.md)
SUBSTITUTIONS = [
    ("Human Frontiers Postdoctoral Fellowship",
     "Human Frontier Science Program Postdoctoral Fellowship"),
]

DOCS = {
    "Church_Deanna_Resume": {
        "source": "DEANNA_CHURCH_UPDATED_RESUME_16.docx",
        # Source segments rendered differently on purpose (CHANGES.md):
        "skip": [
            # line 1 (name + tagline) and the contact line: from facts.tex
            r"^DEANNA M\. CHURCH, PhD",
            r"^Boulder, Colorado, USA \|",
            # publications are generated from the .bib (title case/journals)
            r"^A Next-Generation Human Genome Sequence",
            r"^A General Approach for Detecting Expressed Mutations",
            r"^Evaluation of GRCh38 and De Novo Haploid",
            r"^Lineage-Specific Biology Revealed",
        ],
        "allowed_extra": [
            # header from facts.tex
            "Deanna M. Church, PhD",
            "Genomics & Functional Genomics Executive | Scientific Advisor | Technology & Product Strategy",
            "Boulder, Colorado | (301) 233-2991 | deanna.church@gmail.com | linkedin.com/in/deanna-church",
            # publications from the .bib
            "A next-generation human genome sequence — Science (2022).",
            "A general approach for detecting expressed mutations in AML cells using single cell RNA-sequencing — Nature Communications (2019).",
            "Evaluation of GRCh38 and de novo haploid genome assemblies demonstrates the enduring quality of the reference assembly — Genome Research (2017).",
            "Lineage-specific biology revealed by a finished genome assembly of the mouse — PLoS Biology (2009).",
        ],
    },
}

HEADER = DOCS["Church_Deanna_Resume"]["allowed_extra"][:3]

DOCS["Church_Deanna_CV"] = {
    "source": "DEANNA_CHURCH_UPDATED_RESUME_16.docx",
    "skip": DOCS["Church_Deanna_Resume"]["skip"] + [
        # CV prints all publications under "Publications" instead
        r"^SELECTED PUBLICATIONS & SCIENTIFIC CONTRIBUTIONS",
    ],
    # everything after this heading is generated from the .bib and is
    # checked by check_publications() instead
    "pubs_start": "PUBLICATIONS Articles",
    "allowed_extra": HEADER + [
        # CV-only additions from the old CV (approved; CHANGES.md)
        "Phenotype-genotype correlation in the Cri-du-Chat region of chromosome 5",
        "Bachelor of Liberal Arts — University of Virginia (1986–1990).",
        "Research project focused on cell cycle regulation using yeast",
        "Postdoctoral Fellowship — Laboratory of Janet Rossant, Mt. Sinai Hospital (1997–1999).",
        "For extraordinary effort in providing access to the 1000 Genomes Project data.",
        "Awarded to early-career scientists to broaden their skills in a new country.",
        "Awarded to select undergraduates who exhibit academic independence.",
        "Biological Data Sciences, Cold Spring Harbor — Keynote Speaker, Analog Reporting in a Digital Age (2014).",
        "Sequencing Finishing and Analysis in the Future — Keynote Address, Keep Calm and Carry On Sequencing (2013).",
        "BIO-IT APAC Conference and Expo — Keynote Speaker, The Evolution of the Reference Human Genome (2011).",
        "Finishing in the Future — Keynote Speaker, Great Expectations: Fulfilling the Promises of the Human Genome Project (2008).",
        "TEACHING",
        "Stanford, Informatics in Industry — Prepared lecture for 50 students (2017).",
        "54th Annual Short Course on Medical and Experimental Mammalian Genetics — Prepared 6 hours of lecture and online tutorials for 75 students (2013).",
        "Genome Reference Consortium Workshop at ASHG — Prepared 4 hours of lecture on the human reference assembly for 250 people (2012, 2008).",
        "Frontiers in Reproduction — Prepared 4 hours of lecture and online tutorials for 25 students (2011–2012).",
        "International Mammalian Genome Conference — Co-organized and prepared 4 hours of lecture and online tutorials for 50–75 students (2003–2012).",
        "NIDA Short Course on Genetics and Epigenetics — Prepared 2 hours of lecture for 100 students (2008).",
        "AGBT workshop — Prepared 1 hour lecture for the pre-meeting workshop (2004–2005).",
        "The Jackson Laboratory Bioinformatics for Bench Scientists — Co-organized this two week course to introduce bench scientists to bioinformatics (2003–2005).",
        "PEER REVIEW",
        "Reviewer for scientific journals and member of grant review panels.",
    ],
}

CONTACT = HEADER[2]

DOCS["Church_Deanna_ExecutiveBio"] = {
    "source": "DEANNA M. CHURCH PHD, EXECUTIVE BIOGRAPHY16.docx",
    "skip": [r"^DEANNA M\. CHURCH, PhD$"],
    "allowed_extra": [HEADER[0], CONTACT, "Executive Biography"],
}

DOCS["Church_Deanna_BoardValueProposition"] = {
    "source": "DEANNA_M._CHURCH_PHD_BOARD_VALUE_PROPOSITION16_docx.docx",
    # header block of the source (name, wrong phone, email, location, and a
    # stray "D" from a Word frame) is replaced by the shared header
    "skip": [r"^D$", r"^DEANNA M\. CHURCH, PHD$", r"^443-223-3700$",
             r"^deanna\.church@gmail\.com$", r"^Boulder, Colorado, USA$"],
    "allowed_extra": [HEADER[0], CONTACT],
}

BIB = os.path.join(os.path.dirname(__file__), "..", "dmc_bibliography.bib")

# Local reordering tolerated (squashed chars, ~3 lines): pdftotext reads
# right-aligned dates after the organization line, and two-column lists
# row by row. Larger moves still fail.
WINDOW = 400

FOOTER = re.compile(r"Deanna M\. Church\s*—\s*p\.\s*\d+\s*of\s*\d+")


def squash(text):
    return re.sub(r"[^a-z0-9]", "", text.lower())


def source_segments(docx, skip):
    txt = subprocess.run(["textutil", "-convert", "txt", "-stdout", docx],
                         capture_output=True, text=True, check=True).stdout
    for old, new in SUBSTITUTIONS:
        txt = txt.replace(old, new)
    segs = []
    for line in txt.splitlines():
        if any(re.search(p, line.strip().lstrip("•\t ")) for p in skip):
            continue
        for cell in line.split("\t"):
            if squash(cell):
                segs.append(cell.strip())
    return segs


def bib_entries():
    """(type, title) for every entry in the .bib."""
    text = open(BIB, encoding="utf-8").read()
    out = []
    for m in re.finditer(r'^@(\w+)\{.*?^\}', text, re.S | re.M):
        t = re.search(r'^\s*title\s*=\s*"(.*?)",\s*$', m.group(0), re.S | re.M)
        title = t.group(1) if t else ""
        title = re.sub(r"\\[a-zA-Z]+", "", title)  # drop TeX commands (\textit)
        out.append((m.group(1).lower(), title))
    return out


def check_publications(name, pubs_txt):
    """All .bib entries present; articles numbered N..1 newest first."""
    ok = True
    entries = bib_entries()
    pubs = squash(pubs_txt)
    for typ, title in entries:
        if squash(title) not in pubs:
            print(f"FAIL {name}: publication missing: {title[:80]}")
            ok = False
    n_art = sum(1 for typ, _ in entries if typ == "article")
    art_txt = "\n\n" + pubs_txt.split("Preprints")[0].replace("\f", "\n\n").lstrip()
    # labels stand alone between blank lines; wrapped page ranges don't
    nums = [int(x) for x in re.findall(r"(?:\A|\n\n)(\d+)\.(?=\n\n)", art_txt)]
    if nums != list(range(n_art, 0, -1)):
        print(f"FAIL {name}: article numbers are not {n_art}..1: {nums[:5]}...{nums[-5:]}")
        ok = False
    if ok:
        print(f"ok   {name}: all {len(entries)} publications present, "
              f"articles numbered {n_art}..1")
    return ok


def check(name, cfg, textdir):
    pdf_txt = open(os.path.join(textdir, name + ".txt"), encoding="utf-8").read()
    pdf_txt = FOOTER.sub(" ", pdf_txt)
    pubs_ok = True
    if cfg.get("pubs_start"):
        m = re.search(r"\s+".join(map(re.escape, cfg["pubs_start"].split())), pdf_txt)
        if not m:
            print(f"FAIL {name}: no '{cfg['pubs_start']}' heading")
            return False
        pubs_ok = check_publications(name, pdf_txt[m.end():])
        pdf_txt = pdf_txt[:m.start()]
    pdf = squash(pdf_txt)
    covered = [False] * len(pdf)
    ok = True
    pos = 0
    for seg in source_segments(os.path.join(HAGINS, cfg["source"]), cfg["skip"]):
        s = squash(seg)
        # first not-yet-matched occurrence at or after pos - WINDOW
        i = pdf.find(s, max(0, pos - WINDOW))
        while i >= 0 and any(covered[i:i + len(s)]):
            i = pdf.find(s, i + 1)
        if i < 0:
            elsewhere = pdf.find(s)
            where = "out of order" if elsewhere >= 0 else "missing"
            print(f"FAIL {name}: {where}: {seg[:90]}")
            ok = False
            continue
        covered[i:i + len(s)] = [True] * len(s)
        pos = max(pos, i + len(s))
    for extra in cfg["allowed_extra"]:
        e = squash(extra)
        i = pdf.find(e) if e else -1
        while i >= 0 and any(covered[i:i + len(e)]):
            i = pdf.find(e, i + 1)
        if i >= 0:
            covered[i:i + len(e)] = [True] * len(e)
    leftovers = re.findall(r"[^\x00]+", "".join(
        "\x00" if c else ch for ch, c in zip(pdf, covered)))
    leftovers = [l for l in leftovers if len(l) > 2]
    for l in leftovers:
        print(f"FAIL {name}: extra text not in source: {l[:90]}")
        ok = False
    if ok:
        print(f"ok   {name}: text matches source in order")
    return ok and pubs_ok


def main(textdir):
    ok = True
    for name, cfg in DOCS.items():
        if os.path.exists(os.path.join(textdir, name + ".txt")):
            ok &= check(name, cfg, textdir)
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1]))
