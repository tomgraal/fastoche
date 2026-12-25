# De vrais clics de souris sur la barre, l'accueil et les boutons des fenêtres.
source /projet/test/commun.sh

pendant_session() {
  f=org.gnome.Nautilus
  hyprctl dismissnotify >/dev/null
  # Le premier clic ne fait que réveiller la souris, sur une zone vide.
  cliquer 100 600; cliquer 145 22; sleep 0.8; photo 7-menu
  cliquer 180 400; sleep 0.6; photo 8-aide
  cliquer 1700 700; sleep 0.4
  cliquer 145 22; cliquer 200 108; sleep 1.5; photo 8b-applications
  cliquer 30 900; sleep 0.6
  cliquer 1290 772; attendre $f; photo 7b-ouvert
  verifier "clic sur Documents dans l'accueil" "[[ '$(champ $f .workspace.id)' == 1 ]]"
  taille=$(champ $f '.size[0]')
  cliquer 132 78; sleep 1
  verifier "clic sur le bouton vert" "(( $(champ $f '.size[0]') < ${taille:-0} ))"
  read -r x y < <(champ $f '"\(.at[0]) \(.at[1])"')
  echo "$x $y $(champ $f '.size|tostring')" >/sortie/position.txt
  # Points logiques vers points de l'écran : échelle 1,25. Le jaune est le deuxième.
  cliquer $(( (x + 62) * 5 / 4 )) $(( (y - 20) * 5 / 4 )); sleep 1
  verifier "clic sur le bouton jaune" "[[ '$(champ $f .workspace.name)' == special:minimized ]]"
  cliquer 1240 1040; sleep 1
  verifier "clic dans le dock pour revenir" "[[ '$(champ $f .workspace.id)' == 1 ]]"
  photo 7c-revenu
  read -r x y < <(champ $f '"\(.at[0]) \(.at[1])"')
  cliquer 60 22; sleep 1
  verifier "clic sur Accueil" "[[ '$(champ $f .workspace.name)' == special:minimized ]]"
  cliquer 1240 1040; sleep 1
  cliquer $(( (x + 26) * 5 / 4 )) $(( (y - 20) * 5 / 4 )); sleep 1.5
  verifier "clic sur le bouton rouge" "[[ -z '$(champ $f .address)' || '$(champ $f .address)' == null ]]"
}
