#!/usr/bin/env python3
"""Convertit les fichiers .md (markup léger) en PDF format TSB Hyundai, en français."""
import os, re, sys
from fpdf import FPDF
from fpdf.fonts import FontFace

SRC = "/workspace/tsb-francais/src"
OUT = "/workspace/tsb-francais"

_TR = {"—": "-", "–": "-", "’": "'", "‘": "'", "“": '"', "”": '"',
       "…": "...", "œ": "oe", "Œ": "OE", "€": "EUR", "\u00a0": " ", "\u2022": "-", "\u2610": "[ ]"}

def S(t):
    for k, v in _TR.items():
        t = t.replace(k, v)
    t = t.encode("latin-1", "replace").decode("latin-1")
    out = []
    for tok in t.split(" "):
        while len(tok) > 45:
            out.append(tok[:45] + " ")
            tok = tok[45:]
        out.append(tok)
    return " ".join(out)

class TSB(FPDF):
    def cell(self, w, h=0, text="", **kw):
        return super().cell(w, h, S(text), **kw)
    def __init__(self, meta):
        super().__init__(format="A4", unit="mm")
        self.meta = meta
        self.set_auto_page_break(auto=True, margin=18)
        self.set_margins(15, 14, 15)
        self.tsb_no = meta.get("tsb", "")

    def header(self):
        if self.page_no() == 1:
            return
        self.set_font("helvetica", "B", 9)
        self.set_text_color(60, 60, 60)
        self.cell(0, 5, S("HYUNDAI - Bulletin Technique de Service"), align="L")
        self.cell(0, 5, self.tsb_no, align="R", new_x="LMARGIN", new_y="NEXT")
        self.set_draw_color(180, 180, 180)
        self.line(self.l_margin, self.get_y(), self.w - self.r_margin, self.get_y())
        self.ln(3)
        self.set_text_color(0, 0, 0)

    def footer(self):
        self.set_y(-14)
        self.set_font("helvetica", "I", 8)
        self.set_text_color(100, 100, 100)
        self.cell(0, 5, S(f"TSB n° {self.tsb_no} - Page {self.page_no()}/{{nb}}  -  Traduction française (document original Hyundai Motor America, NHTSA)"), align="C")
        self.set_text_color(0, 0, 0)


def title_block(pdf, meta):
    pdf.add_page()
    pdf.set_font("helvetica", "B", 22)
    pdf.set_text_color(0, 51, 102)
    pdf.cell(0, 12, S("HYUNDAI"), new_x="LMARGIN", new_y="NEXT")
    pdf.set_font("helvetica", "B", 15)
    pdf.set_text_color(0, 0, 0)
    pdf.cell(0, 9, S("Bulletin Technique de Service"), new_x="LMARGIN", new_y="NEXT")
    pdf.ln(4)
    rows = [
        ("GROUPE", meta.get("group", ""), "CAMPAGNE", meta.get("campaign", "")),
        ("NUMÉRO", meta.get("tsb", ""), "DATE", meta.get("date", "")),
        ("MODÈLE(S)", meta.get("model", ""), "", ""),
    ]
    col_w = [28, 62, 28, 62]
    pdf.set_font("helvetica", "B", 10)
    for r in rows:
        max_h = 7
        pdf.set_fill_color(235, 240, 246)
        for i, txt in enumerate(r):
            style = "B" if i % 2 == 0 else ""
            pdf.set_font("helvetica", style, 10)
            pdf.cell(col_w[i], max_h, S(txt), border=1, fill=(i % 2 == 0))
        pdf.ln(max_h)
    pdf.ln(4)
    pdf.set_font("helvetica", "B", 12)
    pdf.multi_cell(0, 6.5, S("OBJET : " + meta.get("subject", "")))
    pdf.ln(2)


def box(pdf, label, text, color):
    pdf.set_fill_color(*color)
    pdf.set_font("helvetica", "B", 10)
    y0 = pdf.get_y()
    pdf.set_x(pdf.l_margin)
    pdf.cell(0, 6, S("  " + label), fill=True, new_x="LMARGIN", new_y="NEXT")
    pdf.set_font("helvetica", "", 9.5)
    pdf.set_fill_color(250, 250, 250)
    pdf.multi_cell(0, 5, S(text), border="LRB", fill=True)
    pdf.ln(2)


