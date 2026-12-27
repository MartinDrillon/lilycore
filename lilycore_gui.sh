#!/usr/bin/env bash
# Lanceur graphique Linux de l'interface Lilycore.
# Équivalent de lilycore_gui.bat : résout son propre dossier, vérifie python3
# et tkinter, puis lance interface_paroles.py en arrière-plan (détaché) en
# transmettant les fichiers/dossiers passés en arguments.
# Glisser-déposer Linux optionnel : pip install tkinterdnd2 (sans dépendance
# obligatoire ; le sélecteur intégré et les boutons restent fonctionnels).
# Usage : ./lilycore_gui.sh [fichiers_ou_dossiers ...]
set -euo pipefail

ICIL="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
SCRIPT="$ICIL/interface_paroles.py"

if [[ ! -f "$SCRIPT" ]]; then
    echo "Erreur : interface_paroles.py introuvable dans « $ICIL »." >&2
    exit 1
fi

if ! command -v python3 >/dev/null 2>&1; then
    echo "Erreur : python3 est introuvable dans le PATH." >&2
    echo "Installez Python 3 (et python3-tk pour tkinter), puis relancez ce lanceur." >&2
    exit 1
fi

if ! python3 -c 'import tkinter' >/dev/null 2>&1; then
    echo "Erreur : le module tkinter de Python 3 est absent." >&2
    echo "Sous Debian/Ubuntu : sudo apt install python3-tk ; Fedora : sudo dnf install python3-tkinter." >&2
    exit 1
fi

# Lancement détaché : le terminal ou l'explorateur de fichiers n'attend pas la
# fermeture de la fenêtre. La sortie standard et d'erreur va dans un journal
# (~/.local/state/lilycore_gui.log, ou /tmp/lilycore_gui.log en repli).
LOG="${XDG_STATE_HOME:-${HOME:-/tmp}/.local/state}/lilycore_gui.log"
if ! mkdir -p -- "$(dirname -- "$LOG")" 2>/dev/null || ! : >>"$LOG" 2>/dev/null; then
    LOG="${TMPDIR:-/tmp}/lilycore_gui.log"
fi

nohup python3 "$SCRIPT" "$@" >>"$LOG" 2>&1 </dev/null &
PID=$!

# Vérification courte : si le processus meurt quasi immédiatement (absence de
# DISPLAY, erreur Python au démarrage), on le signale clairement avec un code
# de sortie non nul au lieu de prétendre au succès. Le journal n'est affiché
# que s'il contient des lignes (l'application peut terminer sans rien écrire).
sleep 0.3
if ! kill -0 "$PID" 2>/dev/null; then
    echo "Erreur : l'interface n'a pas démarré (journal : $LOG)." >&2
    if [[ -s "$LOG" ]]; then
        echo "Dernières lignes du journal :" >&2
        tail -n 20 -- "$LOG" >&2 || true
    else
        echo "Le journal est vide ; vérifiez l'affichage graphique (DISPLAY/WAYLAND_DISPLAY) et l'installation de python3-tk." >&2
    fi
    exit 1
fi

echo "Interface Lilycore lancée (pid $PID). Journal : $LOG"
echo "Astuce : glisser-déposer Linux optionnel via « pip install tkinterdnd2 » (repli : boutons et sélecteur intégré)."
exit 0
