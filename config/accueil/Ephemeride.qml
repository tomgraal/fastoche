// L'éphéméride de l'accueil : la météo, la fête du jour et le soleil.
// La météo vient de bin/fastoche-meteo ; sans Internet, seule la fête reste.
import QtQuick
import Quickshell

Row {
  id: ephemeride
  required property real u
  required property date maintenant
  property var meteo: ({})
  property var saints: ({})

  readonly property string aujourdhui: Qt.formatDate(maintenant, "yyyy-MM-dd")
  readonly property bool aMeteo: meteo.date === aujourdhui
  readonly property var saint: saints[Qt.formatDate(maintenant, "MM-dd")] || ({})

  spacing: 14 * u

  // Codes météo de l'OMM, en mots simples.
  function decrire(code) {
    if (code === 0) return ["Ciel dégagé", "soleil"]
    if (code === 1) return ["Beau temps", "soleil"]
    if (code === 2) return ["Éclaircies", "eclaircie"]
    if (code === 3) return ["Couvert", "nuage"]
    if (code === 45 || code === 48) return ["Brouillard", "brouillard"]
    if (code >= 51 && code <= 57) return ["Bruine", "pluie"]
    if (code >= 61 && code <= 67) return ["Pluie", "pluie"]
    if (code >= 71 && code <= 77) return ["Neige", "neige"]
    if (code >= 80 && code <= 82) return ["Averses", "pluie"]
    if (code === 85 || code === 86) return ["Averses de neige", "neige"]
    if (code >= 95) return ["Orage", "orage"]
    return ["", "nuage"]
  }
  function heure(hhmm) {
    const p = (hhmm || "").split(":")
    return p.length === 2 ? parseInt(p[0], 10) + " h " + p[1] : ""
  }

  readonly property var temps: decrire(meteo.code)
  // La nuit, un ciel dégagé montre la lune.
  readonly property string iconeMeteo: !meteo.jour && (temps[1] === "soleil" || temps[1] === "eclaircie") ? "lune" : temps[1]

  component Carte: Rectangle {
    id: carte
    property string icone
    property string ligne1
    property string ligne2
    width: 280 * ephemeride.u
    height: 88 * ephemeride.u
    radius: 20 * ephemeride.u
    color: "#99ffffff"
    border.color: "#14000000"
    border.width: 1

    Image {
      id: image
      x: 16 * ephemeride.u
      anchors.verticalCenter: parent.verticalCenter
      width: 52 * ephemeride.u
      height: width
      sourceSize: Qt.size(128, 128)
      source: Quickshell.shellPath("../icones/fastoche-meteo-" + carte.icone + ".svg")
    }
    Column {
      anchors.left: image.right
      anchors.leftMargin: 14 * ephemeride.u
      anchors.right: parent.right
      anchors.rightMargin: 14 * ephemeride.u
      anchors.verticalCenter: parent.verticalCenter
      spacing: 2 * ephemeride.u
      Text {
        width: parent.width
        text: carte.ligne1
        textFormat: Text.PlainText
        elide: Text.ElideRight
        font.family: "Adwaita Sans"
        font.pixelSize: 21 * ephemeride.u
        font.weight: Font.DemiBold
        color: "#1d1d1f"
      }
      Text {
        width: parent.width
        visible: text !== ""
        text: carte.ligne2
        textFormat: Text.PlainText
        elide: Text.ElideRight
        font.family: "Adwaita Sans"
        font.pixelSize: 17 * ephemeride.u
        color: "#4a4a4e"
      }
    }
  }

  Carte {
    objectName: "meteo"
    visible: ephemeride.aMeteo
    icone: ephemeride.iconeMeteo
    ligne1: ephemeride.meteo.temperature + "°" + (ephemeride.temps[0] ? " · " + ephemeride.temps[0] : "")
    ligne2: ephemeride.meteo.pluie >= 60 ? "Pensez au parapluie"
          : "De " + ephemeride.meteo.min + "° à " + ephemeride.meteo.max + "°"
  }

  Carte {
    objectName: "fete"
    visible: ephemeride.saint.fete !== undefined || ephemeride.saint.prenom !== undefined
    icone: "fete"
    ligne1: ephemeride.saint.fete || "Bonne fête"
    ligne2: !ephemeride.saint.prenom ? ""
          : (ephemeride.saint.fete ? "Bonne fête aux " : "aux ") + ephemeride.saint.prenom
  }

  Carte {
    objectName: "soleil"
    visible: ephemeride.aMeteo && ephemeride.meteo.lever !== undefined
    icone: "lever"
    ligne1: ephemeride.heure(ephemeride.meteo.lever) + " – " + ephemeride.heure(ephemeride.meteo.coucher)
    ligne2: {
      const a = ephemeride.meteo.allongement || 0
      if (Math.abs(a) < 10)
        return ephemeride.maintenant.getMonth() === 11 ? "Les jours vont rallonger" : "Les jours vont raccourcir"
      return a > 0 ? "Les jours rallongent" : "Les jours raccourcissent"
    }
  }
}
