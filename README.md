<p align="center"><img src="logo/fastoche.svg" alt="Fastoche" width="420"></p>

Un Omarchy pour des personnes qui ne connaissent pas l'informatique : un écran
d'accueil avec de gros boutons, un dock, et des fenêtres qui se comportent comme
sur un Mac.

![L'écran d'accueil](docs/accueil.png)

![Une fenêtre](docs/fenetre.png)

## Ce qui change

- **Écran d'accueil** : Internet, Courrier, Banque, Impôts, Services publics, Facebook, YouTube, Photos, Documents, chacun avec son nom. Recliquer sur une appli ouverte la ramène, sans en ouvrir une seconde.
- **Fenêtres** : elles s'ouvrent en grand, avec trois boutons à gauche (× fermer, − ranger dans le dock, + agrandir ou réduire). Le dock reste toujours visible.
- **Services publics** : Sécurité sociale, Mon espace santé, retraite, impôts, papiers d'identité, Service Public, CAF, immatriculation, amendes, France Travail. Ces boutons mènent aux sites officiels sans passer par un moteur de recherche. La liste est dans `config/accueil/services.json`.
- **Photos** : celles du dossier Images y apparaissent toutes seules.
- **Fermer l'accueil** : son bouton rouge laisse voir le fond d'écran ; `Accueil`, en haut à gauche, le ramène.
- **Réglages** (dans `Menu` et dans le dock) : fond d'écran (y compris leurs photos), imprimante, téléphone par câble, télévision, Wi-Fi, son, Bluetooth, et « Tous les réglages » qui ouvre ceux d'Omarchy. Brancher une télévision affiche tout seul la question « Où voulez-vous voir l'image ? ».
- **Barre du haut** : `Accueil` range tout ; `Menu` permet de voir plus gros, d'afficher qui appeler, d'éteindre. À droite, le son, le Wi-Fi et la batterie.
- **Mode d'emploi** (`Menu` > « J'ai besoin d'aide ») : douze fiches courtes, des fenêtres aux arnaques. Les textes sont dans `config/accueil/manuel.json`.
- **Aide à distance** : d'un clic, ils vous laissent voir et commander leur écran. Aucun compte à créer, ni chez eux ni chez vous ([comment faire](#aider-à-distance)).
- **Clavier** : aucun raccourci caché. Restent le volume, la luminosité, Alt+Tab, Alt+F4, Impr. écran, et Super+C/V/X/A.
- **Navigateur** : bloqueur de publicités (uBlock Origin Lite) installé d'office, demandes de notifications des sites refusées, autres extensions du magasin interdites. Chrome affiche alors « Géré par votre organisation » : c'est normal.
- **Démarrage** : le logo de Fastoche remplace celui d'Omarchy au démarrage, à la connexion et à l'extinction. Si une mise à jour d'Omarchy change cet écran, celui d'Omarchy revient de lui-même.
- **Verrouillage** au bout de 30 minutes, sans économiseur d'écran.

## Essayer d'abord

**Toute l'installation, sur un ordinateur vierge :** `./machine-virtuelle` allume un
Omarchy neuf dans une fenêtre (compte et mot de passe : ceux choisis pendant son
installation). `garder` retient un état, `revenir` y retourne, `supprimer` efface tout.

**Seulement le résultat :**
Sur un ordinateur Omarchy, `./essayer` ouvre ce bureau dans une fenêtre, sans rien
installer. Tout est oublié quand on ferme la fenêtre.

## Installer sur leur ordinateur

Il faut Omarchy 4.6 ou plus récent, installé en français, avec leur compte ouvert.

```bash
git clone https://github.com/tomgraal/fastoche
cd fastoche
./installer.sh
```

L'installation demande qui appeler en cas de souci. La banque, elle, se choisit dans
une liste au premier clic sur son bouton. Le bouton « Banque » affiche ensuite les leurs, à
ouvrir, ajouter ou retirer. Si l'une n'est pas dans la liste, remplissez `BANQUE_NOM` et `BANQUE_URL` : copiez l'adresse
depuis un courrier de la banque plutôt que depuis un moteur de recherche. Ces
réponses restent dans `~/.config/fastoche/reglages.conf`, jamais dans le dépôt ;
pour en changer, modifiez ce fichier et relancez `./installer.sh`.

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
d'avant revient à l'identique. Les captures arrivent dans `test/sortie/`.

Il faut `sway`, `nautilus`, `shotwell` et [`dumbpipe`](https://github.com/n0-computer/dumbpipe), installés ou simplement extraits :
`SWAY_RACINE` et `PAQUETS_RACINE` désignent alors leurs dossiers.

Ce bac ne couvre ni les paquets, ni la langue, ni les règles du navigateur, ni le logo de démarrage, qui
demandent les droits d'administration.

## Crédits

Les fonds d'écran sont libres de droits, pris sur Wikimedia Commons et recadrés :

- [le lac](https://commons.wikimedia.org/wiki/File:Stanton_Mountain_reflected_in_Lake_McDonald.jpg) : Glacier National Park, domaine public ;
- [la plage](https://commons.wikimedia.org/wiki/File:Tropical-beach.jpg) : Brodie Vissers, CC0 ;
- [la lavande](https://commons.wikimedia.org/wiki/File:Lavender_field_at_La_Seigneurie_de_l%27%C3%8Ele_d%27Orl%C3%A9ans_1.jpg) : Wilfredo Rodríguez, CC0 ;
- [l'arc-en-ciel](https://commons.wikimedia.org/wiki/File:Rainbow_and_Lone_Tree_North_of_the_Dunes_%2853206856075%29.jpg) : Great Sand Dunes National Park, domaine public.

`test/wlr-virtual-pointer-unstable-v1.xml` vient de wlr-protocols.

## Note

Ce projet a été développé avec l'aide d'un agent IA (LLM).
