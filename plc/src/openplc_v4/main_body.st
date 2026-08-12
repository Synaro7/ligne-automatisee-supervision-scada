(* Etats : 0=arrêt, 10=prêt, 20=alimentation, 30=traitement,
   40=évacuation, 90=défaut. *)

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
