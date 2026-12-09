#!/usr/bin/env bash
set -euo pipefail

PG_VERSION="17"
DB_NAME="app_dev"
DB_USER="app_user"
DB_PASS="DevPass#2026"
SUBNET_CIDR="192.168.15.0/24"

export DEBIAN_FRONTEND=noninteractive

# Remove eventual lista de repositório inválida de execuções anteriores
rm -f /etc/apt/sources.list.d/pgdg.list

apt-get update -y
apt-get install -y curl ca-certificates gnupg

# Adiciona repositório oficial do PostgreSQL (PGDG) usando /etc/os-release
install -d /usr/share/postgresql-common/pgdg
curl -fsSL https://www.postgresql.org/media/keys/ACCC4CF8.asc \
  -o /usr/share/postgresql-common/pgdg/apt.postgresql.org.asc

. /etc/os-release
echo "deb [signed-by=/usr/share/postgresql-common/pgdg/apt.postgresql.org.asc] https://apt.postgresql.org/pub/repos/apt ${VERSION_CODENAME}-pgdg main" \
  > /etc/apt/sources.list.d/pgdg.list

apt-get update -y
apt-get install -y "postgresql-${PG_VERSION}" "postgresql-client-${PG_VERSION}"

PG_CONF="/etc/postgresql/${PG_VERSION}/main/postgresql.conf"
HBA_CONF="/etc/postgresql/${PG_VERSION}/main/pg_hba.conf"

# Escuta em todas as interfaces de rede da VM
if ! grep -qE "^listen_addresses\s*=" "$PG_CONF"; then
  echo "listen_addresses = '*'" >> "$PG_CONF"
else
  sed -i "s/^#\?listen_addresses\s*=.*/listen_addresses = '*'/" "$PG_CONF"
fi

# Permite conexão autenticada via senha na sub-rede da rede interna
HBA_RULE="host    ${DB_NAME}    ${DB_USER}    ${SUBNET_CIDR}    scram-sha-256"
if ! grep -Fxq "$HBA_RULE" "$HBA_CONF"; then
  echo "$HBA_RULE" >> "$HBA_CONF"
fi

systemctl enable postgresql
systemctl restart postgresql

# Cria role e banco de dados de forma idempotente
sudo -u postgres psql -v ON_ERROR_STOP=1 <<SQL
DO \$\$
BEGIN
  IF NOT EXISTS (SELECT FROM pg_catalog.pg_roles WHERE rolname = '${DB_USER}') THEN
    CREATE ROLE ${DB_USER} WITH LOGIN PASSWORD '${DB_PASS}';
  ELSE
    ALTER ROLE ${DB_USER} WITH PASSWORD '${DB_PASS}';
  END IF;
END
\$\$;

SELECT 'CREATE DATABASE ${DB_NAME} OWNER ${DB_USER}'
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = '${DB_NAME}')\gexec
SQL

# Cria tabela de exemplo e insere registros iniciais de forma idempotente
PGPASSWORD="${DB_PASS}" psql -h 127.0.0.1 -p 5432 -U "${DB_USER}" -d "${DB_NAME}" -v ON_ERROR_STOP=1 <<SQL
CREATE TABLE IF NOT EXISTS clientes (
    id SERIAL PRIMARY KEY,
    nome VARCHAR(120) NOT NULL,
    email VARCHAR(160) UNIQUE NOT NULL,
    ativo BOOLEAN NOT NULL DEFAULT TRUE,
    criado_em TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

INSERT INTO clientes (nome, email)
VALUES
    ('Ana Souza', 'ana.souza@exemplo.local'),
    ('Bruno Lima', 'bruno.lima@exemplo.local')
ON CONFLICT (email) DO NOTHING;
SQL

echo "PostgreSQL ${PG_VERSION} provisionado com sucesso."