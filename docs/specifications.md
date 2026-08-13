# Cahier des charges — Ligne Automatisée & Supervision SCADA

## 1. Contexte

Ce projet portfolio complète deux réalisations antérieures : un jumeau numérique multi-lignes (MQTT, supervision, historisation, détection de dérive) et une plateforme de traçabilité automobile/aéronautique (OPC-UA). Ces projets démontrent la consommation et l'exploitation de données industrielles. Le présent projet cible le maillon restant : la programmation d'un automate selon l'IEC 61131-3 et l'utilisation d'une plateforme SCADA métier.

Le système représente une ligne de production simulée, sans matériel physique. La décision opérationnelle reste dans l'automate : aucune valeur métier n'est produite aléatoirement par une couche applicative intermédiaire.

## 2. Objectif

Concevoir une ligne de production virtuelle commandée par une logique OpenPLC, exposée en Modbus TCP et supervisée directement dans Ignition. Le résultat doit être démontrable localement, documenté et réutilisable comme projet de portfolio IT/OT.

## 3. Périmètre fonctionnel

La ligne MVP comporte une alimentation, un poste de traitement et une évacuation. Le cycle nominal est :

1. L'opérateur arme la ligne puis demande le démarrage.
2. L'automate vérifie les permissifs de sécurité et de disponibilité.
3. Une pièce est alimentée, détectée au poste, traitée pendant une temporisation définie, puis évacuée.
4. À la fin du cycle, l'automate incrémente les compteurs de pièces et de cycles.
5. Un défaut, une perte de permissif ou un dépassement de temps arrête la séquence dans un état sûr jusqu'à acquittement et retour des conditions normales.

Les capteurs et actionneurs sont simulés par des entrées/sorties logicielles cohérentes avec cette séquence. Ils ne remplacent pas la logique de décision de l'automate.

## 4. Exigences fonctionnelles

| ID | Exigence | Priorité |
|---|---|---|
| EF-01 | La logique de contrôle est écrite dans OpenPLC en langage IEC 61131-3, privilégiant Structured Text pour sa lisibilité dans le dépôt. | Obligatoire |
| EF-02 | L'automate gère des états explicites au minimum : arrêt, prêt, alimentation, traitement, évacuation et défaut. | Obligatoire |
| EF-03 | Le démarrage est conditionné par un arrêt d'urgence relâché, une sécurité active et l'absence de défaut actif. | Obligatoire |
| EF-04 | Le cycle utilise des temporisations PLC pour le traitement et la surveillance des délais de mouvement. | Obligatoire |
| EF-05 | Le PLC compte les pièces bonnes, les cycles terminés et les défauts détectés. | Obligatoire |
| EF-06 | Le PLC détecte au minimum : arrêt d'urgence, perte de sécurité, timeout d'alimentation, timeout de traitement et timeout d'évacuation. | Obligatoire |
| EF-07 | Un défaut arrête les sorties de mouvement, mémorise sa cause et requiert un acquittement après retour à une situation saine. | Obligatoire |
| EF-08 | Les commandes, états, compteurs et codes défaut sont disponibles à Ignition par Modbus TCP, sans passerelle applicative entre les deux. | Obligatoire |
| EF-09 | Ignition fournit une vue de conduite de la ligne, des commandes opérateur et les états principaux. | Obligatoire |
| EF-10 | Ignition configure des alarmes basées sur les tags PLC et conserve un historique de tags significatifs. | Obligatoire |
| EF-11 | Ignition distingue au minimum les rôles opérateur et superviseur pour les actions sensibles ; l'accès administrateur technique est conservé. | Obligatoire |
| EF-12 | La documentation inclut le mapping Modbus, la séquence automate, les étapes d'installation et les preuves de test. | Obligatoire |

## 5. Exigences non fonctionnelles et contraintes

| ID | Exigence / contrainte |
|---|---|
| ENF-01 | L'environnement est intégralement local et ne nécessite aucun automate, capteur ou licence de production. |
| ENF-02 | OpenPLC et Ignition sont utilisés dans leurs modes locaux disponibles (Ignition en essai). |
| ENF-03 | La communication exploite Modbus TCP sur le réseau local ; l'hôte, le port, l'unit ID et le mapping sont documentés. |
| ENF-04 | Le dépôt et les documents sont en français ; les identifiants techniques peuvent rester en anglais lorsqu'ils correspondent aux outils. |
| ENF-05 | Les secrets, fichiers temporaires, sauvegardes volumineuses et artefacts propres à l'installation locale ne sont pas versionnés. |
| ENF-06 | Les changements suivent les conventions Git `feat:`, `fix:`, `docs:` et `chore:`. |
| ENF-07 | La progression est séquencée : PLC MVP, validation Modbus, HMI, alarmes/historien/droits, puis clôture documentaire. |

## 6. Critères de réussite

Le projet est accepté lorsque les conditions suivantes sont démontrées :

- le code OpenPLC s'importe et s'exécute localement sans erreur de compilation ;
- un scénario nominal produit au moins une pièce et incrémente les compteurs dans le PLC ;
- chaque défaut prévu force un arrêt maîtrisé, est visible par Modbus et peut être acquitté selon les règles définies ;
- Ignition lit les tags PLC et écrit les commandes autorisées via Modbus TCP ;
- la vue de conduite reflète le cycle en direct, les alarmes sont configurées et les tags sélectionnés sont historisés ;
- les rôles opérateur et superviseur ont des autorisations distinctes vérifiées ;
- les documents permettent à un tiers de reproduire la démonstration localement.

## 7. Hors périmètre

- raccordement à des équipements physiques et validation de sécurité machine réelle ;
- certification fonctionnelle (SIL/PL), cybersécurité de production ou haute disponibilité ;
- MES/ERP, ordonnancement de production et accès cloud ;
- optimisation industrielle par IA ou génération de données aléatoires à la place du contrôle PLC.

## 8. Jalons et validations

| Jalon | Livrable | Validation attendue |
|---|---|---|
| J1 | Arborescence et présent cahier des charges | périmètre et critères approuvés |
| J2 | Sources OpenPLC et documentation de séquence | cycle nominal et défauts relus |
| J3 | Mapping et tests Modbus TCP | lecture/écriture locale vérifiée |
| J4 | Projet Ignition : tags et vue de conduite | supervision directe opérationnelle |
| J5 | Alarmes, historien et rôles | cas d'usage opérateur/admin vérifiés |
| J6 | Documentation finale portfolio | démonstration reproductible |
