<p align="center"><img src="logo/fastoche.svg" alt="Fastoche" width="420"></p>

Une surcouche d'[Omarchy](https://omarchy.org) pour les personnes que l'informatique met
en difficulté : un écran d'accueil avec de gros boutons, un dock, des fenêtres qui se
comportent comme sur un Mac, et un accès direct aux démarches de tous les jours (banque,
impôts, santé, retraite, papiers).

![L'écran d'accueil](docs/accueil.png)

## L'idée

Beaucoup de gens n'utilisent leur ordinateur que pour quelques choses : lire leurs
courriels, consulter leur compte en banque, déclarer leurs impôts, suivre leurs
remboursements, regarder des vidéos, ranger leurs photos. Pour eux, un bureau classique est
plein de pièges : des menus cachés, des raccourcis qu'on déclenche sans le vouloir, des
fenêtres qui disparaissent. Il y a surtout le moteur de recherche, où le premier résultat
pour « impôts » ou « carte grise » est parfois un site payant ou une arnaque.

Fastoche part de ces usages-là et retire tout le reste de la vue :

- **Tout est visible et porte un nom.** Pas d'icône mystérieuse, pas de raccourci caché :
  chaque bouton dit ce qu'il fait (« Banque », « Impôts », « Photos »).
- **Les vrais sites, sans détour.** Les boutons de la banque et des services publics
  ouvrent directement les sites officiels, sans passer par un moteur de recherche. On ne
  peut pas tomber sur une copie.
- **On ne se perd pas.** `Accueil`, en haut à gauche, range tout et revient au départ.
  Recliquer sur une appli déjà ouverte la ramène au lieu d'en ouvrir une seconde.
- **Quelqu'un à appeler.** Le nom et le numéro de la personne qui aide sont toujours
  affichés dans `Menu` > « J'ai besoin d'aide ». D'un clic, cette personne peut voir leur
  écran et le commander à distance, sans qu'ils aient de compte à créer.
- **Une surcouche, pas un nouveau système.** Fastoche ne remplace rien : c'est Omarchy en
  dessous, avec ses mises à jour, son navigateur et ses réglages. Avant d'installer, tout
  fichier modifié est mis de côté, et `./desinstaller.sh` rend le bureau d'avant.
