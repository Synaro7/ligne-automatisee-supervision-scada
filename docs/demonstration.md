# Démonstration portfolio — Ligne Automatisée & Supervision SCADA

## Préparation

1. Démarrer le conteneur `openplc-runtime`.
2. Vérifier Modbus TCP sur `127.0.0.1:5020`.
3. Démarrer le service Ignition et ouvrir `http://127.0.0.1:8088`.
4. Lancer la session Perspective du projet `LigneAutomatiseeSCADA`.

## Scénario de démonstration en cinq minutes

1. **Architecture** — présenter la liaison directe OpenPLC → Modbus TCP → Ignition.
2. **Conduite** — se connecter avec `operateur_ligne`, armer la ligne et démarrer un cycle.
3. **Séparation des rôles** — constater que l'opérateur ne peut ni simuler une pièce ni acquitter un défaut.
4. **Supervision** — se reconnecter avec `superviseur_ligne`, simuler la pièce, valider traitement et évacuation ; les compteurs progressent.
5. **Défaut et alarme** — laisser expirer l'alimentation pour générer PLC-05, observer l'alarme native, puis acquitter.
6. **Historisation** — ouvrir `/tendances` et montrer les courbes du cycle dans le Power Chart.

## Comptes de démonstration

| Compte | Usage |
|---|---|
| `operateur_ligne` | Conduite normale : armer, démarrer, arrêt normal. |
| `superviseur_ligne` | Conduite, simulation procédé et acquittement de défaut. |
| `synaro` | Administration technique du Gateway et du Designer. |

Les mots de passe ne sont jamais stockés dans le dépôt.
