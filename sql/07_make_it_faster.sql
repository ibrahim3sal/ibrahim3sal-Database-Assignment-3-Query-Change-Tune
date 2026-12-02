CREATE INDEX IX_Users_Email ON [identity].Users (Email) INCLUDE (FirstName, LastName);
CREATE INDEX IX_Users_LastName ON [identity].Users (LastName) INCLUDE (FirstName, Email);
CREATE INDEX IX_Users_CreatedAtUtc ON [identity].Users (CreatedAtUtc) INCLUDE (Email);
CREATE INDEX IX_Payments_PaidAtUtc ON finance.Payments (PaidAtUtc) INCLUDE (InvoiceId, Amount);
CREATE INDEX IX_Invoices_Number ON finance.Invoices (InvoiceNumber);

SET STATISTICS IO, TIME ON;

--7.1
SELECT Id, Email
FROM [identity].Users
WHERE YEAR(CreatedAtUtc) = 2026
  AND MONTH(CreatedAtUtc) = 3;
 ----
SELECT Id, Email
FROM [identity].Users
WHERE CreatedAtUtc >= '2026-03-01T00:00:00'
  AND CreatedAtUtc <  '2026-04-01T00:00:00';

--7.2
SELECT Id, InvoiceId, Amount
FROM finance.Payments
WHERE DATEDIFF(DAY, PaidAtUtc, SYSUTCDATETIME()) <= 30;
-----
DECLARE @Cutoff DATETIME2 = DATEADD(DAY, -30, SYSUTCDATETIME());

SELECT Id, InvoiceId, Amount
FROM finance.Payments
WHERE PaidAtUtc >= @Cutoff
  AND PaidAtUtc <= SYSUTCDATETIME();

--7.3
SELECT Id, FirstName, LastName
FROM [identity].Users
WHERE LEFT(LastName, 3) = N'Abd';
-----
SELECT Id, FirstName, LastName
FROM [identity].Users
WHERE LastName LIKE N'Abd%';

--7.4
SELECT *
FROM operations.AuditLogs
WHERE Id + 1 = 50001;
-----
SELECT *
FROM operations.AuditLogs
WHERE Id = 50000;

--7.5
SELECT Id, TotalAmount, PaidAmount
FROM finance.Invoices
WHERE InvoiceNumber = N'LAB-INV-2026-000001';
-----
SELECT Id, TotalAmount, PaidAmount
FROM finance.Invoices
WHERE InvoiceNumber = 'LAB-INV-2026-000001';

--7.6
DECLARE @Email NVARCHAR(320) = N'...';
SELECT Id, FirstName, LastName
FROM [identity].Users
WHERE UPPER(Email) = UPPER(@Email);
-----
DECLARE @Email NVARCHAR(320) = N'...';

SELECT Id, FirstName, LastName
FROM [identity].Users
WHERE Email = @Email;

--7.7
DECLARE @LastName NVARCHAR(100) = N'Hassan';
SELECT Id, FirstName, Email
FROM [identity].Users
WHERE (@LastName IS NULL OR LastName = @LastName);
-----
DECLARE @LastName NVARCHAR(100) = N'Hassan';

SELECT Id, FirstName, Email
FROM [identity].Users
WHERE (@LastName IS NULL OR LastName = @LastName)
OPTION (RECOMPILE);

-- 7.8 (Slow query): CAST on CompletedAtUtc makes the filter non-SARGable
SELECT StudentId, SectionId, FinalScore
FROM delivery.Enrollments
WHERE CAST(CompletedAtUtc AS DATE) = '2026-05-01';

-- 7.8 (Fast version): Direct range comparison on CompletedAtUtc
SELECT StudentId, SectionId, FinalScore
FROM delivery.Enrollments
WHERE CompletedAtUtc >= '2026-05-01T00:00:00'
  AND CompletedAtUtc <  '2026-05-02T00:00:00';