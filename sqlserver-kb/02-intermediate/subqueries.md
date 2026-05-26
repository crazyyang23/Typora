# 子查询与 CTE

## 简介
在查询中嵌套查询，或使用公共表表达式（CTE）组织复杂查询逻辑。

## 子查询

### 标量子查询（返回单个值）

```sql
SELECT FirstName, Salary
FROM dbo.Employees
WHERE Salary > (SELECT AVG(Salary) FROM dbo.Employees);
```

### IN 子查询

```sql
SELECT * FROM dbo.Employees
WHERE DepartmentID IN (SELECT DepartmentID FROM dbo.Departments WHERE IsActive = 1);
```

### EXISTS 子查询

```sql
-- 查找至少有一个订单的员工
SELECT e.FirstName, e.LastName
FROM dbo.Employees e
WHERE EXISTS (
    SELECT 1 FROM dbo.Orders o WHERE o.EmployeeID = e.EmployeeID
);

-- 查找没有任何订单的客户
SELECT c.CustomerName
FROM dbo.Customers c
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.Orders o WHERE o.CustomerID = c.CustomerID
);
```

### FROM 子查询（派生表）

```sql
SELECT DeptName, AvgSalary
FROM (
    SELECT
        d.DepartmentName AS DeptName,
        AVG(e.Salary) AS AvgSalary
    FROM dbo.Employees e
    JOIN dbo.Departments d ON e.DepartmentID = d.DepartmentID
    GROUP BY d.DepartmentName
) AS DeptStats
WHERE AvgSalary > 15000;
```

## CTE（公共表表达式）

### 基本 CTE

```sql
WITH DeptStats AS (
    SELECT
        d.DepartmentName,
        COUNT(*) AS EmpCount,
        AVG(e.Salary) AS AvgSalary
    FROM dbo.Employees e
    JOIN dbo.Departments d ON e.DepartmentID = d.DepartmentID
    GROUP BY d.DepartmentName
)
SELECT * FROM DeptStats
WHERE AvgSalary > 15000
ORDER BY AvgSalary DESC;
```

### 多个 CTE

```sql
WITH DeptStats AS (
    SELECT DepartmentID, AVG(Salary) AS AvgSalary FROM dbo.Employees GROUP BY DepartmentID
),
HighDepts AS (
    SELECT DepartmentID FROM DeptStats WHERE AvgSalary > 15000
)
SELECT e.FirstName, e.Salary
FROM dbo.Employees e
JOIN HighDepts hd ON e.DepartmentID = hd.DepartmentID;
```

### 递归 CTE

```sql
-- 查询组织架构（员工 → 领导 → 领导的领导...）
WITH OrgChart AS (
    -- 锚点成员：顶层领导（没有上级的）
    SELECT EmployeeID, FirstName, ManagerID, 0 AS Level
    FROM dbo.Employees
    WHERE ManagerID IS NULL

    UNION ALL

    -- 递归成员
    SELECT e.EmployeeID, e.FirstName, e.ManagerID, oc.Level + 1
    FROM dbo.Employees e
    JOIN OrgChart oc ON e.ManagerID = oc.EmployeeID
)
SELECT * FROM OrgChart ORDER BY Level, FirstName;
```

## 注意事项
- `EXISTS` 比 `IN` 在子查询结果较大时性能更好（短路）
- CTE 不物化数据，每次引用都会重新计算，复杂场景用 `#临时表`
- 递归 CTE 默认最大 100 层，可用 `MAXRECURSION` 提示调整
- CTE 的作用域只在紧跟其后的第一条语句

## 相关参考
- [[joins]] - 多表连接
- [[window-functions]] - 窗口函数
