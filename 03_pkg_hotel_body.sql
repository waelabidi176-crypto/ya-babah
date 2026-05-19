-- Corps du package pkg_hotel
CREATE OR REPLACE PACKAGE BODY pkg_hotel AS

  PROCEDURE inscrire_client(
    p_nom     IN VARCHAR2,
    p_prenom  IN VARCHAR2,
    p_email   IN VARCHAR2,
    p_tel     IN VARCHAR2,
    p_id_out  OUT NUMBER
  ) IS
  BEGIN
    SELECT NVL(MAX(id_client), 0) + 1 INTO p_id_out FROM clients;

    INSERT INTO clients (id_client, nom, prenom, email, telephone)
    VALUES (p_id_out, p_nom, p_prenom, LOWER(TRIM(p_email)), p_tel);

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('[OK] Client inscrit - ID : ' || p_id_out);
  EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
      ROLLBACK;
      RAISE_APPLICATION_ERROR(-20010, 'Email déjà utilisé');
  END inscrire_client;


  FUNCTION nb_reservations_client(p_id_client IN NUMBER) RETURN NUMBER IS
    v_nb NUMBER;
  BEGIN
    SELECT COUNT(*)
      INTO v_nb
      FROM reservations
     WHERE id_client = p_id_client
       AND statut = 'EN_COURS';
    RETURN NVL(v_nb, 0);
  END nb_reservations_client;


  FUNCTION calculer_frais_supp(p_id_reservation IN NUMBER) RETURN NUMBER IS
    v_prev      DATE;
    v_reelle    DATE;
    v_statut    VARCHAR2(15);
    v_jours     NUMBER;
  BEGIN
    SELECT date_depart_prevue, date_depart_reelle, statut
      INTO v_prev, v_reelle, v_statut
      FROM reservations
     WHERE id_reservation = p_id_reservation;

    IF v_reelle IS NOT NULL THEN
      v_jours := TRUNC(v_reelle) - TRUNC(v_prev);
    ELSE
      v_jours := TRUNC(SYSDATE) - TRUNC(v_prev);
    END IF;

    IF v_jours < 0 THEN
      v_jours := 0;
    END IF;

    RETURN v_jours * 5;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RETURN 0;
    WHEN TOO_MANY_ROWS THEN
      RAISE_APPLICATION_ERROR(-20011, 'Erreur interne : plusieurs réservations');
  END calculer_frais_supp;


  PROCEDURE reserver_chambre(
    p_id_client   IN NUMBER,
    p_id_chambre  IN NUMBER,
    p_arrivee     IN DATE,
    p_nb_nuits    IN NUMBER DEFAULT 1
  ) IS
    v_statut_client VARCHAR2(10);
    v_dispo         VARCHAR2(3);
    v_nb_actives    NUMBER;
    v_id_res        NUMBER;
    v_depart        DATE;
  BEGIN
    IF p_nb_nuits IS NULL OR p_nb_nuits < 1 THEN
      RAISE_APPLICATION_ERROR(-20012, 'Nombre de nuits invalide');
    END IF;

    BEGIN
      SELECT statut INTO v_statut_client FROM clients WHERE id_client = p_id_client;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20003, 'Client introuvable');
    END;

    IF v_statut_client <> 'ACTIF' THEN
      RAISE_APPLICATION_ERROR(-20002, 'Client non ACTIF');
    END IF;

    v_nb_actives := nb_reservations_client(p_id_client);
    IF v_nb_actives >= 3 THEN
      RAISE_APPLICATION_ERROR(-20005, 'Plus de 3 réservations actives');
    END IF;

    BEGIN
      SELECT disponible INTO v_dispo FROM chambres WHERE id_chambre = p_id_chambre;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20004, 'Chambre introuvable');
    END;

    IF v_dispo <> 'OUI' THEN
      RAISE_APPLICATION_ERROR(-20001, 'Chambre indisponible');
    END IF;

    SELECT NVL(MAX(id_reservation), 0) + 1 INTO v_id_res FROM reservations;
    v_depart := TRUNC(p_arrivee) + p_nb_nuits;

    INSERT INTO reservations (
      id_reservation, id_client, id_chambre,
      date_arrivee, date_depart_prevue, statut
    ) VALUES (
      v_id_res, p_id_client, p_id_chambre,
      TRUNC(p_arrivee), v_depart, 'EN_COURS'
    );

    UPDATE chambres SET disponible = 'NON' WHERE id_chambre = p_id_chambre;

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('[OK] Réservation #' || v_id_res || ' créée, départ prévu le '
      || TO_CHAR(v_depart, 'DD/MM/YYYY'));
  END reserver_chambre;


  PROCEDURE checkout(p_id_reservation IN NUMBER) IS
    v_id_ch NUMBER;
    v_stat  VARCHAR2(15);
    v_frais NUMBER;
  BEGIN
    SELECT id_chambre, statut
      INTO v_id_ch, v_stat
      FROM reservations
     WHERE id_reservation = p_id_reservation;

    IF v_stat = 'TERMINEE' THEN
      RAISE_APPLICATION_ERROR(-20013, 'Réservation déjà terminée');
    END IF;

    UPDATE reservations
       SET date_depart_reelle = TRUNC(SYSDATE),
           statut = 'TERMINEE'
     WHERE id_reservation = p_id_reservation;

    UPDATE chambres SET disponible = 'OUI' WHERE id_chambre = v_id_ch;

    v_frais := calculer_frais_supp(p_id_reservation);

    COMMIT;

    IF v_frais > 0 THEN
      DBMS_OUTPUT.PUT_LINE('[OK] Checkout avec dépassement. Frais supplémentaires : ' || v_frais || ' DT');
    ELSE
      DBMS_OUTPUT.PUT_LINE('[OK] Checkout dans les délais.');
    END IF;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      ROLLBACK;
      RAISE_APPLICATION_ERROR(-20014, 'Réservation introuvable');
  END checkout;


  PROCEDURE lister_reservations_retard IS
    CURSOR c_retard IS
      SELECT r.id_reservation,
             r.id_client,
             c.nom,
             c.prenom,
             r.date_depart_prevue,
             calculer_frais_supp(r.id_reservation) AS frais
        FROM reservations r
        JOIN clients c ON c.id_client = r.id_client
       WHERE r.statut = 'EN_RETARD'
       ORDER BY r.id_reservation;

    v_rec   c_retard%ROWTYPE;
    v_lignes PLS_INTEGER := 0;
  BEGIN
    OPEN c_retard;
    LOOP
      FETCH c_retard INTO v_rec;
      EXIT WHEN c_retard%NOTFOUND;
      v_lignes := v_lignes + 1;
      DBMS_OUTPUT.PUT_LINE(
        'Réservation #' || v_rec.id_reservation || ' | Client ' || v_rec.nom || ' ' || v_rec.prenom
        || ' | Départ prévu ' || TO_CHAR(v_rec.date_depart_prevue, 'DD/MM/YYYY')
        || ' | Frais supp. ' || v_rec.frais || ' DT'
      );
    END LOOP;
    CLOSE c_retard;

    IF v_lignes = 0 THEN
      DBMS_OUTPUT.PUT_LINE('(Aucune réservation en retard avec statut EN_RETARD)');
    END IF;
  END lister_reservations_retard;


  PROCEDURE maj_statuts_retard IS
    TYPE t_nested_ids IS TABLE OF NUMBER;
    v_ids t_nested_ids;
  BEGIN
    SELECT id_reservation
      BULK COLLECT INTO v_ids
      FROM reservations
     WHERE statut = 'EN_COURS'
       AND TRUNC(date_depart_prevue) < TRUNC(SYSDATE);

    IF v_ids.COUNT = 0 THEN
      DBMS_OUTPUT.PUT_LINE('Aucune réservation à passer en EN_RETARD.');
      RETURN;
    END IF;

    FORALL i IN 1 .. v_ids.COUNT
      UPDATE reservations
         SET statut = 'EN_RETARD'
       WHERE id_reservation = v_ids(i);

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Mise à jour en masse : ' || v_ids.COUNT || ' réservation(s) en EN_RETARD.');
  END maj_statuts_retard;

END pkg_hotel;
/
