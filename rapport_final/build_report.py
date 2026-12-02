# -*- coding: utf-8 -*-
"""Construit le rapport final : diagrammes (PIL) + document Word (.docx).

Source de vérité : RAPPORT_FINAL.md (dans le même dossier).
Aucun fichier du code source de l'application n'est modifié.
"""
import os
import re
import sys

from PIL import Image, ImageDraw, ImageFont

from docx import Document
from docx.shared import Pt, Cm, RGBColor, Emu
from docx.enum.text import WD_ALIGN_PARAGRAPH, WD_BREAK
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.oxml.ns import qn
from docx.oxml import OxmlElement

ICI = os.path.dirname(os.path.abspath(__file__))
RACINE = os.path.dirname(ICI)              # dossier du projet Flutter
IMAGES = os.path.join(ICI, "images")
os.makedirs(IMAGES, exist_ok=True)

# --------------------------------------------------------------------------
# Palette (identique à lib/theme/app_theme.dart)
# --------------------------------------------------------------------------
LAVANDE      = (139, 124, 246)
LAVANDE_CLR  = (233, 229, 255)
MENTHE       = (111, 207, 174)
MENTHE_FONCE = (31, 122, 92)
PECHE        = (255, 181, 158)
FOND         = (248, 247, 255)
TEXTE        = (43, 42, 58)
TEXTE_2      = (110, 107, 133)
BLANC        = (255, 255, 255)
BORDURE      = (207, 201, 230)

FONT_REG = "C:/Windows/Fonts/segoeui.ttf"
FONT_BLD = "C:/Windows/Fonts/segoeuib.ttf"


def police(taille, gras=False):
    chemin = FONT_BLD if gras else FONT_REG
    try:
        return ImageFont.truetype(chemin, taille)
    except OSError:
        return ImageFont.load_default()


def texte_centre(d, boite, txt, font, couleur):
    x0, y0, x1, y1 = boite
    lignes = txt.split("\n")
    hauteurs = []
    for ligne in lignes:
        bb = d.textbbox((0, 0), ligne, font=font)
        hauteurs.append(bb[3] - bb[1])
    total = sum(hauteurs) + (len(lignes) - 1) * 6
    y = y0 + ((y1 - y0) - total) / 2
    for ligne, h in zip(lignes, hauteurs):
        bb = d.textbbox((0, 0), ligne, font=font)
        w = bb[2] - bb[0]
        d.text((x0 + ((x1 - x0) - w) / 2, y), ligne, font=font, fill=couleur)
        y += h + 6


def boite(d, xy, txt, fond, bord, txt_coul, font, rayon=18):
    d.rounded_rectangle(xy, radius=rayon, fill=fond, outline=bord, width=3)
    texte_centre(d, xy, txt, font, txt_coul)


def fleche(d, p1, p2, couleur=LAVANDE, largeur=5):
    d.line([p1, p2], fill=couleur, width=largeur)
    import math
    angle = math.atan2(p2[1] - p1[1], p2[0] - p1[0])
    t = 18
    for da in (math.radians(150), math.radians(-150)):
        d.line(
            [p2, (p2[0] + t * math.cos(angle + da), p2[1] + t * math.sin(angle + da))],
            fill=couleur, width=largeur,
        )


