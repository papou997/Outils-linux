# Outils-linux

> Suite d’outils Linux améliorant des outils système existants.

**Auteur :** [papou997](https://github.com/papou997)  
**Langage :** Shell — 100 %  
**Licence :** MIT

## Présentation

Ce dépôt contient des scripts Bash destinés à faciliter certaines tâches Linux. Le projet inclut actuellement un assistant en ligne de commande basé sur Hashcat.

## Outil principal

### `hack.sh`

`hack.sh` organise l’exécution de Hashcat pour tester la robustesse de mots de passe à partir d’un dictionnaire et d’une capture au format compatible `.hc22000`.

### Utilisation

```bash
chmod +x hack.sh

./hack.sh \
  --dict /chemin/vers/dictionnaire.txt \
  --file /chemin/vers/capture.hc22000
```

Alias disponibles :

```bash
./hack.sh -d dictionnaire.txt -f capture.hc22000
```

## Prérequis

- Linux
- Bash
- Hashcat
- `xterm`
- `nproc`, `lscpu`, `free` et `lspci`
- `watch` et `sensors` pour le moniteur matériel

Sur Debian ou Ubuntu, installez les dépendances nécessaires depuis les dépôts de votre distribution :

```bash
sudo apt update
sudo apt install hashcat xterm lm-sensors
```

## Installation

```bash
git clone https://github.com/papou997/Outils-linux.git
cd Outils-linux
chmod +x hack.sh
```

## Options

| Option | Alias | Description |
|---|---:|---|
| `--dict` | `-d` | Chemin du dictionnaire |
| `--file` | `-f` | Chemin du fichier de capture `.hc22000` |

## Exemple complet

Vérifiez d’abord que les fichiers et Hashcat sont disponibles :

```bash
test -f mots.txt && echo "Dictionnaire disponible"
test -f capture.hc22000 && echo "Capture disponible"
hashcat --version
```

Puis lancez l’outil :

```bash
./hack.sh --dict mots.txt --file capture.hc22000
```

Le script affiche des informations sur la machine, puis ouvre des fenêtres `xterm` pour les traitements Hashcat et le suivi des capteurs. Il nécessite donc une session graphique et un affichage X fonctionnel.

## Utilisation responsable

Utilisez ce projet uniquement sur vos propres réseaux et fichiers, ou dans un environnement pour lequel vous avez reçu une autorisation explicite. N’essayez pas d’accéder à un réseau ou à un système tiers sans consentement.

## Limites connues

Le script actuel est conçu pour un environnement avec interface graphique. Les positions des fenêtres sont prédéfinies et peuvent nécessiter un ajustement selon votre écran. Il est recommandé de vérifier le script et ses dépendances avant exécution ; il ne devrait pas nécessiter de privilèges administrateur pour lancer Hashcat.

## Structure du dépôt

```text
Outils-linux/
├── LICENSE
├── execution.gif
├── hack.sh
└── hash
```

## Licence

Le projet est distribué sous licence [MIT](LICENSE).
