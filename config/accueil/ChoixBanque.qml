// L'écran du bouton « Banque » : « Quelle est votre banque ? » au premier
// démarrage, puis les siennes, à ouvrir, ajouter ou retirer.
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

  LazyLoader {
    active: choix.ouvert

    Panneau {
      id: fenetre
      WlrLayershell.namespace: "siiimple-banque"
      titre: choix.page === "absente" ? "Pas de souci"
        : choix.page === "retirer" ? "Quelle banque retirer ?"
        : choix.page === "liste" ? (choix.miennes.length > 0 ? "Quelle banque ajouter ?" : "Quelle est votre banque ?")
        : choix.miennes.length > 1 ? "Quelle banque voulez-vous ouvrir ?" : "Votre banque"
      sousTitre: choix.page === "liste" ? "Le bouton « Banque » ouvrira toujours son vrai site."
        : choix.page === "mes" ? "Cliquez sur son nom pour l'ouvrir."
        : choix.page === "retirer" ? "Elle disparaît seulement de cette liste : votre compte ne change pas."
        : (choix.contact.nom ? "Demandez à " + choix.contact.nom : "Demandez à la personne qui vous dépanne")
          + (choix.contact.telephone ? " (" + choix.contact.telephone + ")" : "")
          + " d'ajouter votre banque. Ne la cherchez pas sur Internet : il existe de faux sites."

      Grid {
        visible: choix.page === "liste"
        columns: 3
        spacing: 12 * fenetre.u
        Repeater {
          model: choix.restantes
          Bouton {
            required property var modelData
            u: fenetre.u
            width: (fenetre.largeur - 24 * fenetre.u) / 3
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
