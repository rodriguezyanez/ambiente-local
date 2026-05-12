# Ambiente de Desarrollo Docker - SVBO

Ambiente de desarrollo compartido para los microservicios del sistema de liquidación SVBO. Proporciona la infraestructura común que puede ser levantada una sola vez y compartida por todos los microservicios.

## Servicios incluidos

| Servicio     | Puerto | Descripción                          |
|--------------|--------|--------------------------------------|
| PostgreSQL   | 5432   | Base de datos relacional             |
| Kafka        | 9092   | Broker de mensajería                 |
| Kafka UI     | 8090   | Interfaz web para administrar Kafka  |
| dbmate       | -      | Migraciones de base de datos         |

## Inicio rápido

**Windows:**
```cmd
start-local.bat
```

**Linux/Mac:**
```bash
./start-local.sh
```

**O directamente con Docker Compose:**
```bash
docker-compose up -d
```

## Detener el ambiente

**Windows:**
```cmd
stop.bat
```

**Linux/Mac:**
```bash
./stop.sh
```

Los scripts de stop ofrecen tres opciones:
1. Solo detener (datos persisten)
2. Detener y eliminar contenedores (datos persisten)
3. Limpiar todo (elimina contenedores y datos)

## Conexión a servicios

**PostgreSQL:**
- Host: `localhost`
- Puerto: `5432`
- Base de datos: `dev`
- Usuario: `svbo_user`
- Password: `svbo_password`

**Kafka:**
- Bootstrap server: `localhost:9092` (desde el host)
- Bootstrap server: `kafka:29092` (entre contenedores)
- Kafka UI: http://localhost:8090

## Migraciones con dbmate

Las migraciones se encuentran en `db/migrations/`. dbmate las aplica automáticamente al levantar el ambiente.

**Crear una nueva migración:**
```bash
docker-compose run --rm dbmate new nombre_de_la_migracion
```

**Aplicar migraciones manualmente:**
```bash
docker-compose run --rm dbmate up
```

**Ver estado de migraciones:**
```bash
docker-compose run --rm dbmate status
```

**Revertir última migración:**
```bash
docker-compose run --rm dbmate down
```

Los archivos de migración tienen el formato `YYYYMMDDHHMMSS_nombre.sql` y contienen dos secciones:

```sql
-- migrate:up
CREATE TABLE ejemplo (...);

-- migrate:down
DROP TABLE ejemplo;
```

## Tópicos de Kafka

Se crean automáticamente 14 tópicos al iniciar:

**Tópicos principales (3 particiones):**
- `bysf-liqsvbo-notificacion`
- `bysf-liqsvbo-orden-pago`
- `bysf-liqsvbo-preliquidacion`
- `bysf-liqsvbo-resultado-proceso`
- `bysf-liqsvbo-retenciones`
- `bysf-liqsvbo-transfer`
- `bysf-liqsvbo-validacion-op`

**Dead Letter Queues (1 partición):**
- `dlq-bysf-liqsvbo-*` (uno por cada tópico principal)

## Configuración de microservicios

**application.yml:**
```yaml
spring:
  kafka:
    bootstrap-servers: localhost:9092

  datasource:
    url: jdbc:postgresql://localhost:5432/dev
    username: svbo_user
    password: svbo_password
    driver-class-name: org.postgresql.Driver

  jpa:
    properties:
      hibernate:
        default_schema: backoffice_serv_fin
```

## Estructura del directorio

```
docker-env/
├── docker-compose.yml      # Definición de servicios
├── db/
│   └── migrations/         # Archivos de migración dbmate
├── start-local.sh/.bat     # Script para iniciar el ambiente
├── stop.sh/.bat            # Script para detener el ambiente
├── .env.example            # Variables de entorno de ejemplo
└── backup-config/          # Archivos de configuraciones anteriores
```

## Persistencia de datos

| Comando                  | Contenedores  | Datos         |
|--------------------------|---------------|---------------|
| `docker-compose stop`    | Detenidos     | Persisten     |
| `docker-compose down`    | Eliminados    | Persisten     |
| `docker-compose down -v` | Eliminados    | Eliminados    |

## Comandos útiles

```bash
# Ver estado de los servicios
docker-compose ps

# Ver logs
docker-compose logs -f
docker-compose logs -f kafka
docker-compose logs -f postgres

# Conectar a PostgreSQL
docker-compose exec postgres psql -U svbo_user -d dev

# Listar tópicos de Kafka
docker-compose exec kafka kafka-topics --list --bootstrap-server localhost:9092

# Reconstruir solo dbmate (útil al agregar migraciones)
docker-compose up -d dbmate
```
