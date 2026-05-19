-- Installation complète (Oracle 12c ou plus — IDENTITY sur audit_reservations)
-- Exécuter depuis SQL*Plus connecté au schéma cible :
--   sqlplus utilisateur/motdepasse@XE
--   SQL> @c:\Users\wael\Desktop\tpppp\hotel_gestion_plsql\00_install.sql
SET DEFINE OFF;
SET ECHO ON;
SET SERVEROUTPUT ON SIZE UNLIMITED;

@@00_drop_all.sql
@@01_ddl_tables.sql
@@02_pkg_hotel_spec.sql
@@03_pkg_hotel_body.sql
@@04_triggers.sql
@@05_data_test.sql

PROMPT === Installation terminée. Lancer @@06_tests.sql pour les tests. ===
SHOW ERRORS PACKAGE BODY pkg_hotel;
