-- Mini-projet Gestion Hôtelière — DDL (sans séquences, sans index, sans vues)
SET DEFINE OFF;

CREATE TABLE clients (
  id_client     NUMBER        PRIMARY KEY,
  nom           VARCHAR2(60)  NOT NULL,
  prenom        VARCHAR2(60)  NOT NULL,
  email         VARCHAR2(120) NOT NULL UNIQUE,
  telephone     VARCHAR2(20),
  date_inscr    DATE          DEFAULT SYSDATE,
  statut        VARCHAR2(10)  DEFAULT 'ACTIF'
                  CONSTRAINT ck_clients_statut CHECK (statut IN ('ACTIF','BLOQUE','VIP'))
);

CREATE TABLE chambres (
  id_chambre    NUMBER        PRIMARY KEY,
  numero        VARCHAR2(10)  NOT NULL UNIQUE,
  type_chambre  VARCHAR2(20)  CONSTRAINT ck_chambres_type
                  CHECK (type_chambre IN ('SIMPLE','DOUBLE','SUITE')),
  prix_nuit     NUMBER(8,2)   NOT NULL CONSTRAINT ck_chambres_prix CHECK (prix_nuit >= 0),
  capacite      NUMBER(2)     DEFAULT 1,
  disponible    VARCHAR2(3)   DEFAULT 'OUI'
                  CONSTRAINT ck_chambres_dispo CHECK (disponible IN ('OUI','NON'))
);

CREATE TABLE reservations (
  id_reservation      NUMBER        PRIMARY KEY,
  id_client           NUMBER        NOT NULL,
  id_chambre          NUMBER        NOT NULL,
  date_arrivee        DATE          NOT NULL,
  date_depart_prevue  DATE          NOT NULL,
  date_depart_reelle  DATE,
  statut              VARCHAR2(15)  DEFAULT 'EN_COURS'
                        CONSTRAINT ck_res_statut CHECK (statut IN ('EN_COURS','TERMINEE','EN_RETARD')),
  CONSTRAINT fk_res_client  FOREIGN KEY (id_client)  REFERENCES clients(id_client),
  CONSTRAINT fk_res_chambre FOREIGN KEY (id_chambre) REFERENCES chambres(id_chambre)
);

CREATE TABLE audit_reservations (
  id_audit        NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  action          VARCHAR2(20),
  id_reservation  NUMBER,
  id_client       NUMBER,
  date_action     DATE DEFAULT SYSDATE,
  utilisateur     VARCHAR2(50) DEFAULT USER
);

PROMPT Tables créées : clients, chambres, reservations, audit_reservations.
