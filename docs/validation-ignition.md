# Validation Ignition — supervision, alarmes, historisation et droits

## Environnement validé

- Ignition Gateway 8.3.8 local : `127.0.0.1:8088`
- Automate : OpenPLC Runtime v4 local dans Docker
- Liaison : Modbus TCP, `127.0.0.1:5020`, Unit ID `1`
- Driver Ignition : `OpenPLC_ModbusTCP`

## Cas de validation

| ID | Scénario | Résultat attendu | Résultat |
|---|---|---|---|
| IGN-01 | Connexion Modbus TCP | Device Ignition `CONNECTED` et lecture des tags PLC | Validé |
| IGN-02 | Cycle nominal depuis Perspective | États 10 → 20 → 30 → 40 → 10, compteurs incrémentés | Validé |
| IGN-03 | Défaut PLC | `Code_Defaut` déclenche une alarme native haute priorité | Validé |
| IGN-04 | Historisation | Les cinq tags métier sont historisés dans `Historien_Ligne` et visibles dans Power Chart | Validé |
| IGN-05 | Rôle opérateur | Démarrage autorisé ; simulation et acquittement refusés | Validé |
| IGN-06 | Rôle superviseur | Simulation, acquittement du défaut et cycle complet autorisés | Validé |
| IGN-07 | Navigation Perspective | Accès à `/tendances` depuis la conduite et retour vers `/` | Validé |
| IGN-08 | Session utilisateur | Utilisateur connecté affiché et déconnexion Perspective opérationnelle | Validé |

| IGN-09 | Démonstration finale superviseur | Cycle terminé, 4 pièces et 4 cycles affichés, sans alarme active | Validé |

## Tags historisés

- `Etat_Ligne`
- `Code_Defaut`
- `Compteur_Pieces`
- `Compteur_Cycles`
- `Compteur_Defauts`

Historien utilisé : `Historien_Ligne`, de type Core Historian, avec échantillonnage `On Change`.

## Règles de droits

- `Operateur` : armer, démarrer le cycle et arrêt normal.
- `Superviseur` : droits opérateur, simulation du procédé et acquittement des défauts.
- `Administrator` : accès technique conservé pour l'administration et les essais.

## Sauvegarde de configuration

Une sauvegarde complète du Gateway Ignition a été générée localement après validation. Le fichier `.gwbk` est conservé dans `ignition/exports/` et est ignoré par Git, car il peut contenir des paramètres sensibles.

Sauvegarde de clôture créée le 13 août 2026 : `ignition/exports/LigneAutomatiseeSCADA_final_2026-08-13.gwbk`.
