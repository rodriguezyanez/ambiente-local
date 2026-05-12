-- migrate:up
CREATE OR REPLACE FUNCTION backoffice_serv_fin.actualizar_estado_bloqueo_comercio()
RETURNS TRIGGER AS $$
BEGIN
UPDATE backoffice_serv_fin.comercios_bloqueados
SET
    estado_bloqueo = NEW.estado_bloqueo,
    motivo_bloqueo = NEW.motivo_bloqueo
WHERE rut = NEW.rut;

RETURN NEW;
END;
$$ LANGUAGE plpgsql;

COMMENT ON FUNCTION backoffice_serv_fin.actualizar_estado_bloqueo_comercio() IS 'Función trigger que actualiza automáticamente el estado y motivo de bloqueo actual en la tabla comercios_bloqueados cuando se inserta un nuevo registro en auditoria_bloqueos_comercio.';

CREATE TRIGGER trg_actualizar_estado_bloqueo
    AFTER INSERT ON backoffice_serv_fin.auditoria_bloqueos_comercio
    FOR EACH ROW
    EXECUTE FUNCTION backoffice_serv_fin.actualizar_estado_bloqueo_comercio();

COMMENT ON TRIGGER trg_actualizar_estado_bloqueo ON backoffice_serv_fin.auditoria_bloqueos_comercio IS 'Trigger que se ejecuta después de cada inserción en auditoria_bloqueos_comercio para mantener sincronizado el estado actual en comercios_bloqueados.';


-- migrate:down

DROP TRIGGER IF EXISTS trg_actualizar_estado_bloqueo ON backoffice_serv_fin.auditoria_bloqueos_comercio;

DROP FUNCTION IF EXISTS backoffice_serv_fin.actualizar_estado_bloqueo_comercio();