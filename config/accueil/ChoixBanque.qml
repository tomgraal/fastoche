// « Quelle est votre banque ? » : au premier démarrage, puis à la demande.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

Scope {
  id: choix

  property bool ouvert: false
  property bool absente: false
  property var banques: []
  property var contact: ({})
  readonly property string commande: Quickshell.shellPath("../bin/siiimple-banque")

  function demander() {
    choix.absente = false
    choix.ouvert = true
    // Posée une fois : ensuite, c'est le bouton Banque qui la repose.
    Quickshell.execDetached(["touch", Quickshell.shellPath("../banque-demandee")])
  }

  function retenir(id) {
    enregistrer.command = [choix.commande, "choisir", id]
    enregistrer.running = true
  }

  IpcHandler {
    target: "banque"
    function demander(): void { choix.demander() }
  }

  Process {
    command: [choix.commande, "a-demander"]
    running: true
    onExited: function(code) { if (code === 0) choix.demander() }
  }

  Process {
    id: enregistrer
    onExited: function(code) {
      if (code !== 0) { choix.absente = true; return }
      choix.ouvert = false
      Quickshell.execDetached([Quickshell.shellPath("../bin/siiimple-ouvrir"), "siiimple-banque"])
    }
  }

  FileView {
    path: Quickshell.shellPath("banques.json")
    onLoaded: choix.banques = JSON.parse(text())
  }
  FileView {
    path: Quickshell.shellPath("../aide.json")
    onLoaded: choix.contact = JSON.parse(text())
  }

  component Bouton: Rectangle {
    id: bouton
    property string texte
    property real u: 1
    property bool discret: false
    signal clic()
    height: 58 * u
    radius: 14 * u
    color: souris.pressed ? "#b9d5f8" : souris.containsMouse ? "#dceafc" : discret ? "transparent" : "#eef0f4"
    border.width: discret ? 0 : 1
    border.color: "#d2d2d9"
    Text {
      anchors.centerIn: parent
      text: bouton.texte
      textFormat: Text.PlainText
      font.family: "Adwaita Sans"
      font.pixelSize: 20 * bouton.u
      font.weight: Font.Medium
      color: bouton.discret ? "#0a66d8" : "#1d1d1f"
    }
    MouseArea {
      id: souris
      anchors.fill: parent
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor
      onClicked: bouton.clic()
    }
  }

  LazyLoader {
    active: choix.ouvert

    PanelWindow {
      id: fenetre
      color: "#80202028"
      WlrLayershell.namespace: "siiimple-banque"
      WlrLayershell.layer: WlrLayer.Overlay
      exclusionMode: ExclusionMode.Ignore
      anchors { top: true; bottom: true; left: true; right: true }
      readonly property real u: Math.max(0.55, Math.min(height / 860, width / 1200))

      // Un clic à côté ne ferme rien : on sort par un bouton, jamais par surprise.
      MouseArea { anchors.fill: parent }

      Rectangle {
        anchors.centerIn: parent
        width: 960 * fenetre.u
        height: page.height + 70 * fenetre.u
        radius: 28 * fenetre.u
        color: "#fafafc"

        Column {
          id: page
          anchors.centerIn: parent
          width: parent.width - 80 * fenetre.u
          spacing: 22 * fenetre.u

          Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: choix.absente ? "Pas de souci" : "Quelle est votre banque ?"
            font.family: "Adwaita Sans"
            font.pixelSize: 34 * fenetre.u
            font.weight: Font.DemiBold
            color: "#1d1d1f"
          }
          Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            textFormat: Text.PlainText
            text: !choix.absente ? "Le bouton « Banque » ouvrira toujours son vrai site."
              : (choix.contact.nom ? "Demandez à " + choix.contact.nom : "Demandez à la personne qui vous dépanne")
                + (choix.contact.telephone ? " (" + choix.contact.telephone + ")" : "")
                + " d'ajouter votre banque. Ne la cherchez pas sur Internet : il existe de faux sites."
            font.family: "Adwaita Sans"
            font.pixelSize: 20 * fenetre.u
            color: "#4a4a4e"
          }

          Grid {
            visible: !choix.absente
            columns: 3
            spacing: 12 * fenetre.u
            Repeater {
              model: choix.banques
              Bouton {
                required property var modelData
                u: fenetre.u
                width: (page.width - 24 * fenetre.u) / 3
                texte: modelData.nom
                onClic: if (!enregistrer.running) choix.retenir(modelData.id)
              }
            }
          }

          Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 20 * fenetre.u
            Bouton {
              u: fenetre.u
              width: 380 * fenetre.u
              discret: true
              texte: choix.absente ? "Revenir à la liste" : "Ma banque n'est pas dans la liste"
              onClic: choix.absente = !choix.absente
            }
            Bouton {
              u: fenetre.u
              width: 200 * fenetre.u
              discret: true
              texte: choix.absente ? "Fermer" : "Plus tard"
              onClic: choix.ouvert = false
            }
          }
        }
      }
    }
  }
}
