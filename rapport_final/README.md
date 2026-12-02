# Rapport final — Dépenses partagées

Ce dossier contient le rapport final du mini-projet 7 et les fichiers qui
servent à le produire. **Aucun fichier du code source de l'application
(`lib/`, `test/`, `firestore.rules`, …) n'a été modifié.**

## Livrables

| Fichier | Description |
|---|---|
| `RAPPORT_FINAL.docx` | **Livrable principal** — rapport Word (Calibri 11, interligne 1,15, marges 2,5 cm, pied de page numéroté, palette lavande). |
| `RAPPORT_FINAL.pdf` | Version PDF du même rapport. |
| `RAPPORT_FINAL.md` | Source Markdown du rapport (texte éditable). |
| `RAPPORT_FINAL.html` | Version web (bonus). |
| `images/` | Schémas générés (architecture, flux, Firestore). |

Le rapport contient 14 captures réelles de l'application (dossier
`../docs/captures/`) et des emplacements `[CAPTURE À INSÉRER : …]` pour les
écrans qui n'ont pas de capture (dialogue d'invitation, vérification du ticket).

## Regénérer les livrables

```bash
python build_report.py      # schémas + RAPPORT_FINAL.docx
python md_to_html.py        # RAPPORT_FINAL.html
powershell -File docx_to_pdf.ps1   # RAPPORT_FINAL.pdf (via Word)
```

## Outils utilisés

- Python 3.13 + `python-docx` (Word) + `Pillow` (schémas) + `pypdf` (contrôle).
- Microsoft Word (export PDF et comptage des pages).
- Les schémas remplacent les blocs `mermaid` du Markdown (Word ne les lit pas).
