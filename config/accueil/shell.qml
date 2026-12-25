// L'écran d'accueil : de grands boutons avec leur nom, posés sur le fond
// d'écran, derrière les fenêtres. Programme indépendant du shell d'Omarchy.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

ShellRoot {
  id: racine

  property var applis: []
  property date maintenant: new Date()
  // Refermé pour voir le fond d'écran, l'accueil revient par le bouton « Accueil ».
  property bool ouvert: true

  IpcHandler {
    target: "accueil"
    function montrer(): void { racine.ouvert = true }
  }

  // L'éphéméride : la fête du jour, et la météo rafraîchie toutes les demi-heures.
  property var saints: ({})
  property var meteo: ({})
  property var dictons: ({})
  FileView {
    path: Quickshell.shellPath("dictons.json")
    onLoaded: racine.dictons = JSON.parse(text())
  }
  // Le dicton du jour : celui de la date s'il y en a un, parfois celui du mois,
  // sinon un proverbe qui change chaque jour.
  readonly property string dicton: {
    const d = racine.maintenant
    if (!racine.dictons.tous) return ""
    const jour = Qt.formatDate(d, "MM-dd")
    if (racine.dictons.jours[jour]) return racine.dictons.jours[jour]
    const rang = Math.floor((d - new Date(d.getFullYear(), 0, 1)) / 86400000)
    const duMois = racine.dictons.mois[Qt.formatDate(d, "MM")]
    if (duMois && rang % 4 === 0) return duMois[(rang / 4) % duMois.length]
    const tous = racine.dictons.tous
    return tous[(rang + 7 * d.getFullYear()) % tous.length]
  }
  FileView {
    path: Quickshell.shellPath("saints.json")
    onLoaded: racine.saints = JSON.parse(text())
  }
  FileView {
    id: fichierMeteo
    path: (Quickshell.env("XDG_CACHE_HOME") || Quickshell.env("HOME") + "/.cache") + "/fastoche/meteo.json"
    printErrors: false
    watchChanges: true
    onFileChanged: reload()
    onLoaded: { try { racine.meteo = JSON.parse(text()) } catch (e) { racine.meteo = {} } }
  }
  // Toutes les deux minutes, le script ne va sur Internet que si sa météo a vieilli :
  // à l'ouverture de la session, la connexion arrive parfois après l'accueil.
  Timer {
    interval: 120000
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: if (!chercherMeteo.running) chercherMeteo.running = true
  }
  // Le fichier n'existe pas encore au premier lancement : on le relit après chaque passage.
  Process {
    id: chercherMeteo
    command: [Quickshell.shellPath("../bin/fastoche-meteo")]
    onExited: fichierMeteo.reload()
  }

  ChoixBanque {}
  ChoixService {}
  Reglages {}
  ModeEmploi {}

  FileView {
    path: Quickshell.shellPath("applis.json")
    watchChanges: true
    onFileChanged: reload()
    onLoaded: racine.applis = JSON.parse(text())
  }

  // La barre et le dock reviennent d'eux-mêmes si on les défait à la souris.
  FileView {
    path: Quickshell.env("HOME") + "/.config/omarchy/shell.json"
    watchChanges: true
    onFileChanged: { reload(); remettre.restart() }
  }
  Timer {
    id: remettre
    interval: 800
    running: true
    onTriggered: Quickshell.execDetached([Quickshell.shellPath("../bin/fastoche-barre")])
  }

  // L'aide à distance se referme seule au bout de deux heures.
  property var distance: ({})
  FileView {
    path: Quickshell.env("HOME") + "/.local/state/fastoche/distance.json"
    printErrors: false
    watchChanges: true
    onFileChanged: reload()
    onLoaded: { try { racine.distance = JSON.parse(text()) } catch (e) { racine.distance = {} } }
  }

  Timer {
    interval: 20000
    running: true
    repeat: true
    onTriggered: {
      racine.maintenant = new Date()
      if (racine.distance.fin > 0 && racine.distance.fin * 1000 < Date.now())
        Quickshell.execDetached([Quickshell.shellPath("../bin/fastoche-distance"), "fermer"])
    }
  }

  Variants {
    model: Quickshell.screens

    PanelWindow {
      id: ecran
      required property var modelData
      screen: modelData
      visible: racine.ouvert
      color: "transparent"
      WlrLayershell.namespace: "fastoche-accueil"
      WlrLayershell.layer: WlrLayer.Bottom
      WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
      exclusionMode: ExclusionMode.Normal
      exclusiveZone: 0
      anchors { top: true; bottom: true; left: true; right: true }

      // Tout suit la hauteur de l'écran, du petit portable au grand moniteur.
      readonly property real u: Math.max(0.6, Math.min(height / 900, width / 1300))
      readonly property int colonnes: racine.applis.length > 8 ? 5 : Math.min(4, Math.max(1, racine.applis.length))

      Rectangle {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: -30 * ecran.u
        width: contenu.width + 90 * ecran.u
        height: contenu.height + 70 * ecran.u
        radius: 32 * ecran.u
        color: "#e6fafafc"

        // Le même bouton rouge que sur les fenêtres.
        Rectangle {
          x: 24 * ecran.u
          y: 24 * ecran.u
          width: 34 * ecran.u
          height: width
          radius: width / 2
          color: fermer.pressed ? "#d9473f" : "#ff6159"
          Text {
            anchors.centerIn: parent
            text: "×"
            font.family: "Adwaita Sans"
            font.pixelSize: 24 * ecran.u
            color: "#3a1512"
          }
          MouseArea {
            id: fermer
            anchors.fill: parent
            anchors.margins: -8 * ecran.u
            cursorShape: Qt.PointingHandCursor
            onClicked: racine.ouvert = false
          }
        }

        Column {
          id: contenu
          anchors.centerIn: parent
          spacing: 30 * ecran.u

          Column {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 4 * ecran.u
            Text {
              anchors.horizontalCenter: parent.horizontalCenter
              text: racine.maintenant.getHours() >= 18 || racine.maintenant.getHours() < 5 ? "Bonsoir" : "Bonjour"
              font.family: "Adwaita Sans"
              font.pixelSize: 40 * ecran.u
              font.weight: Font.DemiBold
              color: "#1d1d1f"
            }
            Text {
              anchors.horizontalCenter: parent.horizontalCenter
              text: "Nous sommes le " + racine.maintenant.toLocaleDateString(Qt.locale("fr_FR"), "dddd d MMMM yyyy")
              font.family: "Adwaita Sans"
              font.pixelSize: 21 * ecran.u
              color: "#4a4a4e"
            }
          }

          Ephemeride {
            anchors.horizontalCenter: parent.horizontalCenter
            u: ecran.u
            maintenant: racine.maintenant
            meteo: racine.meteo
            saints: racine.saints
          }

          Text {
            visible: racine.dicton !== ""
            anchors.horizontalCenter: parent.horizontalCenter
            width: Math.min(implicitWidth, 860 * ecran.u)
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            text: "« " + racine.dicton + " »"
            textFormat: Text.PlainText
            font.family: "Adwaita Sans"
            font.pixelSize: 19 * ecran.u
            font.italic: true
            color: "#4a4a4e"
          }

          Grid {
            anchors.horizontalCenter: parent.horizontalCenter
            columns: ecran.colonnes
            spacing: 14 * ecran.u

            Repeater {
              model: racine.applis

              Rectangle {
                id: bouton
                required property var modelData
                width: 176 * ecran.u
                height: 168 * ecran.u
                radius: 22 * ecran.u
                color: zone.pressed ? "#cfe2fb" : zone.containsMouse ? "#e3eefc" : "transparent"

                Column {
                  anchors.centerIn: parent
                  spacing: 10 * ecran.u
                  Image {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 96 * ecran.u
                    height: width
                    sourceSize: Qt.size(256, 256)
                    source: Quickshell.shellPath("../icones/" + bouton.modelData.icone + ".svg")
                    opacity: attente.running ? 0.45 : 1
                  }
                  Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: attente.running ? "Ça s'ouvre…" : bouton.modelData.nom
                    textFormat: Text.PlainText
                    font.family: "Adwaita Sans"
                    font.pixelSize: 22 * ecran.u
                    font.weight: Font.Medium
                    color: "#1d1d1f"
                  }
                }

                // Un double-clic, réflexe courant, n'ouvre pas deux fenêtres.
                Timer { id: attente; interval: 4000 }

                MouseArea {
                  id: zone
                  anchors.fill: parent
                  hoverEnabled: true
                  cursorShape: Qt.PointingHandCursor
                  onClicked: {
                    if (attente.running) return
                    attente.start()
                    Quickshell.execDetached([Quickshell.shellPath("../bin/fastoche-ouvrir"), bouton.modelData.id])
                  }
                }
              }
            }
          }
        }
      }
    }
  }
}
