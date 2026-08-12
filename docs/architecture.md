# Architecture technique — Ligne Automatisée & Supervision SCADA

## 1. Vue d'ensemble

```mermaid
flowchart LR
    E["OpenPLC Editor v4<br/>Windows"]
    R["OpenPLC Runtime v4<br/>Docker local"]
    P["POU main<br/>Structured Text IEC 61131-3<br/>cycle 20 ms"]
    M["Serveur Modbus TCP<br/>127.0.0.1:5020 · Unit ID 1"]
    I["Ignition Gateway 8.3.8 local<br/>127.0.0.1:8088"]
    H["Perspective<br/>conduite · alarmes · tendances · rôles"]

    E -->|"build, upload et démarrage"| R
    R --> P
    P --> M
    M -->|"Modbus TCP réel"| I
    I --> H
```

## 2. Composants et responsabilités

| Composant | Responsabilité |
|---|---|
| OpenPLC Editor v4 | Édition du programme, compilation, déploiement et debug. |
| OpenPLC Runtime v4 dans Docker | Exécution du soft-PLC localement, tâche cyclique et exposition réseau. |
| POU `main` en Structured Text | Machine d'états, permissifs, temporisations, défauts, actionneurs et compteurs. |
| Serveur Modbus TCP | Exposition directe des zones `%QX` et `%MW` au client SCADA. |
| Ignition Gateway 8.3.8 | Driver `OpenPLC_ModbusTCP`, tags, alarmes, Core Historian et sécurité. |
| Perspective | IHM de conduite, Power Chart de tendances et contrôle des actions par rôle. |

## 3. Flux de données

1. La logique du PLC décide seule des transitions de cycle et des défauts.
2. OpenPLC expose les coils et holding registers via Modbus TCP.
3. Ignition lit les états, compteurs et défauts ; il écrit uniquement les commandes autorisées.
4. Perspective affiche l'état courant, les compteurs, les alarmes et les données historisées.

Les scripts Python de validation sont exclusivement un banc de test automatique. Ils ne font pas partie du chemin fonctionnel de production.

## 4. Justification des choix

### OpenPLC

OpenPLC place la logique métier dans un automate IEC 61131-3 réellement exécuté. Le projet démontre la programmation PLC : scan cyclique, temporisateurs TON, machine d'états, permissifs, variables adressées et gestion de défauts.

### Ignition plutôt qu'un dashboard sur mesure

Ignition apporte les fonctions SCADA attendues en environnement industriel : tags, qualité de communication, alarmes, historisation, HMI Perspective et gestion de droits. Un dashboard Streamlit serait utile pour l'analytique, mais ne démontrerait pas l'usage d'une plateforme SCADA métier ni une liaison automate-supervision directe.

### Modbus TCP direct

Ignition se connecte directement à OpenPLC sur `127.0.0.1:5020`. Les états, compteurs et commandes n'empruntent aucune couche applicative intermédiaire.

## 5. Historisation et sécurité

- Historien natif : `Historien_Ligne`, de type Core Historian.
- Tags historisés à chaque changement : état de ligne, code défaut et trois compteurs.
- Alarme native haute priorité : `Defaut_PLC_Actif` lorsque `Code_Defaut` est non nul.
- Rôle `Operateur` : armement, démarrage et arrêt normal.
- Rôle `Superviseur` : droits opérateur, simulation de procédé et acquittement de défaut.
- Rôle `Administrator` : accès technique conservé pour l'administration et les essais.

## 6. Limites connues

- Le système est une simulation locale, sans équipement ni chaîne de sécurité certifiée.
- Les capteurs sont des coils de simulation Modbus ; ils ne représentent pas des entrées de sécurité réelles.
- Docker Desktop/WSL 2 fournit un environnement de développement ; il ne remplace pas une architecture de production durcie.
- Les compteurs utilisent des `INT` 16 bits et ne couvrent pas encore la persistance après redémarrage ni le rollover.
- Ignition fonctionne en mode essai ; un redémarrage périodique du Gateway est requis après expiration du trial.
