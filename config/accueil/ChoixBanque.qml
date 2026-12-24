// Les banques : « Quelle est votre banque ? » au premier démarrage, puis
// « Quelle banque voulez-vous ouvrir ? » quand il y en a plusieurs.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

Scope {
  id: choix

  property bool ouvert: false
  // "liste" : en choisir une ; "mes" : les siennes ; "retirer" ; "absente".
  property string page: "liste"
  property var banques: []
  property var miennes: []
  property var contact: ({})
  readonly property string commande: Quickshell.shellPath("../bin/siiimple-banque")
  readonly property var restantes: banques.filter(function(b) {
    return !choix.miennes.some(function(m) { return m.id === b.id })
  })

  function afficher(page) {
    choix.page = page
    choix.ouvert = true
    lire.running = true
    // Posée une fois : ensuite, c'est le bouton Banque qui la repose.
    Quickshell.execDetached(["touch", Quickshell.shellPath("../banque-demandee")])
  }

  function changer(ordre, id) {
    if (modifier.running) return
    modifier.command = [choix.commande, ordre, id]
    modifier.running = true
  }

  function ouvrir(id) {
    choix.ouvert = false
    Quickshell.execDetached([Quickshell.shellPath("../bin/siiimple-ouvrir"), "siiimple-banque-" + id])
  }

  IpcHandler {
    target: "banque"
    function demander(): void { choix.afficher("liste") }
    function mesBanques(): void { choix.afficher("mes") }
  }

  Process {
    command: [choix.commande, "a-demander"]
    running: true
    onExited: function(code) { if (code === 0) choix.afficher("liste") }
  }

  Process {
    id: lire
    command: [choix.commande, "liste"]
    stdout: StdioCollector {
      onStreamFinished: {
        choix.miennes = JSON.parse(text)
        if (choix.miennes.length === 0 && (choix.page === "mes" || choix.page === "retirer")) choix.page = "liste"
      }
    }
  }

  Process {
    id: modifier
    onExited: function(code) {
      choix.page = code === 0 ? "mes" : "absente"
      lire.running = true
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
            text: choix.page === "absente" ? "Pas de souci"
              : choix.page === "retirer" ? "Quelle banque retirer ?"
              : choix.page === "liste" ? (choix.miennes.length > 0 ? "Quelle banque ajouter ?" : "Quelle est votre banque ?")
              : choix.miennes.length > 1 ? "Quelle banque voulez-vous ouvrir ?" : "Votre banque"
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
            text: choix.page === "liste" ? "Le bouton « Banque » ouvrira toujours son vrai site."
              : choix.page === "mes" ? "Cliquez sur son nom pour l'ouvrir."
              : choix.page === "retirer" ? "Elle disparaît seulement de cette liste : votre compte ne change pas."
              : (choix.contact.nom ? "Demandez à " + choix.contact.nom : "Demandez à la personne qui vous dépanne")
                + (choix.contact.telephone ? " (" + choix.contact.telephone + ")" : "")
                + " d'ajouter votre banque. Ne la cherchez pas sur Internet : il existe de faux sites."
            font.family: "Adwaita Sans"
            font.pixelSize: 20 * fenetre.u
            color: "#4a4a4e"
          }

          Grid {
            visible: choix.page === "liste"
            columns: 3
            spacing: 12 * fenetre.u
            Repeater {
              model: choix.restantes
              Bouton {
                required property var modelData
                u: fenetre.u
                width: (page.width - 24 * fenetre.u) / 3
                texte: modelData.nom
                onClic: choix.changer("ajouter", modelData.id)
              }
            }
          }

          Grid {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: choix.page === "mes" || choix.page === "retirer"
            // En une colonne tant qu'elles tiennent, plus lisible.
            columns: choix.miennes.length > 5 ? 2 : 1
            spacing: 12 * fenetre.u
            Repeater {
              model: choix.miennes
              Bouton {
                required property var modelData
                u: fenetre.u
                width: 420 * fenetre.u
                height: 72 * fenetre.u
                texte: choix.page === "retirer" ? "Retirer " + modelData.nom : modelData.nom
                onClic: choix.page === "retirer" ? choix.changer("retirer", modelData.id) : choix.ouvrir(modelData.id)
              }
            }
          }

          Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 20 * fenetre.u
            Bouton {
              u: fenetre.u
              width: (choix.page === "mes" ? 300 : 380) * fenetre.u
              discret: true
              texte: choix.page === "liste" ? "Ma banque n'est pas dans la liste"
                : choix.page === "mes" ? "Ajouter une autre banque" : "Revenir"
              onClic: choix.page = choix.page === "liste" ? "absente" : choix.page === "retirer" ? "mes" : "liste"
            }
            Bouton {
              visible: choix.page === "mes"
              u: fenetre.u
              width: 250 * fenetre.u
              discret: true
              texte: "Retirer une banque"
              onClic: choix.page = "retirer"
            }
            Bouton {
              u: fenetre.u
              width: (choix.page === "mes" ? 160 : 200) * fenetre.u
              discret: true
              texte: choix.page === "liste" && choix.miennes.length === 0 ? "Plus tard" : "Fermer"
              onClic: choix.ouvert = false
            }
          }
        }
      }
    }
  }
}
