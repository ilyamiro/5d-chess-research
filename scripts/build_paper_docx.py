#!/usr/bin/env python3
"""Build a styled research-paper Word document (paper_draft.docx) from paper_draft.md.

Uses pandoc to convert LaTeX equations into native Word OMML equations, then
applies clean academic typography, margins, table borders/header shading, and
figure sizing via python-docx. The table of contents is a normal Word field that is
pre-filled with page numbers read from a LibreOffice PDF of the same document.
"""

from __future__ import annotations

import os
import pathlib
import re
import subprocess
import sys
import tempfile

import docx
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.oxml import OxmlElement, parse_xml
from docx.oxml.ns import nsdecls, qn
from docx.shared import Inches, Pt, RGBColor


ROOT = pathlib.Path(__file__).resolve().parent.parent
MD_SRC = ROOT / "paper_draft.md"
DOCX_OUT = ROOT / "paper_draft.docx"


def set_cell_shading(cell, fill_hex: str) -> None:
    shading = parse_xml(f'<w:shd {nsdecls("w")} w:fill="{fill_hex}"/>')
    cell._tc.get_or_add_tcPr().append(shading)


def set_table_borders(table) -> None:
    tbl_pr = table._tbl.tblPr
    borders = parse_xml(
        f'<w:tblBorders {nsdecls("w")}>'
        '<w:top w:val="single" w:sz="8" w:space="0" w:color="334155"/>'
        '<w:bottom w:val="single" w:sz="8" w:space="0" w:color="334155"/>'
        '<w:insideH w:val="single" w:sz="4" w:space="0" w:color="CBD5E1"/>'
        '<w:left w:val="none"/>'
        '<w:right w:val="none"/>'
        '<w:insideV w:val="none"/>'
        "</w:tblBorders>"
    )
    tbl_pr.append(borders)


def set_cell_margins(cell, top=80, bottom=80, left=110, right=110) -> None:
    tc_pr = cell._tc.get_or_add_tcPr()
    tc_mar = OxmlElement("w:tcMar")
    for side, val in (("top", top), ("bottom", bottom), ("left", left), ("right", right)):
        node = OxmlElement(f"w:{side}")
        node.set(qn("w:w"), str(val))
        node.set(qn("w:type"), "dxa")
        tc_mar.append(node)
    tc_pr.append(tc_mar)


