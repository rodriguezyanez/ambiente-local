# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Purpose

This repository provides a **shared Docker development environment** for the SVBO (Sistema de Ventas con Banda Operacional) liquidation microservices ecosystem. It is independent and reusable, providing common infrastructure (Kafka, PostgreSQL, DynamoDB) that can be started once and shared by multiple microservices simultaneously.

## Environment Overview

**Technology Stack:**
- Apache Kafka 7.5.0 (Confluent Platform)
- Apache Zookeeper 2181
- PostgreSQL 16 (Aurora-compatible)
- LocalStack 3.0 (AWS services emulator: DynamoDB, Redshift, Lambda)
- Kafka UI (provectuslabs)

**Available Environments:**
- **Local/Development** (`docker-compose.yml`): Uses `desa-` prefix for DynamoDB tables
- **QA** (`docker-compose.qa.yml`): Uses `qa-` prefix for DynamoDB tables

## Essential Commands

### Starting Environments

**Local/Development:**
```bash
# Using helper scripts (recommended)
./start-local.sh          # Linux/Mac
start-local.bat           # Windows

# Or using docker-compose directly
docker-compose up -d
```

**QA:**
```bash
# Using helper scripts
./start-qa.sh             # Linux/Mac
start-qa.bat              # Windows

# Or using docker-compose directly
docker-compose -f docker-compose.qa.yml up -d
```

### Stopping Environments

```bash
# Stop services (keeps data)
docker-compose stop

# Stop and remove containers (keeps volumes/data)
docker-compose down

# DESTRUCTIVE: Stop and remove all data
docker-compose down -v
```

**Important:** `docker-compose down` preserves data in Kafka topics and DynamoDB tables. Only `docker-compose down -v` deletes data.

### Data Management

**Clean data interactively:**
```bash
./clean-data.sh           # Linux/Mac
clean-data.bat            # Windows
```

The clean-data script provides:
- Confirmation prompts before deletion
- Selective environment cleanup (Local, QA, or both)
- Selective service cleanup (Kafka, DynamoDB, or both)

**Manual volume cleanup (Local):**
```bash
docker volume rm docker-env_svbo-local-kafka-data
docker volume rm docker-env_svbo-local-zookeeper-data
docker volume rm docker-env_svbo-local-localstack-data
```

**Manual volume cleanup (QA):**
```bash
docker volume rm docker-env_svbo-qa-kafka-data
docker volume rm docker-env_svbo-qa-zookeeper-data
docker volume rm docker-env_svbo-qa-localstack-data
```

### Verification Commands

**Check service status:**
```bash
docker-compose ps
```

**View logs:**
```bash
# All services
docker-compose logs -f

# Specific service
docker-compose logs -f kafka
docker-compose logs --tail=100 localstack
```

**Verify Kafka topics:**
```bash
docker-compose exec kafka kafka-topics --list --bootstrap-server localhost:9092
```

**Verify DynamoDB tables (Local):**
```bash
# List all tables
docker-compose exec localstack awslocal dynamodb list-tables

# Count records in liquidacion-klap
docker-compose exec localstack awslocal dynamodb scan \
  --table-name desa-bysf-liqsvbo-liquidacion-klap \
  --select COUNT

# View sample records
docker-compose exec localstack awslocal dynamodb scan \
  --table-name desa-bysf-liqsvbo-liquidacion-klap \
  --limit 5
```

**Verify DynamoDB tables (QA):**
```bash
# List all tables
docker-compose -f docker-compose.qa.yml exec localstack awslocal dynamodb list-tables

# Count records
docker-compose -f docker-compose.qa.yml exec localstack awslocal dynamodb scan \
  --table-name qa-bysf-liqsvbo-liquidacion-klap \
  --select COUNT
```

## Architecture

### Service Endpoints

- **Kafka Broker**: `localhost:9092` (external), `kafka:29092` (internal)
- **Kafka UI**: http://localhost:8090
- **LocalStack (DynamoDB)**: http://localhost:4566
- **PostgreSQL**: `localhost:5432` (user: svbo_user, database: dev)
- **Zookeeper**: `localhost:2181`
- **AWS Region**: `us-east-2`

### Docker Services

**zookeeper** (port 2181)
- Kafka coordinator
- Health check on port 2181
- Data persisted in volume: `svbo-{env}-zookeeper-data`

