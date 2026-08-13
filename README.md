# Ligne Automatisée & Supervision SCADA

Projet portfolio 100 % local d'une ligne de production simulée, pilotée par un automate programmé sous **OpenPLC** et supervisée dans **Ignition** via **Modbus TCP**.

## Objectif

Mettre en œuvre une logique automate IEC 61131-3 réelle — séquence, temporisations, défauts et comptage — et l'exposer à une plateforme SCADA reconnue. Le chemin fonctionnel est direct :

`OpenPLC Runtime → Modbus TCP → Ignition`

Les scripts Python présents dans le dépôt sont uniquement des bancs de validation. Ils ne participent pas au pilotage de la ligne.

## Réalisations validées

- [x] Socle du dépôt et cahier des charges
- [x] Automate OpenPLC : machine d'états, permissifs, temporisations, défauts et compteurs
- [x] Validation locale et mapping Modbus TCP
- [x] Supervision Ignition : tags, vue de conduite Perspective et commandes
- [x] Alarmes natives, Core Historian et droits utilisateurs
- [x] Validation finale et documentation de démonstration

## Architecture

```text
OpenPLC Editor v4
        │ build / upload
        ▼
OpenPLC Runtime v4 (Docker local)
        │ Modbus TCP · 127.0.0.1:5020 · Unit ID 1
        ▼
Ignition Gateway 8.3.8 (local)
        │
        ├── Perspective : conduite de ligne et tendances
        ├── Alarmes natives : Code_Defaut
        ├── Core Historian : Historien_Ligne
        └── Droits : Operateur / Superviseur / Administrator
```

## Arborescence

```text
.
├── docs/                 # Spécifications, architecture, validation et pitch
├── ignition/             # Exports et captures Ignition
├── plc/
│   ├── src/              # Sources IEC 61131-3 (Structured Text)
│   └── runtime-config/   # Configuration Modbus du Runtime
├── scripts/              # Scripts locaux de validation non métier
├── tests/                # Scénarios de validation PLC
├── .gitignore
├── LICENSE
└── README.md
```

## Démarrage local

1. Démarrer le conteneur OpenPLC Runtime.
2. Vérifier que Modbus TCP répond sur `127.0.0.1:5020`.
3. Démarrer le service Ignition et ouvrir `http://127.0.0.1:8088`.
4. Lancer la session Perspective :

```text
http://127.0.0.1:8088/data/perspective/client/LigneAutomatiseeSCADA
```

Les consignes complètes sont documentées dans `docs/`.

## Conventions Git

Branches : `main` (stable), `dev` (intégration), `feature/<sujet>` (développement ciblé).

Préfixes de commits : `feat:`, `fix:`, `docs:`, `chore:`.

## Licence

Ce projet est distribué sous licence [MIT](LICENSE).
