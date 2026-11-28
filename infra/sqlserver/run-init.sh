#!/bin/bash
set -euo pipefail
echo "Creating PayGuard databases and logins..."
/opt/mssql-tools18/bin/sqlcmd -S sqlserver -U sa -P "$MSSQL_SA_PASSWORD" -C -b \
  -i /init/init.sql \
  -v AUTH_DB_PASSWORD="$AUTH_DB_PASSWORD" \
  -v ACCOUNT_DB_PASSWORD="$ACCOUNT_DB_PASSWORD" \
  -v WALLET_DB_PASSWORD="$WALLET_DB_PASSWORD" \
  -v PAYMENT_DB_PASSWORD="$PAYMENT_DB_PASSWORD" \
  -v FRAUD_DB_PASSWORD="$FRAUD_DB_PASSWORD" \
  -v NOTIFICATION_DB_PASSWORD="$NOTIFICATION_DB_PASSWORD" \
  -v KEYCLOAK_DB_PASSWORD="$KEYCLOAK_DB_PASSWORD"
echo "Done."