**kafka** (ports 9092, 29092)
- Message broker
- Port 9092: Host connections (Spring Boot applications)
- Port 29092: Internal container connections
- Auto-create topics enabled
- Log retention: 168 hours (7 days)
- Data persisted in volume: `svbo-{env}-kafka-data`

**kafka-ui** (port 8090)
- Web interface for Kafka administration
- View topics, messages, consumer groups, offsets

**localstack** (port 4566)
- AWS services emulator (DynamoDB, Redshift, Lambda)
- Persistence enabled
- Lambda executor: Docker
- Data persisted in volume: `svbo-{env}-localstack-data`

**kafka-init**
- One-time initialization container
- Creates all required Kafka topics
- Runs automatically on first startup

**dynamodb-init**
- One-time initialization container
- Creates all DynamoDB tables
- Inserts test data (10 records in liquidacion-klap)
- Runs automatically on first startup

**postgres** (port 5432)
- PostgreSQL 16 (compatible with Aurora PostgreSQL)
- Database: `dev` (both Local and QA environments)
- User: `svbo_user`
- Auto-initialization with Aurora-compatible schemas
- Data persisted in volume: `svbo-{env}-postgres-data`
- Local schema: `backoffice_serv_fin`
- QA schema: `dev_backoffice_serv_fin` (with `backoffice_serv_fin` alias)

### Kafka Topics

All topics use the same names across environments (no prefix).

**Main Topics (3 partitions each):**
- `bysf-liqsvbo-notificacion`
- `bysf-liqsvbo-orden-pago`
- `bysf-liqsvbo-preliquidacion`
- `bysf-liqsvbo-resultado-proceso`
- `bysf-liqsvbo-retenciones`
- `bysf-liqsvbo-transfer`
- `bysf-liqsvbo-validacion-op`

**Dead Letter Queues (1 partition each):**
- `dlq-bysf-liqsvbo-notificacion`
- `dlq-bysf-liqsvbo-orden-pago`
- `dlq-bysf-liqsvbo-preliquidacion`
- `dlq-bysf-liqsvbo-resultado-proceso`
- `dlq-bysf-liqsvbo-retenciones`
- `dlq-bysf-liqsvbo-transfer`
- `dlq-bysf-liqsvbo-validacion-op`

**Total:** 14 topics (7 main + 7 DLQs)

### DynamoDB Tables

Tables are prefixed by environment:
- **Local/Development**: `desa-bysf-liqsvbo-*`
- **QA**: `qa-bysf-liqsvbo-*`

**1. liquidacion-klap**
- PK: `id_proceso` (String)
- SK: `sucursal` (Number)
- Billing: PAY_PER_REQUEST

**2. regla-validacion-tarifa**
- PK: `reglas_tarifa` (String)
- SK: `id_regla` (Number)
- GSI: `estado_index` (PK: `estado`)
- Billing: PAY_PER_REQUEST

**3. transfer**
- PK: `id_proceso` (String)
- SK: `rut_comercio` (String)
- GSI: `rut_comercio_index` (PK: `rut_comercio`)
- Billing: PAY_PER_REQUEST

**4. notificaciones**
- PK: `id_proceso` (String)
- SK: `rut_sucursal` (String)
- GSI: `fecha_proceso_index` (PK: `fecha_proceso`, SK: `id_proceso`)
- Billing: PAY_PER_REQUEST

**5. comercios-bloqueados**
- PK: `rut_comercio` (String)
- SK: `estado_bloqueo` (String)
- Billing: PROVISIONED (ReadCapacityUnits=5, WriteCapacityUnits=5)

## Redshift Clusters

Redshift clusters are automatically created for data warehousing replication. The initialization includes schema creation, table definitions, and test data insertion.

**Local/Development Cluster:**
- Cluster ID: `desa-bysf-liqsvbo-redshift-cluster`
- Database: `dev`
- Schema: `dev_backoffice_serv_fin`
- Username: `admin`
- Password: `Admin123!`
- Node Type: `dc2.large`
- Port: `5439`

**QA Cluster:**
- Cluster ID: `qa-bysf-liqsvbo-redshift-cluster`
- Database: `dev`
- Schema: `dev_backoffice_serv_fin`
- Username: `admin`
- Password: `Admin123!`
- Node Type: `dc2.large`
- Port: `5439`

**Redshift Tables:**

All tables are created in the `dev_backoffice_serv_fin` schema and automatically initialized on first startup.

