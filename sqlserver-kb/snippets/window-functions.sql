-- ============================================
-- 窗口函数示例
-- ============================================

-- 1. 排名函数对比
USE [MyDatabase];
GO

SELECT
    EmployeeID,
    FirstName,
    DepartmentID,
    Salary,
    ROW_NUMBER() OVER (ORDER BY Salary DESC)             AS RowNum,
    RANK()       OVER (ORDER BY Salary DESC)             AS Rank,
    DENSE_RANK() OVER (ORDER BY Salary DESC)             AS DenseRank,
    NTILE(4)     OVER (ORDER BY Salary DESC)             AS Quartile
FROM dbo.Employees;

-- 2. 部门内排名
SELECT
    EmployeeID,
    FirstName,
    DepartmentID,
    Salary,
    ROW_NUMBER() OVER (PARTITION BY DepartmentID ORDER BY Salary DESC) AS DeptRank,
    DENSE_RANK() OVER (PARTITION BY DepartmentID ORDER BY Salary DESC) AS DeptDenseRank
FROM dbo.Employees
WHERE DepartmentID IS NOT NULL;

-- 3. 同比/环比
SELECT
    Month,
    Revenue,
    LAG(Revenue, 1) OVER (ORDER BY Month)             AS PrevMonth,
    LEAD(Revenue, 1) OVER (ORDER BY Month)            AS NextMonth,
    Revenue - LAG(Revenue, 1) OVER (ORDER BY Month)   AS MoM_Change,
    CASE WHEN LAG(Revenue, 1) OVER (ORDER BY Month) > 0
        THEN CAST((Revenue - LAG(Revenue, 1) OVER (ORDER BY Month))
                  * 100.0 / LAG(Revenue, 1) OVER (ORDER BY Month) AS DECIMAL(10,2))
        ELSE NULL
    END AS MoM_Pct
FROM dbo.MonthlyRevenue
ORDER BY Month;

-- 4. 累计求和
SELECT
    OrderDate,
    Amount,
    SUM(Amount) OVER (ORDER BY OrderDate ROWS UNBOUNDED PRECEDING) AS RunningTotal,
    COUNT(*) OVER (ORDER BY OrderDate ROWS UNBOUNDED PRECEDING)    AS RunningCount
FROM dbo.Orders;

-- 5. 移动平均（7天）
SELECT
    DateKey,
    DailySales,
    AVG(DailySales) OVER (
        ORDER BY DateKey
        ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
    ) AS MovingAvg7Days,
    MAX(DailySales) OVER (
        ORDER BY DateKey
        ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
    ) AS Max7Days
FROM dbo.DailySalesReport
ORDER BY DateKey;

-- 6. 部门占比
SELECT
    DepartmentID,
    FirstName,
    Salary,
    SUM(Salary) OVER (PARTITION BY DepartmentID)         AS DeptTotal,
    SUM(Salary) OVER ()                                  AS GrandTotal,
    CAST(Salary * 100.0 / SUM(Salary) OVER (PARTITION BY DepartmentID) AS DECIMAL(10,2)) AS DeptPct,
    CAST(SUM(Salary) OVER (PARTITION BY DepartmentID) * 100.0 / SUM(Salary) OVER () AS DECIMAL(10,2)) AS DeptOfTotalPct
FROM dbo.Employees
ORDER BY DepartmentID, Salary DESC;

-- 7. 首末值
SELECT
    EmployeeID,
    DepartmentID,
    HireDate,
    FIRST_VALUE(HireDate) OVER (PARTITION BY DepartmentID ORDER BY HireDate) AS FirstHire,
    LAST_VALUE(HireDate) OVER (
        PARTITION BY DepartmentID ORDER BY HireDate
        ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
    ) AS LastHire
FROM dbo.Employees;