def render_table(pdf, lines):
    data = [ln.strip().strip("|").split("|") for ln in lines]
    data = [[c.strip() for c in row] for row in data]
    data = [row for row in data if any(row)]
    if not data:
        return
    ncol = max(len(r) for r in data)
    data = [r + [""] * (ncol - len(r)) for r in data]
    pdf.set_font("helvetica", "", 8)
    with pdf.table(col_widths=tuple([1] * ncol), text_align="LEFT",
                   headings_style=FontFace(emphasis="BOLD", fill_color=(230, 230, 230)),
                   line_height=4.6, width=pdf.epw) as table:
        for row in data:
            r = table.row()
            for c in row:
                r.cell(S(c))
    pdf.set_x(pdf.l_margin)
    pdf.ln(3)


def convert(md_path, pdf_path, meta):
    pdf = TSB(meta)
    title_block(pdf, meta)
    in_table = False
    table_buf = []
    with open(md_path, encoding="utf-8") as f:
        for raw in f:
            line = raw.rstrip("\n")
            if line.strip().startswith("|"):
                in_table = True
                table_buf.append(line)
                continue
            else:
                if in_table:
                    render_table(pdf, table_buf)
                    table_buf = []
                    in_table = False
            s = line.strip()
            pdf.set_x(pdf.l_margin)
            import re as _re
            parts = _re.split(r'(\[img:[^\]]+\])', s)
            if any(p.startswith("[img:") for p in parts):
                for part in parts:
                    if part.startswith("[img:"):
                        img_line = part
                        # render image via same logic
                        class _L: pass
                        # inline image render
                        import os as _os
                        from PIL import Image as _Image
                        ipath = _os.path.join("/workspace/tsb-francais", img_line[5:-1])
                        if _os.path.exists(ipath):
                            im = _Image.open(ipath); w, h = im.size
                            disp_w = pdf.epw; disp_h = disp_w * h / w
                            if disp_h > 90:
                                disp_h = 90; disp_w = disp_h * w / h
                            if pdf.get_y() + disp_h > pdf.page_break_trigger:
                                pdf.add_page()
                            pdf.image(ipath, x=pdf.l_margin + (pdf.epw - disp_w) / 2, w=disp_w, h=disp_h)
                            pdf.ln(disp_h + 2)
                    elif part.strip():
                        pdf.set_font("helvetica", "", 10)
                        pdf.multi_cell(0, 5.4, S(part.strip()))
                continue
            if not s:
                pdf.ln(1.5)
                continue
            if s.startswith("### "):
                pdf.ln(2)
                pdf.set_font("helvetica", "B", 11)
                pdf.multi_cell(0, 6, S(s[4:]))
            elif s.startswith("## "):
                pdf.ln(2.5)
                pdf.set_font("helvetica", "B", 13)
                pdf.set_text_color(0, 51, 102)
                pdf.multi_cell(0, 7, S(s[3:]))
                pdf.set_text_color(0, 0, 0)
            elif s.startswith("# "):
                pdf.ln(3)
                pdf.set_font("helvetica", "B", 15)
                pdf.multi_cell(0, 8, S(s[2:]))
            elif s.startswith("> "):
                box(pdf, "NOTE", S(s[2:]), (255, 243, 205))
            elif s.startswith("! "):
                box(pdf, "ATTENTION", S(s[2:]), (248, 215, 218))
            elif s.startswith("- "):
                pdf.set_font("helvetica", "", 10)
                x = pdf.get_x()
                pdf.cell(5, 5.4, S("•"))
                pdf.multi_cell(0, 5.4, S(s[2:]))
            elif s.startswith("[img:"):
                import os as _os
                from PIL import Image as _Image
                ipath = _os.path.join("/workspace/tsb-francais", s[5:-1])
                if _os.path.exists(ipath):
                    im = _Image.open(ipath)
                    w, h = im.size
                    disp_w = pdf.epw
                    disp_h = disp_w * h / w
                    max_h = 90
                    if disp_h > max_h:
                        disp_h = max_h
                        disp_w = disp_h * w / h
                    if pdf.get_y() + disp_h > pdf.page_break_trigger:
                        pdf.add_page()
                    pdf.image(ipath, x=pdf.l_margin + (pdf.epw - disp_w) / 2, w=disp_w, h=disp_h)
                    pdf.ln(disp_h + 2)
                else:
                    pdf.set_font("helvetica", "I", 9)
                    pdf.multi_cell(0, 5, S("[Image : voir PDF original]"))
            elif s.startswith("[image]"):
                pdf.set_font("helvetica", "I", 9)
                pdf.set_text_color(120, 120, 120)
                pdf.multi_cell(0, 5, S("[Capture d'écran - voir le PDF original]"))
                pdf.set_text_color(0, 0, 0)
            else:
                pdf.set_font("helvetica", "", 10)
                pdf.multi_cell(0, 5.4, S(s))
    if in_table:
        render_table(pdf, table_buf)
    pdf.output(pdf_path)
    print("OK:", pdf_path)


