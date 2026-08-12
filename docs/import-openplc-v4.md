# Importer la logique dans OpenPLC Editor v4

OpenPLC Editor v4 gère la déclaration des variables séparément du corps Structured Text. Il ne faut donc pas coller un fichier `PROGRAM … VAR … END_PROGRAM` complet dans la zone du corps du POU.

## Procédure

1. Ouvrir le POU `Programs/main`.
2. Dans la table **Variables** située au-dessus de la zone de code, basculer en mode texte (`VAR … END_VAR`).
3. Remplacer uniquement les déclarations par le contenu de `plc/src/openplc_v4/main_declarations.st`.
4. Dans la zone **Structured Text** inférieure, remplacer uniquement le corps par `plc/src/openplc_v4/main_body.st`.
5. Enregistrer puis compiler.

L'éditeur produit lui-même l'enveloppe `PROGRAM main … END_PROGRAM`. Les deux fichiers fournis ne doivent donc pas être collés l'un dans l'autre.

## Adresses exposées

Les coils `%QX0.0` à `%QX3.7` et les mots `%MW0` à `%MW4` correspondent à la future interface Modbus TCP. Les positions seront vérifiées avec Ignition après le premier démarrage du PLC.
