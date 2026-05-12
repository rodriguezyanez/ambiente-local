-- migrate:up
CREATE INDEX idx_preliq_clearing_streaming
  ON backoffice_serv_fin.pre_liquidacion_comercio
      (codigo_sucursal, fecha_trx, oper_id)
  WHERE id_orden_pago IS NULL
    AND id_proceso IS NULL
    AND (multiservicio = 'False' OR multiservicio IS NULL);
-- migrate:down
DROP INDEX IF EXISTS backoffice_serv_fin.idx_preliq_clearing_streaming;