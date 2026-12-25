import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "fastoche.menu"
  implicitWidth: boutons.implicitWidth
  implicitHeight: boutonMenu.implicitHeight

  readonly property string dossier: Quickshell.env("HOME") + "/.config/fastoche"
  property bool popupOpen: false
  property string page: "menu" // menu, aide ou distance
  property var contact: ({})
  function close() { popupOpen = false }

  function lancer(commande) {
    root.close()
    root.bar.run(commande)
  }

  FileView {
    path: root.dossier + "/aide.json"
    watchChanges: true
    onFileChanged: reload()
    onLoaded: root.contact = JSON.parse(text())
  }

  // L'aide à distance : fermee, ouverte (on peut entrer) ou connectee (on regarde).
  property string distance: "fermee"
  readonly property string aideur: root.contact.nom || "La personne qui vous aide"
  // Le code à donner une seule fois, pendant la préparation.
  property var code: ({})
  FileView {
    path: Quickshell.env("HOME") + "/.local/state/fastoche/code.json"
    printErrors: false
    watchChanges: true
    onFileChanged: reload()
    onLoaded: { try { root.code = JSON.parse(text()) } catch (e) { root.code = {} } root.demande = false }
  }
  property bool demande: false
  function preparer() {
    root.demande = true
    root.bar.run(root.dossier + "/bin/fastoche-distance preparer")
  }
  function regler(action) { root.lancer(root.dossier + "/bin/fastoche-distance " + action) }
  FileView {
    path: Quickshell.env("HOME") + "/.local/state/fastoche/distance.json"
    printErrors: false
    watchChanges: true
    onFileChanged: reload()
    onLoaded: { try { root.distance = JSON.parse(text()).etat } catch (e) { root.distance = "fermee" } }
  }

  Row {
    id: boutons
    anchors.fill: parent

    WidgetButton {
      height: root.height
      bar: root.bar
      fontFamily: "Adwaita Sans"
      text: "Accueil"
      onPressed: root.lancer(root.dossier + "/bin/fastoche-accueil")
    }
    WidgetButton {
      id: boutonMenu
      height: root.height
      bar: root.bar
      fontFamily: "Adwaita Sans"
      text: "Menu"
      onPressed: { root.page = "menu"; root.popupOpen = !root.popupOpen }
    }
    // Toujours sous leurs yeux tant que l'accès est ouvert.
    WidgetButton {
      visible: root.distance !== "fermee"
      height: root.height
      bar: root.bar
      fontFamily: "Adwaita Sans"
      active: true
      // Court : sur un petit écran, l'heure est juste à côté.
      text: (root.distance === "connectee" ? "Écran partagé" : "Aide ouverte") + "  —  Arrêter"
      onPressed: root.regler("fermer")
    }
  }

  PopupCard {
    id: popup
    anchorItem: boutonMenu
    bar: root.bar
    owner: root
    open: root.popupOpen
    contentWidth: popup.fittedContentWidth(Style.space(270))
    contentHeight: popup.fittedContentHeight((root.page === "menu" ? pageMenu : root.page === "aide" ? pageAide : pageDistance).implicitHeight)

    Column {
      id: pageMenu
      visible: root.page === "menu"
      width: parent.width
      spacing: Style.space(2)

      Repeater {
        model: [
          { icone: "󰀻", texte: "Toutes les applications", commande: "omarchy-shell omarchy.dock apps" },
          { icone: "󰒓", texte: "Réglages", commande: "quickshell ipc -p " + root.dossier + "/accueil call reglages afficher reglages" },
          { icone: "󰍉", texte: "Voir plus gros", commande: "omarchy-hyprland-monitor-scaling up" },
          { icone: "󰍊", texte: "Voir plus petit", commande: "omarchy-hyprland-monitor-scaling down" },
          { icone: "󰋖", texte: "J'ai besoin d'aide", commande: "" },
          { icone: "󰒲", texte: "Mettre en veille", commande: "systemctl suspend" },
          { icone: "󰜉", texte: "Redémarrer", commande: "omarchy-system reboot" },
          { icone: "󰐥", texte: "Éteindre l'ordinateur", commande: "omarchy-system shutdown" }
        ]

        Button {
          required property var modelData
          width: pageMenu.width
          leftAlign: true
          iconText: modelData.icone
          text: modelData.texte
          fontFamily: "Adwaita Sans"
          fontSize: Style.font.title
          iconSize: Style.font.iconLarge
          verticalPadding: Style.space(9)
          onClicked: modelData.commande ? root.lancer(modelData.commande) : root.page = "aide"
        }
      }
    }

    Column {
      id: pageAide
      visible: root.page === "aide"
      width: parent.width
      spacing: Style.space(10)

      Text {
        width: parent.width
        wrapMode: Text.WordWrap
        textFormat: Text.PlainText
        text: root.contact.nom ? "Appelez " + root.contact.nom : "Appelez la personne qui vous dépanne"
        color: Commons.Color.popups.text
        font.family: "Adwaita Sans"
        font.pixelSize: Style.font.heading
        font.bold: true
      }
      Text {
        visible: !!root.contact.telephone
        textFormat: Text.PlainText
        text: root.contact.telephone || ""
        color: Commons.Color.accent
        font.family: "Adwaita Sans"
        font.pixelSize: Style.font.displayLarge
      }
      Text {
        width: parent.width
        wrapMode: Text.WordWrap
        textFormat: Text.PlainText
        text: "Un message fait peur, demande d'appeler un numéro ou de payer ? C'est une arnaque : ne touchez à rien et appelez."
        color: Commons.Color.popups.text
        font.family: "Adwaita Sans"
        font.pixelSize: Style.font.body
      }
      Button {
        width: parent.width
        text: "Prise en main à distance"
        bordered: true
        foreground: Commons.Color.accent
        fontFamily: "Adwaita Sans"
        fontSize: Style.font.title
        verticalPadding: Style.space(9)
        onClicked: root.page = "distance"
      }
      Button {
        width: parent.width
        text: "Mode d'emploi"
        bordered: true
        foreground: Commons.Color.accent
        fontFamily: "Adwaita Sans"
        fontSize: Style.font.title
        verticalPadding: Style.space(9)
        onClicked: root.lancer("quickshell ipc -p " + root.dossier + "/accueil call manuel afficher")
      }
      Button {
        width: parent.width
        text: "Retour"
        fontFamily: "Adwaita Sans"
        fontSize: Style.font.title
        verticalPadding: Style.space(9)
        onClicked: root.page = "menu"
      }
    }

    Column {
      id: pageDistance
      visible: root.page === "distance"
      width: parent.width
      spacing: Style.space(10)

      Text {
        width: parent.width
        wrapMode: Text.WordWrap
        textFormat: Text.PlainText
        text: "Prise en main à distance"
        color: Commons.Color.popups.text
        font.family: "Adwaita Sans"
        font.pixelSize: Style.font.heading
        font.bold: true
      }
      Text {
        width: parent.width
        wrapMode: Text.WordWrap
        textFormat: Text.PlainText
        text: root.contact.distance === true ? (root.distance === "fermee"
            ? "Vous êtes au téléphone avec " + root.aideur.replace(/^La/, "la") + " ? Cliquez ci-dessous. Sans ce clic, personne ne peut entrer."
            : root.aideur + (root.distance === "connectee" ? " voit votre écran." : " peut se connecter."))
          : root.code.code ? "Donnez ce code à " + root.aideur.replace(/^La/, "la") + ", et à personne d'autre :"
          : root.code.erreur ? root.code.erreur
          : root.demande ? "Un instant…"
          : "À préparer une seule fois, avec " + root.aideur.replace(/^La/, "la") + ". Il n'y a pas de compte à créer."
        color: Commons.Color.popups.text
        font.family: "Adwaita Sans"
        font.pixelSize: Style.font.body
      }
      // Réduit s'il le faut : il doit rester entier, sur une ligne.
      Text {
        visible: root.contact.distance !== true && !!root.code.code
        width: parent.width
        fontSizeMode: Text.HorizontalFit
        minimumPixelSize: Style.font.body
        textFormat: Text.PlainText
        text: root.code.code || ""
        color: Commons.Color.accent
        font.family: "Adwaita Sans"
        font.pixelSize: Style.font.displayLarge
      }
      Button {
        visible: root.contact.distance !== true && !root.code.code && !root.demande
        width: parent.width
        text: "Préparer cet ordinateur"
        bordered: true
        foreground: Commons.Color.accent
        fontFamily: "Adwaita Sans"
        fontSize: Style.font.title
        verticalPadding: Style.space(9)
        onClicked: root.preparer()
      }
      Button {
        visible: root.contact.distance === true
        width: parent.width
        text: root.distance === "fermee" ? "Laisser " + (root.contact.nom || "cette personne") + " prendre la main" : "Arrêter la prise en main"
        bordered: true
        foreground: Commons.Color.accent
        fontFamily: "Adwaita Sans"
        fontSize: Style.font.title
        verticalPadding: Style.space(9)
        onClicked: root.regler(root.distance === "fermee" ? "ouvrir" : "fermer")
      }
      Button {
        width: parent.width
        text: "Retour"
        fontFamily: "Adwaita Sans"
        fontSize: Style.font.title
        verticalPadding: Style.space(9)
        onClicked: root.page = "aide"
      }
    }
  }
}
