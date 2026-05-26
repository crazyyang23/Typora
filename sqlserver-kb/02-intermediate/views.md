# 视图（Views）

## 简介
视图是预定义的查询结果集，像一个虚拟表，简化复杂查询并控制数据访问。

## 基本视图

```sql
CREATE VIEW dbo.vEmployeeDetails
AS
SELECT
    e.EmployeeID,
    e.FirstName + ' ' + e.LastName AS FullName,
    e.Email,
    d.DepartmentName,
    e.Salary,
    e.HireDate
FROM dbo.Employees e
LEFT JOIN dbo.Departments d ON e.DepartmentID = d.DepartmentID;
GO

-- 使用
SELECT * FROM dbo.vEmployeeDetails WHERE Salary > 15000;
```

## 带过滤的视图

```sql
CREATE VIEW dbo.vActiveEmployees
AS
SELECT EmployeeID, FirstName, LastName, DepartmentID
FROM dbo.Employees
WHERE IsActive = 1;
GO
```

## 加密视图

```sql
CREATE VIEW dbo.vSensitiveData
WITH ENCRYPTION    -- 隐藏视图定义
AS
SELECT EmployeeID, Salary, Bonus
FROM dbo.Employees;
GO
```

## 索引视图（物化视图）

```sql
-- 必须有 SCHEMABINDING
CREATE VIEW dbo.vDepartmentSalarySummary
WITH SCHEMABINDING
AS
SELECT
    d.DepartmentName,
    COUNT_BIG(*) AS EmpCount,
    SUM(e.Salary) AS TotalSalary,
    AVG(e.Salary) AS AvgSalary
FROM dbo.Employees e
JOIN dbo.Departments d ON e.DepartmentID = d.DepartmentID
GROUP BY d.DepartmentName;
GO

-- 在视图上创建聚集索引（物化）
CREATE UNIQUE CLUSTERED INDEX IX_vDeptSummary_DepartmentName
    ON dbo.vDepartmentSalarySummary(DepartmentName);
GO

-- 之后查询可以直接走视图索引
SELECT * FROM dbo.vDepartmentSalarySummary WITH (NOEXPAND);
```

## 修改与删除

```sql
ALTER VIEW dbo.vEmployeeDetails AS ...;
DROP VIEW IF EXISTS dbo.vEmployeeDetails;
```

## 注意事项
- 视图只是保存的查询定义，不存储数据（索引视图除外）
- `WITH SCHEMABINDING` 锁定底层表结构，防止被修改导致视图失效
- 索引视图需要 `COUNT_BIG(*)` 而非 `COUNT(*)`
- 视图不宜过深嵌套，一般不超过 3 层

## 相关参考
- [[stored-procedures]] - 存储过程
- [[indexing]] - 索引
