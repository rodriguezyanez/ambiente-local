-- migrate:up
CREATE SCHEMA IF NOT EXISTS backoffice_serv_fin;

-- migrate:down
DROP SCHEMA backoffice_serv_fin;