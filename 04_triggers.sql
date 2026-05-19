-- Triggers (COMPOUND pour trg_avant : évite ORA-04091 table mutante sur le COUNT)
SET DEFINE OFF;

CREATE OR REPLACE TRIGGER trg_avant_reservation
  FOR INSERT ON reservations
COMPOUND TRIGGER

  BEFORE EACH ROW IS
    v_statut VARCHAR2(10);
    v_dispo  VARCHAR2(3);
    v_cnt    NUMBER;
  BEGIN
    BEGIN
      SELECT statut INTO v_statut FROM clients WHERE id_client = :NEW.id_client;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20003, 'Client introuvable');
    END;

    IF v_statut <> 'ACTIF' THEN
      RAISE_APPLICATION_ERROR(-20002, 'Client non ACTIF');
    END IF;

    SELECT COUNT(*)
      INTO v_cnt
      FROM reservations
     WHERE id_client = :NEW.id_client
       AND statut = 'EN_COURS';

    IF v_cnt >= 3 THEN
      RAISE_APPLICATION_ERROR(-20005, 'Plus de 3 réservations actives');
    END IF;

    BEGIN
      SELECT disponible INTO v_dispo FROM chambres WHERE id_chambre = :NEW.id_chambre;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20004, 'Chambre introuvable');
    END;

    IF v_dispo <> 'OUI' THEN
      RAISE_APPLICATION_ERROR(-20001, 'Chambre indisponible');
    END IF;

  END BEFORE EACH ROW;

END trg_avant_reservation;
/


CREATE OR REPLACE TRIGGER trg_audit_reservations
  AFTER INSERT OR UPDATE ON reservations
  FOR EACH ROW
DECLARE
  v_action VARCHAR2(20);
BEGIN
  IF INSERTING THEN
    v_action := 'RESERVATION';
  ELSE
    IF :NEW.statut = 'TERMINEE' AND NVL(:OLD.statut, 'X') <> 'TERMINEE' THEN
      v_action := 'CHECKOUT';
    ELSIF :NEW.statut = 'EN_RETARD' AND NVL(:OLD.statut, 'X') <> 'EN_RETARD' THEN
      v_action := 'MAJ_RETARD';
    ELSE
      v_action := 'UPDATE';
    END IF;
  END IF;

  INSERT INTO audit_reservations (action, id_reservation, id_client)
  VALUES (v_action, :NEW.id_reservation, :NEW.id_client);
END trg_audit_reservations;
/


CREATE OR REPLACE TRIGGER trg_detection_retard
  AFTER UPDATE OF statut ON reservations
  FOR EACH ROW
  WHEN (NEW.statut = 'EN_RETARD' AND OLD.statut <> 'EN_RETARD')
BEGIN
  DBMS_OUTPUT.PUT_LINE(
    '*** ALERTE : Réservation #' || :NEW.id_reservation || ' passée en EN_RETARD ***'
  );
END trg_detection_retard;
/

PROMPT Triggers créés : trg_avant_reservation, trg_audit_reservations, trg_detection_retard.
