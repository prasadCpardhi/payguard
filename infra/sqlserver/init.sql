-- Creates one database and one login per service. Safe to run again.

-- auth-service
IF DB_ID('payguard_auth') IS NULL CREATE DATABASE [payguard_auth];
GO
IF NOT EXISTS (SELECT 1 FROM sys.server_principals WHERE name = 'auth_svc')
    CREATE LOGIN [auth_svc] WITH PASSWORD = '$(AUTH_DB_PASSWORD)', CHECK_POLICY = ON;
GO
USE [payguard_auth];
IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = 'auth_svc')
    CREATE USER [auth_svc] FOR LOGIN [auth_svc];
-- db_owner so Flyway can run DDL. In real production use a separate migration login.
ALTER ROLE db_owner ADD MEMBER [auth_svc];
GO

-- account-service
IF DB_ID('payguard_account') IS NULL CREATE DATABASE [payguard_account];
GO
IF NOT EXISTS (SELECT 1 FROM sys.server_principals WHERE name = 'account_svc')
    CREATE LOGIN [account_svc] WITH PASSWORD = '$(ACCOUNT_DB_PASSWORD)', CHECK_POLICY = ON;
GO
USE [payguard_account];
IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = 'account_svc')
    CREATE USER [account_svc] FOR LOGIN [account_svc];
-- db_owner so Flyway can run DDL. In real production use a separate migration login.
ALTER ROLE db_owner ADD MEMBER [account_svc];
GO

-- wallet-service
IF DB_ID('payguard_wallet') IS NULL CREATE DATABASE [payguard_wallet];
GO
IF NOT EXISTS (SELECT 1 FROM sys.server_principals WHERE name = 'wallet_svc')
    CREATE LOGIN [wallet_svc] WITH PASSWORD = '$(WALLET_DB_PASSWORD)', CHECK_POLICY = ON;
GO
USE [payguard_wallet];
IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = 'wallet_svc')
    CREATE USER [wallet_svc] FOR LOGIN [wallet_svc];
-- db_owner so Flyway can run DDL. In real production use a separate migration login.
ALTER ROLE db_owner ADD MEMBER [wallet_svc];
GO

-- payment-service
IF DB_ID('payguard_payment') IS NULL CREATE DATABASE [payguard_payment];
GO
IF NOT EXISTS (SELECT 1 FROM sys.server_principals WHERE name = 'payment_svc')
    CREATE LOGIN [payment_svc] WITH PASSWORD = '$(PAYMENT_DB_PASSWORD)', CHECK_POLICY = ON;
GO
USE [payguard_payment];
IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = 'payment_svc')
    CREATE USER [payment_svc] FOR LOGIN [payment_svc];
-- db_owner so Flyway can run DDL. In real production use a separate migration login.
ALTER ROLE db_owner ADD MEMBER [payment_svc];
GO

-- fraud-service
IF DB_ID('payguard_fraud') IS NULL CREATE DATABASE [payguard_fraud];
GO
IF NOT EXISTS (SELECT 1 FROM sys.server_principals WHERE name = 'fraud_svc')
    CREATE LOGIN [fraud_svc] WITH PASSWORD = '$(FRAUD_DB_PASSWORD)', CHECK_POLICY = ON;
GO
USE [payguard_fraud];
IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = 'fraud_svc')
    CREATE USER [fraud_svc] FOR LOGIN [fraud_svc];
-- db_owner so Flyway can run DDL. In real production use a separate migration login.
ALTER ROLE db_owner ADD MEMBER [fraud_svc];
GO

-- notification-service
IF DB_ID('payguard_notification') IS NULL CREATE DATABASE [payguard_notification];
GO
IF NOT EXISTS (SELECT 1 FROM sys.server_principals WHERE name = 'notification_svc')
    CREATE LOGIN [notification_svc] WITH PASSWORD = '$(NOTIFICATION_DB_PASSWORD)', CHECK_POLICY = ON;
GO
USE [payguard_notification];
IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = 'notification_svc')
    CREATE USER [notification_svc] FOR LOGIN [notification_svc];
-- db_owner so Flyway can run DDL. In real production use a separate migration login.
ALTER ROLE db_owner ADD MEMBER [notification_svc];
GO

-- keycloak: identity provider. UTF-8 collation, as Keycloak recommends.
IF DB_ID('payguard_keycloak') IS NULL CREATE DATABASE [payguard_keycloak] COLLATE Latin1_General_100_CI_AS_SC_UTF8;
GO
IF NOT EXISTS (SELECT 1 FROM sys.server_principals WHERE name = 'keycloak_svc')
    CREATE LOGIN [keycloak_svc] WITH PASSWORD = '$(KEYCLOAK_DB_PASSWORD)', CHECK_POLICY = ON;
GO
USE [payguard_keycloak];
IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = 'keycloak_svc')
    CREATE USER [keycloak_svc] FOR LOGIN [keycloak_svc];
-- db_owner so Keycloak can create its own tables on first start
ALTER ROLE db_owner ADD MEMBER [keycloak_svc];
GO
