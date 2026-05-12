-- migrate:up

CREATE TABLE IF NOT EXISTS backoffice_serv_fin.auditoria_transfer (
    id                      BIGSERIAL       PRIMARY KEY,
    transaction_id          VARCHAR(50)     NOT NULL,
    agreement               VARCHAR(10),
    numero_id_beneficiario  VARCHAR(13),
    nombre_beneficiario     VARCHAR(50),
    email_beneficiario      VARCHAR(60),
    numero_cuenta           VARCHAR(20),
    tipo_cuenta             INT,
    banco_id                VARCHAR(4),
    monto                   DECIMAL(11,2),
    descripcion             VARCHAR(100),
    estado                  VARCHAR(20)     NOT NULL,
    request_itau            TEXT,
    response_itau           TEXT,
    intentos                INT             DEFAULT 0,
    fecha_creacion          TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion     TIMESTAMP
);

COMMENT ON TABLE  backoffice_serv_fin.auditoria_transfer                        IS 'Registro de auditoría de cada transferencia procesada, incluyendo estado, intentos y trazabilidad con el servicio Itaú';

COMMENT ON COLUMN backoffice_serv_fin.auditoria_transfer.id                     IS 'Identificador único autoincremental del registro de auditoría';
COMMENT ON COLUMN backoffice_serv_fin.auditoria_transfer.transaction_id         IS 'Identificador único de la transacción de transferencia';
COMMENT ON COLUMN backoffice_serv_fin.auditoria_transfer.agreement              IS 'Código de convenio asociado a la transferencia';
COMMENT ON COLUMN backoffice_serv_fin.auditoria_transfer.numero_id_beneficiario IS 'Número de identificación del beneficiario (DNI/CUIT/CUIL)';
COMMENT ON COLUMN backoffice_serv_fin.auditoria_transfer.nombre_beneficiario    IS 'Nombre completo del beneficiario de la transferencia';
COMMENT ON COLUMN backoffice_serv_fin.auditoria_transfer.email_beneficiario     IS 'Correo electrónico del beneficiario para notificaciones';
COMMENT ON COLUMN backoffice_serv_fin.auditoria_transfer.numero_cuenta          IS 'Número de cuenta destino del beneficiario';
COMMENT ON COLUMN backoffice_serv_fin.auditoria_transfer.tipo_cuenta            IS 'Tipo de cuenta destino (según codificación del banco)';
COMMENT ON COLUMN backoffice_serv_fin.auditoria_transfer.banco_id               IS 'Código identificador del banco destino';
COMMENT ON COLUMN backoffice_serv_fin.auditoria_transfer.monto                  IS 'Monto de la transferencia con hasta 2 decimales';
COMMENT ON COLUMN backoffice_serv_fin.auditoria_transfer.descripcion            IS 'Descripción o concepto de la transferencia';
COMMENT ON COLUMN backoffice_serv_fin.auditoria_transfer.estado                 IS 'Estado actual de la transferencia (PENDIENTE, ERROR_NEGOCIO, ERROR_TECNICO, EXITOSO)';
COMMENT ON COLUMN backoffice_serv_fin.auditoria_transfer.request_itau           IS 'Payload completo enviado al servicio Itaú';
COMMENT ON COLUMN backoffice_serv_fin.auditoria_transfer.response_itau          IS 'Respuesta completa recibida del servicio Itaú';
COMMENT ON COLUMN backoffice_serv_fin.auditoria_transfer.intentos               IS 'Cantidad de intentos de procesamiento realizados';
COMMENT ON COLUMN backoffice_serv_fin.auditoria_transfer.fecha_creacion         IS 'Fecha y hora de creación del registro';
COMMENT ON COLUMN backoffice_serv_fin.auditoria_transfer.fecha_actualizacion    IS 'Fecha y hora de la última actualización del registro';

-- migrate:down

DROP TABLE IF EXISTS backoffice_serv_fin.auditoria_transfer;