def style_docx(path: pathlib.Path) -> None:
    doc = docx.Document(str(path))

    # Page setup: standard 1-inch margins
    for sec in doc.sections:
        sec.top_margin = Inches(1.0)
        sec.bottom_margin = Inches(1.0)
        sec.left_margin = Inches(1.0)
        sec.right_margin = Inches(1.0)

    # Base Normal font: clean academic serif
    normal = doc.styles["Normal"]
    normal.font.name = "Liberation Serif"
    normal.font.size = Pt(11)
    normal.font.color.rgb = RGBColor(0x1E, 0x29, 0x3B)
    normal.paragraph_format.line_spacing = 1.15
    normal.paragraph_format.space_after = Pt(6)

    # Title / Subtitle / Author / Date styles
    for style_name, size, bold, color, align in [
        ("Title", 18, True, (0x0F, 0x17, 0x2A), WD_ALIGN_PARAGRAPH.LEFT),
        ("Subtitle", 13, False, (0x33, 0x41, 0x55), WD_ALIGN_PARAGRAPH.LEFT),
        ("Author", 11, False, (0x33, 0x41, 0x55), WD_ALIGN_PARAGRAPH.LEFT),
        ("Date", 10, False, (0x64, 0x74, 0x8B), WD_ALIGN_PARAGRAPH.LEFT),
        ("Heading 1", 14, True, (0x0F, 0x17, 0x2A), WD_ALIGN_PARAGRAPH.LEFT),
        ("Heading 2", 12, True, (0x1E, 0x3A, 0x5F), WD_ALIGN_PARAGRAPH.LEFT),
        ("Heading 3", 11, True, (0x33, 0x41, 0x55), WD_ALIGN_PARAGRAPH.LEFT),
    ]:
        if style_name in doc.styles:
            st = doc.styles[style_name]
            face = "Liberation Sans" if style_name.startswith("Heading") or style_name == "Title" else "Liberation Serif"
            st.font.name = face
            rf = st.element.get_or_add_rPr().get_or_add_rFonts()
            for a in list(rf.attrib):  # theme fonts would override the named ones
                del rf.attrib[a]
            for a in ("ascii", "hAnsi", "cs"):
                rf.set(qn(f"w:{a}"), face)
            st.font.size = Pt(size)
            st.font.bold = bold
            st.font.color.rgb = RGBColor(*color)
            st.paragraph_format.alignment = align
            if style_name == "Heading 1":
                st.paragraph_format.space_before = Pt(14)
                st.paragraph_format.space_after = Pt(6)
            elif style_name == "Heading 2":
                st.paragraph_format.space_before = Pt(10)
                st.paragraph_format.space_after = Pt(4)

    # Format callout blockquotes (planned-phase scaffolds) and image captions
    for p in doc.paragraphs:
        sname = p.style.name if p.style else ""
        if sname in ("Block Text", "Quote"):
            pPr = p._p.get_or_add_pPr()
            shd = parse_xml(f'<w:shd {nsdecls("w")} w:fill="F1F5F9"/>')
            pBdr = parse_xml(
                f'<w:pBdr {nsdecls("w")}>'
                '<w:left w:val="single" w:sz="18" w:space="8" w:color="3B82F6"/>'
                "</w:pBdr>"
            )
            pPr.append(shd)
            pPr.append(pBdr)
            p.paragraph_format.left_indent = Inches(0.25)
            p.paragraph_format.right_indent = Inches(0.15)
            p.paragraph_format.space_before = Pt(4)
            p.paragraph_format.space_after = Pt(6)
        elif sname in ("Image Caption", "Captioned Figure"):
            p.alignment = WD_ALIGN_PARAGRAPH.CENTER
            for r in p.runs:
                r.italic = True
                r.font.size = Pt(9.5)
                r.font.color.rgb = RGBColor(0x47, 0x55, 0x69)

        # Center paragraphs containing images and cap width at 6.5 inches
        for drawing in p._p.findall(f".//{qn('wp:extent')}"):
            cx = int(drawing.attrib.get("cx", "0"))
            cy = int(drawing.attrib.get("cy", "0"))
            max_cx = int(6.5 * 914400)
            if cx > max_cx and cx > 0:
                scale = max_cx / cx
                new_cx = str(int(cx * scale))
                new_cy = str(int(cy * scale))
                drawing.attrib["cx"] = new_cx
                drawing.attrib["cy"] = new_cy
                for ext in p._p.findall(f".//{qn('a:ext')}"):
                    if ext.attrib.get("cx") == str(cx):
                        ext.attrib["cx"] = new_cx
                        ext.attrib["cy"] = new_cy
            p.alignment = WD_ALIGN_PARAGRAPH.CENTER

    # Table captions sit above their table and stay on the same page
    for p in doc.paragraphs:
        if re.match(r"Table \d+\.", p.text):
            p.paragraph_format.keep_with_next = True
            p.paragraph_format.space_before = Pt(10)
            p.paragraph_format.space_after = Pt(4)
            for r in p.runs:
                r.font.size = Pt(9.5)
        elif any(True for _ in p._p.iter(qn("w:drawing"))):
            p.paragraph_format.keep_with_next = True
            p.paragraph_format.space_before = Pt(10)

    add_page_numbers(doc)

    # Academic booktabs-style tables with autofit, non-splitting rows, and repeating headers
    for tbl in doc.tables:
        tbl.alignment = WD_TABLE_ALIGNMENT.CENTER
        tbl.autofit = True
        tbl_pr = tbl._tbl.tblPr
        # Set 100% width and autofit layout so wide text columns expand naturally
        for old_tag in ("w:tblW", "w:tblLayout"):
            existing = tbl_pr.find(qn(old_tag))
            if existing is not None:
                tbl_pr.remove(existing)
        tbl_pr.append(parse_xml(f'<w:tblW {nsdecls("w")} w:w="5000" w:type="pct"/>'))
        tbl_pr.append(parse_xml(f'<w:tblLayout {nsdecls("w")} w:type="fixed"/>'))
        set_table_borders(tbl)

        ncols = len(tbl.columns)
        if ncols >= 10:
            font_pt, pad_lr = 7.5, 42
        elif ncols >= 7:
            font_pt, pad_lr = 8.2, 55
        else:
            font_pt, pad_lr = 9.5, 100

        # Column widths follow the longest text in each column (6.5 inches in total)
        longest = [max(len("".join(t.text or "" for t in row.cells[c]._tc.iter(qn("w:t"), qn("m:t")))) for row in tbl.rows)
                   for c in range(ncols)]
        weight = [min(max(n, 9), 46) ** 0.8 for n in longest]
        widths = [int(9360 * w / sum(weight)) for w in weight]
        for gc, w in zip(tbl._tbl.find(qn("w:tblGrid")), widths):
            gc.set(qn("w:w"), str(w))

        for row_idx, row in enumerate(tbl.rows):
            tr_pr = row._tr.get_or_add_trPr()
            tr_pr.append(OxmlElement("w:cantSplit"))
            if row_idx == 0:
                tr_pr.append(OxmlElement("w:tblHeader"))
            for cell in row.cells:
                tc_pr = cell._tc.get_or_add_tcPr()
                tc_w = tc_pr.find(qn("w:tcW"))
                if tc_w is not None:
                    tc_pr.remove(tc_w)
                tc_pr.insert(0, parse_xml(f'<w:tcW {nsdecls("w")} w:w="{widths[[c._tc for c in row.cells].index(cell._tc)]}" w:type="dxa"/>'))
                set_cell_margins(cell, top=65, bottom=65, left=pad_lr, right=pad_lr)
                if row_idx == 0:
                    set_cell_shading(cell, "E2E8F0")
                elif row_idx % 2 == 0:
                    set_cell_shading(cell, "F8FAFC")
                for mr in cell._tc.iter(qn("m:r")):
                    rpr = parse_xml(f'<w:rPr {nsdecls("w")}><w:rFonts w:ascii="Cambria Math" w:hAnsi="Cambria Math"/>'
                                    f'<w:sz w:val="{int(font_pt * 2)}"/></w:rPr>')
                    mr.insert(1 if mr.find(qn("m:rPr")) is not None else 0, rpr)
                for p in cell.paragraphs:
                    p.paragraph_format.keep_with_next = row_idx < len(tbl.rows) - 1
                    p.paragraph_format.space_before = Pt(1)
                    p.paragraph_format.space_after = Pt(1)
                    for r in p.runs:
                        r.font.name = "Liberation Sans"
                        r.font.size = Pt(font_pt)
                        if row_idx == 0:
                            r.bold = True

    doc.save(str(path))


