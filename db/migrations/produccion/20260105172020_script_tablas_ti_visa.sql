--migrate:up

-- ==============================================================================
-- Script de Creación de Schema: Programas y Reglas
-- ==============================================================================
-- Descripción: Schema para gestión de programas, tarifas (fees) y reglas de
--              filtrado para el sistema de liquidación.
--
-- Base de Datos: Aurora PostgreSQL
-- Schema: backoffice_serv_fin
--
-- Tablas:
--   - programs: Programas de tarjetas por jurisdicción
--   - program_fees: Tarifas asociadas a cada programa
--   - rule_sets: Conjuntos de reglas por jurisdicción
--   - rules: Reglas de negocio para aplicación de programas
--   - rule_filter_values: Valores permitidos/denegados para cada regla
--
-- Enums:
--   - rule_filter_type: Tipos de filtros (AFS, PID, MCC, etc.)
--   - rule_list_type: Tipo de lista (ALLOW, DENY)
--   - rule_filter_operator: Operador del filtro (IN, RANGE, PRESENT)
-- ==============================================================================

-- ==============================================================================
-- 1. TIPOS ENUM
-- ==============================================================================

-- Tipo: Categorías de filtros disponibles para las reglas
CREATE TYPE backoffice_serv_fin.rule_filter_type AS ENUM (
  'AFS',                  -- Acquiring Financial Institution
  'PID',                  -- Product ID
  'MCC',                  -- Merchant Category Code
  'POS_ENTRY_MODE',       -- Point of Sale Entry Mode
  'RA',                   -- Region/Area
  'B2B',                  -- Business to Business
  'AUTH',                 -- Authorization
  'TRANSACTION_TYPE',     -- Tipo de Transacción
  'MVV'                   -- Match/Verification Value
);

-- Tipo: Estrategia de lista (permitir o denegar)
CREATE TYPE backoffice_serv_fin.rule_list_type AS ENUM ('ALLOW', 'DENY');
CREATE TYPE backoffice_serv_fin.rule_filter_operator AS ENUM ('IN', 'RANGE', 'PRESENT');

-- ==============================================================================
-- 2. TABLA: programs
-- ==============================================================================
-- Descripción: Programas de tarjetas asociados a jurisdicciones específicas.
--              Un programa define las características y tarifas aplicables
--              a un grupo de transacciones.
-- ==============================================================================
CREATE TABLE backoffice_serv_fin.programs (
    program_id VARCHAR(128) PRIMARY KEY,
    jurisdiccion VARCHAR(64) NOT NULL CHECK (jurisdiccion = upper(jurisdiccion)) DEFAULT '',
    programa VARCHAR(255) NOT NULL DEFAULT '',
    slug VARCHAR(255) NOT NULL DEFAULT '',
    updated_at TIMESTAMP NOT NULL
);

-- Índice para búsqueda por jurisdicción
CREATE INDEX idx_programs_jurisdiccion ON backoffice_serv_fin.programs (jurisdiccion);

-- ==============================================================================
-- 3. TABLA: program_fees
-- ==============================================================================
-- Descripción: Tarifas (fees) asociadas a cada programa. Cada tarifa tiene un
--              orden de prioridad y puede tener filtros específicos por producto,
--              región, MCC, etc.
-- ==============================================================================
CREATE TABLE backoffice_serv_fin.program_fees (
    fee_id VARCHAR(128) PRIMARY KEY,
    program_id VARCHAR(128) NOT NULL REFERENCES backoffice_serv_fin.programs(program_id) ON DELETE CASCADE,
    fee_order INT NOT NULL,
    product VARCHAR(255) DEFAULT '',
    fee_descriptor VARCHAR(64) DEFAULT '',
    fee_rate NUMERIC(12,8) DEFAULT 0,
    afs JSONB,
    pid JSONB,
    regions JSONB,
    b2b_program_id VARCHAR(128) DEFAULT '',
    fee_program VARCHAR(128) DEFAULT '',
    merchant_segment VARCHAR(128) DEFAULT '',
    mccs JSONB,
    fpi VARCHAR(64) DEFAULT ''
);

