-- ============================================
-- CTE 与递归查询
-- ============================================

-- 1. 基础 CTE
USE [MyDatabase];
GO

WITH DeptStats AS (
    SELECT
        DepartmentID,
        COUNT(*) AS EmpCount,
        AVG(Salary) AS AvgSalary,
        MAX(Salary) AS MaxSalary
    FROM dbo.Employees
    GROUP BY DepartmentID
)
SELECT
    d.DepartmentName,
    ds.EmpCount,
    ds.AvgSalary,
    ds.MaxSalary
FROM DeptStats ds
JOIN dbo.Departments d ON ds.DepartmentID = d.DepartmentID
WHERE ds.AvgSalary > 10000
ORDER BY ds.AvgSalary DESC;

-- 2. 多级 CTE
WITH DeptAvg AS (
    SELECT DepartmentID, AVG(Salary) AS AvgSalary
    FROM dbo.Employees
    GROUP BY DepartmentID
),
HighDepts AS (
    SELECT DepartmentID FROM DeptAvg WHERE AvgSalary > 15000
)
SELECT e.FirstName, e.LastName, e.Salary
FROM dbo.Employees e
JOIN HighDepts hd ON e.DepartmentID = hd.DepartmentID
ORDER BY e.Salary DESC;

-- 3. 递归 CTE：组织架构
WITH OrgChart AS (
    -- 锚点：顶级领导（没有上级）
    SELECT
        EmployeeID,
        FirstName,
        LastName,
        ManagerID,
        0 AS Level,
        CAST(FirstName + ' ' + LastName AS NVARCHAR(MAX)) AS Path
    FROM dbo.Employees
    WHERE ManagerID IS NULL

    UNION ALL

    -- 递归：下属
    SELECT
        e.EmployeeID,
        e.FirstName,
        e.LastName,
        e.ManagerID,
        oc.Level + 1,
        CAST(oc.Path + ' -> ' + e.FirstName + ' ' + e.LastName AS NVARCHAR(MAX))
    FROM dbo.Employees e
    JOIN OrgChart oc ON e.ManagerID = oc.EmployeeID
)
SELECT
    REPLICATE('  ', Level) + FirstName + ' ' + LastName AS Employee,
    Level,
    Path
FROM OrgChart
ORDER BY Path
OPTION (MAXRECURSION 20);  -- 最大递归层数

-- 4. 递归 CTE：BOM（物料清单）
WITH BOM AS (
    -- 根产品
    SELECT
        ComponentID,
        ComponentName,
        ParentID,
        Quantity,
        0 AS Level,
        CAST(ComponentName AS NVARCHAR(MAX)) AS BOMPath
    FROM dbo.Components
    WHERE ParentID IS NULL
    AND ProductID = 1

    UNION ALL

    -- 子组件
    SELECT
        c.ComponentID,
        c.ComponentName,
        c.ParentID,
        c.Quantity,
        b.Level + 1,
        CAST(b.BOMPath + ' -> ' + c.ComponentName AS NVARCHAR(MAX))
    FROM dbo.Components c
    JOIN BOM b ON c.ParentID = b.ComponentID
)
SELECT
    REPLICATE('  ', Level * 2) + ComponentName AS Component,
    Quantity,
    Level,
    BOMPath
FROM BOM
ORDER BY BOMPath;

-- 5. 递归 CTE：日期序列生成
WITH DateSequence AS (
    SELECT CAST('2026-01-01' AS DATE) AS DateValue
    UNION ALL
    SELECT DATEADD(DAY, 1, DateValue)
    FROM DateSequence
    WHERE DateValue < '2026-12-31'
)
SELECT DateValue
FROM DateSequence
OPTION (MAXRECURSION 366);

-- 6. 递归 CTE：数字序列
WITH Numbers AS (
    SELECT 1 AS n
    UNION ALL
    SELECT n + 1 FROM Numbers WHERE n < 1000
)
SELECT n FROM Numbers
OPTION (MAXRECURSION 1000);
