#!/bin/bash

# couleurs

RED='\e[1;31m'
GREEN='\e[1;32m'
BROWN='\e[1;33m'
BLUE='\e[1;34m'

N='\e[0m'



# ... (garder tes variables de couleurs ici) ...

function usage() {
    echo -e "${BROWN}Usage:${N} $0 --dict /chemin/dict.txt --file /chemin/hash.hc22000"
    echo -e "Options:"
    echo -e "  --dict, -d    Chemin vers le dictionnaire"
    echo -e "  --file, -f    Chemin vers le fichier de hash"
    exit 1
}

# Gestion des arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        --dict|-d)
            DICT="$2"
            shift 2
            ;;
        --file|-f)
            HASH="$2"
            shift 2
            ;;
        *)
            usage
            ;;
    esac
done

# Vérification que les variables ne sont pas vides
if [[ -z "$DICT" || -z "$HASH" ]]; then
    echo -e "${RED}Erreur : Arguments manquants.${N}"
    usage
fi

# Vérification si les fichiers existent
if [[ ! -f "$DICT" ]]; then echo -e "${RED}Fichier dictionnaire introuvable !${N}"; exit 1; fi
if [[ ! -f "$HASH" ]]; then echo -e "${RED}Fichier de hash introuvable !${N}"; exit 1; fi



function charge() {
	if ! command -v hashcat >/dev/null 2>&1; then
		apt-get update && apt-get upgrade
		apt-get install hashcat -y
	fi
	# Initialisation du materiels
	B=""
	for i in {1..100}; do
		if (( "$i" < 50 )); then 
			C=$RED
		elif (( "$i" >= 50 && "$i" < 80 )); then 
			C=$BLUE
		else 
			C=$GREEN
		fi
		B+="#"
		echo -ne "\rAnnalyse du materiels [${C}${B}${N}] $i%"
		sleep 0.2
	done
	echo ""
}


function materiels(){
    # Récupération des infos
    COEURS=$(nproc)
    MODEL_CPU=$(lscpu | grep -iE "Model name|Nom de modèle" | cut -d':' -f2 | sed 's/^[ \t]*//' | cut -c 1-40 || echo "Inconnu")
    RAM_TOTALE=$(free -h | grep "Mem:" | awk '{print $2}')
    GPU_INFO=$(lspci | grep -i vga | cut -d':' -f3 | sed 's/^[ \t]*//' | cut -c 1-38)
    [ -z "$GPU_INFO" ] && GPU_INFO="Contrôleur intégré"

    # Calcul Performance
    if (( $COEURS <= 4 )); then PERF="BASSE"; COLOR_P=$RED
    elif (( $COEURS <= 12 )); then PERF="MOYENNE"; COLOR_P=$BROWN
    else PERF="OPTIMALE"; COLOR_P=$GREEN; fi

    # Largeur du cadre
    WIDTH=58

    echo -e "${BLUE}╔$(printf '%.0s═' $(seq 1 $WIDTH))╗${N}"
    printf "${BLUE}║${N} %-${WIDTH}s ${BLUE}║${N}\n" "  $(echo -e "${BROWN}SYSTEM DIAGNOSTIC V1.0${N}")"
    echo -e "${BLUE}╠$(printf '%.0s═' $(seq 1 $WIDTH))╣${N}"
    
    # Lignes de données avec printf pour cadrage parfait
    printf "${BLUE}║${N}  %-15s : %-38s ${BLUE}║${N}\n" "PROCESSEUR" "$MODEL_CPU"
    printf "${BLUE}║${N}  %-15s : %-38s ${BLUE}║${N}\n" "COEURS" "$COEURS Threads"
    printf "${BLUE}║${N}  %-15s : %-38s ${BLUE}║${N}\n" "MEMOIRE RAM" "$RAM_TOTALE"
    printf "${BLUE}║${N}  %-15s : %-38s ${BLUE}║${N}\n" "GRAPHIQUE" "$GPU_INFO"
    
    echo -e "${BLUE}╟$(printf '%.0s─' $(seq 1 $WIDTH))╢${N}"
    
    # Ligne de performance
    PERF_TEXT="CAPACITÉ DE CALCUL : $PERF"
    printf "${BLUE}║${N}  $(echo -ne "${COLOR_P}%-${WIDTH}s${N}" "  $PERF_TEXT") ${BLUE}║${N}\n"
    
    echo -e "${BLUE}╚$(printf '%.0s═' $(seq 1 $WIDTH))╝${N}"
    echo ""
}

