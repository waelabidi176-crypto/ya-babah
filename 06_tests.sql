-- Tests proposés dans le PDF
SET DEFINE OFF;
SET SERVEROUTPUT ON SIZE UNLIMITED;

PROMPT === Réservations ===
BEGIN
  pkg_hotel.reserver_chambre(1, 1, SYSDATE, 3);
  pkg_hotel.reserver_chambre(2, 2, SYSDATE, 2);
  pkg_hotel.reserver_chambre(3, 3, SYSDATE, 5);
END;
/

PROMPT === Checkout réservation #1 ===
BEGIN
  pkg_hotel.checkout(1);
END;
/

-- Démo retards : avec SYSDATE les départs prévus sont dans le futur ; on recule la résa #2
UPDATE reservations
   SET date_depart_prevue = TRUNC(SYSDATE) - 2
 WHERE id_reservation = 2
   AND statut = 'EN_COURS';
COMMIT;

PROMPT === Mise à jour retards (package) ===
BEGIN
  pkg_hotel.maj_statuts_retard;
END;
/

PROMPT === Liste retards (curseur explicite) ===
BEGIN
  pkg_hotel.lister_reservations_retard;
END;
/

PROMPT === Fonctions (client 2) ===
SELECT pkg_hotel.nb_reservations_client(2) AS reservations_actives,
       pkg_hotel.calculer_frais_supp(2)     AS frais_supplementaires
  FROM dual;

PROMPT === Audit ===
SELECT * FROM audit_reservations ORDER BY date_action DESC, id_audit DESC;

PROMPT === Test email doublon (ORA-20010 attendu) ===
DECLARE
  v_id NUMBER;
BEGIN
  pkg_hotel.inscrire_client('TEST', 'Doublon', 'nour@hotel.tn', '29999999', v_id);
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE(SQLERRM);
END;
/
