-- migrate:up
ALTER TABLE backoffice_serv_fin.ordenes_de_pago
    ADD COLUMN IF NOT EXISTS id_proceso BIGINT NOT NULL DEFAULT 0,
    ADD COLUMN IF NOT EXISTS monto_total_tarifas_reversa_ventas BIGINT DEFAULT 0,
    ADD COLUMN IF NOT EXISTS monto_total_tarifas_reversa_anulaciones BIGINT DEFAULT 0;
COMMENT ON COLUMN backoffice_serv_fin.ordenes_de_pago.id_proceso IS 'Identificador del proceso asociado a la orden de pago.';
COMMENT ON COLUMN backoffice_serv_fin.ordenes_de_pago.monto_total_tarifas_reversa_ventas IS 'Monto total de tarifas por reversa ventas.';
COMMENT ON COLUMN backoffice_serv_fin.ordenes_de_pago.monto_total_tarifas_reversa_anulaciones IS 'Monto total de tarifas por reversa anulaciones.';
-- migrate:down

ALTER TABLE backoffice_serv_fin.ordenes_de_pago
DROP COLUMN IF EXISTS id_proceso,
    DROP COLUMN IF EXISTS monto_total_tarifas_reversa_ventas,
    DROP COLUMN IF EXISTS monto_total_tarifas_reversa_anulaciones;