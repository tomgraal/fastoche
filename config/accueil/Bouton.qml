// Un bouton des panneaux : un nom, et au besoin une icône et une explication.
import QtQuick
import Quickshell

Rectangle {
  id: bouton
  property string texte
  property string detail
  property string icone
  property real u: 1
  property bool discret: false
  signal clic()

  height: 58 * u
  radius: 14 * u
  color: souris.pressed ? "#b9d5f8" : souris.containsMouse ? "#dceafc" : discret ? "transparent" : "#eef0f4"
  border.width: discret ? 0 : 1
  border.color: "#d2d2d9"

  Image {
    id: image
    visible: bouton.icone !== ""
    x: 12 * bouton.u
    anchors.verticalCenter: parent.verticalCenter
    width: 56 * bouton.u
    height: width
    sourceSize: Qt.size(160, 160)
    source: bouton.icone ? Quickshell.shellPath("../icones/fastoche-" + bouton.icone + ".svg") : ""
  }
  Column {
    // Centré seul, aligné à gauche à côté d'une icône.
    anchors.verticalCenter: parent.verticalCenter
    x: image.visible ? image.x + image.width + 12 * bouton.u : (parent.width - width) / 2
    spacing: 2 * bouton.u
    Text {
      text: bouton.texte
      textFormat: Text.PlainText
      font.family: "Adwaita Sans"
      font.pixelSize: 20 * bouton.u
      font.weight: Font.Medium
      color: bouton.discret ? "#0a66d8" : "#1d1d1f"
    }
    Text {
      visible: bouton.detail !== ""
      text: bouton.detail
      textFormat: Text.PlainText
      font.family: "Adwaita Sans"
      font.pixelSize: 15 * bouton.u
      color: "#4a4a4e"
    }
  }
  MouseArea {
    id: souris
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: bouton.clic()
  }
}
