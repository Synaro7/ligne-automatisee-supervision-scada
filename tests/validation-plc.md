# Validation locale — MVP OpenPLC

## Préconditions

- POU `LINE_AUTOMATISEE` importé dans OpenPLC Editor et associé à une tâche cyclique.
- Runtime OpenPLC exécutant le programme compilé.
- Valeurs initiales des compteurs et du code défaut relevées.
- Les impulsions de commande sont ramenées à `FALSE` après leur prise en compte.

## Cas de test

| ID | Scénario | Action | Résultat attendu | Statut |
|---|---|---|---|---|
| PLC-01 | Cycle nominal | Exécuter `scripts/validation_cycle_modbus.py` | Retour état 10, pièces +1, cycles +1, défauts inchangé | Validé le 2026-08-11 |
| PLC-02 | Arrêt d'urgence | Pendant l'alimentation, passer `Arret_Urgence_Relache` à `FALSE` | état 90, code 1, sorties à FALSE, défauts +1 | À exécuter |
| PLC-03 | Acquittement protégé | Avec code 1, envoyer acquittement alors que l'AU reste actif | état 90, code 1 conservé | À exécuter |
| PLC-04 | Retour après défaut | Rétablir l'AU, envoyer acquittement | état 0, code 0, sorties à FALSE | À exécuter |
| PLC-05 | Timeout alimentation | Exécuter `scripts/validation_defauts_modbus.py` sans capteur poste pendant 5 s | état 90, code 10, défauts +1 | Validé le 2026-08-11 |
| PLC-06 | Timeout traitement | Exécuter `scripts/validation_defauts_modbus.py` sans retour traitement pendant 8 s | état 90, code 11, défauts +1 | Validé le 2026-08-11 |
| PLC-07 | Timeout évacuation | Exécuter `scripts/validation_defauts_modbus.py` sans capteur évacuation pendant 5 s | état 90, code 12, défauts +1 | Validé le 2026-08-11 |
| PLC-08 | Arrêt normal | Pendant un cycle, activer `Cmd_Arret_Normal` | état 0, sorties à FALSE, pas de nouveau défaut | À exécuter |

## Preuves à conserver

Pour chaque cas, relever les valeurs des registres `%MW0` à `%MW4`. À l'étape Ignition, une capture de l'écran de supervision et du client Modbus remplacera les relevés manuels lorsque pertinent.
