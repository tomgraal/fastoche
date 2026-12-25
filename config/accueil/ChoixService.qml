// L'écran du bouton « Services publics » : leurs vrais sites, sans passer par
// une recherche, où des sites payants les imitent.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

Scope {
  id: choix
  property bool ouvert: false
  property var services: []

  IpcHandler {
    target: "services"
    function afficher(): void { choix.ouvert = true }
  }

  FileView {
    path: Quickshell.shellPath("services.json")
    onLoaded: choix.services = JSON.parse(text())
  }

  LazyLoader {
    active: choix.ouvert

    Panneau {
      id: fenetre
      WlrLayershell.namespace: "fastoche-services"
      titre: "Quel service voulez-vous ouvrir ?"
      sousTitre: "Ces boutons ouvrent toujours les vrais sites officiels."

      Grid {
        columns: 3
        spacing: 12 * fenetre.u
        Repeater {
          model: choix.services
          Bouton {
            required property var modelData
            u: fenetre.u
            width: (fenetre.largeur - 24 * fenetre.u) / 3
            height: 88 * fenetre.u
            icone: modelData.icone
            texte: modelData.nom
            detail: modelData.detail
            onClic: {
              choix.ouvert = false
              Quickshell.execDetached([Quickshell.shellPath("../bin/fastoche-ouvrir"), modelData.id])
            }
          }
        }
      }

      Bouton {
        anchors.horizontalCenter: parent.horizontalCenter
        u: fenetre.u
        width: 200 * fenetre.u
        discret: true
        texte: "Fermer"
        onClic: choix.ouvert = false
      }
    }
  }
}
