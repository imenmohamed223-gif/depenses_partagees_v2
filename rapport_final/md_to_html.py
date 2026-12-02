# -*- coding: utf-8 -*-
"""Convertit RAPPORT_FINAL.md en HTML imprimable (pour le PDF via Edge)."""
import os
import re
import html

ICI = os.path.dirname(os.path.abspath(__file__))
RACINE = os.path.dirname(ICI)
IMAGES = os.path.join(ICI, "images")

DIAGRAMMES = [
    os.path.join(IMAGES, "architecture.png"),
    os.path.join(IMAGES, "flux.png"),
    os.path.join(IMAGES, "firestore.png"),
]


def chemin_url(p):
    return "file:///" + os.path.abspath(p).replace("\\", "/")


TOKEN = re.compile(r"(\*\*.+?\*\*|`[^`]+`|\*[^*]+?\*)")


def analyser_inline(txt):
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


def inline(txt):
    out = []
    for morceau, style in analyser_inline(txt):
        e = html.escape(morceau)
        if style == "bold":
            out.append("<strong>%s</strong>" % e)
        elif style == "bold_code":
            out.append("<strong><code>%s</code></strong>" % e)
        elif style == "code":
            out.append("<code>%s</code>" % e)
        elif style == "italic":
            out.append("<em>%s</em>" % e)
        else:
            out.append(e)
    return "".join(out)


SPECIAL = re.compile(
    r"^(\s*$|#{1,4}\s|\||```|>|-\s|\d+\.\s|!\[|\[CAPTURE|-{3,}\s*$|\*Figure)"
)


def fusionner_paragraphes(lignes):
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