1. **estados_flujo**
   - Primary Key: `id_estado` (INT)
   - Catalog table for workflow states
   - Fields: modulo, nombre, descripcion
   - Initial data: 12 predefined workflow states automatically inserted

2. **flujo**
   - Primary Key: `id_orden_pago` (BIGINT)
   - Workflow tracking for payment orders
   - Fields: id_proceso, productor, validacion_tarifa, saldo_cliente, retenciones, compensacion, transfer
   - Distribution: DISTKEY(id_orden_pago), SORTKEY(id_orden_pago)

3. **ordenes_de_pago**
   - Primary Key: `id` (BIGINT IDENTITY)
   - Foreign Key: `id_orden_pago` references `flujo(id_orden_pago)`
   - Payment order details with merchant and transaction totals
   - Fields: rut_comercio, codigo_sucursal, tipo_comercio, montos (ventas, anulaciones, reversas, tarifas), bloqueo, estadísticas
   - Distribution: DISTKEY(id_orden_pago), SORTKEY(id_orden_pago)

4. **pre_liquidacion_comercio**
   - Primary Key: `oper_id` (BIGINT)
   - Foreign Key: `id_orden_pago` references `flujo(id_orden_pago)`
   - Transaction pre-settlement data
   - Fields: Transaction data including amounts, fees, merchant info, processing dates, validation states
   - Distribution: DISTKEY(codigo_mc), COMPOUND SORTKEY(id_orden_pago, file_date)

5. **notificaciones**
   - Auto-increment ID: `id` (BIGINT IDENTITY)
   - Notification tracking for processes
   - Fields: id_proceso, codigo_sucursal, rut_comercio, fechas, estadísticas, problemas (SUPER type)
   - Sort: SORTKEY(id_proceso)

6. **auditoria_compensacion_liquidacion**
   - Primary Key: `id` (BIGINT IDENTITY)
   - Audit trail for settlement compensation
   - Fields: id_proceso, id_orden_pago, fecha_registro, saldos, deudas, abonos, observacion
   - Distribution: DISTKEY(id_orden_pago), SORTKEY(id_orden_pago)

7. **secuencia_ordenes_pago**
   - Auto-increment ID: `id` (BIGINT IDENTITY)
   - Sequence tracking for payment order generation
   - Fields: id_proceso, inicio, fin, fecha_proceso

**Redshift Commands:**

```bash
# List clusters
aws redshift describe-clusters --endpoint-url http://localhost:4566 --region us-east-2

# List all tables (Local)
aws redshift-data execute-statement \
  --endpoint-url http://localhost:4566 \
  --cluster-identifier desa-bysf-liqsvbo-redshift-cluster \
  --database dev \
  --db-user admin \
  --sql "SELECT tablename FROM pg_tables WHERE schemaname = 'dev_backoffice_serv_fin'"

# View workflow states
aws redshift-data execute-statement \
  --endpoint-url http://localhost:4566 \
  --cluster-identifier desa-bysf-liqsvbo-redshift-cluster \
  --database dev \
  --db-user admin \
  --sql "SELECT * FROM dev_backoffice_serv_fin.estados_flujo"

# Count records in all tables
aws redshift-data execute-statement \
  --endpoint-url http://localhost:4566 \
  --cluster-identifier desa-bysf-liqsvbo-redshift-cluster \
  --database dev \
  --db-user admin \
  --sql "SELECT 'estados_flujo' as tabla, COUNT(*) FROM dev_backoffice_serv_fin.estados_flujo
         UNION ALL SELECT 'flujo', COUNT(*) FROM dev_backoffice_serv_fin.flujo
         UNION ALL SELECT 'ordenes_de_pago', COUNT(*) FROM dev_backoffice_serv_fin.ordenes_de_pago
         UNION ALL SELECT 'pre_liquidacion_comercio', COUNT(*) FROM dev_backoffice_serv_fin.pre_liquidacion_comercio"

# Query payment orders with workflow
aws redshift-data execute-statement \
  --endpoint-url http://localhost:4566 \
  --cluster-identifier desa-bysf-liqsvbo-redshift-cluster \
  --database dev \
  --db-user admin \
  --sql "SELECT o.*, f.* FROM dev_backoffice_serv_fin.ordenes_de_pago o
         LEFT JOIN dev_backoffice_serv_fin.flujo f ON o.id_orden_pago = f.id_orden_pago
         LIMIT 10"

# Re-initialize Redshift manually (recreates all tables)
./init-redshift.sh         # Local
./init-redshift-qa.sh      # QA
```

