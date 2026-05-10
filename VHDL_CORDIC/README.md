# README – Projet FPGA : Réseau XOR avec UART

Ce projet implémente un réseau de neurones simple sur FPGA permettant de réaliser la fonction logique XOR.
La communication entre le PC et la carte FPGA se fait avec une liaison UART, pilotée par le script Python `cordic.py`.
Le script Python envoie au FPGA les deux entrées `A` et `B`, la sortie attendue `Y = A XOR B`, ainsi qu’un bit de mode permettant de choisir entre l’inférence et l’apprentissage.

Le projet existe en deux versions.
La première version est une version sans apprentissage, dans laquelle les fichiers VHDL réalisent uniquement l’inférence du réseau.
Dans cette version, le top level s’appelle `UART.vhd`. Cette version fonctionnait déjà correctement : le réseau XOR est déjà défini dans les fichiers VHDL et il suffit d’envoyer les entrées depuis le script Python pour observer le résultat.
La deuxième version est une version avec apprentissage, dans laquelle le FPGA peut mettre à jour les poids du réseau. Dans cette version, le top level utilisé est `CORDIC.vhd`.

La fonction XOR attendue est la suivante :
pour `A = 0` et `B = 0`, la sortie attendue est `0`;
pour `A = 0` et `B = 1`, la sortie attendue est `1`;
pour `A = 1` et `B = 0`, la sortie attendue est `1`; 
pour `A = 1` et `B = 1`, la sortie attendue est `0`.

Le script Python `cordic.py` peut être utilisé pour les deux versions du projet. Il n’est donc pas nécessaire d’avoir deux scripts différents.
La différence se fait surtout côté FPGA, selon le top level utilisé et les fichiers VHDL programmés sur la carte.
Pour la version sans apprentissage, il faut utiliser les fichiers VHDL correspondants avec le top level `UART.vhd`.
Pour la version avec apprentissage, il faut utiliser les fichiers VHDL correspondants avec le top level `CORDIC.vhd`.

Chaque trame UART envoyée par le script Python est codée sur un octet.
Le bit 0 correspond à l’entrée `A`, le bit 1 correspond à l’entrée `B`,
le bit 2 correspond à la sortie attendue `Y = A XOR B`,
et le bit 3 correspond au mode de fonctionnement.
Si ce bit vaut `0`, le FPGA est en mode inférence:
les poids ne sont pas modifiés et le réseau calcule simplement une sortie.
Si ce bit vaut `1`, le FPGA est en mode apprentissage : les poids internes du réseau sont mis à jour.
Les bits 4 à 7 sont laissés à zéro.

Le format de la trame est donc:
`bit 0 = A`, `bit 1 = B`, `bit 2 = Y`, `bit 3 = train`, et `bits 4 à 7 = 0`.
Par exemple, pour `A = 0`, `B = 1`, `Y = 1` et `train = 0`,
l’octet envoyé est `00000110`, soit `0x06`.
Pour le même échantillon en mode apprentissage, avec `train = 1`, l’octet envoyé est `00001110`, soit `0x0E`.