clear
echo -e "${BLUE}"
cat << "EOF"
  ▄████▄   ██▀███   ▄▄▄       ▄████▄   ██    ▄  
 ▒██▀ ▀█  ▓██ ▒ ██▒▒████▄    ▒██▀ ▀█  ▓██   █    
 ▒▓█    ▄ ▓██ ░▄█ ▒▒██  ▀█▄  ▒▓█    ▄ ▒████ ▀    
 ▒▓▓▄ ▄██▒▒██▀▀█▄  ░██▄▄▄▄██ ▒▓▓▄ ▄██▒░▓█▒ ▄     
 ▒ ▓███▀ ░░██▓ ▒██▒ ▓█   ▓██▒▒ ▓███▀ ░░▒█ █      
 ░ ░▒ ▒  ░░ ▒▓ ░▒▓░ ▒▒   ▓▒█░░ ░▒ ▒  ░░▒ ▒       
   ░  ▒     ░▒ ░ ▒░  ▒   ▒▒ ░  ░  ▒   ░ ░        
 ░          ░░   ░   ░   ▒   ░        ░ ░        
 ░ ░         ░           ░  ░░ ░        ░        

      -   H  A  S  H   -   T  O  O  L   -
             By: Euronymous
          - Version: 1.0.0 -
EOF
echo -e "\e[0m"

charge
materiels

echo -e "Coeurs: $COEURS\n"

if (( $COEURS == 4 )); then 
	INSTANCES=4 
else 
	INSTANCES=$((COEURS > 1 ? COEURS - 1 : COEURS))
fi

echo -e "Instances: $INSTANCES"


# Calcul du nombre de lignes par tranche (25% chacune)
TOTAL_LINES=$(wc -l < "$DICT")
CHUNK=$((TOTAL_LINES / INSTANCES))

# Coordonnées pour les 4 coins (à ajuster selon ta résolution)
# Format : LargeurxHauteur+X+Y
POSITIONS=(
  # Coin Haut-Gauche et sa suite
  "0+0" "25+25" "50+50" "75+75"
  
  # Coin Haut-Droit (960) et sa suite
  "960+0" "985+25" "1010+50" "1035+75"
  
  # Coin Bas-Gauche (960) et sa suite
  "0+960" "25+985" "50+1010" "75+1035"
  
  # Coin Bas-Droit (960+960) et sa suite
  "960+960" "985+985" "1010+1010" "1035+1035"
)



for (( i=0; i<$INSTANCES; i++ )); do
    SKIP=$((i * CHUNK))
     # On s'assure de ne pas dépasser le tableau POSITIONS
    POS=${POSITIONS[$i]}
    [ -z "$POS" ] && POS="100+100" 
    
    # Lancement de xterm
    # -s (skip) : ignore les X premières lignes
    # -l (limit) : ne traite que X lignes
    # --force : nécessaire car hashcat n'aime pas tourner en plusieurs exemplaires
    xterm -hold -geometry 113x25+${POSITIONS[$i]} -T "Hashcat Instance $((i+1))" -e "hashcat -m 22000 '$HASH' '$DICT' -s $SKIP -l $CHUNK --force --session Instance_$i --status --status-timer 2" &
done
xterm -geometry 60x10+500+0 -T "TEMP_MONITOR" -e "watch -n 1 sensors" &

#hashcat -m 22000 /home/yanogo/Bureau/wpa.hc22000 /home/yanogo/Bureau/passwd_wifi.txt
