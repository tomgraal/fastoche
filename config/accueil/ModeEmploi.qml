// Le mode d'emploi (Menu > J'ai besoin d'aide) : des fiches courtes, une par sujet.
// Les textes sont dans manuel.json.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

Scope {
  id: manuel
  property bool ouvert: false
  property var fiches: []
  // -1 : le sommaire.
  property int numero: -1
  readonly property var fiche: fiches[numero] || null

  IpcHandler {
    target: "manuel"
    function afficher(): void { manuel.numero = -1; manuel.ouvert = true }
    function fiche(numero: int): void { manuel.numero = numero; manuel.ouvert = true }
  }

  FileView {
    path: Quickshell.shellPath("manuel.json")
    onLoaded: manuel.fiches = JSON.parse(text())
  }

  LazyLoader {
    active: manuel.ouvert

    Panneau {
      id: fenetre
      WlrLayershell.namespace: "fastoche-manuel"
      titre: manuel.fiche ? manuel.fiche.nom : "Mode d'emploi"
      sousTitre: manuel.fiche ? manuel.fiche.detail : "Que voulez-vous savoir faire ?"

      Grid {
        visible: !manuel.fiche
        columns: 3
        spacing: 12 * fenetre.u
        Repeater {
          model: manuel.fiches
          Bouton {
            required property var modelData
            required property int index
            u: fenetre.u
            width: (fenetre.largeur - 24 * fenetre.u) / 3
            height: 88 * fenetre.u
            icone: modelData.icone
            texte: modelData.nom
            detail: modelData.detail
            onClic: manuel.numero = index
          }
        }
      }

      // Les mêmes ronds que sur les vraies fenêtres.
      Row {
        visible: !!manuel.fiche && manuel.fiche.boutons === true
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 44 * fenetre.u
        Repeater {
          model: [
            { signe: "×", fond: "#ff6159", sens: "Fermer" },
            { signe: "−", fond: "#ffbd2e", sens: "Ranger en bas" },
            { signe: "+", fond: "#28c941", sens: "Agrandir ou réduire" }
          ]
          Row {
            id: rond
            required property var modelData
            spacing: 12 * fenetre.u
            Rectangle {
              width: 44 * fenetre.u
              height: width
              radius: width / 2
              color: rond.modelData.fond
              Text {
                anchors.centerIn: parent
                text: rond.modelData.signe
                font.family: "Adwaita Sans"
                font.pixelSize: 30 * fenetre.u
                color: "#3a1512"
              }
            }
            Text {
              anchors.verticalCenter: parent.verticalCenter
              text: rond.modelData.sens
              font.family: "Adwaita Sans"
              font.pixelSize: 21 * fenetre.u
              font.weight: Font.Medium
              color: "#1d1d1f"
            }
          }
        }
      }

      Column {
        visible: !!manuel.fiche
        width: parent.width
        spacing: 18 * fenetre.u
        Repeater {
          model: manuel.fiche ? manuel.fiche.etapes : []
          Row {
            id: etape
            required property string modelData
            required property int index
            width: parent.width
            spacing: 16 * fenetre.u
            Rectangle {
              width: 38 * fenetre.u
              height: width
              radius: width / 2
              color: "#0a66d8"
              Text {
                anchors.centerIn: parent
                text: etape.index + 1
                font.family: "Adwaita Sans"
                font.pixelSize: 21 * fenetre.u
                font.weight: Font.DemiBold
                color: "white"
              }
            }
            Text {
              width: parent.width - 54 * fenetre.u
              topPadding: 5 * fenetre.u
              wrapMode: Text.WordWrap
              textFormat: Text.PlainText
              // Un guillemet ou un « ? » ne passe pas seul à la ligne.
              text: etape.modelData.replace(/« /g, "«\u00a0").replace(/ ([»?:!])/g, "\u00a0$1")
              font.family: "Adwaita Sans"
              font.pixelSize: 22 * fenetre.u
              lineHeight: 1.15
              color: "#1d1d1f"
            }
          }
        }
      }

      Row {
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 20 * fenetre.u
        Bouton {
          visible: !!manuel.fiche
          u: fenetre.u
          width: 200 * fenetre.u
          discret: true
          texte: "Sommaire"
          onClic: manuel.numero = -1
        }
        Bouton {
          visible: !!manuel.fiche
          u: fenetre.u
          width: 200 * fenetre.u
          discret: true
          texte: "Fiche suivante"
          onClic: manuel.numero = (manuel.numero + 1) % manuel.fiches.length
        }
        Bouton {
          u: fenetre.u
          width: 200 * fenetre.u
          discret: true
          texte: "Fermer"
          onClic: manuel.ouvert = false
        }
      }
    }
  }
}