Dans la version sans apprentissage, le top level est `UART.vhd`.
Cette version sert uniquement à tester le réseau XOR en inférence.
Les poids ou les paramètres du réseau sont déjà définis dans les fichiers VHDL, donc le FPGA ne fait pas d’apprentissage.
Pour tester cette version, il faut programmer la carte avec le bitstream généré à partir du top level `UART.vhd`, connecter la carte au PC, vérifier dans `cordic.py` que le port série est correct, puis lancer le script Python.
Dans le menu du script, il faut choisir le mode `2 - Inférence une fois`.
Le script envoie alors les quatre combinaisons possibles de `A` et `B` avec `train = 0`.
Le FPGA doit alors afficher ou produire les résultats attendus du XOR :
00 -> 0`, `01 -> 1`, `10 -> 1` et `11 -> 0`.

Dans cette version sans apprentissage, le bit `train` n’a pas d’effet utile sur l’apprentissage, puisqu’il n’y a pas de mise à jour des poids.
Le script Python reste tout de même compatible, car en choisissant le mode inférence, il envoie uniquement des trames avec `train = 0`.
C’est pour cela que le même script peut être utilisé avec cette version, à condition de choisir le mode `2`.

Dans la version avec apprentissage, le top level est `CORDIC.vhd`.
Ce fichier principal instancie les différents blocs nécessaires au fonctionnement du projet avec apprentissage:
le récepteur UART, le décodeur de trame, le réseau de neurones pour le calcul du XOR, le bloc d’apprentissage, les registres de poids et l’affichage.
Le fichier `fsmcor.vhd` sert à récupérer l’octet reçu par UART et à extraire les signaux `A`, `B`, `Y` et `mode_training`.
Le fichier `uart_recv_generic.vhd` correspond au récepteur UART utilisé pour recevoir les octets envoyés depuis le PC.
Le dossier `xor_app_calc/` contient les fichiers VHDL générés pour la propagation avant du réseau, c’est-à-dire le calcul de la sortie à partir de `A` et `B`.
Le dossier `mach_learning/` contient les fichiers VHDL générés pour l’apprentissage, c’est-à-dire le calcul des nouveaux poids à partir des entrées, de la sortie attendue et de la sortie actuelle du réseau.

Pour tester la version avec apprentissage, il faut programmer la carte FPGA avec le bitstream généré à partir du top level `CORDIC.vhd`.
Il est conseillé de faire un reset de la carte avant chaque nouvel apprentissage, afin de remettre les poids du réseau dans leur état initial.
Ensuite, il faut lancer le script `cordic.py` et choisir le mode `3 - Apprentissage anti-décalage puis inférence`.
Le script demande alors un nombre d’epochs. Une epoch correspond à l’envoi des quatre cas du XOR : `00`, `01`, `10` et `11`.
On peut commencer par exemple avec `1000`, `5000` ou `10000` epochs, puis ajuster selon les résultats observés.

Une partie importante de la version avec apprentissage est la gestion du décalage temporel.
Le réseau implémenté sur FPGA possède une latence : sa sortie n’est pas forcément disponible immédiatement après l’envoi d’un nouvel échantillon.
Si le script envoyait directement chaque échantillon avec `train = 1`, le bloc d’apprentissage pourrait utiliser la sortie correspondant à l’échantillon précédent, ce qui provoquerait un mauvais apprentissage.
Pour éviter ce problème, le script Python utilise une méthode anti-décalage.
Pour chaque échantillon, il envoie d’abord la trame avec `train = 0`, attend un court délai pour laisser le réseau calculer et stabiliser la sortie, puis renvoie exactement le même échantillon avec `train = 1`.
De cette manière, la mise à jour des poids se fait avec une sortie correctement alignée avec l’entrée actuelle.

Le script Python contient plusieurs paramètres importants.
Le paramètre `PORT` indique le port série utilisé par la carte, par exemple `COM9` sous Windows ou `/dev/ttyUSB0` sous Linux.
Le paramètre `BAUD` vaut `921600`, ce qui correspond à la vitesse UART utilisée par le récepteur côté FPGA.
Le paramètre `SETTLE_TIME` correspond au temps d’attente après l’envoi d’un échantillon en mode test, afin de laisser le réseau calculer la bonne sortie.
Le paramètre `TRAIN_GAP` correspond au délai laissé après l’envoi d’un échantillon en mode apprentissage, pour permettre la mise à jour des poids avant l’échantillon suivant.
Le paramètre `TEST_TIME` permet de garder chaque résultat d’inférence visible assez longtemps sur l’affichage.

Le script Python propose plusieurs modes.
Le mode `1` lance uniquement l’apprentissage.
Le mode `2` lance uniquement l’inférence une fois: c’est le mode à utiliser pour la version sans apprentissage avec `UART.vhd`, mais il peut aussi être utilisé après un apprentissage dans la version avec `CORDIC.vhd`.
Le mode `3` lance l’apprentissage puis l’inférence automatiquement: c’est le mode le plus pratique pour tester la version avec apprentissage.
Le mode `4` correspond à un debug UART lent, qui permet d’envoyer les trames une par une avec un délai plus long afin de vérifier que le FPGA reçoit correctement les signaux `A`, `B`, `Y` et `train`.

La procédure recommandée pour la version sans apprentissage est donc la suivante:
- ouvrir le projet Vivado correspondant à la version sans apprentissage
- vérifier que le top level est `UART.vhd`
- générer le bitstream
- programmer la carte FPGA, lancer `cordic.py`
- choisir le mode `2 - Inférence une fois`.
Le résultat attendu est directement la table XOR : `00 -> 0`, `01 -> 1`, `10 -> 1` et `11 -> 0`.

La procédure recommandée pour la version avec apprentissage est la suivante:
- ouvrir le projet Vivado correspondant à la version avec apprentissage
- vérifier que le top level est `CORDIC.vhd`
- générer le bitstream
- programmer la carte FPGA
- faire un reset de la carte
- lancer `cordic.py`
- choisir le mode `3 - Apprentissage anti-décalage puis inférence`.
Après avoir choisi le nombre d’epochs, le script entraîne le réseau puis teste automatiquement les quatre cas du XOR.
Le résultat attendu après un apprentissage correct est également `00 -> 0`, `01 -> 1`, `10 -> 1` et `11 -> 0`.

Avant chaque apprentissage, il est préférable de faire un reset de la carte FPGA.
Cela permet de repartir des poids initiaux définis dans `CORDIC.vhd`.
Si les résultats sont incohérents, il faut vérifier que le bon bitstream est programmé, que le bon top level a été utilisé, que le port série dans `cordic.py` est correct, que le baudrate est bien `921600`, et que le mode choisi dans le script correspond bien à la version testée.
Pour la version sans apprentissage, il faut utiliser le mode inférence. Pour la version avec apprentissage, il faut utiliser le mode apprentissage puis inférence.

En résumé, la version sans apprentissage utilise le top level `UART.vhd` et permet de tester directement le réseau XOR avec le mode `2` du script Python.
La version avec apprentissage utilise le top level `CORDIC.vhd` et permet d’entraîner le réseau directement sur FPGA avec le mode `3` du script Python.
Le même script `cordic.py` est compatible avec les deux versions, car il envoie toujours le même format de trame UART ; seul le mode choisi dans le menu et le bitstream programmé sur la carte changent.