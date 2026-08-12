# Logique automate — MVP OpenPLC

## 1. Intention de conception

Le contrôleur est une machine d'états finie à cycle cyclique, implémentée dans le POU `LINE_AUTOMATISEE` en Structured Text IEC 61131-3. Il prend des décisions à partir de commandes opérateur et de capteurs simulés, pilote les trois actionneurs de ligne et publie ses états et compteurs. La simulation est déterministe : les capteurs sont fournis par un banc de test local ; ils ne sont pas créés par des données aléatoires.

Le source IEC de référence est [../plc/src/ligne_automatisee.st](../plc/src/ligne_automatisee.st). Pour OpenPLC Editor v4, utiliser les fichiers séparés de [../plc/src/openplc_v4/](../plc/src/openplc_v4/) conformément à [import-openplc-v4.md](import-openplc-v4.md) : l'éditeur gère les déclarations et le corps Structured Text dans deux zones distinctes.

## 2. Séquence nominale

```text
ARRET --(armer)--> PRET --(démarrer cycle)--> ALIMENTATION
  ^                                               |
  |                                        capteur poste
  |                                               v
  +<--(arrêt normal)---- PRET <--(pièce évacuée)-- EVACUATION
                                                  ^       |
                                  traitement OK après 3 s |
                                                  |       v
                                             TRAITEMENT

Tous les états --(AU, sécurité ou timeout)--> DEFAUT
DEFAUT --(conditions saines + acquittement)--> ARRET
```

| État | Valeur | Action | Condition de sortie |
|---|---:|---|---|
| Arrêt | 0 | Sorties arrêtées | commande `Armer` |
| Prêt | 10 | Ligne armée, attente | commande `Démarrer cycle` |
| Alimentation | 20 | Convoyeur d'alimentation actif | capteur de pièce au poste |
| Traitement | 30 | Poste de traitement actif | 3 s écoulées et retour traitement OK |
| Évacuation | 40 | Convoyeur d'évacuation actif | capteur évacuation OK |
| Défaut | 90 | Toutes sorties arrêtées | acquittement avec permissifs sains |

Après l'évacuation, les compteurs `Compteur_Pieces` et `Compteur_Cycles` sont incrémentés une seule fois, puis la ligne revient à l'état prêt.

## 3. Permissifs et gestion des défauts

Les permissifs `Arret_Urgence_Relache` et `Securite_Protecteur_OK` sont vérifiés à chaque scan et préemptent tout état de production. Un défaut est mémorisé, impose l'état 90 et bloque tout redémarrage tant que l'opérateur n'a pas acquitté après rétablissement des permissifs.

| Code | Libellé | Déclenchement |
|---:|---|---|
| 1 | Arrêt d'urgence actif | `Arret_Urgence_Relache = FALSE` |
| 2 | Protecteur non sûr | `Securite_Protecteur_OK = FALSE` |
| 10 | Timeout alimentation | aucun capteur poste après 5 s |
| 11 | Timeout traitement | aucun retour traitement OK après 8 s |
| 12 | Timeout évacuation | aucun capteur évacuation OK après 5 s |

La temporisation de traitement minimale (3 s) est distincte du timeout de traitement (8 s) : un retour de traitement anticipé n'autorise pas l'évacuation avant les 3 secondes minimales.

## 4. Interface de simulation locale

Pour un environnement 100 % logiciel, les commandes et les capteurs virtuels sont déclarés dans une zone de coils `%QX` afin de pouvoir être pilotés par un client Modbus à l'étape d'intégration. Les actionneurs et états utilisent des plages séparées. Ce compromis est propre à la démonstration : sur une machine physique, les capteurs de sûreté seraient câblés sur des entrées dédiées et la sécurité serait réalisée par une architecture certifiée indépendante.

| Plage PLC | Rôle | Accès prévu |
|---|---|---|
| `%QX0.0` à `%QX0.3` | Commandes : armer, démarrer, arrêt, acquitter | écriture IHM |
| `%QX1.0` à `%QX1.4` | Capteurs virtuels : AU, protecteur, poste, traitement, évacuation | écriture banc de test |
| `%QX2.0` à `%QX2.2` | Actionneurs : alimentation, traitement, évacuation | lecture IHM |
| `%QX3.0` à `%QX3.7` | États et autorisations | lecture IHM |
| `%MW0` à `%MW4` | État, code défaut, compteurs | lecture IHM |

Avec le fichier `plc/runtime-config/modbus_slave_config.json` livré localement, les 64 mots `%QW` occupent d'abord les holding registers 0 à 63. Les variables `%MW0` à `%MW4` commencent donc aux adresses Modbus à base zéro 64 à 68. Le détail sera figé dans `docs/mapping-modbus.md` après la validation complète.

## 5. Essai local à exécuter dans OpenPLC

Initialiser `Arret_Urgence_Relache` et `Securite_Protecteur_OK` à `TRUE`. Les commandes peuvent être forcées temporairement depuis le monitor OpenPLC ; les commandes d'impulsion doivent être remises à `FALSE` après un scan.

| Étape | Action | Résultat attendu |
|---:|---|---|
| 1 | Forcer les deux permissifs à `TRUE` | `Statut_Autorise = TRUE`, état 0 |
| 2 | Impulsion `Cmd_Armer` | état 10, `Statut_Pret = TRUE` |
| 3 | Impulsion `Cmd_Demarrer_Cycle` | état 20, convoyeur alimentation actif |
| 4 | Forcer `Capteur_Piece_Poste = TRUE`, puis le remettre à `FALSE` | état 30, poste traitement actif |
| 5 | Attendre 3 s, forcer `Retour_Traitement_OK = TRUE`, puis le remettre à `FALSE` | état 40, convoyeur évacuation actif |
| 6 | Forcer `Capteur_Evacuation_OK = TRUE`, puis le remettre à `FALSE` | état 10, compteurs pièces et cycles +1 |

Les scénarios de défaut et la fiche de résultats sont définis dans [../tests/validation-plc.md](../tests/validation-plc.md).