def add_page_numbers(doc) -> None:
    for sec in doc.sections:
        p = sec.footer.paragraphs[0] if sec.footer.paragraphs else sec.footer.add_paragraph()
        p.alignment = WD_ALIGN_PARAGRAPH.CENTER
        for kind in ("begin", None, "end"):
            r = p.add_run()
            r.font.size = Pt(9)
            if kind:
                el = OxmlElement("w:fldChar")
                el.set(qn("w:fldCharType"), kind)
            else:
                el = OxmlElement("w:instrText")
                el.text = " PAGE "
            r._r.append(el)


def headings(doc):
    return [p for p in doc.paragraphs if p.style.name in ("Heading 1", "Heading 2")]


def add_contents(path: pathlib.Path, pages: dict[str, int] | None) -> None:
    """Insert a contents list before the Introduction (page numbers are 0 until they are known)."""
    doc = docx.Document(str(path))
    hs = headings(doc)
    intro = next(p for p in hs if p.text.startswith("1. "))
    esc = lambda t: t.replace("&", "&amp;").replace("<", "&lt;")
    run = lambda inner: f"<w:r>{inner}</w:r>"
    fld = lambda k: run(f'<w:fldChar w:fldCharType="{k}"/>')
    entries = [h for h in hs if h.text != "Abstract"]
    out = []
    title = parse_xml(f'<w:p {nsdecls("w")}><w:pPr><w:pageBreakBefore/><w:spacing w:after="120"/></w:pPr>'
                      '<w:r><w:rPr><w:rFonts w:ascii="Liberation Sans" w:hAnsi="Liberation Sans"/><w:b/><w:sz w:val="28"/></w:rPr>'
                      "<w:t>Contents</w:t></w:r></w:p>")
    out.append(title)
    for i, h in enumerate(entries):
        lvl = 1 if h.style.name == "Heading 1" else 2
        name = f"_toc{i}"
        for tag, extra in (("bookmarkStart", f'w:name="{name}"'), ("bookmarkEnd", "")):
            el = parse_xml(f'<w:{tag} {nsdecls("w")} w:id="{9000 + i}" {extra}/>')
            h._p.append(el) if tag == "bookmarkEnd" else h._p.insert(1, el)
        page = (pages or {}).get(h.text, 0)
        first = fld("begin") + run('<w:instrText xml:space="preserve"> TOC \\o "1-2" \\h \\z \\u </w:instrText>') + fld("separate") if i == 0 else ""
        last = fld("end") if i == len(entries) - 1 else ""
        bold = "<w:rPr><w:b/></w:rPr>" if lvl == 1 else ""
        out.append(parse_xml(
            f'<w:p {nsdecls("w")}><w:pPr><w:tabs><w:tab w:val="right" w:leader="dot" w:pos="9350"/></w:tabs>'
            f'<w:spacing w:before="{60 if lvl == 1 else 0}" w:after="0" w:line="250" w:lineRule="auto"/><w:ind w:left="{0 if lvl == 1 else 280}"/></w:pPr>'
            f'{first}<w:hyperlink w:anchor="{name}" w:history="1"><w:r>{bold}<w:t xml:space="preserve">{esc(h.text)}</w:t></w:r>'
            f'<w:r><w:tab/></w:r><w:r><w:t>{page}</w:t></w:r></w:hyperlink>{last}</w:p>'))
    for el in out:
        intro._p.addprevious(el)
    intro.paragraph_format.page_break_before = True
    doc.save(str(path))


