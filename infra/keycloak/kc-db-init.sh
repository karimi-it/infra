#!/bin/bash
sql() { /opt/mssql-tools18/bin/sqlcmd -C -b -S sqlserver -U sa -P "$SA_PASSWORD" "$@"; }

echo "waiting for SQL Server..."
for i in $(seq 1 60); do
  sql -Q "SELECT 1" >/dev/null 2>&1 && break
  [ "$i" = 60 ] && { echo "SQL Server not reachable. Start the sqlserver folder first."; exit 1; }
  sleep 3
done

sql -Q "IF DB_ID('keycloak') IS NULL CREATE DATABASE keycloak COLLATE Latin1_General_100_CI_AS_SC_UTF8" &&
sql -Q "IF (SELECT is_read_committed_snapshot_on FROM sys.databases WHERE name='keycloak') = 0 ALTER DATABASE keycloak SET READ_COMMITTED_SNAPSHOT ON WITH ROLLBACK IMMEDIATE" &&
sql -Q "IF SUSER_ID('keycloak') IS NULL CREATE LOGIN keycloak WITH PASSWORD='$KC_DB_PASSWORD'" &&
sql -d keycloak -Q "IF USER_ID('keycloak') IS NULL CREATE USER keycloak FOR LOGIN keycloak; ALTER ROLE db_owner ADD MEMBER keycloak" &&
echo "keycloak database is ready"
