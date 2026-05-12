-- migrate:up

-- =====================================================
-- Table 1: estados_flujo
-- =====================================================
CREATE TABLE IF NOT EXISTS backoffice_serv_fin.estados_flujo (
    id_estado INT PRIMARY KEY,
    modulo VARCHAR(50) DEFAULT '',
    nombre VARCHAR(50) DEFAULT '',
    descripcion VARCHAR(255) DEFAULT ''
);

COMMENT ON TABLE backoffice_serv_fin.estados_flujo IS 'Almacena los posibles estados (ej: PENDIENTE, OK, ERROR) que puede tener cada componente o módulo dentro del flujo de procesamiento de una orden de pago.';
COMMENT ON COLUMN backoffice_serv_fin.estados_flujo.id_estado IS 'Identificador numérico único para cada estado.';
COMMENT ON COLUMN backoffice_serv_fin.estados_flujo.modulo IS 'Nombre del módulo del sistema al que pertenece el estado (ej: validacion_tarifa).';
COMMENT ON COLUMN backoffice_serv_fin.estados_flujo.nombre IS 'Nombre legible del estado (ej: OK, ERROR_SALDO).';
COMMENT ON COLUMN backoffice_serv_fin.estados_flujo.descripcion IS 'Descripción detallada del significado del estado.';

-- =====================================================
-- Table 2: flujo
-- =====================================================
CREATE TABLE IF NOT EXISTS backoffice_serv_fin.flujo (
    id_orden_pago BIGINT PRIMARY KEY,
    id_proceso BIGINT NOT NULL,
    productor INT NOT NULL,
    validacion_tarifa INT NOT NULL,
    saldo_cliente INT NOT NULL,
    retenciones INT NOT NULL,
    compensacion INT NOT NULL,
    transfer INT NULL DEFAULT 0
);

COMMENT ON TABLE backoffice_serv_fin.flujo IS 'Almacena el estado general del flujo por el que atraviesa una orden de pago. Se inserta un registro al inicio del proceso y se va actualizando para reflejar el avance o detener el flujo si ocurre un error.';
COMMENT ON COLUMN backoffice_serv_fin.flujo.id_orden_pago IS 'Identificador único de la orden de pago, actúa como clave principal.';
COMMENT ON COLUMN backoffice_serv_fin.flujo.id_proceso IS 'Identificador del proceso batch que está ejecutando esta liquidación.';
COMMENT ON COLUMN backoffice_serv_fin.flujo.productor IS 'Estado numérico (id_estado) del paso "productor".';
COMMENT ON COLUMN backoffice_serv_fin.flujo.validacion_tarifa IS 'Estado numérico (id_estado) del paso "validación de tarifa".';
COMMENT ON COLUMN backoffice_serv_fin.flujo.saldo_cliente IS 'Estado numérico (id_estado) del paso "saldo de cliente".';
COMMENT ON COLUMN backoffice_serv_fin.flujo.retenciones IS 'Estado numérico (id_estado) del paso "retenciones".';
COMMENT ON COLUMN backoffice_serv_fin.flujo.compensacion IS 'Estado numérico (id_estado) del paso "compensación".';
COMMENT ON COLUMN backoffice_serv_fin.flujo.transfer IS 'Estado numérico (id_estado) del paso "transferencia".';

CREATE INDEX IF NOT EXISTS idx_flujo_id_proceso ON backoffice_serv_fin.flujo(id_proceso);

-- =====================================================
-- Table 3: ordenes_de_pago
-- =====================================================
CREATE TABLE IF NOT EXISTS backoffice_serv_fin.ordenes_de_pago (
    id BIGSERIAL PRIMARY KEY,
    id_orden_pago BIGINT NOT NULL REFERENCES backoffice_serv_fin.flujo(id_orden_pago),
    id_proceso BIGINT NOT NULL,
    rut_comercio VARCHAR(11) NOT NULL,
    codigo_sucursal BIGINT NOT NULL,
    tipo_comercio VARCHAR(100) DEFAULT '',
    monto_total_ventas BIGINT DEFAULT 0,
    monto_total_anulaciones BIGINT DEFAULT 0,
    monto_total_reversas_venta BIGINT DEFAULT 0,
    monto_total_reversas_anulacion BIGINT DEFAULT 0,
    monto_total_tarifas_ventas BIGINT DEFAULT 0,
    monto_total_tarifas_anulaciones BIGINT DEFAULT 0,
    monto_total_tarifas_reversa_ventas BIGINT DEFAULT 0,
    monto_total_tarifas_reversa_anulaciones BIGINT DEFAULT 0,
    saldo_cliente BIGINT DEFAULT 0,
    monto_total_tarifas_ventas_usd BIGINT DEFAULT 0,
    monto_total_tarifas_anulaciones_usd NUMERIC(18, 2) DEFAULT 0,
    monto_total_interchange_fee_clp BIGINT DEFAULT 0,
    fecha_hora_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    bloqueo BOOLEAN DEFAULT false,
    total_procesadas BIGINT DEFAULT 0,
    total_exitosas BIGINT DEFAULT 0,
    total_fallidas BIGINT DEFAULT 0,
    total_reportados BIGINT DEFAULT 0,
    dinero_total_procesado BIGINT DEFAULT 0,
    dinero_total_exitoso BIGINT DEFAULT 0,
    dinero_total_fallido BIGINT DEFAULT 0,
    dinero_total_reportados BIGINT DEFAULT 0
);

