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
  // L'adresse Tailscale, demandée à chaque ouverture de la page ; vide s'il n'y en a pas.
  property string adresse: ""
  property bool cherche: false
  function montrerDistance() {
    root.page = "distance"
    root.cherche = true
    lireAdresse.running = true
  }
  Process {
    id: lireAdresse
    command: [root.dossier + "/bin/fastoche-distance", "adresse"]
    stdout: StdioCollector { onStreamFinished: { root.adresse = text.trim(); root.cherche = false } }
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
      text: root.aideur + (root.distance === "connectee" ? " voit votre écran" : " peut se connecter") + "  —  Arrêter"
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
        onClicked: root.montrerDistance()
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
        text: root.adresse ? "L'adresse de cet ordinateur :" : root.cherche ? "Recherche de l'adresse…"
          : root.contact.distance === true ? "Sans adresse : l'ordinateur n'est pas sur Internet, ou plus relié à Tailscale."
          : "Cet ordinateur n'a pas encore d'adresse."
        color: Commons.Color.popups.text
        font.family: "Adwaita Sans"
        font.pixelSize: Style.font.body
      }
      // Réduite s'il le faut : elle doit rester entière, sur une ligne.
      Text {
        visible: root.adresse !== ""
        width: parent.width
        fontSizeMode: Text.HorizontalFit
        minimumPixelSize: Style.font.body
        textFormat: Text.PlainText
        text: root.adresse
        color: Commons.Color.accent
        font.family: "Adwaita Sans"
        font.pixelSize: Style.font.displayLarge
      }
      Text {
        visible: root.distance === "fermee" && (root.adresse !== "" || root.contact.distance !== true)
        width: parent.width
        wrapMode: Text.WordWrap
        textFormat: Text.PlainText
        text: root.contact.distance === true
          ? "Donnez-la à " + root.aideur + ", puis cliquez ci-dessous. Sans ce clic, personne ne peut entrer."
          : "À préparer une seule fois, avec " + (root.contact.nom || "la personne qui vous aide") + " à côté de vous :"
        color: Commons.Color.popups.text
        font.family: "Adwaita Sans"
        font.pixelSize: Style.font.body
      }
      Button {
        visible: root.contact.distance !== true
        width: parent.width
        text: "Préparer cet ordinateur"
        bordered: true
        foreground: Commons.Color.accent
        fontFamily: "Adwaita Sans"
        fontSize: Style.font.title
        verticalPadding: Style.space(9)
        onClicked: root.regler("preparer")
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