- **Testé avant d'arriver chez eux.** Chaque bouton est cliqué automatiquement dans un
  Omarchy neuf, à chaque modification (voir [Tester sans rien installer](#tester-sans-rien-installer)).

## Ce qui change

- **Écran d'accueil** : Internet, Courrier, Banque, Impôts, Services publics, Facebook, YouTube, Photos, Documents, chacun avec son nom. Le même ensemble se retrouve dans le dock, toujours visible en bas.
- **Éphéméride** : sous « Bonjour », un dicton du jour et trois cartes : la météo du jour (« Pensez au parapluie » quand la pluie est probable), la fête du jour (« Bonne fête aux Étienne », Noël, le 14 Juillet…) et les heures de lever et de coucher du soleil, avec « Les jours rallongent » ou « raccourcissent » ([détails](#léphéméride)).
- **Fenêtres** : elles s'ouvrent en grand, avec trois boutons à gauche (× fermer, − ranger dans le dock, + agrandir ou réduire).
- **Photos** : celles du dossier Images y apparaissent toutes seules, sans rien importer.
- **Fermer l'accueil** : son bouton rouge laisse voir le fond d'écran ; `Accueil`, en haut à gauche, le ramène.
- **Réglages** (dans `Menu` et dans le dock) : fond d'écran (y compris leurs photos), météo (choisir sa ville), imprimante, téléphone par câble, télévision, Wi-Fi, son, Bluetooth, et « Tous les réglages » qui ouvre ceux d'Omarchy pour la personne qui dépanne. Brancher une télévision affiche tout seul la question « Où voulez-vous voir l'image ? ».
- **Barre du haut** : `Accueil` range tout ; `Menu` permet de voir plus gros, d'afficher qui appeler, d'éteindre. À droite, le son, le Wi-Fi et la batterie.
- **Mode d'emploi** (`Menu` > « J'ai besoin d'aide ») : douze fiches courtes, de l'écran d'accueil aux arnaques. Les textes sont dans `config/accueil/manuel.json`.
- **Aide à distance** : d'un clic, ils vous laissent voir et commander leur écran. Aucun compte à créer, ni chez eux ni chez vous ([comment faire](#aider-à-distance)).
- **Clavier** : aucun raccourci caché. Restent le volume, la luminosité, Alt+Tab, Alt+F4, Impr. écran, et Super+C/V/X/A.
- **Navigateur** : bloqueur de publicités installé d'office, demandes de notifications des sites refusées, autres extensions interdites ([détails](#le-navigateur)).
- **Dossiers en français** : Bureau, Téléchargements, Modèles, Musique, Images, Vidéos.
- **Démarrage** : le logo de Fastoche remplace celui d'Omarchy au démarrage, à la connexion et à l'extinction. Si une mise à jour d'Omarchy change cet écran, celui d'Omarchy revient de lui-même.
- **Verrouillage** au bout de 30 minutes, sans économiseur d'écran.

| | |
|---|---|
| ![Une fenêtre](docs/fenetre.png) | ![Les réglages](docs/reglages.png) |
| Une fenêtre : trois boutons à gauche, le dock en bas | Les réglages, en mots simples |
| ![J'ai besoin d'aide](docs/aide.png) | ![Le mode d'emploi](docs/mode-emploi.png) |
| « J'ai besoin d'aide » : qui appeler, l'aide à distance | Le mode d'emploi en douze fiches |

## L'éphéméride

En haut de l'écran d'accueil, trois cartes changent chaque jour :

- **La météo** : la température, le temps en un ou deux mots (« Ciel dégagé », « Averses »…), le minimum et le maximum de la journée. Si la pluie est probable à plus de 60 %, la carte dit « Pensez au parapluie ». La nuit, un ciel dégagé montre une lune.
- **La fête du jour** : le prénom du calendrier (`config/accueil/saints.json`, 366 jours) et les jours fériés ou à part (Bonne année, Chandeleur, Fête de la musique, 14 Juillet, Toussaint, 11 Novembre, Noël…).
- **Le soleil** : l'heure du lever et celle du coucher, et si les jours rallongent ou raccourcissent.

Dessous, en italique, **le dicton du jour** (`config/accueil/dictons.json`) : celui de la
date quand il y en a un de connu (« À la Sainte-Catherine, tout bois prend racine », « Quand
il pleut à la Saint-Médard… », « Noël au balcon, Pâques au tison »), parfois celui du mois
(« En avril, ne te découvre pas d'un fil »), sinon un proverbe qui change chaque jour.

La météo vient d'[Open-Meteo](https://open-meteo.com), gratuit et sans compte. Elle est
rafraîchie toutes les demi-heures par `bin/fastoche-meteo`. Le lieu est, dans l'ordre :
`VILLE` dans `~/.config/fastoche/reglages.conf`, celui de la météo d'Omarchy, ou celui que
devine la connexion Internet, parfois à plusieurs dizaines de kilomètres près.

![Choisir sa ville](docs/meteo.png)

Pour choisir ou changer de ville : `Réglages` > « Météo ». On tape le nom de la ville, et
Fastoche propose les villes de ce nom avec leur département et leur code postal (« Saint-Martin,
Gers · 32300 »), pour choisir la bonne parmi les homonymes. La météo change aussitôt.
L'installation pose aussi la question. Sans Internet, la météo et le soleil disparaissent et la fête du jour
reste.

## Les services publics

![Les services publics](docs/services.png)

Le bouton « Services publics » ouvre un écran avec les démarches les plus courantes. Chaque
bouton ouvre le site officiel dans sa propre fenêtre, comme une application :

| Bouton | Pour | Site ouvert |
|---|---|---|
| Sécurité sociale | Remboursements, attestations, carte Vitale | [ameli.fr](https://www.ameli.fr/) |
| Mon espace santé | Ordonnances, résultats d'analyses, vaccins | [monespacesante.fr](https://www.monespacesante.fr/) |
| Retraite | Tous les régimes au même endroit | [info-retraite.fr](https://www.info-retraite.fr/) |
| Impôts | Déclarer, payer, avis d'imposition | [impots.gouv.fr](https://www.impots.gouv.fr/accueil) |
| Papiers d'identité | Carte d'identité, passeport, permis de conduire | [ants.gouv.fr](https://ants.gouv.fr/) |
| Immatriculation | Carte grise, vente d'une voiture | [immatriculation.ants.gouv.fr](https://immatriculation.ants.gouv.fr/) |
| Service Public | Toutes les autres démarches | [service-public.gouv.fr](https://www.service-public.gouv.fr/) |
| CAF | Aides au logement, allocations | [caf.fr](https://www.caf.fr/) |
| Amendes | Payer ou contester une amende | [amendes.gouv.fr](https://www.amendes.gouv.fr/) |
| France Travail | Emploi, chômage | [francetravail.fr](https://www.francetravail.fr/) |

« Impôts » a aussi son propre bouton sur l'écran d'accueil, parce qu'on y va souvent. La
liste est dans `config/accueil/services.json` : on peut y ajouter ou retirer un service
(nom, courte description, icône, adresse), puis relancer `./installer.sh`.

Pour se connecter, ces sites proposent presque tous FranceConnect : un seul identifiant
(celui des impôts ou d'ameli, par exemple) ouvre tous les autres.

## La banque

![Le choix de la banque](docs/banque.png)

Rien n'est demandé à l'installation. Au premier clic sur « Banque », Fastoche demande
« Quelle est votre banque ? » et propose les plus courantes :

Crédit Agricole, Société Générale, BNP Paribas, La Banque Postale, Caisse d'Épargne,
Banque Populaire, Crédit Mutuel, Crédit Mutuel de Bretagne, CIC, LCL, CCF, Crédit
Coopératif, BoursoBank, Fortuneo, Hello bank!, Monabanq et BforBank.

- **Une seule banque** : le bouton « Banque » ouvre ensuite directement son site.
- **Plusieurs banques** : on peut en ajouter d'autres ; le bouton demande alors laquelle
  ouvrir. On peut aussi en retirer une.
- **Pas dans la liste** : « Ma banque n'est pas dans la liste » leur dit d'appeler la
  personne qui aide, et de ne pas chercher la banque sur Internet. Celle-ci renseigne alors `BANQUE_NOM` et `BANQUE_URL` dans
  `~/.config/fastoche/reglages.conf`, puis relance `./installer.sh`. Copiez l'adresse
  depuis un courrier ou une carte de la banque, jamais depuis un moteur de recherche.
- **« Plus tard »** ferme la question ; elle revient au prochain clic sur « Banque ».

Les adresses sont celles des espaces clients officiels, dans
`config/accueil/banques.json`. Fastoche ne voit jamais les identifiants ni les mots de
passe : il ouvre seulement le bon site.

## Applications et paquets

### Ce qui est installé

`./installer.sh` ajoute ces paquets (avec `omarchy-pkg-add`, depuis les dépôts d'Arch et
d'Omarchy) :

| Paquet | Pourquoi |
|---|---|
| `nautilus` | le bouton « Documents » : les fichiers, la clé USB, le téléphone |
| `shotwell` | le bouton « Photos » : importe tout seul le dossier Images |
| `adwaita-fonts` | une police lisible pour les fenêtres |
| `gvfs-gphoto2`, `gvfs-afc` | voir les photos d'un téléphone Android ou d'un iPhone branché par câble |
| `ipp-usb` | les imprimantes USB récentes, sans pilote à chercher |
| `system-config-printer` | ajouter une imprimante et voir les impressions en cours |
| `openssh`, `gliff` | l'aide à distance : `gliff` (« Remote Omarchy ») partage l'écran |

S'y ajoutent, hors paquets :

- **dumbpipe** `0.40.4`, téléchargé depuis [ses versions officielles](https://github.com/n0-computer/dumbpipe/releases) et vérifié par son empreinte : il relie les deux ordinateurs pour l'aide à distance ;
- **uBlock Origin Lite**, installé dans le navigateur par une règle (voir plus bas) ;
- la **langue française** pour tout le système, si Omarchy n'y était pas déjà.

`./desinstaller.sh` laisse ces paquets et la langue en place : ils ne gênent pas et
peuvent servir.

### Ce qui reste dans « Toutes les applications »

Le premier bouton du dock ouvre la grille de toutes les applications. Fastoche n'y laisse
que ce qui peut leur servir :

![Toutes les applications](docs/applications.png)

- tout ce qu'il ajoute : Internet, Courrier, Banque (et une entrée par banque choisie),
  Services publics et chacun des dix services, Facebook, YouTube, Photos, Documents,
  Imprimantes, Réglages ;
- parmi les applications d'Omarchy, si elles sont là : le visionneur de documents (PDF),
  Omacalc, Omawrite, LibreOffice Writer et Calc, Google Maps, WhatsApp et Zoom.

Le reste (terminal, éditeurs de code, outils système…) est masqué, pas supprimé :
`Super+Ctrl+Alt+T` ouvre toujours un terminal pour la personne qui dépanne. La liste est
la variable `VISIBLES` de `lib/commun.sh`.

### Le navigateur

Le navigateur d'Omarchy (Chromium) reçoit une règle d'administration
(`config/navigateur.json`) :

- **uBlock Origin Lite** est installé d'office et ne peut pas être retiré : moins de
  publicités, donc moins de faux boutons « Télécharger » ou « Vous avez gagné » ;
- les sites ne peuvent plus **demander à envoyer des notifications** (une source
  fréquente de fausses alertes) ;
- les **autres extensions** du magasin sont interdites ;
- la navigation sécurisée de Google reste active, et les publicités de Chrome pour lui-même
  sont coupées.

Chrome affiche alors « Géré par votre organisation » : c'est normal.

## Essayer d'abord

Sur un ordinateur Omarchy, `./essayer` ouvre ce bureau dans une fenêtre, sans rien
installer. Tout est oublié quand on ferme la fenêtre.

## Installer sur leur ordinateur

Il faut Omarchy 4.6 ou plus récent, installé en français, avec leur compte ouvert.

```bash
git clone https://github.com/tomgraal/fastoche
cd fastoche
./installer.sh
```

L'installation demande le site où ils lisent leurs courriels (pour le bouton « Courrier »),
leur ville (pour la météo) et qui appeler en cas de souci. La banque, elle, se choisit au premier clic sur son bouton
([voir plus haut](#la-banque)). Ces réponses restent dans `~/.config/fastoche/reglages.conf`,
jamais dans le dépôt ; pour en changer, modifiez ce fichier et relancez `./installer.sh`.
Le même fichier règle la taille du texte des menus et de la barre (`TEXTE`).

Pour revenir au bureau d'avant : `./desinstaller.sh`.

## Aider à distance

Votre ordinateur doit aussi être sous Omarchy. Aucun compte à créer, ni chez eux ni chez
vous. À préparer une seule fois, à côté d'eux ou au téléphone :

1. sur le leur : `Menu` > « J'ai besoin d'aide » > « Prise en main à distance » >
   « Préparer cet ordinateur ». Un code de douze chiffres s'affiche, valable un quart d'heure ;
2. sur le vôtre, dans une copie de ce dépôt : `./aider.sh`, et tapez ce code.

Ensuite, quand ils appellent : au même endroit, ils cliquent sur « Laisser … prendre la
main », et vous ouvrez l'application « Aider … » créée chez vous. Leur écran s'ouvre dans
une fenêtre, avec la souris et le clavier.

- Rien ne tourne tant qu'ils n'ont pas cliqué ; tout se referme au bout de deux heures ou
  au redémarrage. La barre affiche « Écran partagé — Arrêter » pendant tout ce temps.
- Seul votre ordinateur est reconnu, et seulement pour l'écran. Le code ne sert qu'une
  fois : ensuite il n'y a plus rien à dicter, donc rien qu'un faux dépanneur puisse obtenir.
- Pour changer de dépanneur : `~/.config/fastoche/bin/fastoche-distance oublier`.

L'image passe par [gliff](https://github.com/omacom/gliff) (« Remote Omarchy »), fourni avec
Omarchy. [dumbpipe](https://github.com/n0-computer/dumbpipe) relie les deux ordinateurs,
directement si possible, sinon par les relais publics de son auteur ; tout est chiffré d'un
bout à l'autre. L'installation télécharge une version précise, dont l'empreinte est vérifiée.

## Dépanner

- La barre et le dock reviennent seuls si on les défait à la souris. Pour les changer
  vraiment : `~/.config/fastoche/shell.json`.
- `Super+Ctrl+Alt+T` ouvre un terminal, `Super+Ctrl+Alt+M` le menu Omarchy.
- **Mises à jour** : leur bureau ne les propose pas. Faites-les vous-même de temps en temps avec `omarchy update`, puis vérifiez que tout s'ouvre.

## Tester sans rien installer

`test/tout` lance un Omarchy neuf, sans écran, dans un bac à sable : système en
lecture seule, dossier personnel jetable, aucun accès à la session en
cours, et pas de réseau sauf pour les scénarios qui en ont besoin (sites, banque, services, aide à distance). Il installe fastoche, clique partout, le retire, et vérifie que le bureau
d'avant revient à l'identique. Les captures arrivent dans `test/sortie/` ; celles de ce
README en viennent.

Il faut `sway`, `nautilus`, `shotwell` et [`dumbpipe`](https://github.com/n0-computer/dumbpipe), installés ou simplement extraits :
`SWAY_RACINE` et `PAQUETS_RACINE` désignent alors leurs dossiers.

Ce bac ne couvre ni les paquets, ni la langue, ni les règles du navigateur, ni le logo de démarrage, qui
demandent les droits d'administration.

## Licence

[MIT](LICENSE). Les fonds d'écran ont leur propre licence, ci-dessous.

## Crédits

Les fonds d'écran sont libres de droits, pris sur Wikimedia Commons et recadrés :

- [le lac](https://commons.wikimedia.org/wiki/File:Stanton_Mountain_reflected_in_Lake_McDonald.jpg) : Glacier National Park, domaine public ;
- [la plage](https://commons.wikimedia.org/wiki/File:Tropical-beach.jpg) : Brodie Vissers, CC0 ;
- [la lavande](https://commons.wikimedia.org/wiki/File:Lavender_field_at_La_Seigneurie_de_l%27%C3%8Ele_d%27Orl%C3%A9ans_1.jpg) : Wilfredo Rodríguez, CC0 ;
- [l'arc-en-ciel](https://commons.wikimedia.org/wiki/File:Rainbow_and_Lone_Tree_North_of_the_Dunes_%2853206856075%29.jpg) : Great Sand Dunes National Park, domaine public.

`test/wlr-virtual-pointer-unstable-v1.xml` vient de wlr-protocols.

## Note

Ce projet a été développé avec l'aide d'un agent IA (LLM).
