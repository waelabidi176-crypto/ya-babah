-- Bloc anonyme : BULK COLLECT dans une collection de records, boucle (total frais), FORALL
-- À exécuter sur un schéma où des réservations EN_COURS sont déjà en retard (après 05 sans 06, ou données adaptées).
SET DEFINE OFF;
SET SERVEROUTPUT ON SIZE UNLIMITED;

DECLARE
  TYPE t_rec_res IS RECORD (
    id_reservation     NUMBER,
    date_depart_prevue DATE
  );
  TYPE t_tab_res IS TABLE OF t_rec_res;
  v_coll   t_tab_res;
  v_total  NUMBER := 0;
  v_jours  NUMBER;
  i        PLS_INTEGER;
BEGIN
  SELECT id_reservation, date_depart_prevue
    BULK COLLECT INTO v_coll
    FROM reservations
   WHERE statut = 'EN_COURS'
     AND TRUNC(date_depart_prevue) < TRUNC(SYSDATE);

  IF v_coll.COUNT = 0 THEN
    DBMS_OUTPUT.PUT_LINE('Aucune ligne pour la démo collections (EN_COURS + date passée).');
    RETURN;
  END IF;

  FOR i IN 1 .. v_coll.COUNT LOOP
    v_jours := TRUNC(SYSDATE) - TRUNC(v_coll(i).date_depart_prevue);
    IF v_jours < 0 THEN
      v_jours := 0;
    END IF;
    v_total := v_total + v_jours * 5;
  END LOOP;

  DBMS_OUTPUT.PUT_LINE('Total frais supplémentaires estimés (collection) : ' || v_total || ' DT');

  FORALL i IN 1 .. v_coll.COUNT
    UPDATE reservations
       SET statut = 'EN_RETARD'
     WHERE id_reservation = v_coll(i).id_reservation;

  COMMIT;
  DBMS_OUTPUT.PUT_LINE('FORALL : ' || v_coll.COUNT || ' ligne(s) passées en EN_RETARD.');
END;
/