COMMENT ON TABLE backoffice_serv_fin.ordenes_de_pago IS 'Almacena la orden de pago de un comercio y sucursal, consolidando los montos totales y los resultados del procesamiento de sus transacciones.';
COMMENT ON COLUMN backoffice_serv_fin.ordenes_de_pago.id IS 'Identificador único autoincremental de la tabla.';
COMMENT ON COLUMN backoffice_serv_fin.ordenes_de_pago.id_orden_pago IS 'ID de la orden de pago, relacionado con la tabla flujo.';
COMMENT ON COLUMN backoffice_serv_fin.ordenes_de_pago.rut_comercio IS 'RUT del comercio asociado a la orden de pago.';
COMMENT ON COLUMN backoffice_serv_fin.ordenes_de_pago.codigo_sucursal IS 'Código de la sucursal del comercio.';
COMMENT ON COLUMN backoffice_serv_fin.ordenes_de_pago.tipo_comercio IS 'Tipo o categoría del comercio.';
COMMENT ON COLUMN backoffice_serv_fin.ordenes_de_pago.monto_total_ventas IS 'Monto total de ventas.';
COMMENT ON COLUMN backoffice_serv_fin.ordenes_de_pago.monto_total_anulaciones IS 'Monto total de anulaciones.';
COMMENT ON COLUMN backoffice_serv_fin.ordenes_de_pago.monto_total_reversas_venta IS 'Monto total de reversas de ventas.';
COMMENT ON COLUMN backoffice_serv_fin.ordenes_de_pago.monto_total_reversas_anulacion IS 'Monto total de reversas de anulaciones.';
COMMENT ON COLUMN backoffice_serv_fin.ordenes_de_pago.monto_total_tarifas_ventas IS 'Monto total de tarifas por ventas.';
COMMENT ON COLUMN backoffice_serv_fin.ordenes_de_pago.monto_total_tarifas_anulaciones IS 'Monto total de tarifas por anulaciones.';
COMMENT ON COLUMN backoffice_serv_fin.ordenes_de_pago.monto_total_tarifas_reversa_ventas IS 'Monto total de tarifas por reversa ventas.';
COMMENT ON COLUMN backoffice_serv_fin.ordenes_de_pago.monto_total_tarifas_reversa_anulaciones IS 'Monto total de tarifas por reversa anulaciones.';
COMMENT ON COLUMN backoffice_serv_fin.ordenes_de_pago.saldo_cliente IS 'Saldo del cliente.';
COMMENT ON COLUMN backoffice_serv_fin.ordenes_de_pago.monto_total_tarifas_ventas_usd IS 'Monto total de tarifas por ventas en USD.';
COMMENT ON COLUMN backoffice_serv_fin.ordenes_de_pago.monto_total_tarifas_anulaciones_usd IS 'Monto total de tarifas por anulaciones en USD.';
COMMENT ON COLUMN backoffice_serv_fin.ordenes_de_pago.monto_total_interchange_fee_clp IS 'Monto total del Interchange Fee en CLP.';
COMMENT ON COLUMN backoffice_serv_fin.ordenes_de_pago.fecha_hora_creacion IS 'Fecha y hora en que se creó el registro.';
COMMENT ON COLUMN backoffice_serv_fin.ordenes_de_pago.bloqueo IS 'Indica si la orden de pago está bloqueada.';
COMMENT ON COLUMN backoffice_serv_fin.ordenes_de_pago.total_procesadas IS 'Cantidad total de transacciones procesadas.';
COMMENT ON COLUMN backoffice_serv_fin.ordenes_de_pago.total_exitosas IS 'Cantidad de transacciones exitosas.';
COMMENT ON COLUMN backoffice_serv_fin.ordenes_de_pago.total_fallidas IS 'Cantidad de transacciones fallidas.';
COMMENT ON COLUMN backoffice_serv_fin.ordenes_de_pago.total_reportados IS 'Cantidad de transacciones reportadas.';
COMMENT ON COLUMN backoffice_serv_fin.ordenes_de_pago.dinero_total_procesado IS 'Dinero total procesado.';
COMMENT ON COLUMN backoffice_serv_fin.ordenes_de_pago.dinero_total_exitoso IS 'Dinero total exitoso.';
COMMENT ON COLUMN backoffice_serv_fin.ordenes_de_pago.dinero_total_fallido IS 'Dinero total fallido.';
COMMENT ON COLUMN backoffice_serv_fin.ordenes_de_pago.dinero_total_reportados IS 'Dinero total reportado.';

CREATE INDEX IF NOT EXISTS idx_ordenes_pago_id_orden ON backoffice_serv_fin.ordenes_de_pago(id_orden_pago);
CREATE INDEX IF NOT EXISTS idx_ordenes_pago_fecha ON backoffice_serv_fin.ordenes_de_pago(fecha_hora_creacion);

-- =====================================================
-- Table 4: pre_liquidacion_comercio
-- =====================================================
CREATE TABLE IF NOT EXISTS backoffice_serv_fin.pre_liquidacion_comercio (
    oper_id BIGINT PRIMARY KEY,
    codigo_mc BIGINT NOT NULL,
    fecha_trx TIMESTAMP NOT NULL,
    fecha_negocio DATE NULL,
    marca_tarjeta VARCHAR(16) NOT NULL,
    categoria_producto VARCHAR(16) NOT NULL,
    codigo_sucursal BIGINT NOT NULL,
    n_terminal BIGINT NULL DEFAULT 0,
    identificador_emisor BIGINT NULL DEFAULT 0,
    tipo_trx VARCHAR(16) NOT NULL,
    es_reversa SMALLINT DEFAULT 0 NOT NULL,
    multiservicio VARCHAR(32) NULL DEFAULT '',
    servicio VARCHAR(32) NULL DEFAULT '',
    jurisdiccion VARCHAR(32) NULL DEFAULT '',
    unidad_medida VARCHAR(8) DEFAULT 'CLP' NULL,
    tipo_cuota SMALLINT NULL DEFAULT 0,
    numero_cuota INTEGER NULL DEFAULT 0,
    total_cuotas INTEGER NULL DEFAULT 0,
    monto_total_cuotas NUMERIC(18, 2) NULL DEFAULT 0,
    monto_trx NUMERIC(18, 2) NOT NULL,
    monto_propina NUMERIC(18, 2) DEFAULT 0 NOT NULL,
    monto_vuelto NUMERIC(18, 2) DEFAULT 0 NOT NULL,
    monto_fijo_merchant NUMERIC(18, 4) NULL DEFAULT 0,
    monto_variable_merchant NUMERIC(18, 4) NULL DEFAULT 0,
    monto_total_merchant NUMERIC(18, 4) NULL DEFAULT 0,
    pct_monto_fijo_merchant NUMERIC(9, 6) NULL DEFAULT 0,
    pct_monto_variable_merchant NUMERIC(9, 6) NULL DEFAULT 0,
    pct_ti NUMERIC(9, 6) NULL DEFAULT 0,
    pct_costo_marca NUMERIC(9, 6) NULL DEFAULT 0,
    pct_ma NUMERIC(9, 6) NULL DEFAULT 0,
    monto_ti NUMERIC(18, 4) NULL DEFAULT 0,
    monto_costo_marca NUMERIC(18, 4) NULL DEFAULT 0,
    monto_ma NUMERIC(18, 4) NULL DEFAULT 0,
    arn VARCHAR(23) NULL DEFAULT 0,
    codigo_autorizacion_trx VARCHAR(32) NULL DEFAULT 0,
    pan_last4 VARCHAR(4) NULL DEFAULT 0,
    ica VARCHAR(32) NULL DEFAULT 0,
    rut_comercio VARCHAR(12) NULL DEFAULT 0,
    rut_sub_comercio VARCHAR(12) NULL DEFAULT 0,
    id_canal INTEGER NULL DEFAULT 0,
    mcc INTEGER NULL DEFAULT 0,
    bin VARCHAR(8) NULL DEFAULT 0,
    pos_entry_mode VARCHAR(3) NULL DEFAULT 0,
    reimbursement_attribute INTEGER NULL DEFAULT 0,
    moneda_transaccion INTEGER NULL DEFAULT 0,
    status_transaccion VARCHAR(16) NULL DEFAULT 0,
    mvv VARCHAR(64) NULL DEFAULT 0,
    processing_date DATE NOT NULL,
    monto_unidad_medida NUMERIC(18, 6) NULL DEFAULT 0,
    id_proceso BIGINT NULL,
    dolar_dia_trx NUMERIC(18, 6) NULL DEFAULT 0,
    ti_aplicada_dolar NUMERIC(18, 6) NULL DEFAULT 0,
    ti_aplicada_peso NUMERIC(18, 6) NULL DEFAULT 0,
    monto_trx_dolar NUMERIC(18, 6) NULL DEFAULT 0,
    file_date DATE NOT NULL,
    monto_merchant_neto NUMERIC(18, 4) DEFAULT 0 NULL,
    monto_merchant_iva NUMERIC(18, 4) DEFAULT 0 NULL,
    monto_merchant_discount_total NUMERIC(18, 4) DEFAULT 0 NULL,
    id_orden_pago BIGINT NULL REFERENCES backoffice_serv_fin.flujo(id_orden_pago),
    estado_validacion_tarifa BOOLEAN DEFAULT true,
    estado_proceso VARCHAR(50) DEFAULT 'PENDIENTE',
    observacion_validacion TEXT DEFAULT ''
);

