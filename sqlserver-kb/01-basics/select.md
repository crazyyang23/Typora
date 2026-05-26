# SELECT 查询语句

## 简介
SQL 中最常用的查询语句，用于从表中检索数据。

## 核心语法

```sql
SELECT 列名
FROM 表名
WHERE 条件
GROUP BY 列名
HAVING 聚合条件
ORDER BY 列名
OFFSET 行数 ROWS FETCH NEXT 行数 ROWS ONLY;
```

## 常用示例

### 基础查询

```sql
-- 查询所有列
SELECT * FROM dbo.Employees;

-- 查询指定列
SELECT FirstName, LastName, Salary FROM dbo.Employees;

-- 别名
SELECT FirstName AS 名, LastName AS 姓, Salary AS 薪资 FROM dbo.Employees;

-- 去重
SELECT DISTINCT DepartmentID FROM dbo.Employees;

-- TOP N
SELECT TOP 10 * FROM dbo.Employees ORDER BY Salary DESC;
SELECT TOP 10 PERCENT * FROM dbo.Employees ORDER BY HireDate;
```

### WHERE 条件

```sql
-- 比较运算符
SELECT * FROM dbo.Employees WHERE Salary > 15000;
SELECT * FROM dbo.Employees WHERE Salary BETWEEN 10000 AND 20000;

-- 逻辑运算符
SELECT * FROM dbo.Employees
WHERE DepartmentID = 3 AND Salary >= 15000
   OR DepartmentID = 1;

-- LIKE 模糊匹配
SELECT * FROM dbo.Employees WHERE Email LIKE '%@example.com';
SELECT * FROM dbo.Employees WHERE FirstName LIKE '张%';

-- IN
SELECT * FROM dbo.Employees WHERE DepartmentID IN (1, 2, 5);

-- NULL 判断
SELECT * FROM dbo.Employees WHERE DepartmentID IS NULL;
SELECT * FROM dbo.Employees WHERE DepartmentID IS NOT NULL;
```

### GROUP BY + 聚合函数

```sql
SELECT
    DepartmentID,
    COUNT(*) AS 人数,
    AVG(Salary) AS 平均薪资,
    SUM(Salary) AS 薪资总额,
    MAX(Salary) AS 最高薪资,
    MIN(Salary) AS 最低薪资
FROM dbo.Employees
GROUP BY DepartmentID
HAVING COUNT(*) > 5
ORDER BY AVG(Salary) DESC;
```

### 分页查询

```sql
-- SQL Server 2012+ 分页
SELECT *
FROM dbo.Employees
ORDER BY EmployeeID
OFFSET 20 ROWS FETCH NEXT 10 ROWS ONLY;  -- 第3页，每页10条
```

## 注意事项
- `SELECT *` 在生产环境中不推荐，应明确列名
- `LIKE '%xxx'`（前导通配符）会导致索引失效，全表扫描
- `HAVING` 在 `GROUP BY` 之后过滤聚合结果，`WHERE` 在聚合前过滤行
- 分页查询必须有 `ORDER BY`

## 相关参考
- [[joins]] - 多表连接
- [[functions]] - 常用函数
- [[dml]] - 数据操作
