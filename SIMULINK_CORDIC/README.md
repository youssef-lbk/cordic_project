# Documentation MATLAB / Simulink — Projet CORDIC

## Overview

Dans ce dossier, vous trouverez les schémas Simulink et scripts MATLAB utilisés pour le projet CORDIC.

---

# Dossier `tanh`

Le dossier `tanh` contient deux schémas Simulink (`.slx`) permettant de calculer la fonction `tanh(x)`.

## 1. `VFLOT_calc_tanh_plage_grande.slx`

Ce schéma permet de calculer :

```text
tanh(x)
```

en virgule flottante pour :

```text
x ∈ [-6 ; 6]
```

---

## 2. `VFIX_calc_tanh.slx`

Ce schéma permet de calculer :

```text
tanh(x)
```

en virgule fixe :

```text
sfix18_En12
```

pour :

```text
x ∈ [-6 ; 6]
```

### Remarque

Les calculs internes de la fonction `tanh` sont réalisés en :

```text
sfix48_En24
```

---

# Dossier `sans_apprentissage`

Le dossier `sans_apprentissage` correspond à la première partie du projet :

- implémentation de l’inférence uniquement sur FPGA
- apprentissage réalisé en software

---

## Contenu

### Script MATLAB — `apprentissage.m`

Ce script permet de calculer :

- les poids du réseau de neurones
- les biais du réseau

---

### Schéma Simulink — Inférence

Le dossier contient également un schéma Simulink correspondant à :

```text
forward propagation
```

Ce schéma utilise :

- les poids
- les biais

calculés dans le script MATLAB.

Le schéma a ensuite été converti en module VHDL grâce à :

```text
HDL Coder
```

---

# Dossier `avec_apprentissage`

Le dossier `avec_apprentissage` correspond à la deuxième partie du projet :

- implémentation de l’apprentissage sur FPGA
- implémentation de l’inférence sur FPGA

---

## Contenu

### 1. `forward.slx`

Schéma Simulink correspondant à l’inférence :

```text
forward propagation
```

### Entrées

- poids
- biais

Le schéma a été converti en module VHDL via :

```text
HDL Coder
```

Il est utilisé comme module de calcul de la sortie prédite du réseau.

---

### 2. `backward.slx`

Schéma Simulink correspondant à :

```text
backward propagation
```

### Sorties

- nouveaux poids
- nouveaux biais

Le schéma a été converti en module VHDL via :

```text
HDL Coder
```

Il est utilisé comme module de calcul des nouveaux poids et biais du réseau.

---

### 3. `derive_tanh.slx`

Schéma Simulink correspondant à :

```text
dérivée de tanh(x)
```

Utilisé pour les calculs liés à la rétropropagation.