def convertir(md_path, html_path):
    with open(md_path, "r", encoding="utf-8") as f:
        lignes = f.read().split("\n")
    lignes = fusionner_paragraphes(lignes)

    corps = []
    i, n = 0, len(lignes)
    idx_diag = 0
    premier_titre = True

    while i < n:
        b = lignes[i].rstrip()

        if b.startswith("```"):
            lang = b[3:].strip()
            contenu = []
            i += 1
            while i < n and not lignes[i].startswith("```"):
                contenu.append(lignes[i])
                i += 1
            i += 1
            if lang == "mermaid":
                if idx_diag < len(DIAGRAMMES):
                    corps.append('<figure><img class="diag" src="%s"/></figure>' % chemin_url(DIAGRAMMES[idx_diag]))
                    idx_diag += 1
            else:
                corps.append("<pre>%s</pre>" % html.escape("\n".join(contenu)))
            continue

        if b.startswith("|") and i + 1 < n and re.match(r"^\|[\s:|-]+\|$", lignes[i + 1]):
            entetes = [c.strip() for c in b.strip("|").split("|")]
            i += 2
            rows = []
            while i < n and lignes[i].strip().startswith("|"):
                rows.append([c.strip() for c in lignes[i].strip().strip("|").split("|")])
                i += 1
            th = "".join("<th>%s</th>" % inline(c) for c in entetes)
            tr = "".join("<tr>%s</tr>" % "".join("<td>%s</td>" % inline(c) for c in r) for r in rows)
            corps.append("<table><thead><tr>%s</tr></thead><tbody>%s</tbody></table>" % (th, tr))
            continue

        m = re.match(r"^!\[(.*?)\]\((.*?)\)\s*$", b)
        if m:
            chemin_abs = os.path.normpath(os.path.join(RACINE, m.group(2)))
            if os.path.exists(chemin_abs):
                corps.append('<figure><img class="capture" src="%s"/></figure>' % chemin_url(chemin_abs))
            else:
                corps.append('<p class="manquant">[image introuvable : %s]</p>' % html.escape(m.group(2)))
            i += 1
            continue

        if re.match(r"^\*Figure .*\*$", b):
            corps.append('<p class="legende">%s</p>' % html.escape(b.strip("*")))
            i += 1
            continue

        if b.startswith("[CAPTURE À INSÉRER"):
            corps.append('<p class="a-inserer">%s</p>' % html.escape(b))
            i += 1
            continue

        if b.startswith(">"):
            corps.append("<blockquote>%s</blockquote>" % inline(b.lstrip(">").strip()))
            i += 1
            continue

        m = re.match(r"^(#{1,4})\s+(.*)$", b)
        if m:
            niveau = len(m.group(1))
            titre = m.group(2).strip()
            if niveau == 1 and premier_titre:
                corps.append('<h1 class="couverture">%s</h1>' % inline(titre))
                premier_titre = False
            else:
                classes = " chapitre" if (niveau == 2 and re.match(r"^\d+\.", titre)) else ""
                corps.append("<h%d class=\"%s\">%s</h%d>" % (niveau, classes.strip(), inline(titre), niveau))
            i += 1
            continue

        if re.match(r"^-{3,}\s*$", b):
            corps.append("<hr/>")
            i += 1
            continue

        if b.startswith("- "):
            corps.append("<ul><li>%s</li></ul>" % inline(b[2:]))
            i += 1
            continue
        m = re.match(r"^(\d+)\.\s+(.*)$", b)
        if m:
            corps.append("<ol><li>%s</li></ol>" % inline(m.group(2)))
            i += 1
            continue

        if b.strip() == "":
            i += 1
            continue

        corps.append("<p>%s</p>" % inline(b))
        i += 1

    style = """
@page { size: A4; margin: 2.5cm; }
* { box-sizing: border-box; }
body { font-family: "Calibri", "Segoe UI", sans-serif; font-size: 11pt;
       line-height: 1.15; color: #2B2A3A; margin: 0; }
h1, h2, h3, h4 { color: #6B5BE0; font-family: "Calibri", "Segoe UI", sans-serif; }
h1 { font-size: 20pt; }
h1.couverture { font-size: 30pt; text-align: center; margin-top: 0; }
h2 { font-size: 15pt; margin-top: 10pt; }
h3 { font-size: 12.5pt; }
h4 { font-size: 11.5pt; }
p { margin: 3pt 0; text-align: justify; }
code { font-family: Consolas, monospace; font-size: 9pt; color: #4B4570; }
pre { background: #F3F1FB; padding: 5pt 7pt; border-radius: 4px;
      font-family: Consolas, monospace; font-size: 8.5pt; color: #332E4D;
      white-space: pre-wrap; page-break-inside: avoid; margin: 5pt 0; }
table { border-collapse: collapse; width: 100%; margin: 5pt 0; font-size: 9.5pt;
        page-break-inside: avoid; }
th { background: #E9E5FF; border: 1px solid #CFC9E6; padding: 3pt 5pt; text-align: left; }
td { border: 1px solid #CFC9E6; padding: 3pt 5pt; vertical-align: top; }
blockquote { background: #FFF7E6; border-left: 3px solid #E8A33D;
             margin: 5pt 0; padding: 5pt 9pt; font-style: italic; }
hr { border: none; border-top: 1px solid #CFC9E6; margin: 8pt 0; }
figure { text-align: center; margin: 6pt 0; page-break-inside: avoid; }
img.capture { width: 5.0cm; border: 1px solid #ECE9FB; border-radius: 6px; }
img.diag { width: 14cm; }
p.legende { text-align: center; font-style: italic; font-size: 9pt; color: #6E6B85; }
p.a-inserer { text-align: center; font-style: italic; color: #7A5417;
              background: #FFF1D6; border: 1px dashed #E8A33D; padding: 8pt; }
p.manquant { color: #D9576B; font-style: italic; }
.chapitre { margin-top: 16pt; }
h2.chapitre { page-break-after: avoid; }
ul, ol { margin: 4pt 0 4pt 18pt; }
li { margin: 2pt 0; }
"""

    doc = "<!DOCTYPE html><html lang=\"fr\"><head><meta charset=\"utf-8\"/>"
    doc += "<title>Dépenses partagées — Rapport final</title>"
    doc += "<style>%s</style></head><body>%s</body></html>" % (style, "\n".join(corps))

    with open(html_path, "w", encoding="utf-8") as f:
        f.write(doc)
    return html_path


if __name__ == "__main__":
    h = convertir(os.path.join(ICI, "RAPPORT_FINAL.md"),
                  os.path.join(ICI, "RAPPORT_FINAL.html"))
    print("OK ->", h)