COMMENT ON TABLE backoffice_serv_fin.pre_liquidacion_comercio IS 'Almacena las transacciones individuales (provenientes del tablón) que componen las órdenes de pago. Se actualizan durante el proceso y pueden ser marcadas como bloqueadas por el validador de tarifas.';
COMMENT ON COLUMN backoffice_serv_fin.pre_liquidacion_comercio.oper_id IS 'Identificador único de la transacción/operación.';
COMMENT ON COLUMN backoffice_serv_fin.pre_liquidacion_comercio.codigo_mc IS 'Código del comercio.';
COMMENT ON COLUMN backoffice_serv_fin.pre_liquidacion_comercio.fecha_trx IS 'Fecha y hora exacta de la transacción.';
COMMENT ON COLUMN backoffice_serv_fin.pre_liquidacion_comercio.fecha_negocio IS 'Fecha de negocio de la transacción.';
COMMENT ON COLUMN backoffice_serv_fin.pre_liquidacion_comercio.marca_tarjeta IS 'Marca de la tarjeta (ej: VISA, MasterCard).';
COMMENT ON COLUMN backoffice_serv_fin.pre_liquidacion_comercio.categoria_producto IS 'Categoría del producto (ej: Débito, Crédito).';
COMMENT ON COLUMN backoffice_serv_fin.pre_liquidacion_comercio.codigo_sucursal IS 'Código de la sucursal donde se realizó la transacción.';
COMMENT ON COLUMN backoffice_serv_fin.pre_liquidacion_comercio.n_terminal IS 'Número de terminal.';
COMMENT ON COLUMN backoffice_serv_fin.pre_liquidacion_comercio.identificador_emisor IS 'Identificador del emisor.';
COMMENT ON COLUMN backoffice_serv_fin.pre_liquidacion_comercio.tipo_trx IS 'Tipo de transacción (ej: VENTA, ANULACION).';
COMMENT ON COLUMN backoffice_serv_fin.pre_liquidacion_comercio.es_reversa IS 'Indicador si la transacción es una reversa (0: no, 1: sí).';
COMMENT ON COLUMN backoffice_serv_fin.pre_liquidacion_comercio.multiservicio IS 'Identificador de multiservicio.';
COMMENT ON COLUMN backoffice_serv_fin.pre_liquidacion_comercio.servicio IS 'Identificador de servicio.';
COMMENT ON COLUMN backoffice_serv_fin.pre_liquidacion_comercio.jurisdiccion IS 'Jurisdicción asociada a la transacción.';
COMMENT ON COLUMN backoffice_serv_fin.pre_liquidacion_comercio.unidad_medida IS 'Unidad de medida del monto (ej: CLP, USD).';
COMMENT ON COLUMN backoffice_serv_fin.pre_liquidacion_comercio.tipo_cuota IS 'Tipo de cuota (ej: 0: ninguna, 1: normal).';
COMMENT ON COLUMN backoffice_serv_fin.pre_liquidacion_comercio.numero_cuota IS 'Número de la cuota actual.';
COMMENT ON COLUMN backoffice_serv_fin.pre_liquidacion_comercio.total_cuotas IS 'Cantidad total de cuotas.';
COMMENT ON COLUMN backoffice_serv_fin.pre_liquidacion_comercio.monto_total_cuotas IS 'Monto total de las cuotas.';
COMMENT ON COLUMN backoffice_serv_fin.pre_liquidacion_comercio.monto_trx IS 'Monto de la transacción.';
COMMENT ON COLUMN backoffice_serv_fin.pre_liquidacion_comercio.monto_propina IS 'Monto de la propina.';
COMMENT ON COLUMN backoffice_serv_fin.pre_liquidacion_comercio.monto_vuelto IS 'Monto del vuelto.';
COMMENT ON COLUMN backoffice_serv_fin.pre_liquidacion_comercio.monto_fijo_merchant IS 'Monto fijo del merchant.';
COMMENT ON COLUMN backoffice_serv_fin.pre_liquidacion_comercio.monto_variable_merchant IS 'Monto variable del merchant.';
COMMENT ON COLUMN backoffice_serv_fin.pre_liquidacion_comercio.monto_total_merchant IS 'Monto total del merchant.';
COMMENT ON COLUMN backoffice_serv_fin.pre_liquidacion_comercio.pct_monto_fijo_merchant IS 'Porcentaje del monto fijo del merchant.';
COMMENT ON COLUMN backoffice_serv_fin.pre_liquidacion_comercio.pct_monto_variable_merchant IS 'Porcentaje del monto variable del merchant.';
COMMENT ON COLUMN backoffice_serv_fin.pre_liquidacion_comercio.pct_ti IS 'Porcentaje de la tasa de intercambio.';
COMMENT ON COLUMN backoffice_serv_fin.pre_liquidacion_comercio.pct_costo_marca IS 'Porcentaje del costo de marca.';
COMMENT ON COLUMN backoffice_serv_fin.pre_liquidacion_comercio.pct_ma IS 'Porcentaje de la marca de adquirente.';
COMMENT ON COLUMN backoffice_serv_fin.pre_liquidacion_comercio.monto_ti IS 'Monto de la tasa de intercambio.';
COMMENT ON COLUMN backoffice_serv_fin.pre_liquidacion_comercio.monto_costo_marca IS 'Monto del costo de marca.';
COMMENT ON COLUMN backoffice_serv_fin.pre_liquidacion_comercio.monto_ma IS 'Monto de la marca de adquirente.';
COMMENT ON COLUMN backoffice_serv_fin.pre_liquidacion_comercio.arn IS 'ARN (Acquirer Reference Number) de la transacción.';
COMMENT ON COLUMN backoffice_serv_fin.pre_liquidacion_comercio.codigo_autorizacion_trx IS 'Código de autorización de la transacción.';
COMMENT ON COLUMN backoffice_serv_fin.pre_liquidacion_comercio.pan_last4 IS 'Últimos 4 dígitos del PAN (Primary Account Number).';
COMMENT ON COLUMN backoffice_serv_fin.pre_liquidacion_comercio.ica IS 'ICA (Interbank Card Association) de la transacción.';
COMMENT ON COLUMN backoffice_serv_fin.pre_liquidacion_comercio.rut_comercio IS 'RUT del comercio.';
COMMENT ON COLUMN backoffice_serv_fin.pre_liquidacion_comercio.rut_sub_comercio IS 'RUT del sub-comercio.';
COMMENT ON COLUMN backoffice_serv_fin.pre_liquidacion_comercio.id_canal IS 'Identificador del canal.';
COMMENT ON COLUMN backoffice_serv_fin.pre_liquidacion_comercio.mcc IS 'MCC (Merchant Category Code).';
COMMENT ON COLUMN backoffice_serv_fin.pre_liquidacion_comercio.bin IS 'BIN (Bank Identification Number) de la tarjeta.';
COMMENT ON COLUMN backoffice_serv_fin.pre_liquidacion_comercio.pos_entry_mode IS 'Modo de entrada en el POS.';
COMMENT ON COLUMN backoffice_serv_fin.pre_liquidacion_comercio.reimbursement_attribute IS 'Atributo de reembolso.';
COMMENT ON COLUMN backoffice_serv_fin.pre_liquidacion_comercio.moneda_transaccion IS 'Código de la moneda de la transacción.';
COMMENT ON COLUMN backoffice_serv_fin.pre_liquidacion_comercio.status_transaccion IS 'Estado de la transacción.';
COMMENT ON COLUMN backoffice_serv_fin.pre_liquidacion_comercio.mvv IS 'MVV (MasterCard Validation Value).';
COMMENT ON COLUMN backoffice_serv_fin.pre_liquidacion_comercio.processing_date IS 'Fecha de procesamiento.';
COMMENT ON COLUMN backoffice_serv_fin.pre_liquidacion_comercio.monto_unidad_medida IS 'Monto en la unidad de medida.';
COMMENT ON COLUMN backoffice_serv_fin.pre_liquidacion_comercio.id_proceso IS 'ID del proceso asociado.';
COMMENT ON COLUMN backoffice_serv_fin.pre_liquidacion_comercio.dolar_dia_trx IS 'Valor del dólar el día de la transacción.';
COMMENT ON COLUMN backoffice_serv_fin.pre_liquidacion_comercio.ti_aplicada_dolar IS 'Tasa de intercambio aplicada en dólares.';
COMMENT ON COLUMN backoffice_serv_fin.pre_liquidacion_comercio.ti_aplicada_peso IS 'Tasa de intercambio aplicada en pesos.';
COMMENT ON COLUMN backoffice_serv_fin.pre_liquidacion_comercio.monto_trx_dolar IS 'Monto de la transacción en dólares.';
COMMENT ON COLUMN backoffice_serv_fin.pre_liquidacion_comercio.file_date IS 'Fecha del archivo de origen.';
COMMENT ON COLUMN backoffice_serv_fin.pre_liquidacion_comercio.monto_merchant_neto IS 'Monto neto del merchant.';
COMMENT ON COLUMN backoffice_serv_fin.pre_liquidacion_comercio.monto_merchant_iva IS 'Monto de IVA del merchant.';
COMMENT ON COLUMN backoffice_serv_fin.pre_liquidacion_comercio.monto_merchant_discount_total IS 'Descuento total del merchant.';
COMMENT ON COLUMN backoffice_serv_fin.pre_liquidacion_comercio.id_orden_pago IS 'Referencia a la orden de pago asociada.';
COMMENT ON COLUMN backoffice_serv_fin.pre_liquidacion_comercio.estado_validacion_tarifa IS 'Indica si la validación de tarifa para esta transacción fue exitosa.';
COMMENT ON COLUMN backoffice_serv_fin.pre_liquidacion_comercio.estado_proceso IS 'Estado actual del procesamiento de la transacción.';
COMMENT ON COLUMN backoffice_serv_fin.pre_liquidacion_comercio.observacion_validacion IS 'Observaciones adicionales de la validación.';