## Lambda Functions

LocalStack supports AWS Lambda for serverless function deployment.

**Lambda Structure:**
```
lambda-functions/
├── README.md              # Complete documentation
├── example-function/      # Example function
│   ├── lambda_function.py # Python code
│   ├── requirements.txt   # Dependencies
│   ├── deploy.sh         # Local deployment
│   └── deploy-qa.sh      # QA deployment
└── [your-functions]/     # Custom functions
```

**Deploy Lambda Function:**

```bash
cd lambda-functions/example-function

# Deploy to Local
./deploy.sh

# Deploy to QA
./deploy-qa.sh
```

**Lambda Commands:**

```bash
# List functions
aws lambda list-functions --endpoint-url http://localhost:4566 --region us-east-2

# Invoke function
aws lambda invoke \
  --endpoint-url http://localhost:4566 \
  --region us-east-2 \
  --function-name desa-bysf-liqsvbo-example-function \
  --payload '{"test":"data"}' \
  response.json

# View response
cat response.json

# Update function code
aws lambda update-function-code \
  --endpoint-url http://localhost:4566 \
  --region us-east-2 \
  --function-name desa-bysf-liqsvbo-example-function \
  --zip-file fileb://package.zip

# Delete function
aws lambda delete-function \
  --endpoint-url http://localhost:4566 \
  --region us-east-2 \
  --function-name desa-bysf-liqsvbo-example-function
```

**Lambda Runtime:** Python 3.11 (also supports Node.js, Java, Go, .NET, Ruby)

**IAM Role for LocalStack:** Use dummy role `arn:aws:iam::000000000000:role/lambda-role`

## PostgreSQL (Aurora-Compatible)

The environment includes a PostgreSQL 16 service that is fully compatible with Aurora PostgreSQL. The database is automatically initialized with schemas and tables on first startup.

**Database Configuration:**
- Database Name: `dev` (both Local and QA)
- User: `svbo_user`
- Password: `svbo_password`
- Port: `5432`

**Schemas:**
- **Local Environment**: `backoffice_serv_fin`
- **QA Environment**: `dev_backoffice_serv_fin` (with alias `backoffice_serv_fin`)
- **Production**: `prod_backoffice_serv_fin` (with alias `backoffice_serv_fin`)

**Tables Created Automatically:**
1. `estados_flujo` - Workflow states catalog
2. `flujo` - Payment order workflow tracking
3. `ordenes_de_pago` - Payment order details
4. `pre_liquidacion_comercio` - Transaction pre-settlement data
5. `notificaciones` - Process notification records
6. `auditoria_compensacion_liquidacion` - Settlement compensation audit
7. `comercios_bloqueados` - Current merchant blocking status
8. `auditoria_bloqueos_comercio` - Full merchant blocking/unblocking history

**Sequences:**
- `seq_orden_pago` - Generates unique payment order IDs

**PostgreSQL Commands:**

```bash
# Connect to PostgreSQL (Local)
docker-compose exec postgres psql -U svbo_user -d dev

# Connect to PostgreSQL (QA)
docker-compose -f docker-compose.qa.yml exec postgres psql -U svbo_user -d dev

# List all tables in schema
docker-compose exec postgres psql -U svbo_user -d dev -c "\dt backoffice_serv_fin.*"

# View table structure
docker-compose exec postgres psql -U svbo_user -d dev -c "\d backoffice_serv_fin.ordenes_de_pago"

# Count records in all tables (Local)
docker-compose exec postgres psql -U svbo_user -d dev -c "
SELECT 'estados_flujo' as tabla, COUNT(*) as total FROM backoffice_serv_fin.estados_flujo
UNION ALL SELECT 'flujo', COUNT(*) FROM backoffice_serv_fin.flujo
UNION ALL SELECT 'ordenes_de_pago', COUNT(*) FROM backoffice_serv_fin.ordenes_de_pago
UNION ALL SELECT 'comercios_bloqueados', COUNT(*) FROM backoffice_serv_fin.comercios_bloqueados;
"

# Get next sequence value
docker-compose exec postgres psql -U svbo_user -d dev -c "
SELECT nextval('backoffice_serv_fin.seq_orden_pago');
"

# View all table comments (documentation)
docker-compose exec postgres psql -U svbo_user -d dev -c "
SELECT
    schemaname, tablename,
    obj_description((schemaname||'.'||tablename)::regclass, 'pg_class') as table_comment
FROM pg_tables
WHERE schemaname = 'backoffice_serv_fin'
ORDER BY tablename;
"
```

