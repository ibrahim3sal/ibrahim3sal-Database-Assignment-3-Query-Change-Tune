-- 5.1
SELECT
    Code AS [Course Code],
    Title AS [Course Title],
    CreditHours AS [Credit Hours]
FROM academic.Courses
ORDER BY
    CreditHours DESC,
    Title ASC;

-- 5.2
SELECT TOP (5) *
FROM [identity].StudentProfiles
ORDER BY NEWID();

-- 5.3
SELECT *
FROM [identity].Users
WHERE Email <> LTRIM(RTRIM(Email))
   OR Email LIKE NCHAR(160) + N'%'
   OR Email LIKE N'%' + NCHAR(160);

-- 5.4
SELECT *
FROM [identity].Users
WHERE Email <> LOWER(Email);

-- 5.5
SELECT *
FROM [identity].Users
WHERE Email IS NULL
   OR CHARINDEX('@', Email) <= 1
   OR CHARINDEX('.', Email, CHARINDEX('@', Email) + 1) = 0;

-- 5.6
SELECT DISTINCT
    SUBSTRING(Email, CHARINDEX('@', Email) + 1, LEN(Email)) AS EmailProvider
FROM [identity].Users
WHERE Email IS NOT NULL
  AND CHARINDEX('@', Email) > 0
  AND CHARINDEX('@', Email) < LEN(Email)
ORDER BY EmailProvider ASC;

-- 5.7
SELECT *
FROM [identity].Users
ORDER BY
    CASE WHEN LastLoginAtUtc IS NULL THEN 1 ELSE 0 END ASC,
    LastLoginAtUtc DESC;

-- 5.8
SELECT *
FROM finance.Payments
WHERE PaidAtUtc >= '2026-10-01T00:00:00'
  AND PaidAtUtc <  '2026-11-01T00:00:00';

-- 5.9
SELECT
    *,
    CAST(PaidAtUtc AT TIME ZONE 'UTC' AT TIME ZONE 'Egypt Standard Time' AS datetime2(0)) AS PaidAtCairo
FROM finance.Payments
WHERE DATEPART(HOUR, PaidAtUtc AT TIME ZONE 'UTC' AT TIME ZONE 'Egypt Standard Time') BETWEEN 0 AND 4;

-- 5.10
SELECT *
FROM attendance.AttendanceSessions
WHERE DATENAME(WEEKDAY, SessionDate) = 'Friday';

-- 5.11
SELECT *
FROM [identity].Users
WHERE PhoneNumber LIKE '010%'
   OR PhoneNumber LIKE '011%'
   OR PhoneNumber LIKE '012%'
   OR PhoneNumber LIKE '015%'
   OR PhoneNumber LIKE '+2010%'
   OR PhoneNumber LIKE '+2011%'
   OR PhoneNumber LIKE '+2012%'
   OR PhoneNumber LIKE '+2015%'
   OR PhoneNumber LIKE '002010%'
   OR PhoneNumber LIKE '002011%'
   OR PhoneNumber LIKE '002012%'
   OR PhoneNumber LIKE '002015%';

-- 5.12
SELECT
    CASE
        WHEN PhoneNumber IS NULL OR LEN(PhoneNumber) <= 5 THEN PhoneNumber
        ELSE LEFT(PhoneNumber, 3)
           + REPLICATE('*', LEN(PhoneNumber) - 5)
           + RIGHT(PhoneNumber, 2)
    END AS MaskedPhoneNumber
FROM [identity].Users;

-- 5.13
SELECT
    InvoiceNumber,
    TRY_CAST(
        CASE
            WHEN CHARINDEX('-', REVERSE(InvoiceNumber)) > 0
                THEN SUBSTRING(
                    InvoiceNumber,
                    LEN(InvoiceNumber) - CHARINDEX('-', REVERSE(InvoiceNumber)) + 2,
                    LEN(InvoiceNumber)
                )
        END AS BIGINT
    ) AS SequenceNumber
