# JOIN 多表连接

## 简介
用于将两个或多个表中的行根据相关列组合在一起。

## 连接类型

| 类型 | 说明 |
|------|------|
| INNER JOIN | 只返回匹配的行 |
| LEFT JOIN | 返回左表所有行，右表不匹配则为 NULL |
| RIGHT JOIN | 返回右表所有行，左表不匹配则为 NULL |
| FULL OUTER JOIN | 返回两表所有行，不匹配则为 NULL |
| CROSS JOIN | 笛卡尔积，每行与另一表每行组合 |

## 核心语法与示例

### INNER JOIN

```sql
SELECT e.FirstName, e.LastName, d.DepartmentName
FROM dbo.Employees e
INNER JOIN dbo.Departments d ON e.DepartmentID = d.DepartmentID;
```

### LEFT JOIN

```sql
-- 查询所有员工及其部门（包含没有部门的员工）
SELECT e.FirstName, e.LastName, d.DepartmentName
FROM dbo.Employees e
LEFT JOIN dbo.Departments d ON e.DepartmentID = d.DepartmentID;

-- 查找没有部门的员工（LEFT JOIN + IS NULL）
SELECT e.FirstName, e.LastName
FROM dbo.Employees e
LEFT JOIN dbo.Departments d ON e.DepartmentID = d.DepartmentID
WHERE d.DepartmentID IS NULL;
```

### 多表连接

```sql
SELECT
    e.FirstName,
    e.LastName,
    d.DepartmentName,
    p.ProjectName
FROM dbo.Employees e
INNER JOIN dbo.Departments d ON e.DepartmentID = d.DepartmentID
LEFT JOIN dbo.EmployeeProjects ep ON e.EmployeeID = ep.EmployeeID
LEFT JOIN dbo.Projects p ON ep.ProjectID = p.ProjectID;
```

### SELF JOIN（自连接）

```sql
-- 查询员工及其上级领导
SELECT
    e.FirstName AS 员工,
    m.FirstName AS 领导
FROM dbo.Employees e
LEFT JOIN dbo.Employees m ON e.ManagerID = m.EmployeeID;
```

### CROSS JOIN

```sql
-- 生成所有日期 × 所有产品的组合
SELECT d.DateKey, p.ProductID
FROM dbo.DimDate d
CROSS JOIN dbo.DimProduct p;
```

## 注意事项
- 连接条件使用 `ON`，不要用 `WHERE` 做连接（那是过滤条件）
- `LEFT JOIN` 的 `WHERE` 条件如果涉及右表列，会退化为 `INNER JOIN`
- 多表连接时，连接顺序会影响性能和结果
- 大表连接确保连接列上有索引

## 相关参考
- [[select]] - 查询语句
- [[subqueries]] - 子查询
