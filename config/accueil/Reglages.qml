// L'écran « Réglages » : ce qu'on change ou branche soi-même. Le reste est dans
// les réglages d'Omarchy, au bout du dernier bouton.
import QtQuick
import QtQuick.Controls as Controls
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland

Scope {
  id: reglages

  property bool ouvert: false
  // "reglages", "fond", "telephone" ou "tele".
  property string page: "reglages"
  property var fonds: []
  property string ecran: "absente"
  property string message: ""
  // La question posée par un branchement se retire quand on débranche.
  property bool automatique: false

  function afficher(page) {
    reglages.page = page
    reglages.automatique = false
    reglages.message = ""
    reglages.ouvert = true
    if (page === "fond") lireFonds.running = true
    if (page === "tele") lireEcran.running = true
  }
  function commande(nom) { return Quickshell.shellPath("../bin/fastoche-" + nom) }
  function lancer(commande) {
    reglages.ouvert = false
    Quickshell.execDetached(commande)
  }

  IpcHandler {
    target: "reglages"
    function afficher(page: string): void { reglages.afficher(page) }
  }

  Process {
    id: lireFonds
    command: [reglages.commande("fond"), "liste"]
    stdout: StdioCollector { onStreamFinished: reglages.fonds = JSON.parse(text) }
  }

  Process {
    id: telephone
    command: [reglages.commande("telephone")]
    onExited: function(code) {
      if (code === 0) reglages.ouvert = false
      else reglages.message = code === 4
        ? "Le téléphone est branché, mais il ne donne pas encore accès à ses photos. Refaites les étapes 2 et 3, puis réessayez."
        : "Je ne vois pas de téléphone. Vérifiez le câble : certains ne servent qu'à recharger."
    }
  }

  Process {
    id: lireEcran
    command: [reglages.commande("tele"), "etat"]
    stdout: StdioCollector { onStreamFinished: {
      reglages.ecran = text.trim()
      if (reglages.ecran === "absente" && reglages.automatique && reglages.page === "tele") reglages.ouvert = false
    } }
  }

  // Une télévision vient d'être branchée : la question se pose d'elle-même.
  Process {
    id: nouvelEcran
    command: [reglages.commande("tele"), "nouveau"]
    running: true
    onExited: function(code) {
      if (code !== 0) return
      reglages.afficher("tele")
      reglages.automatique = true
    }
  }
  Timer {
    id: ecransChanges
    interval: 1500
    onTriggered: {
      nouvelEcran.running = true
      lireEcran.running = true
    }
  }
  Connections {
    target: Hyprland
    function onRawEvent(evenement) {
      if (evenement.name.startsWith("monitor")) ecransChanges.restart()
    }
  }

  LazyLoader {
    active: reglages.ouvert

    Panneau {
      id: fenetre
      WlrLayershell.namespace: "fastoche-reglages"
      titre: reglages.page === "fond" ? "Quel fond d'écran voulez-vous ?"
        : reglages.page === "telephone" ? "Brancher votre téléphone"
        : reglages.page === "tele" ? "Sur la télévision" : "Réglages"
      sousTitre: reglages.page === "fond" ? "Cliquez sur une image. Les photos rangées dans votre dossier Images sont là aussi."
        : reglages.page === "telephone" ? "Pour voir ses photos et les copier sur l'ordinateur."
        : reglages.page === "tele" ? (reglages.ecran === "absente"
          ? "Reliez l'ordinateur à la télévision avec un câble HDMI, puis choisissez l'entrée HDMI avec la télécommande."
          : "La télévision est branchée. Où voulez-vous voir l'image ?")
        : "Que voulez-vous changer ou brancher ?"

      Grid {
        visible: reglages.page === "reglages"
        columns: 2
        spacing: 12 * fenetre.u
        Repeater {
          model: [
            { icone: "fond", nom: "Fond d'écran", detail: "Un paysage ou une de vos photos", page: "fond" },
            { icone: "imprimante", nom: "Imprimante", detail: "En ajouter une, voir les impressions", commande: ["gtk-launch", "system-config-printer"] },
            { icone: "telephone", nom: "Téléphone", detail: "Le brancher et voir ses photos", page: "telephone" },
            { icone: "tele", nom: "Télévision", detail: "Y afficher l'ordinateur", page: "tele" },
            { icone: "wifi", nom: "Wi-Fi", detail: "Choisir la connexion à Internet", commande: ["omarchy-shell", "omarchy.network", "open"] },
            { icone: "son", nom: "Son", detail: "Volume, haut-parleurs, micro", commande: ["omarchy-shell", "omarchy.audio", "open"] },
            { icone: "bluetooth", nom: "Bluetooth", detail: "Écouteurs, enceinte, souris sans fil", commande: ["omarchy-shell", "omarchy.bluetooth", "open"] },
            { icone: "reglages", nom: "Tous les réglages", detail: "Pour la personne qui vous dépanne", commande: ["omarchy-menu", "summon", "setup"] }
          ]
          Bouton {
            required property var modelData
            u: fenetre.u
            width: (fenetre.largeur - 12 * fenetre.u) / 2
            height: 84 * fenetre.u
            icone: modelData.icone
            texte: modelData.nom
            detail: modelData.detail
            onClic: modelData.page ? reglages.afficher(modelData.page) : reglages.lancer(modelData.commande)
          }
        }
      }

      Flickable {
        visible: reglages.page === "fond"
        width: parent.width
        height: Math.min(contentHeight, 440 * fenetre.u)
        contentHeight: vignettes.height
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        Controls.ScrollBar.vertical: Controls.ScrollBar { policy: parent.contentHeight > parent.height ? Controls.ScrollBar.AlwaysOn : Controls.ScrollBar.AlwaysOff }

        Grid {
          id: vignettes
          columns: 3
          spacing: 12 * fenetre.u
          Repeater {
            model: reglages.page === "fond" ? reglages.fonds : []
            Rectangle {
              id: vignette
              required property var modelData
              width: (fenetre.largeur - 44 * fenetre.u) / 3
              height: width * 0.6
              radius: 12 * fenetre.u
              color: modelData.choisi || survol.containsMouse ? "#0a66d8" : "#e4e6eb"
              Image {
                anchors.fill: parent
                anchors.margins: 4 * fenetre.u
                asynchronous: true
                autoTransform: true
                fillMode: Image.PreserveAspectCrop
                clip: true
                sourceSize.width: 480
                source: "file://" + vignette.modelData.chemin.split("/").map(encodeURIComponent).join("/")
              }
              MouseArea {
                id: survol
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: reglages.lancer([reglages.commande("fond"), "mettre", vignette.modelData.chemin])
              }
            }
          }
        }
      }

      Column {
        visible: reglages.page === "telephone"
        width: parent.width
        spacing: 14 * fenetre.u
        Repeater {
          model: [
            "1.  Reliez le téléphone à l'ordinateur avec son câble.",
            "2.  Déverrouillez le téléphone et gardez son écran allumé.",
            "3.  Sur le téléphone, touchez « Se fier » ou « Autoriser » (iPhone). Sur les autres, touchez le message « USB », puis « Transfert de fichiers »."
          ]
          Text {
            required property string modelData
            width: parent.width
            wrapMode: Text.WordWrap
            text: modelData
            font.family: "Adwaita Sans"
            font.pixelSize: 21 * fenetre.u
            color: "#1d1d1f"
          }
        }
      }

      Text {
        visible: text !== ""
        width: parent.width
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        text: reglages.page === "tele" && reglages.ecran !== "absente"
          ? "Quand vous avez fini, débranchez simplement le câble." : reglages.message
        font.family: "Adwaita Sans"
        font.pixelSize: 19 * fenetre.u
        color: reglages.page === "tele" ? "#4a4a4e" : "#a83210"
      }

      Bouton {
        anchors.horizontalCenter: parent.horizontalCenter
        visible: reglages.page === "telephone"
        u: fenetre.u
        width: 420 * fenetre.u
        height: 72 * fenetre.u
        texte: telephone.running ? "Je cherche…" : "C'est fait, voir le téléphone"
        onClic: { reglages.message = ""; telephone.running = true }
      }

      Grid {
        anchors.horizontalCenter: parent.horizontalCenter
        visible: reglages.page === "tele" && reglages.ecran !== "absente"
        columns: 1
        spacing: 12 * fenetre.u
        Repeater {
          model: [
            { nom: "La même image sur les deux", ordre: "pareil" },
            { nom: "Seulement sur la télévision", ordre: "tele" }
          ]
          Bouton {
            required property var modelData
            u: fenetre.u
            width: 460 * fenetre.u
            height: 72 * fenetre.u
            texte: modelData.nom + (reglages.ecran === modelData.ordre ? "  ✓" : "")
            onClic: reglages.lancer([reglages.commande("tele"), modelData.ordre])
          }
        }
        Bouton {
          u: fenetre.u
          width: 460 * fenetre.u
          discret: true
          texte: "Le son ne sort pas de la télévision ?"
          onClic: reglages.lancer(["omarchy-shell", "omarchy.audio", "open"])
        }
      }

      Row {
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 20 * fenetre.u
        Bouton {
          visible: reglages.page !== "reglages"
          u: fenetre.u
          width: 200 * fenetre.u
          discret: true
          texte: "Revenir"
          onClic: reglages.afficher("reglages")
        }
        Bouton {
          u: fenetre.u
          width: 200 * fenetre.u
          discret: true
          texte: "Fermer"
          onClic: reglages.ouvert = false
        }
      }
    }
  }
}