DOCS = [
    ("22-01-094H.md", "22-01-094H_fr.pdf", dict(
        tsb="22-01-094H", group="CAMPAGNE", campaign="T9Q", date="DÉCEMBRE 2022",
        model="Ioniq 5 Electric (NE1)",
        subject="IONIQ 5 — CONDITIONNEMENT DE LA BATTERIE EV POUR OPTIMISER LA CHARGE DC PAR FROID (CAMPAGNE DE SERVICE T9Q)")),
    ("23-01-017H.md", "23-01-017H_fr.pdf", dict(
        tsb="23-01-017H", group="CAMPAGNE", campaign="T9Q", date="MARS 2023",
        model="Ioniq 5 Electric (NE1)",
        subject="IONIQ 5 — CONDITIONNEMENT DE LA BATTERIE EV POUR OPTIMISER LA CHARGE DC PAR FROID (CAMPAGNE DE SERVICE T9Q)")),
    ("23-01-017H-1.md", "23-01-017H-1_fr.pdf", dict(
        tsb="23-01-017H-1", group="CAMPAGNE", campaign="T9Q", date="JUIN 2023",
        model="Ioniq 5 Electric (NE1)",
        subject="IONIQ 5 — CONDITIONNEMENT DE LA BATTERIE EV POUR OPTIMISER LA CHARGE DC PAR FROID (CAMPAGNE DE SERVICE T9Q) — VERSION ACTUELLE")),
    ("23-01-039H.md", "23-01-039H_fr.pdf", dict(
        tsb="23-01-039H", group="CAMPAGNE", campaign="TAF", date="JUIN 2023",
        model="Ioniq 5 Electric (NE1)",
        subject="MISE À JOUR DU VCU ET SUPPLÉMENT DU MANUEL DU PROPRIÉTAIRE (CAMPAGNE TAF)")),
    ("23-EV-002H.md", "23-EV-002H_fr.pdf", dict(
        tsb="23-EV-002H", group="SYSTÈMES EV", campaign="—", date="MARS 2023",
        model="Ioniq 5 Electric (NE1)",
        subject="MISE À JOUR VCU 4WD/AWD POUR AMÉLIORATION DU MODE ECO")),
    ("23-01-067H-1.md", "23-01-067H-1_fr.pdf", dict(
        tsb="23-01-067H-1", group="CAMPAGNE", campaign="9A1", date="OCTOBRE 2023",
        model="Ioniq 5 Electric (NE1) & Ioniq 6 Electric (CE1)",
        subject="CAMPAGNE 9A1 : MISE À JOUR VCU POUR IONIQ 5 (NE1) & IONIQ 6 (CE1) ET SUPPLÉMENT DU MANUEL DU PROPRIÉTAIRE — BONNE PRATIQUE CONCESSIONNAIRE")),
]

if __name__ == "__main__":
    for md, out, meta in DOCS:
        convert(os.path.join(SRC, md), os.path.join(OUT, out), meta)
