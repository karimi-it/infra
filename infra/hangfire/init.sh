#!/bin/bash
set -euo pipefail

# The admin password is available only to SQL Server and this one-shot setup step.
export SQLCMDPASSWORD="${MSSQL_SA_PASSWORD:?SQL Server password missing}"
sqlcmd=/opt/mssql-tools18/bin/sqlcmd
pass="${HANGFIRE_DB_PASSWORD:?Hangfire password missing}"
if [[ ! "$pass" =~ ^[[:alnum:]@._!%+-]{12,128}$ ]]; then
  echo "Use a 12-128 character database password with letters, digits and @._!%+-" >&2
  exit 1
fi

# No destructive resets or password changes when Compose is run again.
"$sqlcmd" -C -b -x -S sqlserver -U sa -d master <<SQL
SET NOCOUNT ON;
IF DB_ID(N'hangfire') IS NULL CREATE DATABASE [hangfire];
GO
IF SUSER_ID(N'hangfire') IS NULL
    CREATE LOGIN [hangfire] WITH PASSWORD = '$pass';
GO
USE [hangfire];
GO
IF USER_ID(N'hangfire') IS NULL CREATE USER [hangfire] FOR LOGIN [hangfire];
IF SCHEMA_ID(N'HangFire') IS NULL
    EXEC(N'CREATE SCHEMA [HangFire] AUTHORIZATION [hangfire]');
GRANT CREATE TABLE TO [hangfire];
GO
SQL

# Check the actual application credentials, including when a volume already exists.
SQLCMDPASSWORD="$pass" "$sqlcmd" -C -b -S sqlserver -U hangfire -d hangfire -Q "SELECT 1" >/dev/null
echo "Hangfire database is ready."
