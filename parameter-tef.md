### SSM Parameter Store

```bash
# --- spring.datasource ---
          
aws ssm put-parameter \
  --endpoint-url http://localstack:4566 \
  --name "/config/mcs-bysf-itau-tef/spring.datasource.url" \
  --value "jdbc:postgresql://localhost:5432/contable" \
  --type "String" \
  --overwrite

aws ssm put-parameter \
  --endpoint-url http://localstack:4566 \
  --name "/config/mcs-bysf-itau-tef/spring.datasource.username" \
  --value "bysf_user" \
  --type "String" \
  --overwrite

# --- spring.kafka ---
aws ssm put-parameter \
  --endpoint-url http://localstack:4566 \
  --name "/config/mcs-bysf-itau-tef/spring.kafka.bootstrap-servers" \
  --value "localhost:9092" \
  --type "String" \
  --overwrite

aws ssm put-parameter \
  --endpoint-url http://localstack:4566 \
  --name "/config/mcs-bysf-itau-tef/spring.kafka.consumer.auto-offset-reset" \
  --value "earliest" \
  --type "String" \
  --overwrite

aws ssm put-parameter \
  --endpoint-url http://localstack:4566 \
  --name "/config/mcs-bysf-itau-tef/spring.kafka.consumer.group-id" \
  --value "group-id-itau-transfer" \
  --type "String" \
  --overwrite

aws ssm put-parameter \
  --endpoint-url http://localstack:4566 \
  --name "/config/mcs-bysf-itau-tef/spring.kafka.consumer.properties.request.timeout.ms" \
  --value "30000" \
  --type "String" \
  --overwrite

aws ssm put-parameter \
  --endpoint-url http://localstack:4566 \
  --name "/config/mcs-bysf-itau-tef/spring.kafka.consumer.properties.max.poll.interval.ms" \
  --value "300000" \
  --type "String" \
  --overwrite

aws ssm put-parameter \
  --endpoint-url http://localstack:4566 \
  --name "/config/mcs-bysf-itau-tef/spring.kafka.consumer.properties.max.poll.records" \
  --value "1" \
  --type "String" \
  --overwrite

aws ssm put-parameter \
  --endpoint-url http://localstack:4566 \
  --name "/config/mcs-bysf-itau-tef/spring.kafka.producer.retries" \
  --value "3" \
  --type "String" \
  --overwrite

aws ssm put-parameter \
  --endpoint-url http://localstack:4566 \
  --name "/config/mcs-bysf-itau-tef/spring.kafka.producer.compression-type" \
  --value "none" \
  --type "String" \
  --overwrite

aws ssm put-parameter \
  --endpoint-url http://localstack:4566 \
  --name "/config/mcs-bysf-itau-tef/spring.kafka.producer.properties.buffer.memory" \
  --value "5242880" \
  --type "String" \
  --overwrite

aws ssm put-parameter \
  --endpoint-url http://localstack:4566 \
  --name "/config/mcs-bysf-itau-tef/spring.kafka.producer.properties.max.request.size" \
  --value "1048576" \
  --type "String" \
  --overwrite

aws ssm put-parameter \
  --endpoint-url http://localstack:4566 \
  --name "/config/mcs-bysf-itau-tef/spring.kafka.properties.security.protocol" \
  --value "PLAINTEXT" \
  --type "String" \
  --overwrite

aws ssm put-parameter \
  --endpoint-url http://localstack:4566 \
  --name "/config/mcs-bysf-itau-tef/spring.kafka.properties.sasl.mechanism" \
  --value "PLAIN" \
  --type "String" \
  --overwrite

aws ssm put-parameter \
  --endpoint-url http://localstack:4566 \
  --name "/config/mcs-bysf-itau-tef/spring.kafka.properties.sasl.jaas.config" \
  --value "" \
  --type "String" \
  --overwrite

aws ssm put-parameter \
  --endpoint-url http://localstack:4566 \
  --name "/config/mcs-bysf-itau-tef/spring.kafka.properties.client.dns.lookup" \
  --value "use_all_dns_ips" \
  --type "String" \
  --overwrite

# --- app.environment ---
aws ssm put-parameter \
  --endpoint-url http://localstack:4566 \
  --name "/config/mcs-bysf-itau-tef/app.environment" \
  --value "desa" \
  --type "String" \
  --overwrite

# --- app.kafka.topic ---
aws ssm put-parameter \
  --endpoint-url http://localstack:4566 \
  --name "/config/mcs-bysf-itau-tef/app.kafka.topic.input" \
  --value "bysf-itau-transfer" \
  --type "String" \
  --overwrite

aws ssm put-parameter \
  --endpoint-url http://localstack:4566 \
  --name "/config/mcs-bysf-itau-tef/app.kafka.topic.dlt" \
  --value "bysf-itau-transfer-dlq" \
  --type "String" \
  --overwrite

# --- app.itau.client ---
aws ssm put-parameter \
  --endpoint-url http://localstack:4566 \
  --name "/config/mcs-bysf-itau-tef/app.itau.client.base-url" \
  --value "https://gw.sb.apis.itau.cl" \
  --type "String" \
  --overwrite

aws ssm put-parameter \
  --endpoint-url http://localstack:4566 \
  --name "/config/mcs-bysf-itau-tef/app.itau.client.connect-timeout-ms" \
  --value "5000" \
  --type "String" \
  --overwrite

aws ssm put-parameter \
  --endpoint-url http://localstack:4566 \
  --name "/config/mcs-bysf-itau-tef/app.itau.client.response-timeout-ms" \
  --value "15000" \
  --type "String" \
  --overwrite

# --- app.itau.mock (solo desa) ---
aws ssm put-parameter \
  --endpoint-url http://localstack:4566 \
  --name "/config/mcs-bysf-itau-tef/app.itau.mock.ibm-client-id" \
  --value "mock-ibm-client-id" \
  --type "String" \
  --overwrite

aws ssm put-parameter \
  --endpoint-url http://localstack:4566 \
  --name "/config/mcs-bysf-itau-tef/app.itau.mock.ibm-client-secret" \
  --value "mock-ibm-client-secret" \
  --type "SecureString" \
  --overwrite

aws ssm put-parameter \
  --endpoint-url http://localstack:4566 \
  --name "/config/mcs-bysf-itau-tef/app.itau.mock.channel-id" \
  --value "11" \
  --type "String" \
  --overwrite

aws ssm put-parameter \
  --endpoint-url http://localstack:4566 \
  --name "/config/mcs-bysf-itau-tef/app.itau.mock.internal-id" \
  --value "11" \
  --type "String" \
  --overwrite

aws ssm put-parameter \
  --endpoint-url http://localstack:4566 \
  --name "/config/mcs-bysf-itau-tef/app.itau.mock.application" \
  --value "TestBYSF" \
  --type "String" \
  --overwrite

aws ssm put-parameter \
  --endpoint-url http://localstack:4566 \
  --name "/config/mcs-bysf-itau-tef/app.itau.mock.client-id" \
  --value "900000049" \
  --type "String" \
  --overwrite

aws ssm put-parameter \
  --endpoint-url http://localstack:4566 \
  --name "/config/mcs-bysf-itau-tef/app.itau.mock.agreement" \
  --value "866986585" \
  --type "String" \
  --overwrite

# --- app.aws.ssm ---
aws ssm put-parameter \
  --endpoint-url http://localstack:4566 \
  --name "/config/mcs-bysf-itau-tef/app.aws.ssm.channel-id-param" \
  --value "ms/desa/config/itau-tef/channel-id" \
  --type "String" \
  --overwrite

aws ssm put-parameter \
  --endpoint-url http://localstack:4566 \
  --name "/config/mcs-bysf-itau-tef/app.aws.ssm.internal-id-param" \
  --value "ms/desa/config/itau-tef/internal-id" \
  --type "String" \
  --overwrite

aws ssm put-parameter \
  --endpoint-url http://localstack:4566 \
  --name "/config/mcs-bysf-itau-tef/app.aws.ssm.application-param" \
  --value "ms/desa/config/itau-tef/application" \
  --type "String" \
  --overwrite

aws ssm put-parameter \
  --endpoint-url http://localstack:4566 \
  --name "/config/mcs-bysf-itau-tef/app.aws.ssm.client-id-param" \
  --value "ms/desa/config/itau-tef/client-id" \
  --type "String" \
  --overwrite

aws ssm put-parameter \
  --endpoint-url http://localstack:4566 \
  --name "/config/mcs-bysf-itau-tef/app.aws.ssm.agreement-param" \
  --value "ms/desa/config/itau-tef/agreement" \
  --type "String" \
  --overwrite

aws ssm put-parameter \
  --endpoint-url http://localstack:4566 \
  --name "/config/mcs-bysf-itau-tef/app.aws.ssm.use-local-mock" \
  --value "true" \
  --type "String" \
  --overwrite

# --- app.aws.secrets-manager ---
aws ssm put-parameter \
  --endpoint-url http://localstack:4566 \
  --name "/config/mcs-bysf-itau-tef/app.aws.secrets-manager.itau-credentials-secret" \
  --value "ms/desa/api/itau-tef/credentials" \
  --type "String" \
  --overwrite

aws ssm put-parameter \
  --endpoint-url http://localstack:4566 \
  --name "/config/mcs-bysf-itau-tef/app.aws.secrets-manager.use-local-mock" \
  --value "true" \
  --type "String" \
  --overwrite
```

### Secrets Manager

```bash
aws secretsmanager create-secret \
  --endpoint-url http://localstack:4566 \
  --name "/secret/mcs-bysf-itau-tef" \
  --secret-string '{"spring.datasource.password":"svbo_password"}' \
  --region us-east-2

# Si el secreto ya existe, usar update-secret:
aws secretsmanager update-secret \
  --endpoint-url http://localstack:4566 \
  --secret-id "/secret/mcs-bysf-itau-tef" \
  --secret-string '{"spring.datasource.password":"svbo_password"}' \
  --region us-east-2
```