CREATE INDEX IF NOT EXISTS idx_pre_liquidacion_codigo_mc ON backoffice_serv_fin.pre_liquidacion_comercio(codigo_mc);
CREATE INDEX IF NOT EXISTS idx_pre_liquidacion_orden_pago ON backoffice_serv_fin.pre_liquidacion_comercio(id_orden_pago, file_date);

-- =====================================================
-- Table 5: notificaciones
-- =====================================================
CREATE TABLE IF NOT EXISTS backoffice_serv_fin.notificaciones (
    id BIGSERIAL,
    id_proceso BIGINT NOT NULL,
    codigo_sucursal BIGINT NOT NULL,
    rut_comercio VARCHAR(11) NOT NULL,
    fecha_proceso TIMESTAMP,
    fecha_notificacion TIMESTAMP,
    descripcion_comercio VARCHAR(255) DEFAULT '',
    modulo VARCHAR(100) DEFAULT '',
    componente VARCHAR(100) DEFAULT '',
    total_procesadas BIGINT DEFAULT 0,
    total_exitosas BIGINT DEFAULT 0,
    total_fallidas BIGINT DEFAULT 0,
    total_reportados BIGINT DEFAULT 0,
    dinero_total_procesado BIGINT DEFAULT 0,
    dinero_total_exitoso BIGINT DEFAULT 0,
    dinero_total_fallido BIGINT DEFAULT 0,
    dinero_total_reportados BIGINT DEFAULT 0,
    problemas JSONB,
    id_orden_pago BIGINT DEFAULT 0
);