-- Índices para optimización de consultas
CREATE INDEX idx_fees_program ON backoffice_serv_fin.program_fees (program_id);
CREATE INDEX idx_fees_program_order ON backoffice_serv_fin.program_fees (program_id, fee_order);

-- ==============================================================================
-- 4. TABLA: rule_sets
-- ==============================================================================
-- Descripción: Conjuntos de reglas por jurisdicción. Cada jurisdicción tiene
--              un único rule_set que agrupa todas sus reglas.
-- ==============================================================================
CREATE TABLE backoffice_serv_fin.rule_sets (
    rule_set_id VARCHAR(128) PRIMARY KEY,
    jurisdiccion VARCHAR(64) NOT NULL UNIQUE CHECK (jurisdiccion = upper(jurisdiccion)) DEFAULT '',
    created_at TIMESTAMP NOT NULL,
    updated_at TIMESTAMP NOT NULL
);

-- ==============================================================================
-- 5. TABLA: rules
-- ==============================================================================
-- Descripción: Reglas de negocio que determinan qué programa aplicar según
--              filtros específicos. Cada regla tiene un orden de evaluación.
-- ==============================================================================
CREATE TABLE backoffice_serv_fin.rules (
    rule_id VARCHAR(128) PRIMARY KEY,
    rule_set_id VARCHAR(128) NOT NULL REFERENCES backoffice_serv_fin.rule_sets(rule_set_id) ON DELETE CASCADE,
    program_id VARCHAR(128) NOT NULL REFERENCES backoffice_serv_fin.programs(program_id),
    estado BOOLEAN NOT NULL,
    rule_order INT NOT NULL,
    created_at TIMESTAMP NOT NULL,
    updated_at TIMESTAMP NOT NULL
);

-- Índices para optimización de consultas
CREATE INDEX idx_rules_rule_set ON backoffice_serv_fin.rules (rule_set_id);
CREATE INDEX idx_rules_program ON backoffice_serv_fin.rules (program_id);
CREATE INDEX idx_rules_rule_set_program ON backoffice_serv_fin.rules (rule_set_id, program_id);

-- ==============================================================================
-- 6. TABLA: rule_filter_values
-- ==============================================================================
-- Descripción: Valores específicos permitidos o denegados para cada filtro
--              de cada regla. Soporta valores y validaciones de presencia:
--              - value_text: Para valores de texto (ej: MCC "5411")
--              - value_from/value_to: Para rangos numéricos (ej: POS 1-10)
--              - operator = PRESENT: Marca que el filtro debe existir
-- ==============================================================================
CREATE TABLE backoffice_serv_fin.rule_filter_values (
    id BIGSERIAL PRIMARY KEY,
    rule_id VARCHAR(128) NOT NULL REFERENCES backoffice_serv_fin.rules(rule_id) ON DELETE CASCADE,
    filter_type backoffice_serv_fin.rule_filter_type NOT NULL,
    list_type backoffice_serv_fin.rule_list_type NOT NULL DEFAULT 'ALLOW',
    operator backoffice_serv_fin.rule_filter_operator NOT NULL DEFAULT 'IN',
    value_text VARCHAR(32) DEFAULT '',
    value_from INT DEFAULT 0,
    value_to INT DEFAULT 0,
    -- Constraint: Solo puede tener value_text O (value_from + value_to), no ambos
    CHECK (
        (operator = 'PRESENT' AND value_text IS NULL AND value_from IS NULL AND value_to IS NULL)
            OR (
                operator <> 'PRESENT'
                AND (
                    (value_text IS NOT NULL AND value_from IS NULL AND value_to IS NULL)
                        OR (value_text IS NULL AND value_from IS NOT NULL AND value_to IS NOT NULL)
                )
            )
        )
);

