(*****************************************************************************
 * Ligne Automatisée & Supervision SCADA
 * POU : LINE_AUTOMATISEE
 * Langage : Structured Text IEC 61131-3, compatible OpenPLC
 *
 * Usage dans OpenPLC Editor :
 *   1. Créer un POU de type PROGRAM nommé LINE_AUTOMATISEE.
 *   2. Copier les déclarations et le corps ci-dessous.
 *   3. Associer le programme à une tâche cyclique (20 ms recommandé).
 *
 * Convention simulation : les commandes et capteurs virtuels sont placés
 * dans la zone %QX afin qu'un client Modbus TCP (Ignition à l'étape 4)
 * puisse les écrire comme des coils. Les actionneurs et statuts sont dans
 * des zones distinctes. Ils ne sont jamais générés aléatoirement.
 ***************************************************************************** )

PROGRAM main
VAR
    (* Commandes opérateur / coils Modbus écrits par l'IHM *)
    Cmd_Armer              AT %QX0.0 : BOOL;
    Cmd_Demarrer_Cycle     AT %QX0.1 : BOOL;
    Cmd_Arret_Normal       AT %QX0.2 : BOOL;
    Cmd_Acquitter_Defaut   AT %QX0.3 : BOOL;

    (* Capteurs virtuels : écrits par le banc de test ou l'IHM de simulation *)
    Arret_Urgence_Relache  AT %QX1.0 : BOOL;
    Securite_Protecteur_OK AT %QX1.1 : BOOL;
    Capteur_Piece_Poste    AT %QX1.2 : BOOL;
    Retour_Traitement_OK   AT %QX1.3 : BOOL;
    Capteur_Evacuation_OK  AT %QX1.4 : BOOL;

    (* Actionneurs : écrits exclusivement par la logique PLC *)
    Convoyeur_Alimentation AT %QX2.0 : BOOL;
    Poste_Traitement       AT %QX2.1 : BOOL;
    Convoyeur_Evacuation   AT %QX2.2 : BOOL;

    (* Etats binaires : lecture IHM *)
    Statut_Arret           AT %QX3.0 : BOOL;
    Statut_Pret            AT %QX3.1 : BOOL;
    Statut_Alimentation    AT %QX3.2 : BOOL;
    Statut_Traitement      AT %QX3.3 : BOOL;
    Statut_Evacuation      AT %QX3.4 : BOOL;
    Statut_Defaut          AT %QX3.5 : BOOL;
    Statut_Cycle_En_Cours  AT %QX3.6 : BOOL;
    Statut_Autorise        AT %QX3.7 : BOOL;

    (* Registres Modbus 16 bits : lecture IHM *)
    Etat_Ligne             AT %MW0 : INT;
    Code_Defaut            AT %MW1 : INT;
    Compteur_Pieces        AT %MW2 : INT;
    Compteur_Cycles        AT %MW3 : INT;
    Compteur_Defauts       AT %MW4 : INT;

    (* Variables internes *)
    Defaut_Memorise : BOOL := FALSE;
    TON_Alimentation : TON;
    TON_Traitement_Min : TON;
    TON_Traitement_Max : TON;
    TON_Evacuation : TON;
END_VAR

VAR CONSTANT
    ETAT_ARRET         : INT := 0;
    ETAT_PRET          : INT := 10;
    ETAT_ALIMENTATION  : INT := 20;
    ETAT_TRAITEMENT    : INT := 30;
    ETAT_EVACUATION    : INT := 40;
    ETAT_DEFAUT        : INT := 90;

    DEFAUT_AU           : INT := 1;
    DEFAUT_SECURITE     : INT := 2;
    DEFAUT_TIMEOUT_ALIM : INT := 10;
    DEFAUT_TIMEOUT_TRMT : INT := 11;
    DEFAUT_TIMEOUT_EVAC : INT := 12;
END_VAR

(* Temporisations évaluées à chaque cycle PLC. *)
TON_Alimentation(
    IN := (Etat_Ligne = ETAT_ALIMENTATION),
    PT := T#5s
);
TON_Traitement_Min(
    IN := (Etat_Ligne = ETAT_TRAITEMENT),
    PT := T#3s
);
TON_Traitement_Max(
    IN := (Etat_Ligne = ETAT_TRAITEMENT),
    PT := T#8s
);
TON_Evacuation(
    IN := (Etat_Ligne = ETAT_EVACUATION),
    PT := T#5s
);

(* Etat sûr par défaut : aucune sortie de mouvement n'est maintenue
   hors de l'état qui l'autorise. *)
Convoyeur_Alimentation := FALSE;
Poste_Traitement := FALSE;
Convoyeur_Evacuation := FALSE;

(* Surveillance prioritaire des permissifs. Un défaut est mémorisé une seule
   fois afin d'éviter l'incrémentation à chaque scan. *)
IF (NOT Arret_Urgence_Relache) AND (NOT Defaut_Memorise) THEN
    Defaut_Memorise := TRUE;
    Code_Defaut := DEFAUT_AU;
    Compteur_Defauts := Compteur_Defauts + 1;
END_IF;

IF Arret_Urgence_Relache AND (NOT Securite_Protecteur_OK)
   AND (NOT Defaut_Memorise) THEN
    Defaut_Memorise := TRUE;
    Code_Defaut := DEFAUT_SECURITE;
    Compteur_Defauts := Compteur_Defauts + 1;
END_IF;

IF Defaut_Memorise THEN
    Etat_Ligne := ETAT_DEFAUT;

    (* L'acquittement est possible uniquement après rétablissement des
       permissifs. Les commandes de cycle ne redémarrent jamais seules. *)
    IF Cmd_Acquitter_Defaut AND Arret_Urgence_Relache
       AND Securite_Protecteur_OK THEN
        Defaut_Memorise := FALSE;
        Code_Defaut := 0;
        Etat_Ligne := ETAT_ARRET;
    END_IF;

ELSIF Cmd_Arret_Normal THEN
    Etat_Ligne := ETAT_ARRET;

ELSE
    CASE Etat_Ligne OF
        ETAT_ARRET:
            IF Cmd_Armer THEN
                Etat_Ligne := ETAT_PRET;
            END_IF;

        ETAT_PRET:
            IF Cmd_Demarrer_Cycle THEN
                Etat_Ligne := ETAT_ALIMENTATION;
            END_IF;

        ETAT_ALIMENTATION:
            Convoyeur_Alimentation := TRUE;
            IF Capteur_Piece_Poste THEN
                Etat_Ligne := ETAT_TRAITEMENT;
            ELSIF TON_Alimentation.Q THEN
                Defaut_Memorise := TRUE;
                Code_Defaut := DEFAUT_TIMEOUT_ALIM;
                Compteur_Defauts := Compteur_Defauts + 1;
                Etat_Ligne := ETAT_DEFAUT;
            END_IF;

        ETAT_TRAITEMENT:
            Poste_Traitement := TRUE;
            IF TON_Traitement_Max.Q THEN
                Defaut_Memorise := TRUE;
                Code_Defaut := DEFAUT_TIMEOUT_TRMT;
                Compteur_Defauts := Compteur_Defauts + 1;
                Etat_Ligne := ETAT_DEFAUT;
            ELSIF TON_Traitement_Min.Q AND Retour_Traitement_OK THEN
                Etat_Ligne := ETAT_EVACUATION;
            END_IF;

        ETAT_EVACUATION:
            Convoyeur_Evacuation := TRUE;
            IF Capteur_Evacuation_OK THEN
                Compteur_Pieces := Compteur_Pieces + 1;
                Compteur_Cycles := Compteur_Cycles + 1;
                Etat_Ligne := ETAT_PRET;
            ELSIF TON_Evacuation.Q THEN
                Defaut_Memorise := TRUE;
                Code_Defaut := DEFAUT_TIMEOUT_EVAC;
                Compteur_Defauts := Compteur_Defauts + 1;
                Etat_Ligne := ETAT_DEFAUT;
            END_IF;

        ELSE
            (* Toute valeur d'état inconnue est ramenée dans un état sûr. *)
            Etat_Ligne := ETAT_ARRET;
    END_CASE;
END_IF;

(* Publication cohérente des états pour la supervision. *)
Statut_Arret := (Etat_Ligne = ETAT_ARRET);
Statut_Pret := (Etat_Ligne = ETAT_PRET);
Statut_Alimentation := (Etat_Ligne = ETAT_ALIMENTATION);
Statut_Traitement := (Etat_Ligne = ETAT_TRAITEMENT);
Statut_Evacuation := (Etat_Ligne = ETAT_EVACUATION);
Statut_Defaut := Defaut_Memorise;
Statut_Cycle_En_Cours := (Etat_Ligne = ETAT_ALIMENTATION)
    OR (Etat_Ligne = ETAT_TRAITEMENT)
    OR (Etat_Ligne = ETAT_EVACUATION);
Statut_Autorise := Arret_Urgence_Relache AND Securite_Protecteur_OK
    AND (NOT Defaut_Memorise);

END_PROGRAM
