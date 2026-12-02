Task 6 — Predicted Plan
Expected Operators (Before Running the Query):

Table Reads:

finance.Invoices: Clustered Index Scan or Index Seek (depending on index coverage and selectivity of PaidAmount < TotalAmount and DueAtUtc < SYSUTCDATETIME()).

identity.StudentProfiles: Clustered Index Seek (or Scan) matching sp.Id = i.StudentId.

Join: Nested Loops or Hash Match (based on estimated row count after filtering).

Calculations, Sorting & Top:

Compute Scalar for derived expressions (Remaining and Urgency).

Sort to order results by Remaining DESC.

Top to return the top 15 rows.


Task 6 — Reading the Plan
IO & Time Metrics (SET STATISTICS IO, TIME ON):

Parse and compile time: CPU time = 16 ms, elapsed time = 51 ms.

finance.Invoices: Scan count 9, logical reads 11007, physical reads 0. High logical reads because the query scans the clustered index and evaluates filter predicates across rows.

identity.StudentProfiles: Scan count 0, logical reads 333, physical reads 0. Scan count is 0 because lookups use Clustered Index Seek on the primary key (Id), reading 333 logical pages across matching probes.

Worktable: Scan count 0, logical reads 0, read-ahead reads 471. Internal worktable activity used during sorting/execution flow.

Execution time: CPU time = 2063 ms, elapsed time = 885 ms. CPU time exceeds elapsed time due to parallel execution across multiple worker threads (Parallelism), while wall-clock elapsed time is lower because threads run concurrently.

Operators & Why SQL Server Chose Them (Right to Left):

Clustered Index Scan ([Invoices].[PK_Invoices] [i]): Scans the clustered index of Invoices and applies i.PaidAmount < i.TotalAmount AND i.DueAtUtc < SYSUTCDATETIME(). Chosen because there is no covering index selective enough to satisfy both predicates via a seek without scanning.

Compute Scalar (early): Computes scalar expressions such as Remaining (i.TotalAmount - i.PaidAmount) needed for sorting. Chosen because scalar evaluation is lightweight CPU work.

Sort: Sorts rows by Remaining DESC to satisfy TOP (15) ... ORDER BY Remaining DESC. Chosen because input rows are not pre-ordered by Remaining. Shows a warning due to row estimate underestimation (111 actual vs. 15 estimated rows).

Nested Loops (Inner Join): Probes StudentProfiles on sp.Id = i.StudentId for rows arriving from the upper input. Chosen because the row count entering the join is relatively small and StudentProfiles supports fast key lookups.

Clustered Index Seek ([StudentProfiles].[PK_StudentProfiles]): Performs direct index seeks on Id to fetch StudentNumber. Chosen because Id is indexed in the clustered index.

Parallelism (Gather Streams): Gathers parallel worker streams back into a serial stream before final output. Chosen to combine parallel execution results safely.

Top: Limits output to 15 rows (TOP (15)).

Compute Scalar (late) & SELECT: Evaluates Urgency (CASE WHEN ...) on the final 15 rows—avoiding unnecessary CASE evaluation on rows discarded by TOP (15)—and returns the result set.

Key Operator Properties Explained:

Physical Operation / Logical Operation: The physical execution algorithm (e.g., Clustered Index Seek, Nested Loops) versus the relational logical operation (e.g., Inner Join).

Estimated Number of Rows vs. Actual Number of Rows: Optimizer row estimates versus actual rows processed; discrepancies highlight cardinality estimation differences.

Estimated Row Size / Actual Row Size: Row width in bytes, affecting memory grant sizing for memory-consuming operators like Sort.

Estimated Operator Cost / Estimated Subtree Cost: Cost of the individual operator versus the cumulative cost of that operator and all its upstream inputs.

Predicate / Seek Predicates: Filter predicates evaluated on rows versus index seek predicates used to locate matching keys directly.

Output List: Columns projected from the operator to downstream operators.

Ordered / Order By: Indicates whether output rows are ordered and by which columns.

Where the Prediction Differed from the Actual Plan:

Parallelism: Parallel execution (Parallelism - Gather Streams, Scan count 9, and CPU time > elapsed time) appeared in the actual plan.

Compute Scalar placement: Urgency is computed late (after Top on 15 rows) rather than computing all select-list expressions early before sorting/joining.

Row count estimates: Actual rows differed from estimates (such as 111 actual vs. 15 estimated rows at Sort/Nested Loops, and 401643 actual vs. 205416 estimated on the Invoices scan path), triggering a warning on Sort.


Task 7 — Make It Faster

7.1
Problem: Non-SARGable filter because YEAR() and MONTH() are applied to CreatedAtUtc before comparison.
Fix: Rewrite March 2026 as a direct range on CreatedAtUtc (>= '2026-03-01T00:00:00' and < '2026-04-01T00:00:00').
Before: [Plan & Logical Reads]
After: [Plan & Logical Reads]

7.2
Problem: Non-SARGable filter because PaidAtUtc is passed into DATEDIFF() instead of staying alone on one side.
Fix: Move the calculation to the other side (DATEADD(DAY, -30, SYSUTCDATETIME())) and compare PaidAtUtc directly.
Before: [Plan & Logical Reads]
After: [Plan & Logical Reads]

7.3
Problem: Non-SARGable pattern because LEFT(LastName, 3) applies a function to LastName.
Fix: Use LastName LIKE N'Abd%' without touching the column.
Before: [Plan & Logical Reads]
After: [Plan & Logical Reads]

7.4
Problem: Non-SARGable expression because Id + 1 modifies the column before comparison.
Fix: Simplify the arithmetic yourself to Id = 50000.
Before: [Plan & Logical Reads]
After: [Plan & Logical Reads]

7.5
Problem: Implicit data type conversion between InvoiceNumber and N'LAB-INV-2026-000001' (shown as a warning on the SELECT operator).
Fix: Match the literal data type to the InvoiceNumber column ('LAB-INV-2026-000001') to remove the warning.
Before: [Plan, Logical Reads & Warning]
After: [Plan, Logical Reads & No Warning]

7.6
Problem: UPPER() on Email is unnecessary when the database/column collation is already case-insensitive, and prevents direct index use.
Fix: Compare Email directly with @Email without UPPER() (matching data types).
Before: [Plan & Logical Reads]
After: [Plan & Logical Reads]

7.7
Problem: A single cached plan must serve all values including NULL due to (@LastName IS NULL OR LastName = @LastName).
Fix: Build the plan for the actual value used (e.g., IF @LastName IS NULL ... ELSE ... WHERE LastName = @LastName or OPTION (RECOMPILE)).
Before: [Plan & Logical Reads]
After: [Plan & Logical Reads]

7.8
Problem: Non-SARGable filter on LMS table due to applying a function/expression to the column.
Fix: Rewrite the condition directly on the column without wrapping it.
Before: [Plan & Logical Reads]
After: [Plan & Logical Reads]