COMMENT ON TABLE backoffice_serv_fin.notificaciones IS 'Almacena las notificaciones generadas durante el proceso para informar sobre resultados, errores o eventos importantes.';
COMMENT ON COLUMN backoffice_serv_fin.notificaciones.id IS 'Identificador único autoincremental de la notificación.';
COMMENT ON COLUMN backoffice_serv_fin.notificaciones.id_proceso IS 'ID del proceso que generó la notificación.';
COMMENT ON COLUMN backoffice_serv_fin.notificaciones.codigo_sucursal IS 'Código de la sucursal relacionada.';
COMMENT ON COLUMN backoffice_serv_fin.notificaciones.rut_comercio IS 'RUT del comercio relacionado.';
COMMENT ON COLUMN backoffice_serv_fin.notificaciones.fecha_proceso IS 'Fecha y hora en que se procesó el evento que generó la notificación.';
COMMENT ON COLUMN backoffice_serv_fin.notificaciones.fecha_notificacion IS 'Fecha y hora de la notificación.';
COMMENT ON COLUMN backoffice_serv_fin.notificaciones.descripcion_comercio IS 'Descripción de la notificación para el comercio.';
COMMENT ON COLUMN backoffice_serv_fin.notificaciones.modulo IS 'Módulo del sistema que emite la notificación.';
COMMENT ON COLUMN backoffice_serv_fin.notificaciones.componente IS 'Componente específico que emite la notificación.';
COMMENT ON COLUMN backoffice_serv_fin.notificaciones.total_procesadas IS 'Cantidad total de elementos procesados.';
COMMENT ON COLUMN backoffice_serv_fin.notificaciones.total_exitosas IS 'Cantidad total de elementos exitosos.';
COMMENT ON COLUMN backoffice_serv_fin.notificaciones.total_fallidas IS 'Cantidad total de elementos fallidos.';
COMMENT ON COLUMN backoffice_serv_fin.notificaciones.total_reportados IS 'Cantidad total de elementos reportados.';
COMMENT ON COLUMN backoffice_serv_fin.notificaciones.dinero_total_procesado IS 'Dinero total procesado.';
COMMENT ON COLUMN backoffice_serv_fin.notificaciones.dinero_total_exitoso IS 'Dinero total exitoso.';
COMMENT ON COLUMN backoffice_serv_fin.notificaciones.dinero_total_fallido IS 'Dinero total fallido.';
COMMENT ON COLUMN backoffice_serv_fin.notificaciones.dinero_total_reportados IS 'Dinero total reportado.';
COMMENT ON COLUMN backoffice_serv_fin.notificaciones.problemas IS 'Campo flexible (tipo JSON) para almacenar detalles de problemas o errores.';
COMMENT ON COLUMN backoffice_serv_fin.notificaciones.id_orden_pago IS 'ID de la orden de pago asociada a la notificación.';

CREATE INDEX IF NOT EXISTS idx_notificaciones_id_proceso ON backoffice_serv_fin.notificaciones(id_proceso);

-- =====================================================
-- Table 6: auditoria_compensacion_liquidacion
-- =====================================================
CREATE TABLE IF NOT EXISTS backoffice_serv_fin.auditoria_compensacion_liquidacion (
    id BIGSERIAL PRIMARY KEY,
    id_proceso BIGINT NOT NULL,
    id_orden_pago BIGINT NOT NULL REFERENCES backoffice_serv_fin.flujo(id_orden_pago),
    fecha_registro TIMESTAMP,
    saldo_cliente BIGINT DEFAULT 0,
    observacion VARCHAR(500) DEFAULT '',
    empresa VARCHAR(50) DEFAULT '',
    monto_abonado BIGINT DEFAULT 0,
    id_sistema_deudas INT DEFAULT 0,
    estado VARCHAR(50) DEFAULT 'OK',
    json_compensacion JSONB,
    cantidad_reintentos INT DEFAULT 0
);

COMMENT ON TABLE backoffice_serv_fin.auditoria_compensacion_liquidacion IS 'Registra cada movimiento realizado contra el sistema de deuda del cliente, sirviendo como un log de auditoría para la compensación y liquidación.';
COMMENT ON COLUMN backoffice_serv_fin.auditoria_compensacion_liquidacion.id IS 'Identificador único del registro de auditoría.';
COMMENT ON COLUMN backoffice_serv_fin.auditoria_compensacion_liquidacion.id_proceso IS 'ID del proceso que realizó el movimiento.';
COMMENT ON COLUMN backoffice_serv_fin.auditoria_compensacion_liquidacion.id_orden_pago IS 'ID de la orden de pago afectada.';
COMMENT ON COLUMN backoffice_serv_fin.auditoria_compensacion_liquidacion.fecha_registro IS 'Fecha y hora exactas del registro del movimiento.';
COMMENT ON COLUMN backoffice_serv_fin.auditoria_compensacion_liquidacion.saldo_cliente IS 'Saldo del cliente en el momento del registro.';
COMMENT ON COLUMN backoffice_serv_fin.auditoria_compensacion_liquidacion.observacion IS 'Descripción del movimiento o evento auditado.';
COMMENT ON COLUMN backoffice_serv_fin.auditoria_compensacion_liquidacion.empresa IS 'Empresa asociada al movimiento de compensación.';
COMMENT ON COLUMN backoffice_serv_fin.auditoria_compensacion_liquidacion.monto_abonado IS 'Monto total abonado en la compensación.';
COMMENT ON COLUMN backoffice_serv_fin.auditoria_compensacion_liquidacion.id_sistema_deudas IS 'Identificador del sistema de deudas asociado.';
COMMENT ON COLUMN backoffice_serv_fin.auditoria_compensacion_liquidacion.estado IS 'Estado del proceso de compensación: OK (exitoso), Pendiente (fallo, requiere reintento)';
COMMENT ON COLUMN backoffice_serv_fin.auditoria_compensacion_liquidacion.json_compensacion IS 'JSON del request enviado al endpoint de compensación (registrar deuda o abonar deuda)';
COMMENT ON COLUMN backoffice_serv_fin.auditoria_compensacion_liquidacion.cantidad_reintentos IS 'Contador de reintentos del proceso. 0=primer intento exitoso, 1=falló y debe reintentarse';

