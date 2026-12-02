-- 1.1
SELECT
    Id AS InvoiceId,
    StudentId,
    TotalAmount,
    PaidAmount,
    (TotalAmount - PaidAmount) AS RemainingAmount,
    DATEDIFF(DAY, CAST(DueAtUtc AS DATE), CAST(SYSUTCDATETIME() AS DATE)) AS DaysLate
FROM finance.Invoices
WHERE DueAtUtc < SYSUTCDATETIME()
  AND (TotalAmount - PaidAmount) > 0;

-- 1.2
SELECT
    StudentId,
    TotalAmount,
    PaidAmount,
    (TotalAmount - PaidAmount) AS RemainingAmount,
    DATEDIFF(DAY, CAST(DueAtUtc AS DATE), CAST(SYSUTCDATETIME() AS DATE)) AS DaysLate,
    CASE
        WHEN DATEDIFF(DAY, CAST(DueAtUtc AS DATE), CAST(SYSUTCDATETIME() AS DATE)) > 60
             OR (TotalAmount - PaidAmount) > 10000 THEN 'urgent'
        WHEN DATEDIFF(DAY, CAST(DueAtUtc AS DATE), CAST(SYSUTCDATETIME() AS DATE)) > 30 THEN 'medium'
        ELSE 'low'
    END AS Priority
FROM finance.Invoices
WHERE DueAtUtc < SYSUTCDATETIME()
  AND (TotalAmount - PaidAmount) > 0;

-- 1.3
SELECT
    StudentId,
    TotalAmount,
    PaidAmount,
    (TotalAmount - PaidAmount) AS RemainingAmount,
    DATEDIFF(DAY, CAST(DueAtUtc AS DATE), CAST(SYSUTCDATETIME() AS DATE)) AS DaysLate,
    CASE
        WHEN DATEDIFF(DAY, CAST(DueAtUtc AS DATE), CAST(SYSUTCDATETIME() AS DATE)) > 60
             OR (TotalAmount - PaidAmount) > 10000 THEN 'urgent'
        WHEN DATEDIFF(DAY, CAST(DueAtUtc AS DATE), CAST(SYSUTCDATETIME() AS DATE)) > 30 THEN 'medium'
        ELSE 'low'
    END AS Priority
FROM finance.Invoices
WHERE DueAtUtc < SYSUTCDATETIME()
  AND (TotalAmount - PaidAmount) > 0
ORDER BY
    CASE
        WHEN DATEDIFF(DAY, CAST(DueAtUtc AS DATE), CAST(SYSUTCDATETIME() AS DATE)) > 60
             OR (TotalAmount - PaidAmount) > 10000 THEN 1
        WHEN DATEDIFF(DAY, CAST(DueAtUtc AS DATE), CAST(SYSUTCDATETIME() AS DATE)) > 30 THEN 2
        ELSE 3
    END ASC,
    (TotalAmount - PaidAmount) DESC;

-- 2.1
INSERT INTO academic.Departments (Name, Code)
VALUES (N'Data Science & Artificial Intelligence', 'DSAI');

-- 2.2
INSERT INTO academic.Courses (DepartmentId, Code, Title, CreditHours, PassingScore)
VALUES (
    (SELECT Id FROM academic.Departments WHERE Code = 'DSAI'),
    'DSAI-101',
    N'Introduction to Data Analysis',
    3,
    60
);

-- 2.3
INSERT INTO delivery.AcademicTerms (
    AcademicYear,
    TermCode,
    Name,
    StartDate,
    EndDate,
    RegistrationStartDate,
    RegistrationEndDate,
    Status
)
VALUES (
    2027,
    'SUM2027-AM',
    N'Summer 2027',
    '2027-06-15',
    '2027-08-31',
    '2027-05-01',
    '2027-06-10',
    1
);

-- 2.4
INSERT INTO communication.Announcements (
    SectionId,
    Title,
    Body,
    PublishedAtUtc,
    ExpiresAtUtc,
    CreatedByUserId,
    CreatedAtUtc,
    UpdatedAtUtc,
    Status
)
VALUES (
    NULL,
    N'Summer 2027 Registration',
    N'Summer 2027 registration opens on 1 May.',
    SYSUTCDATETIME(),
    NULL,
    (SELECT TOP (1) Id FROM [identity].Users ORDER BY Id),
    SYSUTCDATETIME(),
    SYSUTCDATETIME(),
    1
);

-- 2.5
INSERT INTO [identity].Roles (Code, Name, Description, IsSystem, IsDeleted)
VALUES (
    'TA-AM',
    N'Teaching Assistants',
    N'Teaching Assistants role',
    0,
    0
);

-- 3.1
CREATE SEQUENCE finance.InvoiceNumberSeq
    AS BIGINT
    START WITH 1
    INCREMENT BY 1
    NO CYCLE;

-- 3.2
INSERT INTO finance.Invoices (
    InvoiceNumber,
    StudentId,
    TermId,
    CurrencyCode,
    IssuedAtUtc,
    DueAtUtc,
    TotalAmount,
    PaidAmount,
    CreatedAtUtc,
    Status
)
VALUES (
    CONCAT(
        'LAB-INV-',
        YEAR(SYSUTCDATETIME()),
        '-',
        RIGHT('000000' + CAST(NEXT VALUE FOR finance.InvoiceNumberSeq AS VARCHAR(20)), 6)
    ),
    (SELECT TOP (1) Id FROM [identity].StudentProfiles ORDER BY Id),
    (SELECT TOP (1) Id FROM delivery.AcademicTerms ORDER BY Id DESC),
    'EGP',
    SYSUTCDATETIME(),
    DATEADD(DAY, 30, SYSUTCDATETIME()),
    4500.00,
    0.00,
    SYSUTCDATETIME(),
    1
);

-- 3.3
BEGIN TRANSACTION;

SELECT
    CONCAT(
        'LAB-INV-',
        YEAR(SYSUTCDATETIME()),
        '-',
        RIGHT('000000' + CAST(NEXT VALUE FOR finance.InvoiceNumberSeq AS VARCHAR(20)), 6)
    ) AS RolledBackInvoiceNumber;

ROLLBACK TRANSACTION;