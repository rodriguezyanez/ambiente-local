-- migrate:up
-- =====================================================
-- Insert initial data: estados_flujo
-- =====================================================
INSERT INTO backoffice_serv_fin.estados_flujo (id_estado, modulo, nombre, descripcion) VALUES
   (1, 'productor', 'procesado', 'Productor generó completa de sucursal'),
   (2, 'productor', 'no_procesado', 'Productor no pudo generar Op de sucursal'),
   (3, 'validacion_tarifa', 'validacion ok', 'Trx validadas OK'),
   (4, 'validacion_tarifa', 'bloquear', 'no fue posible validar las trx (mcs datos cliente no responde, errores en sistema)'),
   (5, 'saldo_cliente', 'op_ok', 'Saldos op generados correctamente'),
   (6, 'saldo_cliente', 'op_nok', 'No fue posible generar saldos'),
   (7, 'retencion', 'retencion_ok', 'Comercio no cuenta con retencion'),
   (8, 'retencion', 'retencion_nok', 'comercio se encuentra bloqueado por riesgo'),
   (9, 'compensacion', 'comp_ok', 'se genera compensaciones'),
   (10, 'compensacion', 'comp_nok', 'no se genera compensaciones'),
   (11, 'transfer', 'transfer_ok', 'generacion de transfer correcta'),
   (12, 'transfer', 'transfer_nok', 'no se genero transfer');

-- migrate:down

delete from backoffice_serv_fin.estados_flujo where modulo in ('productor', 'validacion_tarifa', 'saldo_cliente', 'retencion', 'compensacion', 'transfer');