# --------------------------------------------------------------------------
# Diagramme 1 : architecture en couches
# --------------------------------------------------------------------------
def diagramme_architecture(chemin):
    W, H = 1500, 1000
    img = Image.new("RGB", (W, H), BLANC)
    d = ImageDraw.Draw(img)
    f_titre = police(34, True)
    f_box = police(30, True)
    f_petit = police(26)
    f_petit2 = police(24)

    # Titre
    texte_centre(d, (0, 20, W, 80), "Architecture en couches", f_titre, TEXTE)

    # Couche UI
    boite(d, (150, 110, W - 150, 230),
          "Écrans et widgets\n(ce que l'utilisateur voit et touche)",
          LAVANDE_CLR, LAVANDE, TEXTE, f_box)

    # Trois couches intermédiaires
    y0, y1 = 330, 470
    marge = 70
    larg = (W - 2 * marge - 2 * 30) // 3
    x = marge
    boite(d, (x, y0, x + larg, y1), "Providers\n(état partagé :\nqui est connecté)",
          FOND, BORDURE, TEXTE, f_petit)
    x += larg + 30
    boite(d, (x, y0, x + larg, y1), "Services métier\n(calculs, règles,\nIA, sécurité)",
          FOND, BORDURE, TEXTE, f_petit)
    x += larg + 30
    boite(d, (x, y0, x + larg, y1), "Repositories / Dépôts\n(seuls à parler\nà la base)",
          FOND, BORDURE, TEXTE, f_petit)

    # Modèles
    boite(d, (W // 2 - 250, 520, W // 2 + 250, 600),
          "Modèles (Groupe, Dépense, Remboursement)", FOND, BORDURE, TEXTE, f_petit2)

    # Firebase
    boite(d, (150, 760, W - 150, 900),
          "Firebase  —  Authentication · Firestore · AI Logic · App Check",
          MENTHE, MENTHE_FONCE, (255, 255, 255), f_box)

    # Flèches
    fleche(d, (W // 2, 235), (W // 2, 325))
    for cx in (marge + larg // 2, W // 2, W - marge - larg // 2):
        fleche(d, (cx, 475), (cx, 515), couleur=BORDURE, largeur=4)
    fleche(d, (W // 2, 605), (W // 2, 755))
    img.save(chemin)


# --------------------------------------------------------------------------
# Diagramme 2 : flux de données
# --------------------------------------------------------------------------
def diagramme_flux(chemin):
    W, H = 1600, 720
    img = Image.new("RGB", (W, H), BLANC)
    d = ImageDraw.Draw(img)
    f_titre = police(34, True)
    f_box = police(28, True)
    f_lab = police(23)
    f_note = police(24)

    texte_centre(d, (0, 20, W, 80), "Flux de données : ajouter une dépense", f_titre, TEXTE)

    noms = ["Utilisateur", "Écran du groupe", "DepenseRepository\n(dépôt)", "Firestore"]
    n = len(noms)
    marge = 60
    larg = (W - 2 * marge - (n - 1) * 40) // n
    y0, y1 = 300, 440
    centres = []
    for i, nom in enumerate(noms):
        x = marge + i * (larg + 40)
        couleur = MENTHE if i == n - 1 else LAVANDE_CLR
        bord = MENTHE_FONCE if i == n - 1 else LAVANDE
        tcol = (255, 255, 255) if i == n - 1 else TEXTE
        boite(d, (x, y0, x + larg, y1), nom, couleur, bord, tcol, f_box)
        centres.append((x, x + larg))

    etiquettes = ["appuie sur\n« Enregistrer »", "ajouter(dépense)", "set(...) dans\nla collection"]
    for i in range(n - 1):
        x1 = centres[i][1]
        x2 = centres[i + 1][0]
        fleche(d, (x1 + 4, 370), (x2 - 4, 370))
        texte_centre(d, (x1, 230, x2, 300), etiquettes[i], f_lab, TEXTE_2)

    # Retour (temps réel)
    fleche(d, (centres[-1][1] - 4, 480), (centres[0][0] + 4, 480),
           couleur=MENTHE_FONCE, largeur=5)
    texte_centre(d, (marge, 500, W - marge, 560),
                 "Firestore renvoie un « snapshot » : l'écran recalcule tout seul\n"
                 "les soldes et les virements, puis se rafraîchit.", f_note, MENTHE_FONCE)
    img.save(chemin)


# --------------------------------------------------------------------------
# Diagramme 3 : arborescence Firestore
# --------------------------------------------------------------------------
def diagramme_firestore(chemin):
    W, H = 1500, 760
    img = Image.new("RGB", (W, H), BLANC)
    d = ImageDraw.Draw(img)
    f_titre = police(34, True)
    f_box = police(26, True)
    f_cle = police(23)

    texte_centre(d, (0, 20, W, 80), "Structure des données dans Firestore", f_titre, TEXTE)

    # users
    boite(d, (80, 140, 470, 230), "users / {uid}\n(profil : nom, e-mail)", FOND, BORDURE, TEXTE, f_box)
    # groupes
    boite(d, (560, 140, 950, 260),
          "groupes / {code}\n(nom, devise, membres, archive)\nle code EST l'identifiant",
          LAVANDE_CLR, LAVANDE, TEXTE, f_box)
    # sous-collections
    boite(d, (430, 430, 870, 540), "depenses / {id}\n(montant, payeur, parts, catégorie)",
          FOND, BORDURE, TEXTE, f_cle)
    boite(d, (930, 430, 1370, 540), "remboursements / {id}\n(de, a, montant, date)",
          FOND, BORDURE, TEXTE, f_cle)

    fleche(d, (720, 265), (650, 425), couleur=LAVANDE, largeur=4)
    fleche(d, (790, 265), (1120, 425), couleur=LAVANDE, largeur=4)
    img.save(chemin)


# --------------------------------------------------------------------------
# Parsing du Markdown
# --------------------------------------------------------------------------
def lire_markdown(chemin):
    with open(chemin, "r", encoding="utf-8") as f:
        return f.read().split("\n")


INLINE = re.compile(r"(\*\*.+?\*\*|`[^`]+`|\*[^*]+?\*)")

TOKEN = re.compile(r"(\*\*.+?\*\*|`[^`]+`|\*[^*]+?\*)")


def analyser_inline(txt):
    """Découpe un texte en morceaux stylés : (texte, style).

    style ∈ {none, bold, code, bold_code, italic}. Gère le code à l'intérieur
    d'un passage en gras (``**`code`**``)."""
    resultat = []
    for morceau in TOKEN.split(txt):
        if not morceau:
            continue
        if morceau.startswith("**") and morceau.endswith("**"):
            for sous in re.split(r"(`[^`]+`)", morceau[2:-2]):
                if not sous:
                    continue
                if sous.startswith("`") and sous.endswith("`"):
                    resultat.append((sous[1:-1], "bold_code"))
                else:
                    resultat.append((sous, "bold"))
        elif morceau.startswith("`") and morceau.endswith("`"):
            resultat.append((morceau[1:-1], "code"))
        elif morceau.startswith("*") and morceau.endswith("*"):
            resultat.append((morceau[1:-1], "italic"))
        else:
            resultat.append((morceau, "none"))
    return resultat


# Lignes qui ne sont PAS du texte courant (titres, tableaux, listes, etc.).
SPECIAL = re.compile(
    r"^(\s*$|#{1,4}\s|\||```|>|-\s|\d+\.\s|!\[|\[CAPTURE|-{3,}\s*$|\*Figure)"
)


def fusionner_paragraphes(lignes):
    """Recolle les lignes d'un même paragraphe ou d'une même citation (le
    Markdown source est renvoyé à la ligne manuellement)."""
    sortie = []
    dans_code = False
    prev = None
    for ligne in lignes:
        if ligne.startswith("```"):
            dans_code = not dans_code
            sortie.append(ligne)
            prev = None
            continue
        if dans_code:
            sortie.append(ligne)
            continue
        if ligne.strip() == "":
            sortie.append(ligne)
            prev = None
            continue
        if ligne.startswith(">"):
            contenu = ligne.lstrip(">").strip()
            if prev == "quote" and sortie:
                sortie[-1] = sortie[-1].rstrip() + " " + contenu
            else:
                sortie.append("> " + contenu)
            prev = "quote"
            continue
        est_plain = not SPECIAL.match(ligne)
        if est_plain and prev == "plain" and sortie:
            sortie[-1] = sortie[-1].rstrip() + " " + ligne.strip()
        else:
            sortie.append(ligne)
        prev = "plain" if est_plain else None
    return sortie



def ajouter_runs(paragraphe, texte, base_gras=False):
    """Ajoute le texte au paragraphe en gérant **gras**, `code` et *italique*."""
    for morceau, style in analyser_inline(texte):
        r = paragraphe.add_run(morceau)
        if style in ("bold", "bold_code"):
            r.bold = True
        if style == "italic":
            r.italic = True
        if style in ("code", "bold_code"):
            r.font.name = "Consolas"
            r.font.size = Pt(9.5)
            r.font.color.rgb = RGBColor(0x4B, 0x45, 0x70)
        if base_gras:
            r.bold = True


def ombre_paragraphe(p, remplissage):
    pPr = p._p.get_or_add_pPr()
    shd = OxmlElement("w:shd")
    shd.set(qn("w:val"), "clear")
    shd.set(qn("w:color"), "auto")
    shd.set(qn("w:fill"), remplissage)
    pPr.append(shd)


def ombre_cellule(cell, remplissage):
    tcPr = cell._tc.get_or_add_tcPr()
    shd = OxmlElement("w:shd")
    shd.set(qn("w:val"), "clear")
    shd.set(qn("w:color"), "auto")
    shd.set(qn("w:fill"), remplissage)
    tcPr.append(shd)


def bordure_paragraphe(p, couleur="D9D3F0"):
    pPr = p._p.get_or_add_pPr()
    pbdr = OxmlElement("w:pBdr")
    for cote in ("top", "left", "bottom", "right"):
        el = OxmlElement("w:" + cote)
        el.set(qn("w:val"), "single")
        el.set(qn("w:sz"), "6")
        el.set(qn("w:space"), "6")
        el.set(qn("w:color"), couleur)
        pbdr.append(el)
    pPr.append(pbdr)


def ajouter_numero_page(paragraphe):
    paragraphe.alignment = WD_ALIGN_PARAGRAPH.CENTER
    run = paragraphe.add_run()
    f1 = OxmlElement("w:fldChar"); f1.set(qn("w:fldCharType"), "begin")
    it = OxmlElement("w:instrText"); it.set(qn("xml:space"), "preserve"); it.text = "PAGE"
    f2 = OxmlElement("w:fldChar"); f2.set(qn("w:fldCharType"), "end")
    run._r.append(f1); run._r.append(it); run._r.append(f2)
    for r in paragraphe.runs:
        r.font.size = Pt(9)
        r.font.color.rgb = RGBColor(0x6E, 0x6B, 0x85)


# --------------------------------------------------------------------------
# Construction du document
# --------------------------------------------------------------------------
def construire_docx(md_path, docx_path, saut_par_chapitre=False):
    lignes = lire_markdown(md_path)
    lignes = fusionner_paragraphes(lignes)
    doc = Document()

    # Marges 2,5 cm
    for section in doc.sections:
        section.top_margin = Cm(2.5)
        section.bottom_margin = Cm(2.5)
        section.left_margin = Cm(2.5)
        section.right_margin = Cm(2.5)

    # Style Normal : Calibri 11, interligne 1,15
    normal = doc.styles["Normal"]
    normal.font.name = "Calibri"
    normal.font.size = Pt(11)
    normal.font.color.rgb = RGBColor(0x2B, 0x2A, 0x3A)
    normal._element.rPr.rFonts.set(qn("w:eastAsia"), "Calibri")
    normal.paragraph_format.line_spacing = 1.15
    normal.paragraph_format.space_after = Pt(3)

    # Titres colorés (lavande)
    for niveau, taille in ((1, 20), (2, 15), (3, 12.5), (4, 11.5)):
        st = doc.styles["Heading %d" % niveau]
        st.font.name = "Calibri"
        st.font.size = Pt(taille)
        st.font.bold = True
        st.font.color.rgb = RGBColor(0x6B, 0x5B, 0xE0)
        st.paragraph_format.space_before = Pt(8 if niveau == 1 else 6)
        st.paragraph_format.space_after = Pt(3)
        st.paragraph_format.keep_with_next = True

    # Pied de page : « Dépenses partagées — page N »
    pied = doc.sections[0].footer.paragraphs[0]
    pied.alignment = WD_ALIGN_PARAGRAPH.CENTER
    r = pied.add_run("Dépenses partagées — page ")
    r.font.size = Pt(9); r.font.color.rgb = RGBColor(0x6E, 0x6B, 0x85)
    ajouter_numero_page(pied)

    diagrammes = [
        os.path.join(IMAGES, "architecture.png"),
        os.path.join(IMAGES, "flux.png"),
        os.path.join(IMAGES, "firestore.png"),
    ]
    idx_diagramme = 0

    i = 0
    n = len(lignes)
    while i < n:
        ligne = lignes[i]
        brute = ligne.rstrip()

        # --- Bloc de code (``` ... ```) ---
        if brute.startswith("```"):
            lang = brute[3:].strip()
            contenu = []
            i += 1
            while i < n and not lignes[i].startswith("```"):
                contenu.append(lignes[i])
                i += 1
            i += 1  # saute la fermeture
            if lang == "mermaid":
                if idx_diagramme < len(diagrammes):
                    doc.add_picture(diagrammes[idx_diagramme], width=Cm(12.0))
                    doc.paragraphs[-1].alignment = WD_ALIGN_PARAGRAPH.CENTER
                    legende = doc.add_paragraph()
                    legende.alignment = WD_ALIGN_PARAGRAPH.CENTER
                    rr = legende.add_run("Schéma — ")
                    rr.italic = True; rr.font.size = Pt(9); rr.font.color.rgb = RGBColor(0x6E, 0x6B, 0x85)
                    rr2 = legende.add_run(str(idx_diagramme + 1))
                    rr2.italic = True; rr2.font.size = Pt(9); rr2.font.color.rgb = RGBColor(0x6E, 0x6B, 0x85)
                    idx_diagramme += 1
            else:
                for j, lc in enumerate(contenu):
                    p = doc.add_paragraph()
                    p.paragraph_format.line_spacing = 1.0
                    p.paragraph_format.space_after = Pt(0)
                    p.paragraph_format.space_before = Pt(0)
                    p.paragraph_format.left_indent = Cm(0.3)
                    ombre_paragraphe(p, "F3F1FB")
                    run = p.add_run(lc if lc else " ")
                    run.font.name = "Consolas"
                    run.font.size = Pt(8.5)
                    run.font.color.rgb = RGBColor(0x33, 0x2E, 0x4D)
            continue

        # --- Tableau ---
        if brute.startswith("|") and i + 1 < n and re.match(r"^\|[\s:|-]+\|$", lignes[i + 1]):
            entetes = [c.strip() for c in brute.strip("|").split("|")]
            i += 2
            corps = []
            while i < n and lignes[i].strip().startswith("|"):
                corps.append([c.strip() for c in lignes[i].strip().strip("|").split("|")])
                i += 1
            table = doc.add_table(rows=1, cols=len(entetes))
            table.style = "Table Grid"
            table.alignment = WD_TABLE_ALIGNMENT.CENTER
            for k, txt in enumerate(entetes):
                cell = table.rows[0].cells[k]
                cell.text = ""
                p = cell.paragraphs[0]
                ajouter_runs(p, txt, base_gras=True)
                ombre_cellule(cell, "E9E5FF")
            for ligne_corps in corps:
                row = table.add_row()
                for k, txt in enumerate(ligne_corps):
                    if k >= len(row.cells):
                        break
                    cell = row.cells[k]
                    cell.text = ""
                    ajouter_runs(cell.paragraphs[0], txt)
            continue

        # --- Image markdown ---
        m = re.match(r"^!\[(.*?)\]\((.*?)\)\s*$", brute)
        if m:
            alt, chemin_rel = m.group(1), m.group(2)
            chemin_abs = os.path.normpath(os.path.join(RACINE, chemin_rel))
            if os.path.exists(chemin_abs):
                doc.add_picture(chemin_abs, width=Cm(4.3))
                doc.paragraphs[-1].alignment = WD_ALIGN_PARAGRAPH.CENTER
            else:
                p = doc.add_paragraph()
                p.alignment = WD_ALIGN_PARAGRAPH.CENTER
                r = p.add_run("[image introuvable : %s]" % chemin_rel)
                r.italic = True; r.font.color.rgb = RGBColor(0xD9, 0x57, 0x6B)
            i += 1
            continue

        # --- Légende d'image (ligne *Figure ...*) ---
        if re.match(r"^\*Figure .*\*$", brute):
            p = doc.add_paragraph()
            p.alignment = WD_ALIGN_PARAGRAPH.CENTER
            r = p.add_run(brute.strip("*"))
            r.italic = True; r.font.size = Pt(9); r.font.color.rgb = RGBColor(0x6E, 0x6B, 0x85)
            i += 1
            continue

        # --- Emplacement de capture à insérer ---
        if brute.startswith("[CAPTURE À INSÉRER"):
            p = doc.add_paragraph()
            p.alignment = WD_ALIGN_PARAGRAPH.CENTER
            bordure_paragraphe(p)
            ombre_paragraphe(p, "FFF1D6")
            r = p.add_run(brute)
            r.italic = True; r.font.size = Pt(10)
            r.font.color.rgb = RGBColor(0x7A, 0x54, 0x17)
            i += 1
            continue

        # --- Citation ---
        if brute.startswith(">"):
            contenu = brute.lstrip(">").strip()
            p = doc.add_paragraph()
            p.paragraph_format.left_indent = Cm(0.6)
            ombre_paragraphe(p, "FFF7E6")
            ajouter_runs(p, contenu)
            for r in p.runs:
                r.italic = True
            i += 1
            continue

        # --- Titres ---
        m = re.match(r"^(#{1,4})\s+(.*)$", brute)
        if m:
            niveau = len(m.group(1))
            titre = m.group(2).strip()
            if niveau == 1:
                p = doc.add_paragraph()
                p.alignment = WD_ALIGN_PARAGRAPH.CENTER
                r = p.add_run(titre)
                r.bold = True; r.font.size = Pt(30)
                r.font.color.rgb = RGBColor(0x6B, 0x5B, 0xE0)
                p.paragraph_format.space_after = Pt(4)
            else:
                if saut_par_chapitre and niveau == 2 and re.match(r"^\d+\.", titre):
                    doc.add_page_break()
                doc.add_heading(titre, level=niveau - 1)
            i += 1
            continue

        # --- Règle horizontale ---
        if re.match(r"^-{3,}\s*$", brute):
            p = doc.add_paragraph()
            p.paragraph_format.space_after = Pt(2)
            bordure_paragraphe(p, "CFC9E6")
            i += 1
            continue

        # --- Listes ---
        if brute.startswith("- "):
            p = doc.add_paragraph(style="List Bullet")
            ajouter_runs(p, brute[2:])
            i += 1
            continue
        m = re.match(r"^(\d+)\.\s+(.*)$", brute)
        if m:
            p = doc.add_paragraph(style="List Number")
            ajouter_runs(p, m.group(2))
            i += 1
            continue

        # --- Ligne vide ---
        if brute.strip() == "":
            i += 1
            continue

        # --- Paragraphe normal ---
        p = doc.add_paragraph()
        p.alignment = WD_ALIGN_PARAGRAPH.JUSTIFY
        ajouter_runs(p, brute)
        i += 1

    doc.save(docx_path)
    return docx_path


def main():
    diagramme_architecture(os.path.join(IMAGES, "architecture.png"))
    diagramme_flux(os.path.join(IMAGES, "flux.png"))
    diagramme_firestore(os.path.join(IMAGES, "firestore.png"))

    md = os.path.join(ICI, "RAPPORT_FINAL.md")
    sortie = os.path.join(ICI, "RAPPORT_FINAL.docx")
    construire_docx(md, sortie)
    print("OK ->", sortie)


if __name__ == "__main__":
    main()
