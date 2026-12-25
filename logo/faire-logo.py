#!/usr/bin/python3
"""Dessine le logo : le mot « fastoche » dont le « o » fait un clin d'œil.

Écrit logo/fastoche.svg (page du projet), logo/icone.svg, demarrage/Logo.qml
(écran de démarrage, sans police : des tracés) et demarrage/arret.png.
Demande pango et cairo pour Python (paquets python-gobject et python-cairo).
"""
import pathlib
import subprocess

import cairo
import gi

gi.require_version("Pango", "1.0")
gi.require_version("PangoCairo", "1.0")
from gi.repository import Pango, PangoCairo  # noqa: E402

ICI = pathlib.Path(__file__).resolve().parent
BLEU, JAUNE, ENCRE = "#0a66d8", "#ffc02e", "#1d1d1f"
CORPS = 200


def mot(texte):
    """Le tracé SVG du texte, sa largeur, sa ligne de base et la hauteur d'un x."""
    ctx = cairo.Context(cairo.RecordingSurface(cairo.CONTENT_ALPHA, None))
    page = PangoCairo.create_layout(ctx)
    police = Pango.FontDescription("Adwaita Sans Heavy")
    police.set_absolute_size(CORPS * Pango.SCALE)
    page.set_font_description(police)
    page.set_text(texte, -1)
    ctx.move_to(0, -page.get_baseline() / Pango.SCALE)
    PangoCairo.layout_path(ctx, page)
    return ctx.copy_path(), ctx.path_extents()


def svg(chemin, dx, dy):
    morceaux = []
    for genre, points in chemin:
        lettre = "MLCZ"[genre]
        xy = [f"{v + (dy if i % 2 else dx):.1f}" for i, v in enumerate(points)]
        morceaux.append(lettre + " ".join(xy))
    return "".join(morceaux)


def rond(cx, cy, r):
    return f"M{cx - r:.1f} {cy:.1f}A{r:.1f} {r:.1f} 0 1 1 {cx + r:.1f} {cy:.1f}A{r:.1f} {r:.1f} 0 1 1 {cx - r:.1f} {cy:.1f}Z"


def visage(cx, cy, r):
    """Un œil ouvert, un clin d'œil, un sourire en coin."""
    p = lambda x, y: f"{cx + x * r:.1f} {cy + y * r:.1f}"
    oeil = rond(cx - 0.34 * r, cy - 0.20 * r, 0.135 * r)
    clin = f"M{p(0.16, -0.14)}Q{p(0.36, -0.38)} {p(0.56, -0.14)}"
    sourire = f"M{p(-0.46, 0.20)}Q{p(0.02, 0.82)} {p(0.50, 0.14)}"
    return rond(cx, cy, r), oeil, [clin, sourire], 0.13 * r


debut, (x1, y1, x2, _) = mot("fast")
fin, (x3, _, x4, _) = mot("che")
_, (_, xh, _, bas) = mot("o")
rayon = (bas - xh) / 2 * 1.06
jeu = CORPS * 0.035
marge = 4
haut = y1
dx1, dy = marge - x1, marge - haut
cx, cy = dx1 + x2 + jeu + rayon, dy + (xh + bas) / 2
dx2 = cx + rayon + jeu - x3
largeur, hauteur = dx2 + x4 + marge, dy + bas + marge
lettres = svg(debut, dx1, dy) + svg(fin, dx2, dy)
tete, oeil, traits, epais = visage(cx, cy, rayon)


def balises(tete, oeil, traits, epais):
    lignes = "".join(f'<path d="{t}" fill="none" stroke="{ENCRE}" stroke-width="{epais:.1f}" stroke-linecap="round"/>' for t in traits)
    return f'<path d="{tete}" fill="{JAUNE}"/><path d="{oeil}" fill="{ENCRE}"/>{lignes}'


(ICI / "fastoche.svg").write_text(
    f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {largeur:.0f} {hauteur:.0f}">'
    f'<path d="{lettres}" fill="{BLEU}"/>{balises(tete, oeil, traits, epais)}</svg>\n')
(ICI / "icone.svg").write_text(
    f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 128 128">'
    f'<rect x="6" y="6" width="116" height="116" rx="27" fill="{BLEU}"/>{balises(*visage(64, 64, 42))}</svg>\n')
subprocess.run(["rsvg-convert", "-w", "180", "-o", ICI.parent / "demarrage/arret.png", ICI / "icone.svg"], check=True)

trait = """
    ShapePath {
      fillColor: "transparent"
      strokeColor: "%s"
      strokeWidth: %.1f
      capStyle: ShapePath.RoundCap
      PathSvg { path: "%s" }
    }"""
plein = """
    ShapePath {
      fillColor: %s
      fillRule: ShapePath.WindingFill
      strokeColor: "transparent"
      PathSvg { path: "%s" }
    }"""
formes = plein % ("logo.color", lettres) + plein % (f'"{JAUNE}"', tete) + plein % (f'"{ENCRE}"', oeil)
formes += "".join(trait % (ENCRE, epais, t) for t in traits)
(ICI.parent / "demarrage/Logo.qml").write_text(f"""// Le logo de Fastoche sur l'écran de démarrage, à la place de celui d'Omarchy.
// Écrit par logo/faire-logo.py, posé par demarrage/fastoche-demarrage.
import QtQuick
import QtQuick.Shapes

Item {{
  id: logo
  property color color
  width: 810
  height: 190

  Shape {{
    width: {largeur:.0f}
    height: {hauteur:.0f}
    anchors.centerIn: parent
    scale: Math.min(logo.width / width, logo.height / height)
    preferredRendererType: Shape.CurveRenderer
{formes}
  }}
}}
""")
