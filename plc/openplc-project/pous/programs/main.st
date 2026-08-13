PROGRAM main
  VAR
    Cmd_Armer : BOOL AT %QX0.0;
    Cmd_Demarrer_Cycle : BOOL AT %QX0.1;
    Cmd_Arret_Normal : BOOL AT %QX0.2;
    Cmd_Acquitter_Defaut : BOOL AT %QX0.3;
    Arret_Urgence_Relache : BOOL AT %QX1.0;
    Securite_Protecteur_OK : BOOL AT %QX1.1;
    Capteur_Piece_Poste : BOOL AT %QX1.2;
    Retour_Traitement_OK : BOOL AT %QX1.3;
    Capteur_Evacuation_OK : BOOL AT %QX1.4;
    Convoyeur_Alimentation : BOOL AT %QX2.0;
    Poste_Traitement : BOOL AT %QX2.1;
    Convoyeur_Evacuation : BOOL AT %QX2.2;
    Statut_Arret : BOOL AT %QX3.0;
    Statut_Pret : BOOL AT %QX3.1;
    Statut_Alimentation : BOOL AT %QX3.2;
    Statut_Traitement : BOOL AT %QX3.3;
    Statut_Evacuation : BOOL AT %QX3.4;
    Statut_Defaut : BOOL AT %QX3.5;
    Statut_Cycle_En_Cours : BOOL AT %QX3.6;
    Statut_Autorise : BOOL AT %QX3.7;
    Etat_Ligne : INT AT %MW0;
    Code_Defaut : INT AT %MW1;
    Compteur_Pieces : INT AT %MW2;
    Compteur_Cycles : INT AT %MW3;
    Compteur_Defauts : INT AT %MW4;
    Defaut_Memorise : BOOL := FALSE;
    TON_Alimentation : TON;
    TON_Traitement_Min : TON;
    TON_Traitement_Max : TON;
    TON_Evacuation : TON;
  END_VAR

TON_Alimentation(IN := (Etat_Ligne = 20), PT := T#5s);
TON_Traitement_Min(IN := (Etat_Ligne = 30), PT := T#3s);
TON_Traitement_Max(IN := (Etat_Ligne = 30), PT := T#8s);
TON_Evacuation(IN := (Etat_Ligne = 40), PT := T#5s);

(* Etat sûr par défaut à chaque scan. *)
Convoyeur_Alimentation := FALSE;
Poste_Traitement := FALSE;
Convoyeur_Evacuation := FALSE;

(* Défauts prioritaires : 1=AU, 2=sécurité. *)
IF (NOT Arret_Urgence_Relache) AND (NOT Defaut_Memorise) THEN
    Defaut_Memorise := TRUE;
    Code_Defaut := 1;
    Compteur_Defauts := Compteur_Defauts + 1;
END_IF;

IF Arret_Urgence_Relache AND (NOT Securite_Protecteur_OK)
   AND (NOT Defaut_Memorise) THEN
    Defaut_Memorise := TRUE;
    Code_Defaut := 2;
    Compteur_Defauts := Compteur_Defauts + 1;
END_IF;

IF Defaut_Memorise THEN
    Etat_Ligne := 90;

    IF Cmd_Acquitter_Defaut AND Arret_Urgence_Relache
       AND Securite_Protecteur_OK THEN
        Defaut_Memorise := FALSE;
        Code_Defaut := 0;
        Etat_Ligne := 0;
    END_IF;

ELSIF Cmd_Arret_Normal THEN
    Etat_Ligne := 0;

ELSE
    CASE Etat_Ligne OF
        0:
            IF Cmd_Armer THEN
                Etat_Ligne := 10;
            END_IF;

        10:
            IF Cmd_Demarrer_Cycle THEN
                Etat_Ligne := 20;
            END_IF;

        20:
            Convoyeur_Alimentation := TRUE;
            IF Capteur_Piece_Poste THEN
                Etat_Ligne := 30;
            ELSIF TON_Alimentation.Q THEN
                Defaut_Memorise := TRUE;
                Code_Defaut := 10;
                Compteur_Defauts := Compteur_Defauts + 1;
                Etat_Ligne := 90;
            END_IF;

        30:
            Poste_Traitement := TRUE;
            IF TON_Traitement_Max.Q THEN
                Defaut_Memorise := TRUE;
                Code_Defaut := 11;
                Compteur_Defauts := Compteur_Defauts + 1;
                Etat_Ligne := 90;
            ELSIF TON_Traitement_Min.Q AND Retour_Traitement_OK THEN
                Etat_Ligne := 40;
            END_IF;

        40:
            Convoyeur_Evacuation := TRUE;
            IF Capteur_Evacuation_OK THEN
                Compteur_Pieces := Compteur_Pieces + 1;
                Compteur_Cycles := Compteur_Cycles + 1;
                Etat_Ligne := 10;
            ELSIF TON_Evacuation.Q THEN
                Defaut_Memorise := TRUE;
                Code_Defaut := 12;
                Compteur_Defauts := Compteur_Defauts + 1;
                Etat_Ligne := 90;
            END_IF;

        ELSE
            Etat_Ligne := 0;
    END_CASE;
END_IF;

Statut_Arret := (Etat_Ligne = 0);
Statut_Pret := (Etat_Ligne = 10);
Statut_Alimentation := (Etat_Ligne = 20);
Statut_Traitement := (Etat_Ligne = 30);
Statut_Evacuation := (Etat_Ligne = 40);
Statut_Defaut := Defaut_Memorise;
Statut_Cycle_En_Cours := (Etat_Ligne = 20)
    OR (Etat_Ligne = 30)
    OR (Etat_Ligne = 40);
Statut_Autorise := Arret_Urgence_Relache AND Securite_Protecteur_OK
    AND (NOT Defaut_Memorise);

END_PROGRAM