-- migrate:up

CREATE SEQUENCE backoffice_serv_fin.secuencia_ordenes_pago;



-- migrate:down
DROP SEQUENCE backoffice_serv_fin.secuencia_ordenes_pago;