-- Índice único para evitar duplicados (considera NULL como valores distintos)
CREATE UNIQUE INDEX uq_rule_filter_values ON backoffice_serv_fin.rule_filter_values
    (rule_id, filter_type, list_type, operator, value_text, value_from, value_to);

-- Índices para optimización de consultas
CREATE INDEX idx_rule_filter_values_rule ON backoffice_serv_fin.rule_filter_values (rule_id, filter_type);
CREATE INDEX idx_rule_filter_values_lookup ON backoffice_serv_fin.rule_filter_values (filter_type, list_type, value_text);
CREATE INDEX idx_rule_filter_values_range ON backoffice_serv_fin.rule_filter_values (filter_type, list_type, value_from, value_to);

-- ==============================================================================
-- COMENTARIOS EN TABLAS Y COLUMNAS
-- ==============================================================================

COMMENT ON TABLE backoffice_serv_fin.programs IS 'Programas de tarjetas asociados a jurisdicciones';
COMMENT ON TABLE backoffice_serv_fin.program_fees IS 'Tarifas (fees) configuradas por programa con orden de prioridad';
COMMENT ON TABLE backoffice_serv_fin.rule_sets IS 'Conjuntos de reglas agrupados por jurisdicción';
COMMENT ON TABLE backoffice_serv_fin.rules IS 'Reglas de negocio para determinar qué programa aplicar';
COMMENT ON TABLE backoffice_serv_fin.rule_filter_values IS 'Valores específicos permitidos/denegados para cada filtro de regla';

COMMENT ON COLUMN backoffice_serv_fin.programs.jurisdiccion IS 'Código de jurisdicción en MAYÚSCULAS (ej: VISA_USA, MC_EUROPE)';
COMMENT ON COLUMN backoffice_serv_fin.programs.slug IS 'Identificador amigable para URLs';
COMMENT ON COLUMN backoffice_serv_fin.program_fees.fee_order IS 'Orden de prioridad para aplicación de tarifas (menor = mayor prioridad)';
COMMENT ON COLUMN backoffice_serv_fin.program_fees.fee_rate IS 'Tasa de tarifa con precisión de 8 decimales';
COMMENT ON COLUMN backoffice_serv_fin.rules.estado IS 'Estado de la regla: true = activa, false = inactiva';
COMMENT ON COLUMN backoffice_serv_fin.rules.rule_order IS 'Orden de evaluación de reglas (menor = mayor prioridad)';
COMMENT ON COLUMN backoffice_serv_fin.rule_filter_values.list_type IS 'Estrategia: ALLOW = lista blanca, DENY = lista negra';
COMMENT ON COLUMN backoffice_serv_fin.rule_filter_values.value_text IS 'Valor de texto para filtros (ej: MCC, AFS)';
COMMENT ON COLUMN backoffice_serv_fin.rule_filter_values.value_from IS 'Inicio de rango para filtros numéricos';
COMMENT ON COLUMN backoffice_serv_fin.rule_filter_values.value_to IS 'Fin de rango para filtros numéricos';

-- ==============================================================================
-- FIN DEL SCRIPT
-- ==============================================================================

--migrate:down

-- 1. Eliminar tablas (en orden inverso a la creación)
DROP TABLE IF EXISTS backoffice_serv_fin.rule_filter_values;
DROP TABLE IF EXISTS backoffice_serv_fin.rules;
DROP TABLE IF EXISTS backoffice_serv_fin.rule_sets;
DROP TABLE IF EXISTS backoffice_serv_fin.program_fees;
DROP TABLE IF EXISTS backoffice_serv_fin.programs;

-- 2. Eliminar tipos ENUM
DROP TYPE IF EXISTS backoffice_serv_fin.rule_filter_operator;
DROP TYPE IF EXISTS backoffice_serv_fin.rule_list_type;
DROP TYPE IF EXISTS backoffice_serv_fin.rule_filter_type;
