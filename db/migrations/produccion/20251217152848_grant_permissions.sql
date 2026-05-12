-- migrate:up

-- permiso sobre el esquema
GRANT USAGE ON SCHEMA backoffice_serv_fin TO bysf_user;

-- permisos sobre tablas y secuencias existentes
GRANT SELECT, INSERT, UPDATE, DELETE
ON ALL TABLES IN SCHEMA backoffice_serv_fin
TO bysf_user;


-- permisos sobre secuencias existentes
GRANT USAGE, SELECT, UPDATE
ON ALL SEQUENCES IN SCHEMA backoffice_serv_fin
TO bysf_user;


-- permisos por defecto para futuras tablas y secuencias
ALTER DEFAULT PRIVILEGES IN SCHEMA backoffice_serv_fin
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO bysf_user;

ALTER DEFAULT PRIVILEGES IN SCHEMA backoffice_serv_fin
GRANT USAGE, SELECT, UPDATE ON SEQUENCES TO bysf_user;


-- permisos sobre funciones existentes

GRANT EXECUTE
ON ALL FUNCTIONS IN SCHEMA backoffice_serv_fin
TO bysf_user;


ALTER DEFAULT PRIVILEGES IN SCHEMA backoffice_serv_fin
GRANT EXECUTE ON FUNCTIONS TO bysf_user;


-- migrate:down

-- quitar permisos por defecto para futuras tablas y secuencias
ALTER DEFAULT PRIVILEGES IN SCHEMA backoffice_serv_fin
REVOKE SELECT, INSERT, UPDATE, DELETE ON TABLES FROM bysf_user;

ALTER DEFAULT PRIVILEGES IN SCHEMA backoffice_serv_fin
REVOKE USAGE, SELECT, UPDATE ON SEQUENCES FROM bysf_user;


-- quitar permisos sobre funciones existentes

REVOKE USAGE, SELECT, UPDATE
ON ALL SEQUENCES IN SCHEMA backoffice_serv_fin
FROM bysf_user;

-- quitar permisos sobre tablas y secuencias existentes
REVOKE SELECT, INSERT, UPDATE, DELETE
ON ALL TABLES IN SCHEMA backoffice_serv_fin
FROM bysf_user;


-- quitar permiso sobre el esquema
REVOKE USAGE ON SCHEMA backoffice_serv_fin FROM bysf_user;