FROM finance.Invoices
ORDER BY SequenceNumber ASC;

-- 5.14
SELECT
    Title,
    CASE
        WHEN EstimatedMinutes IS NULL THEN 'Not set'
        ELSE CONCAT(
            EstimatedMinutes / 60,
            ' h ',
            EstimatedMinutes % 60,
            ' min'
        )
    END AS LessonLength
FROM content.Lessons;

-- 5.15
SELECT *
FROM communication.Announcements
WHERE Body LIKE '%[0-9]%%'
   OR Title LIKE '%[0-9]%%';

-- 5.16
SELECT TOP (5) WITH TIES *
FROM finance.Invoices
ORDER BY TotalAmount DESC;

-- 5.17
SELECT TOP (10) PERCENT *
FROM finance.Payments
ORDER BY Amount DESC;

-- 5.18
SELECT *
FROM delivery.Sections
WHERE Location IS NULL
   OR Location <> N'Hall A';

-- 5.19
SELECT
    *,
    (TotalAmount - PaidAmount) AS AmountOwed,
    CASE
        WHEN PaidAmount = 0 THEN 'Not Paid'
        ELSE 'Partially Paid'
    END AS PaymentStatus,
    CASE
        WHEN DueAtUtc < SYSUTCDATETIME() THEN 'Overdue'
        ELSE 'Not Overdue'
    END AS OverdueStatus,
    CASE
        WHEN TotalAmount = 0 THEN CAST(0.0 AS DECIMAL(5, 1))
        ELSE CAST((PaidAmount * 100.0) / TotalAmount AS DECIMAL(5, 1))
    END AS PercentagePaid
FROM finance.Invoices
WHERE PaidAmount < TotalAmount
ORDER BY AmountOwed DESC;

-- 5.20
SELECT *
FROM [identity].Users
ORDER BY CreatedAtUtc DESC
OFFSET 40 ROWS
FETCH NEXT 20 ROWS ONLY;

-- 5.21
DECLARE @LastId BIGINT = 0;

SELECT TOP (50) *
FROM operations.AuditLogs
WHERE Id > @LastId
ORDER BY Id ASC;

-- 5.22
SELECT TOP (10) *
FROM finance.Payments
ORDER BY PaidAtUtc DESC;

-- 5.23
SELECT DISTINCT TOP (10)
    UPPER(LTRIM(RTRIM(Title))) AS UpperTitle,
    LEN(LTRIM(RTRIM(Title))) AS TitleLength,
    CASE
        WHEN EstimatedMinutes IS NULL THEN 'not set'
        WHEN EstimatedMinutes <= 15 THEN 'quick'
        WHEN EstimatedMinutes <= 45 THEN 'standard'
        ELSE 'long'
    END AS LessonPace
FROM content.Lessons
WHERE IsPublished = 1
  AND LEN(LTRIM(RTRIM(Title))) > 40
ORDER BY
    TitleLength DESC,
    UpperTitle ASC;

-- 5.24
SELECT TOP (12)
    FORMAT(DueAtUtc, 'yyyy-MM') AS DueMonth,
    CurrencyCode,
    CASE
        WHEN PaidAmount = 0 THEN 'Not Paid'
        ELSE 'Partially Paid'
    END AS PaymentState,
    COUNT(*) AS InvoiceCount,
    SUM(TotalAmount - PaidAmount) AS TotalRemaining
FROM finance.Invoices
WHERE DueAtUtc < SYSUTCDATETIME()
  AND PaidAmount < TotalAmount
GROUP BY
    FORMAT(DueAtUtc, 'yyyy-MM'),
    CurrencyCode,
    CASE
        WHEN PaidAmount = 0 THEN 'Not Paid'
        ELSE 'Partially Paid'
    END
ORDER BY
    DueMonth DESC,
    CurrencyCode ASC,
    PaymentState ASC;
