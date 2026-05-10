# FPGA XOR Neural Network with UART

## Overview

Ce projet implémente un réseau de neurones simple sur FPGA permettant de réaliser la fonction logique XOR.

La communication entre le PC et la carte FPGA se fait via une liaison UART pilotée par le script Python `cordic.py`.

Le script Python envoie au FPGA :

- les entrées `A` et `B`
- la sortie attendue `Y = A XOR B`
- un bit de mode permettant de choisir entre :
  - **inférence**
  - **apprentissage**

---

# Versions du projet

Le projet existe en deux versions :

| Version | Description | Top Level |
|---|---|---|
| Sans apprentissage | Réseau XOR déjà configuré, inférence uniquement | `UART.vhd` |
| Avec apprentissage | Mise à jour des poids directement sur FPGA | `CORDIC.vhd` |

---

# Fonction XOR attendue

| A | B | Y attendu |
|---|---|---|
| 0 | 0 | 0 |
| 0 | 1 | 1 |
| 1 | 0 | 1 |
| 1 | 1 | 0 |

---

# Script Python `cordic.py`

Le même script Python est utilisé pour les deux versions du projet.

La différence se fait uniquement côté FPGA :

- **Version sans apprentissage** → bitstream généré avec `UART.vhd`
- **Version avec apprentissage** → bitstream généré avec `CORDIC.vhd`