def heading_pages(path: pathlib.Path) -> dict[str, int]:
    """Page of every heading, from a LibreOffice PDF of the document."""
    import pymupdf

    with tempfile.TemporaryDirectory() as tmp:
        env = {**os.environ, "SAL_DISABLE_OPENCL": "1"}
        odt = pathlib.Path(tmp) / (path.stem + ".odt")
        pdf_path = pathlib.Path(tmp) / (path.stem + ".pdf")
        subprocess.run(["soffice", f"-env:UserInstallation=file://{tmp}/lo_odt", "--headless", "--convert-to", "odt",
                        "--outdir", tmp, str(path)], check=True, capture_output=True, env=env)
        for attempt in range(5):
            if pdf_path.exists():
                pdf_path.unlink()
            r = subprocess.run(["soffice", f"-env:UserInstallation=file://{tmp}/lo_pdf_{attempt}", "--headless",
                                "--convert-to", "pdf", "--outdir", tmp, str(odt)], capture_output=True, env=env)
            if r.returncode == 0 and pdf_path.exists():
                break
        else:
            r.check_returncode()
        pdf = pymupdf.open(str(pdf_path))
        squash = lambda t: re.sub(r"\s+", "", t)
        texts = [squash(pg.get_text()) for pg in pdf]
    start = next(i for i, t in enumerate(texts) if "1.Introduction1.1" in t)
    out, at = {}, start
    for h in headings(docx.Document(str(path))):
        if h.text == "Abstract":
            continue
        at = next((i for i in range(at, len(texts)) if squash(h.text) in texts[i]), at)
        out[h.text] = at + 1
    return out


def main() -> int:
    cmd = [
        "pandoc",
        str(MD_SRC),
        "-f",
        "markdown+tex_math_dollars+pipe_tables+yaml_metadata_block",
        "-t",
        "docx",
        "--resource-path",
        str(ROOT),
        "-o",
        str(DOCX_OUT),
    ]
    subprocess.run(cmd, check=True)
    style_docx(DOCX_OUT)
    plain = DOCX_OUT.read_bytes()
    add_contents(DOCX_OUT, None)
    pages = heading_pages(DOCX_OUT)
    DOCX_OUT.write_bytes(plain)
    add_contents(DOCX_OUT, pages)
    print(f"Built styled Word paper: {DOCX_OUT} ({DOCX_OUT.stat().st_size:,} bytes)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
