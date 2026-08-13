# Preuves visuelles — intégration OpenPLC et Ignition

Les captures ci-dessous documentent les jalons observables du projet. Elles sont volontairement limitées à des preuves techniques utiles au portfolio et ne contiennent aucun mot de passe.

| Capture | Preuve apportée |
|---|---|
| [01-modbus-connected.png](../ignition/screenshots/01-modbus-connected.png) | Driver Ignition `OpenPLC_ModbusTCP` connecté au Runtime OpenPLC via Modbus TCP. |
| [02-perspective-conduite.png](../ignition/screenshots/02-perspective-conduite.png) | Vue Perspective de conduite avec état, compteurs et commandes. |
| [03-alarm-active.png](../ignition/screenshots/03-alarm-active.png) | Alarme native Ignition active lors d'un défaut PLC. |
| [04-historian-power-chart.png](../ignition/screenshots/04-historian-power-chart.png) | Power Chart alimenté par le Core Historian `Historien_Ligne`. |
| [05-users-roles.png](../ignition/screenshots/05-users-roles.png) | Utilisateurs locaux et séparation des rôles opérateur/superviseur. |

| [06-cycle-final-superviseur.png](../ignition/screenshots/06-cycle-final-superviseur.png) | Cycle final validé par `superviseur_ligne` : 4 pièces, 4 cycles et aucune alarme active. |
| [07-tendances-cycle-final.png](../ignition/screenshots/07-tendances-cycle-final.png) | Historique des états, défauts et compteurs obtenu après la démonstration finale. |

Les scénarios fonctionnels correspondants sont consignés dans [validation-ignition.md](validation-ignition.md) et [../tests/validation-plc.md](../tests/validation-plc.md).
