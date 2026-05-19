-- Données initiales (énoncé)
SET DEFINE OFF;
SET SERVEROUTPUT ON SIZE UNLIMITED;

-- Clients via le package
DECLARE
  v_id NUMBER;
BEGIN
  pkg_hotel.inscrire_client('BEN SALAH', 'Nour',   'nour@hotel.tn',   '21000001', v_id);
  pkg_hotel.inscrire_client('GHARBI',    'Mohamed','med@hotel.tn',    '21000002', v_id);
  pkg_hotel.inscrire_client('LAABIDI',   'Sonia',  'sonia@hotel.tn',  '21000003', v_id);
  pkg_hotel.inscrire_client('ROMDHANE',  'Khaled', 'khaled@hotel.tn', '21000004', v_id);
END;
/

INSERT INTO chambres (id_chambre, numero, type_chambre, prix_nuit, capacite)
VALUES (1, '101', 'SIMPLE', 80, 1);

INSERT INTO chambres (id_chambre, numero, type_chambre, prix_nuit, capacite)
VALUES (2, '202', 'DOUBLE', 130, 2);

INSERT INTO chambres (id_chambre, numero, type_chambre, prix_nuit, capacite)
VALUES (3, '305', 'SUITE', 250, 4);

COMMIT;

PROMPT Données de test insérées (4 clients, 3 chambres).
