// Une question posée au milieu de l'écran, par-dessus tout le reste.
import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
  id: panneau
  property string titre
  property string sousTitre
  readonly property real u: Math.max(0.55, Math.min(height / 860, width / 1200))
  readonly property real largeur: colonne.width
  default property alias contenu: colonne.data

  color: "#80202028"
  WlrLayershell.layer: WlrLayer.Overlay
  exclusionMode: ExclusionMode.Ignore
  anchors { top: true; bottom: true; left: true; right: true }

  // Un clic à côté ne ferme rien : on sort par un bouton, jamais par surprise.
  MouseArea { anchors.fill: parent }

  Rectangle {
    anchors.centerIn: parent
    width: 960 * panneau.u
    height: colonne.height + 70 * panneau.u
    radius: 28 * panneau.u
    color: "#fafafc"

    Column {
      id: colonne
      anchors.centerIn: parent
      width: parent.width - 80 * panneau.u
      spacing: 22 * panneau.u

      Text {
        width: parent.width
        horizontalAlignment: Text.AlignHCenter
        text: panneau.titre
        font.family: "Adwaita Sans"
        font.pixelSize: 34 * panneau.u
        font.weight: Font.DemiBold
        color: "#1d1d1f"
      }
      Text {
        width: parent.width
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        textFormat: Text.PlainText
        text: panneau.sousTitre
        font.family: "Adwaita Sans"
        font.pixelSize: 20 * panneau.u
        color: "#4a4a4e"
      }
    }
  }
}
