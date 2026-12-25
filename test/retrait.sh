# Retire fastoche et vérifie que le bureau d'avant revient à l'identique.
source /projet/test/commun.sh

pendant_session() {
  /projet/installer.sh --sans-root >/sortie/reinstallation.log 2>&1
  verifier "réinstaller par-dessus" "(( $? == 0 ))"
  verifier "un seul bloc dans hyprland.lua" "(( $(grep -c fastoche-debut ~/.config/hypr/hyprland.lua) == 2 ))"
  sleep 1
  /projet/desinstaller.sh >/sortie/desinstallation.log 2>&1
  verifier "désinstallation" "(( $? == 0 ))"
  verifier "les dossiers retrouvent leur nom" "[[ -d ~/Pictures && ! -e ~/Images && -d ~/Downloads && -d ~/Desktop && ! -e ~/Bureau && -d ~/Templates && ! -e ~/.hidden ]]"
  sleep 3
  { empreinte; barre; } >/tmp/apres.txt
  diff /tmp/avant.txt /tmp/apres.txt >/sortie/differences.txt
  verifier "le bureau d'avant est revenu à l'identique" "[[ ! -s /sortie/differences.txt ]]"
  photo 9-apres
}