**Rollback Scripts:**

Complete rollback scripts are available in `aurora-init-scripts/`:
- `rollback-dev-local.sql` - Drops all Local tables/sequences
- `rollback-comercios-bloqueados-dev-qa.sql` - Drops all QA tables/sequences
- `rollback-comercios-bloqueados-prod.sql` - Drops all Prod tables/sequences

**⚠️ WARNING:** Rollback scripts delete ALL data. Always backup before executing.

**Aurora PostgreSQL Compatibility:**

The scripts use Aurora PostgreSQL-compatible syntax:
- `BIGSERIAL` instead of `IDENTITY(1,1)`
- `JSONB` instead of `SUPER`
- `CURRENT_TIMESTAMP` instead of `GETDATE()`
- `TEXT` instead of `VARCHAR(65535)`
- Traditional indexes instead of DISTKEY/SORTKEY

All scripts include comprehensive `COMMENT ON` documentation for tables and columns.

## Microservice Integration

### Required Configuration

Microservices must configure these connection parameters:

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
        default_schema: backoffice_serv_fin  # or dev_backoffice_serv_fin for QA

aws:
  region: us-east-2
  endpoint: http://localhost:4566  # For LocalStack
```

**Environment Variables:**
```bash
KAFKA_BOOTSTRAP_SERVERS=localhost:9092
AWS_REGION=us-east-2
AWS_ENDPOINT_URL=http://localhost:4566
DYNAMODB_TABLE_NAME=desa-bysf-liqsvbo-{table-name}  # or qa- for QA

# PostgreSQL
POSTGRES_HOST=localhost
POSTGRES_PORT=5432
POSTGRES_DB=dev
POSTGRES_USER=svbo_user
POSTGRES_PASSWORD=svbo_password
POSTGRES_SCHEMA=backoffice_serv_fin  # or dev_backoffice_serv_fin for QA
```

### Running Multiple Microservices

```bash
# 1. Start shared environment ONCE
cd docker-env/
docker-compose up -d
cd ..

# 2. Start microservice 1 (in separate terminal)
cd mcs-bysf-liqsvbo-saldo-clientes/
./gradlew bootRun --args='--spring.profiles.active=local'

# 3. Start microservice 2 (in separate terminal)
cd mcs-bysf-liqsvbo-validacion-tarifas/
./gradlew bootRun --args='--spring.profiles.active=local'

# All microservices share the same Kafka and DynamoDB instances
```

## Data Persistence

### Persistence Behavior

| Command | Containers | Data | Use Case |
|---------|------------|------|----------|
| `docker-compose stop` | ⏸️ Stopped | ✅ Persist | Pause work temporarily |
| `docker-compose down` | 🗑️ Removed | ✅ Persist | Shutdown environment (data safe) |
| `docker-compose down -v` | 🗑️ Removed | ❌ Deleted | ⚠️ Clean everything |

### Named Volumes

**Local Environment:**
- `svbo-local-kafka-data` - Kafka messages
- `svbo-local-zookeeper-data` - Zookeeper configuration
- `svbo-local-localstack-data` - DynamoDB tables
- `svbo-local-postgres-data` - PostgreSQL database

**QA Environment:**
- `svbo-qa-kafka-data` - Kafka messages
- `svbo-qa-zookeeper-data` - Zookeeper configuration
- `svbo-qa-localstack-data` - DynamoDB tables
- `svbo-qa-postgres-data` - PostgreSQL database

Data persists automatically between restarts unless volumes are explicitly deleted.

## Testing and Debugging

### Publish Test Message to Kafka

```bash
# Access Kafka container
docker-compose exec kafka bash

# Create console producer
kafka-console-producer --bootstrap-server localhost:9092 --topic bysf-liqsvbo-validacion-op

# Paste JSON message (example):
{
  "rutComercio": "12345678-9",
  "idProceso": "PROC-TEST-001",
  "codigoSucursal": 1,
  "data": [{
    "tipoTrx": "100",
    "tipoComercio": "1",
    "montoTrx": 10000.00,
    "reversa": 0,
    "montoFijoMerchant": 100.00,
    "porcFijoMerchant": 0.01,
    "montoVariableMerchant": 50.00,
    "porcVariableMerchant": 0.005
  }]
}
```

### Consume Messages from Kafka

```bash
# Consume from output topic
docker-compose exec kafka kafka-console-consumer \
  --bootstrap-server localhost:9092 \
  --topic bysf-liqsvbo-orden-pago \
  --from-beginning

