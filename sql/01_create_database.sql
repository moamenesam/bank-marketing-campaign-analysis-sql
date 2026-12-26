/* ============================================================
   Bank Marketing Campaign Analysis
   01 - Create the database and the table
   Target: SQL Server 2016 or later (run in SSMS or Azure Data Studio)
   ============================================================ */

IF DB_ID('BankMarketing') IS NULL
    CREATE DATABASE BankMarketing;
GO

USE BankMarketing;
GO

IF OBJECT_ID('dbo.bank_contacts', 'U') IS NOT NULL
    DROP TABLE dbo.bank_contacts;
GO

CREATE TABLE dbo.bank_contacts
(
    age        INT           NOT NULL,
    job        VARCHAR(30)   NOT NULL,
    marital    VARCHAR(20)   NOT NULL,
    education  VARCHAR(20)   NOT NULL,
    [default]  VARCHAR(5)    NOT NULL,   -- has credit in default?
    balance    INT           NOT NULL,   -- average yearly balance, euros
    housing    VARCHAR(5)    NOT NULL,   -- has housing loan?
    loan       VARCHAR(5)    NOT NULL,   -- has personal loan?
    contact    VARCHAR(15)   NOT NULL,   -- contact communication type
    [day]      INT           NOT NULL,   -- last contact day of the month
    [month]    VARCHAR(10)   NOT NULL,   -- last contact month of the year
    duration   INT           NOT NULL,   -- last contact duration, seconds
    campaign   INT           NOT NULL,   -- contacts performed during this campaign
    pdays      INT           NOT NULL,   -- days since the client was last contacted (-1 = never)
    previous   INT           NOT NULL,   -- contacts before this campaign
    poutcome   VARCHAR(15)   NOT NULL,   -- outcome of the previous campaign
    y          VARCHAR(5)    NOT NULL    -- did the client subscribe to a term deposit?
);
GO

-- Sanity check after loading (expect 45211)
SELECT COUNT(*) AS row_count FROM dbo.bank_contacts;
GO