CREATE INDEX IF NOT EXISTS idx_auditoria_id_orden_pago ON backoffice_serv_fin.auditoria_compensacion_liquidacion(id_orden_pago);
CREATE INDEX IF NOT EXISTS idx_auditoria_fecha_registro ON backoffice_serv_fin.auditoria_compensacion_liquidacion(fecha_registro);

-- =====================================================
-- Table 7: transfer_orden_pago_enriquecida
-- =====================================================
CREATE TABLE IF NOT EXISTS backoffice_serv_fin.transfer_orden_pago_enriquecida
(
    id BIGSERIAL PRIMARY KEY,
    id_orden_pago       BIGINT NOT NULL,
    id_archivo_transfer BIGINT NOT NULL,
    banco_destino       INTEGER NOT NULL,
    numero_cuenta       BIGINT NOT NULL,
    email_destinatario  VARCHAR(120) DEFAULT '',
    saldo               NUMERIC(18,2) DEFAULT 0,
    nombre_titular      VARCHAR(120) DEFAULT '',
    rut_destinatario    VARCHAR(12) DEFAULT '',
    dv_destinatario     VARCHAR(1) DEFAULT '',
    fecha_creacion      DATE,
    cod_medio_pago      VARCHAR(2) DEFAULT '',
    cod_act_econo       VARCHAR(2) DEFAULT '',
    fecha_ingreso       TIMESTAMP WITHOUT TIME ZONE DEFAULT now()
);

COMMENT ON TABLE backoffice_serv_fin.transfer_orden_pago_enriquecida IS 'Almacena la información detallada y enriquecida de las órdenes de pago destinadas a transferencias bancarias, incluyendo datos del destinatario y medios de pago.';
COMMENT ON COLUMN backoffice_serv_fin.transfer_orden_pago_enriquecida.id IS 'Identificador único autoincremental de la tabla.';
COMMENT ON COLUMN backoffice_serv_fin.transfer_orden_pago_enriquecida.id_orden_pago IS 'Identificador de la orden de pago asociada.';
COMMENT ON COLUMN backoffice_serv_fin.transfer_orden_pago_enriquecida.id_archivo_transfer IS 'Identificador del archivo de transferencia generado.';
COMMENT ON COLUMN backoffice_serv_fin.transfer_orden_pago_enriquecida.banco_destino IS 'Código numérico del banco de destino del destinatario.';
COMMENT ON COLUMN backoffice_serv_fin.transfer_orden_pago_enriquecida.numero_cuenta IS 'Número de cuenta bancaria del destinatario.';
COMMENT ON COLUMN backoffice_serv_fin.transfer_orden_pago_enriquecida.email_destinatario IS 'Correo electrónico del destinatario para notificaciones de transferencia.';
COMMENT ON COLUMN backoffice_serv_fin.transfer_orden_pago_enriquecida.saldo IS 'Monto o saldo a transferir en la operación.';
COMMENT ON COLUMN backoffice_serv_fin.transfer_orden_pago_enriquecida.nombre_titular IS 'Nombre completo del titular de la cuenta de destino.';
COMMENT ON COLUMN backoffice_serv_fin.transfer_orden_pago_enriquecida.rut_destinatario IS 'RUT del destinatario (sin guion ni dígito verificador).';
COMMENT ON COLUMN backoffice_serv_fin.transfer_orden_pago_enriquecida.dv_destinatario IS 'Dígito verificador del RUT del destinatario.';
COMMENT ON COLUMN backoffice_serv_fin.transfer_orden_pago_enriquecida.fecha_creacion IS 'Fecha en la que se originó la información para la transferencia.';
COMMENT ON COLUMN backoffice_serv_fin.transfer_orden_pago_enriquecida.cod_medio_pago IS 'Código del medio de pago utilizado para la transferencia.';
COMMENT ON COLUMN backoffice_serv_fin.transfer_orden_pago_enriquecida.cod_act_econo IS 'Código de la actividad económica asociada a la operación.';
COMMENT ON COLUMN backoffice_serv_fin.transfer_orden_pago_enriquecida.fecha_ingreso IS 'Fecha y hora de inserción del registro en esta tabla.';

