# Environnement OpenPLC — constat et prérequis de validation

## Installation détectée

L'installation locale détectée est **OpenPLC Editor v4** :

```text
C:\Users\youss\AppData\Local\Programs\open-plc-editor\OpenPLC Editor.exe
```

L'éditeur embarque les bibliothèques IEC (dont `TON`) et permet de créer un projet PLC avec une tâche cyclique. Son modèle de projet utilise notamment :

```text
<projet>/
├── project.json
├── devices/configuration.json
└── pous/programs/main.st
```

La source livrée dans ce dépôt est indépendante de l'interface graphique et reste dans `plc/src/ligne_automatisee.st` afin d'être revue et versionnée proprement.

## Pré-requis encore manquant : OpenPLC Runtime

La recherche locale n'a pas trouvé de commande `openplc` ou `openplc_runtime`, ni de service d'exécution autonome. OpenPLC Editor seul ne permet donc pas de démontrer les deux éléments indispensables à la suite :

- l'exécution cyclique du programme dans un soft-PLC ;
- le serveur Modbus TCP auquel Ignition devra se connecter.

La voie officiellement documentée pour **OpenPLC Runtime v4** est Linux ou son image Docker. Sur ce poste Windows, l'option recommandée est donc Docker Desktop avec le backend WSL 2 : le Runtime reste 100 % local, tandis que l'éditeur Windows s'y connecte sur `127.0.0.1:8443`. Le plugin Modbus TCP du Runtime sera ensuite publié localement sur le port `5020` pour Ignition.

## Vérification attendue après installation du Runtime

1. Le conteneur Runtime démarre localement ; il s'agit d'un service sans interface web utilisateur.
2. Le programme `LINE_AUTOMATISEE` est importé/compilé sans erreur.
3. Une tâche cyclique de 20 ms exécute le POU.
4. Les valeurs de test sont forcées localement pour dérouler au minimum `PLC-01`, `PLC-02`, `PLC-04` et `PLC-05`.
5. Le plugin serveur Modbus TCP est activé ; son hôte, port et Unit ID sont relevés à l'étape suivante.

> Note de sécurité : la simulation de ce portfolio n'est pas une architecture de sécurité machine. En environnement réel, l'arrêt d'urgence et les protecteurs seraient traités par une chaîne de sécurité dédiée et certifiée.
