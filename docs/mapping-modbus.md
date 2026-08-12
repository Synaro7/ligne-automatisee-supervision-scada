# Mapping Modbus TCP — OpenPLC Runtime v4

## 1. Point de connexion validé

| Paramètre | Valeur |
|---|---|
| Hôte | `127.0.0.1` |
| Port TCP | `5020` |
| Unit ID | `1` |
| Rôle OpenPLC | serveur Modbus TCP |
| Rôle Ignition / banc de test | client Modbus TCP |
| Convention d'adressage | adresses à base zéro |

Les scripts `scripts/validation_cycle_modbus.py` et `scripts/validation_defauts_modbus.py` constituent les preuves exécutables de ce mapping.

> Dans Ignition, renseigner les valeurs de la colonne **Adresse Modbus (base 0)**. Certains outils affichent les mêmes registres sous la forme 40001/40065 : cette notation est une convention d'affichage et ne doit pas être saisie comme offset brut.

> Le serveur OpenPLC et les scripts Python utilisent des offsets à base zéro. En revanche, la syntaxe `HRn` du driver Modbus Ignition est à base un : l'offset OpenPLC `64` se saisit donc `HR65` dans un chemin OPC Ignition.

## 2. Coils — commandes, capteurs et états

| Adresse Modbus (base 0) | Adresse PLC | Tag proposé | Sens attendu | Description |
|---:|---|---|---|---|
| 0 | `%QX0.0` | `Cmd_Armer` | écriture | Arme la ligne ; commande impulsionnelle. |
| 1 | `%QX0.1` | `Cmd_Demarrer_Cycle` | écriture | Démarre un cycle ; commande impulsionnelle. |
| 2 | `%QX0.2` | `Cmd_Arret_Normal` | écriture | Arrête la ligne ; commande impulsionnelle. |
| 3 | `%QX0.3` | `Cmd_Acquitter_Defaut` | écriture | Acquitte un défaut si les permissifs sont sains. |
| 8 | `%QX1.0` | `Arret_Urgence_Relache` | écriture banc de test | Simule un arrêt d’urgence relâché. |
| 9 | `%QX1.1` | `Securite_Protecteur_OK` | écriture banc de test | Simule le protecteur fermé et sûr. |
| 10 | `%QX1.2` | `Capteur_Piece_Poste` | écriture banc de test | Pièce détectée au poste de traitement. |
| 11 | `%QX1.3` | `Retour_Traitement_OK` | écriture banc de test | Traitement terminé. |
| 12 | `%QX1.4` | `Capteur_Evacuation_OK` | écriture banc de test | Pièce évacuée. |
| 16 | `%QX2.0` | `Convoyeur_Alimentation` | lecture | Actionneur alimentation demandé par le PLC. |
| 17 | `%QX2.1` | `Poste_Traitement` | lecture | Poste de traitement actif. |
| 18 | `%QX2.2` | `Convoyeur_Evacuation` | lecture | Actionneur évacuation demandé par le PLC. |
| 24 | `%QX3.0` | `Statut_Arret` | lecture | Ligne arrêtée. |
| 25 | `%QX3.1` | `Statut_Pret` | lecture | Ligne prête et armée. |
| 26 | `%QX3.2` | `Statut_Alimentation` | lecture | Étape alimentation active. |
| 27 | `%QX3.3` | `Statut_Traitement` | lecture | Étape traitement active. |
| 28 | `%QX3.4` | `Statut_Evacuation` | lecture | Étape évacuation active. |
| 29 | `%QX3.5` | `Statut_Defaut` | lecture | Défaut mémorisé actif. |
| 30 | `%QX3.6` | `Statut_Cycle_En_Cours` | lecture | Un cycle est en cours. |
| 31 | `%QX3.7` | `Statut_Autorise` | lecture | Les permissifs permettent le fonctionnement. |

## 3. Holding registers — états, défauts et compteurs

La configuration Modbus réserve les holding registers 0 à 63 à `%QW`. La zone `%MW` commence donc à l’offset 64.

| Adresse Modbus (base 0) | Adresse PLC | Tag proposé | Type Ignition | Description |
|---:|---|---|---|---|
| 64 | `%MW0` | `Etat_Ligne` | Signed 16-bit Integer | 0 arrêt, 10 prêt, 20 alimentation, 30 traitement, 40 évacuation, 90 défaut. |
| 65 | `%MW1` | `Code_Defaut` | Signed 16-bit Integer | 0 aucun ; 1 AU ; 2 sécurité ; 10 alimentation ; 11 traitement ; 12 évacuation. |
| 66 | `%MW2` | `Compteur_Pieces` | Signed 16-bit Integer | Pièces évacuées avec succès. |
| 67 | `%MW3` | `Compteur_Cycles` | Signed 16-bit Integer | Cycles terminés. |
| 68 | `%MW4` | `Compteur_Defauts` | Signed 16-bit Integer | Nombre de défauts mémorisés. |

### Chemins OPC Ignition validés

| Tag Ignition | Chemin OPC |
|---|---|
| `Etat_Ligne` | `[OpenPLC_ModbusTCP]1.HR65` |
| `Code_Defaut` | `[OpenPLC_ModbusTCP]1.HR66` |
| `Compteur_Pieces` | `[OpenPLC_ModbusTCP]1.HR67` |
| `Compteur_Cycles` | `[OpenPLC_ModbusTCP]1.HR68` |
| `Compteur_Defauts` | `[OpenPLC_ModbusTCP]1.HR69` |

## 4. Tests exécutés

| Cas | Résultat observé | Verdict |
|---|---|---|
| PLC-01 cycle nominal | 0 → 10 → 20 → 30 → 40 → 10 ; pièces et cycles +1 | Validé |
| PLC-05 timeout alimentation | état 90, code 10 | Validé |
| PLC-06 timeout traitement | état 90, code 11 | Validé |
| PLC-07 timeout évacuation | état 90, code 12 | Validé |
| Acquittement | état 0, code 0 après permissifs sains | Validé |