-- =====================================================
-- Table 8: control_migracion
-- =====================================================
CREATE TABLE IF NOT EXISTS backoffice_serv_fin.control_migracion (
    id             BIGSERIAL PRIMARY KEY,
    proceso        varchar(50) NOT NULL DEFAULT '',
    file_date      varchar(10) NOT NULL DEFAULT '',
    first_oper_id  BIGINT NOT NULL DEFAULT 0,
    last_oper_id   BIGINT NOT NULL DEFAULT 0,
    updated_at     TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

COMMENT ON TABLE backoffice_serv_fin.control_migracion IS 'Tabla de control para gestionar y auditar el avance de los procesos de migración de datos, registrando rangos de operaciones procesadas por fecha.';
COMMENT ON COLUMN backoffice_serv_fin.control_migracion.id IS 'Identificador único autoincremental del registro de control.';
COMMENT ON COLUMN backoffice_serv_fin.control_migracion.proceso IS 'Nombre o identificador del proceso de migración ejecutado.';
COMMENT ON COLUMN backoffice_serv_fin.control_migracion.file_date IS 'Fecha asociada a los archivos o datos procesados (formato YYYY-MM-DD).';
COMMENT ON COLUMN backoffice_serv_fin.control_migracion.first_oper_id IS 'Primer oper_id (ID de operación) incluido en el lote de migración.';
COMMENT ON COLUMN backoffice_serv_fin.control_migracion.last_oper_id IS 'Último oper_id (ID de operación) incluido en el lote de migración.';
COMMENT ON COLUMN backoffice_serv_fin.control_migracion.updated_at IS 'Fecha y hora de la última actualización del registro de control.';

-- =====================================================
-- Table 9: comercios_bloqueados
-- =====================================================
CREATE TABLE IF NOT EXISTS backoffice_serv_fin.comercios_bloqueados (
    id BIGSERIAL PRIMARY KEY,
    rut VARCHAR(12) UNIQUE NOT NULL,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    estado_bloqueo VARCHAR(20) NOT NULL,
    motivo_bloqueo VARCHAR(500) DEFAULT '',
    nombre_fantasia VARCHAR(255) DEFAULT '',
    razon_social VARCHAR(255) DEFAULT '',
    tecnologia VARCHAR(50) DEFAULT ''
);

COMMENT ON TABLE backoffice_serv_fin.comercios_bloqueados IS 'Almacena el estado actual de bloqueo de los comercios. Esta tabla mantiene únicamente el estado más reciente, mientras que el historial completo se encuentra en auditoria_bloqueos_comercio.';
COMMENT ON COLUMN backoffice_serv_fin.comercios_bloqueados.id IS 'Identificador de la tabla principal';
COMMENT ON COLUMN backoffice_serv_fin.comercios_bloqueados.rut IS 'RUT del comercio';
COMMENT ON COLUMN backoffice_serv_fin.comercios_bloqueados.fecha_creacion IS 'Fecha y hora de creación del registro del comercio en el sistema.';
COMMENT ON COLUMN backoffice_serv_fin.comercios_bloqueados.estado_bloqueo IS 'Estado actual del bloqueo (BLOQUEADO/LIBERADO). Se actualiza automáticamente por trigger al insertar en auditoría.';
COMMENT ON COLUMN backoffice_serv_fin.comercios_bloqueados.motivo_bloqueo IS 'Motivo actual del bloqueo o último motivo registrado.';
COMMENT ON COLUMN backoffice_serv_fin.comercios_bloqueados.nombre_fantasia IS 'Nombre comercial o de fantasía del comercio.';
COMMENT ON COLUMN backoffice_serv_fin.comercios_bloqueados.razon_social IS 'Razón social legal del comercio.';
COMMENT ON COLUMN backoffice_serv_fin.comercios_bloqueados.tecnologia IS 'Tecnología utilizada por el comercio (ej: POS, E-COMMERCE, APP).';

CREATE INDEX IF NOT EXISTS idx_comercios_bloqueados_estado ON backoffice_serv_fin.comercios_bloqueados(estado_bloqueo);

-- =====================================================
-- Table 10: auditoria_bloqueos_comercio
-- =====================================================
CREATE TABLE IF NOT EXISTS backoffice_serv_fin.auditoria_bloqueos_comercio (
    id BIGSERIAL PRIMARY KEY,
    rut VARCHAR(12) NOT NULL REFERENCES backoffice_serv_fin.comercios_bloqueados(rut),
    estado_bloqueo VARCHAR(20) NOT NULL,
    motivo_bloqueo VARCHAR(500),
    usuario_id VARCHAR(100),
    usuario_rol VARCHAR(50),
    fecha_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

COMMENT ON TABLE backoffice_serv_fin.auditoria_bloqueos_comercio IS 'Registra el historial completo de todos los cambios de estado de bloqueo de comercios. Cada vez que un comercio es bloqueado o desbloqueado, se inserta un nuevo registro. Un trigger automático actualiza el estado actual en la tabla comercios_bloqueados.';
COMMENT ON COLUMN backoffice_serv_fin.auditoria_bloqueos_comercio.id IS 'Identificador único autoincremental del registro de auditoría.';
COMMENT ON COLUMN backoffice_serv_fin.auditoria_bloqueos_comercio.rut IS 'RUT del comercio relacionado.';
COMMENT ON COLUMN backoffice_serv_fin.auditoria_bloqueos_comercio.estado_bloqueo IS 'Estado del comercio en este momento del historial (BLOQUEADO/LIBERADO).';
COMMENT ON COLUMN backoffice_serv_fin.auditoria_bloqueos_comercio.motivo_bloqueo IS 'Motivo del bloqueo o desbloqueo.';
COMMENT ON COLUMN backoffice_serv_fin.auditoria_bloqueos_comercio.usuario_id IS 'ID o username del usuario que realizó el cambio de estado.';
COMMENT ON COLUMN backoffice_serv_fin.auditoria_bloqueos_comercio.usuario_rol IS 'Rol del usuario que realizó el cambio (ej: ADMIN, SUPERVISOR, OPERADOR).';
COMMENT ON COLUMN backoffice_serv_fin.auditoria_bloqueos_comercio.fecha_registro IS 'Fecha y hora exacta en que se registró este cambio de estado.';

CREATE INDEX IF NOT EXISTS idx_auditoria_bloqueos_rut ON backoffice_serv_fin.auditoria_bloqueos_comercio(rut);
CREATE INDEX IF NOT EXISTS idx_auditoria_bloqueos_fecha ON backoffice_serv_fin.auditoria_bloqueos_comercio(fecha_registro DESC);
CREATE INDEX IF NOT EXISTS idx_auditoria_bloqueos_rut_fecha ON backoffice_serv_fin.auditoria_bloqueos_comercio(rut, fecha_registro DESC);

-- =====================================================
-- Table 11: archivo_transfer
-- =====================================================
CREATE TABLE IF NOT EXISTS backoffice_serv_fin.archivo_transfer
(
    id BIGSERIAL PRIMARY KEY,
    tipo_archivo VARCHAR(30) NOT NULL DEFAULT '',
    nombre_archivo VARCHAR(60) NOT NULL DEFAULT '',
    fecha_generacion TIMESTAMP WITHOUT TIME ZONE DEFAULT now()
);

COMMENT ON TABLE backoffice_serv_fin.archivo_transfer IS 'Metadatos de archivos de transferencia bancaria generados por el módulo de liquidación. Almacena información sobre archivos LBTR (mismo día y día siguiente) y archivos de nómina (Banco Chile y Banco Estado)';
COMMENT ON COLUMN backoffice_serv_fin.archivo_transfer.tipo_archivo IS 'Tipo de archivo de transferencia. Valores posibles: LBTR_D0 (mismo día), LBTR_D1 (día siguiente), NOMINA_CHILE (nómina Banco Chile), NOMINA_ESTADO (nómina Banco Estado)';
COMMENT ON COLUMN backoffice_serv_fin.archivo_transfer.nombre_archivo IS 'Nombre completo del archivo generado incluyendo extensión. El archivo físico se almacena en el bucket S3 configurado';
COMMENT ON COLUMN backoffice_serv_fin.archivo_transfer.fecha_generacion IS 'Timestamp de creación del archivo. Se genera automáticamente al momento de insertar el registro';

-- =====================================================
-- Table 12: tog_mc_calendario
-- =====================================================
CREATE TABLE IF NOT EXISTS backoffice_serv_fin.tlog_mc_calendario (
    id                      BIGSERIAL PRIMARY KEY,
    fecha                   TIMESTAMP WITHOUT TIME ZONE NULL,
    es_feriado              INT4 NULL DEFAULT 0,
    es_ultimo_habil_del_mes INT4 NULL DEFAULT 0,
    uf                      NUMERIC(18, 2) NULL DEFAULT 0,
    id_comuna_bo            VARCHAR(300) DEFAULT '0'::CHARACTER VARYING NOT NULL
);

COMMENT ON TABLE backoffice_serv_fin.tlog_mc_calendario IS 'Tabla de calendario para el control de días feriados, hábiles y valores de UF.';
COMMENT ON COLUMN backoffice_serv_fin.tlog_mc_calendario.id IS 'Identificador único autoincremental.';
COMMENT ON COLUMN backoffice_serv_fin.tlog_mc_calendario.fecha IS 'Fecha del registro.';
COMMENT ON COLUMN backoffice_serv_fin.tlog_mc_calendario.es_feriado IS 'Indicador de día feriado (1: Sí, 0: No).';
COMMENT ON COLUMN backoffice_serv_fin.tlog_mc_calendario.uf IS 'Valor de la Unidad de Fomento para dicha fecha.';


-- ============================================================
-- DDL: Tabla de reglas de validación de tarifa
-- Motor: Aurora PostgreSQL
-- Equivalencia: tabla REGLA_VALIDACION_TARIFA de DynamoDB
--
-- Claves:
--   reglas_tarifa  → partition key original
--   id_regla       → sort key original
--
-- El objeto anidado "reglas" (RuleEntity) se almacena como
-- columnas planas. Los campos duplicados (idRegla, estado)
-- llevan prefijo "regla_" para evitar conflictos.
-- ============================================================
CREATE TABLE IF NOT EXISTS backoffice_serv_fin.regla_validacion_tarifa
(
    reglas_tarifa            VARCHAR(255) NOT NULL,
    id_regla                 BIGINT       NOT NULL,
    estado                   VARCHAR(50) DEFAULT '',

    -- Campos de RuleEntity (objeto anidado "reglas")
    regla_id_regla           BIGINT DEFAULT 0,
    regla_estado             VARCHAR(50) DEFAULT '',
    accion                   VARCHAR(255) NOT NULL,
    clasificacion_regla      VARCHAR(255) DEFAULT '',
    condicion                VARCHAR(500) NOT NULL,
    condiciones_adicionales  TEXT DEFAULT '',
    mensaje_error            VARCHAR(500) DEFAULT '',
    nombre_regla             VARCHAR(255) NOT NULL,
    prioridad                INTEGER      NOT NULL,
    validar_campos           TEXT DEFAULT '',
    valor_esperado_json      TEXT         NOT NULL,

    CONSTRAINT pk_regla_validacion_tarifa
        PRIMARY KEY (reglas_tarifa, id_regla)
);

CREATE INDEX IF NOT EXISTS idx_rvt_reglas_tarifa
    ON backoffice_serv_fin.regla_validacion_tarifa (reglas_tarifa);

CREATE INDEX IF NOT EXISTS idx_rvt_estado
    ON backoffice_serv_fin.regla_validacion_tarifa (estado);

COMMENT ON TABLE  backoffice_serv_fin.regla_validacion_tarifa                         IS 'Reglas de validación de tarifa';
COMMENT ON COLUMN backoffice_serv_fin.regla_validacion_tarifa.reglas_tarifa           IS 'Clasificador de reglas (partition key DynamoDB)';
COMMENT ON COLUMN backoffice_serv_fin.regla_validacion_tarifa.id_regla                IS 'Identificador numérico de la regla (sort key DynamoDB)';
COMMENT ON COLUMN backoffice_serv_fin.regla_validacion_tarifa.estado                  IS 'Estado del registro: activo | inactivo';
COMMENT ON COLUMN backoffice_serv_fin.regla_validacion_tarifa.regla_id_regla          IS 'id_regla dentro del objeto reglas (RuleEntity)';
COMMENT ON COLUMN backoffice_serv_fin.regla_validacion_tarifa.regla_estado            IS 'estado dentro del objeto reglas (RuleEntity)';
COMMENT ON COLUMN backoffice_serv_fin.regla_validacion_tarifa.validar_campos          IS 'JSON con los campos a validar';
COMMENT ON COLUMN backoffice_serv_fin.regla_validacion_tarifa.valor_esperado_json     IS 'JSON con los valores esperados para la validación';
COMMENT ON COLUMN backoffice_serv_fin.regla_validacion_tarifa.condiciones_adicionales IS 'Condiciones adicionales en formato texto o JSON';


-- migrate:down

DROP TABLE IF EXISTS backoffice_serv_fin.auditoria_compensacion_liquidacion;
DROP TABLE IF EXISTS backoffice_serv_fin.notificaciones;
DROP TABLE IF EXISTS backoffice_serv_fin.pre_liquidacion_comercio ;
DROP TABLE IF EXISTS backoffice_serv_fin.ordenes_de_pago ;
DROP TABLE IF EXISTS backoffice_serv_fin.flujo ;
DROP TABLE IF EXISTS backoffice_serv_fin.estados_flujo ;
DROP TABLE IF EXISTS backoffice_serv_fin.transfer_orden_pago_enriquecida;
DROP TABLE IF EXISTS backoffice_serv_fin.control_migracion;
DROP TABLE IF EXISTS backoffice_serv_fin.auditoria_bloqueos_comercio;
DROP TABLE IF EXISTS backoffice_serv_fin.comercios_bloqueados;
DROP TABLE IF EXISTS backoffice_serv_fin.archivo_transfer;
DROP TABLE IF EXISTS backoffice_serv_fin.tlog_mc_calendario;
DROP TABLE IF EXISTS backoffice_serv_fin.regla_validacion_tarifa;