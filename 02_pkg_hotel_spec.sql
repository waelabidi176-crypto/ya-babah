-- Spécification du package pkg_hotel
CREATE OR REPLACE PACKAGE pkg_hotel AS

  /* Exceptions personnalisées (codes imposés par l’énoncé) */
  chambre_indisponible EXCEPTION;
  PRAGMA EXCEPTION_INIT(chambre_indisponible, -20001);

  client_bloque EXCEPTION;
  PRAGMA EXCEPTION_INIT(client_bloque, -20002);

  limite_atteinte EXCEPTION;
  PRAGMA EXCEPTION_INIT(limite_atteinte, -20005);

  PROCEDURE inscrire_client(
    p_nom     IN VARCHAR2,
    p_prenom  IN VARCHAR2,
    p_email   IN VARCHAR2,
    p_tel     IN VARCHAR2,
    p_id_out  OUT NUMBER
  );

  PROCEDURE reserver_chambre(
    p_id_client   IN NUMBER,
    p_id_chambre  IN NUMBER,
    p_arrivee     IN DATE,
    p_nb_nuits    IN NUMBER DEFAULT 1
  );

  PROCEDURE checkout(p_id_reservation IN NUMBER);

  PROCEDURE lister_reservations_retard;

  PROCEDURE maj_statuts_retard;

  FUNCTION nb_reservations_client(p_id_client IN NUMBER) RETURN NUMBER;

  FUNCTION calculer_frais_supp(p_id_reservation IN NUMBER) RETURN NUMBER;

END pkg_hotel;
/