# Consume from DLQ
docker-compose exec kafka kafka-console-consumer \
  --bootstrap-server localhost:9092 \
  --topic dlq-bysf-liqsvbo-orden-pago \
  --from-beginning
```

### Insert Test Data to DynamoDB (Local)

```bash
docker-compose exec localstack awslocal dynamodb put-item \
  --table-name desa-bysf-liqsvbo-liquidacion-klap \
  --item '{"id_proceso": {"S": "PROC-TEST-999"},"sucursal": {"N": "99"},"rutComercio": {"S": "99999999-9"},"ordenPago": {"L": []}}'
```

### Query DynamoDB Data (Local)

```bash
# Scan entire table
docker-compose exec localstack awslocal dynamodb scan \
  --table-name desa-bysf-liqsvbo-liquidacion-klap

# Get specific item (example - replace with actual id_proceso)
docker-compose exec localstack awslocal dynamodb get-item \
  --table-name desa-bysf-liqsvbo-liquidacion-klap \
  --key '{"id_proceso": {"S": "YOUR_PROCESO_ID"}, "sucursal": {"N": "1"}}'
```

## Troubleshooting

### Services Won't Start

1. Check ports are available:
   ```bash
   # Windows
   netstat -ano | findstr "9092"
   netstat -ano | findstr "4566"

   # Linux/Mac
   lsof -i :9092
   lsof -i :4566
   ```

2. Clean and restart:
   ```bash
   docker-compose down -v
   docker-compose up -d
   ```

### Kafka Unavailable

1. Check Kafka logs:
   ```bash
   docker-compose logs -f kafka
   ```

2. Verify Zookeeper health:
   ```bash
   docker-compose ps zookeeper
   ```

3. Restart Kafka:
   ```bash
   docker-compose restart kafka
   ```

### DynamoDB Not Responding

1. Check LocalStack logs:
   ```bash
   docker-compose logs -f localstack
   ```

2. Verify LocalStack health:
   ```bash
   curl http://localhost:4566/_localstack/health
   ```

3. Re-run initialization (for local):
   ```bash
   docker-compose exec localstack bash
   # Then manually run the init commands from dynamodb-init service
   ```

### Topics Not Created

```bash
# Manually create topic
docker-compose exec kafka kafka-topics --create \
  --bootstrap-server localhost:9092 \
  --topic bysf-liqsvbo-validacion-op \
  --partitions 3 \
  --replication-factor 1
```

## Important Notes

- **Port Requirements**: Ensure ports 2181, 9092, 8090, and 4566 are available
- **Docker Resources**: Minimum 4GB RAM allocated to Docker Desktop (6GB recommended for Lambda)
- **Initialization Scripts**: Tables, topics, and Redshift clusters are created automatically on first startup
- **Data Safety**: Use `docker-compose down` for normal shutdown (preserves data)
- **Environment Isolation**: Local and QA environments use different volume names, table prefixes, and cluster IDs
- **Script Compatibility**: `.sh` scripts for Linux/Mac, `.bat` scripts for Windows
- **Test Data**: liquidacion-klap table is seeded with 10 test records on initialization
- **Lambda Deployment**: Functions must be deployed manually using scripts in `lambda-functions/`
- **Redshift Access**: Redshift clusters are accessible through LocalStack Gateway at port 4566
- **AWS CLI**: Required for interacting with LocalStack services (Redshift, Lambda)


docker-compose exec localstack awslocal dynamodb create-table --table-name desa-bysf-liqsvbo-regla-validacion-tarifa --attribute-definitions AttributeName=reglas_tarifa,AttributeType=S AttributeName=id_regla,AttributeType=N AttributeName=estado,AttributeType=S --key-schema AttributeName=reglas_tarifa,KeyType=HASH AttributeName=id_regla,KeyType=RANGE --global-secondary-indexes "[{"IndexName":"estado_index", "KeySchema": [{"AttributeName": "estado", "KeyType": "HASH"}], "Projection": {\"ProjectionType\": \"ALL\"}, \"ProvisionedThroughput\": {\"ReadCapacityUnits\": 5, \"WriteCapacityUnits\": 5}}]" --billing-mode PAY_PER_REQUEST --region us-east-2