-- 4
WITH LatestTerm AS (
    SELECT TOP (1) Id
    FROM delivery.AcademicTerms
    WHERE Name <> N'Summer 2027'
    ORDER BY StartDate DESC, Id DESC
),
SummerTerm AS (
    SELECT TOP (1) Id
    FROM delivery.AcademicTerms
    WHERE Name = N'Summer 2027'
    ORDER BY Id DESC
)
INSERT INTO delivery.Sections (
    CourseId,
    TermId,
    SectionCode,
    Capacity,
    Location,
    CreatedAtUtc,
    DeliveryMode,
    Status
)
SELECT
    s.CourseId,
    (SELECT Id FROM SummerTerm),
    s.SectionCode,
    s.Capacity,
    s.Location,
    SYSUTCDATETIME(),
    s.DeliveryMode,
    s.Status
FROM delivery.Sections AS s
WHERE s.TermId = (SELECT Id FROM LatestTerm);

-- 4: Show the newly copied sections for Summer 2027
SELECT
    Id,
    CourseId,
    TermId,
    SectionCode,
    Capacity,
    Location,
    CreatedAtUtc,
    DeliveryMode,
    Status
FROM delivery.Sections
WHERE TermId = (
    SELECT TOP (1) Id
    FROM delivery.AcademicTerms
    WHERE Name = N'Summer 2027'
    ORDER BY Id DESC
)
ORDER BY Id DESC;