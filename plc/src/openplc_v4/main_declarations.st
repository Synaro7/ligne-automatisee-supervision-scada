VAR
    Cmd_Armer              AT %QX0.0 : BOOL;
    Cmd_Demarrer_Cycle     AT %QX0.1 : BOOL;
    Cmd_Arret_Normal       AT %QX0.2 : BOOL;
    Cmd_Acquitter_Defaut   AT %QX0.3 : BOOL;

    Arret_Urgence_Relache  AT %QX1.0 : BOOL;
    Securite_Protecteur_OK AT %QX1.1 : BOOL;
    Capteur_Piece_Poste    AT %QX1.2 : BOOL;
    Retour_Traitement_OK   AT %QX1.3 : BOOL;
    Capteur_Evacuation_OK  AT %QX1.4 : BOOL;

    Convoyeur_Alimentation AT %QX2.0 : BOOL;
    Poste_Traitement       AT %QX2.1 : BOOL;
    Convoyeur_Evacuation   AT %QX2.2 : BOOL;

    Statut_Arret           AT %QX3.0 : BOOL;
    Statut_Pret            AT %QX3.1 : BOOL;
    Statut_Alimentation    AT %QX3.2 : BOOL;
    Statut_Traitement      AT %QX3.3 : BOOL;
    Statut_Evacuation      AT %QX3.4 : BOOL;
    Statut_Defaut          AT %QX3.5 : BOOL;
    Statut_Cycle_En_Cours  AT %QX3.6 : BOOL;
    Statut_Autorise        AT %QX3.7 : BOOL;

    Etat_Ligne             AT %MW0 : INT;
    Code_Defaut            AT %MW1 : INT;
    Compteur_Pieces        AT %MW2 : INT;
    Compteur_Cycles        AT %MW3 : INT;
    Compteur_Defauts       AT %MW4 : INT;

    Defaut_Memorise : BOOL := FALSE;
    TON_Alimentation : TON;
    TON_Traitement_Min : TON;
    TON_Traitement_Max : TON;
    TON_Evacuation : TON;
END_VAR
