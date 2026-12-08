DROP ROLE IF EXISTS sc_readonly;
CREATE ROLE sc_readonly LOGIN PASSWORD 'changeme_readonly';


DROP ROLE IF EXISTS sc_app;
CREATE ROLE sc_app LOGIN PASSWORD 'changeme_app';


GRANT USAGE ON SCHEMA service_center TO sc_readonly, sc_app;

GRANT SELECT ON ALL TABLES    IN SCHEMA service_center TO sc_readonly;
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA service_center TO sc_app;


ALTER DEFAULT PRIVILEGES IN SCHEMA service_center
    GRANT SELECT ON TABLES TO sc_readonly;
ALTER DEFAULT PRIVILEGES IN SCHEMA service_center
    GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO sc_app;


GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA service_center TO sc_app;
