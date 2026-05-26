# DML（数据操作语言）

## 简介
用于对表中数据进行增、删、改操作。

## 核心语法

### INSERT

```sql
-- 插入单行
INSERT INTO dbo.Employees (FirstName, LastName, Email, HireDate, Salary, DepartmentID)
VALUES ('张三', '李四', 'zhangsan@example.com', '2024-01-15', 15000.00, 3);

-- 插入多行
INSERT INTO dbo.Employees (FirstName, LastName, Email, HireDate, Salary, DepartmentID)
VALUES
    ('王五', '赵六', 'wangwu@example.com', '2024-02-01', 12000.00, 1),
    ('孙七', '周八', 'sunqi@example.com', '2024-03-10', 18000.00, 2);

-- 从查询结果插入
INSERT INTO dbo.Employees_Archive
SELECT * FROM dbo.Employees WHERE HireDate < '2023-01-01';
```

### UPDATE

```sql
-- 更新单条
UPDATE dbo.Employees
SET Salary = 16000.00, Email = 'newemail@example.com'
WHERE EmployeeID = 1;

-- 批量更新（带条件）
UPDATE dbo.Employees
SET Salary = Salary * 1.1
WHERE DepartmentID = 3 AND HireDate < '2023-01-01';

-- 多表关联更新
UPDATE e
SET e.DepartmentName = d.DepartmentName
FROM dbo.Employees e
INNER JOIN dbo.Departments d ON e.DepartmentID = d.DepartmentID;
```

### DELETE

```sql
-- 删除单条
DELETE FROM dbo.Employees WHERE EmployeeID = 5;

-- 条件删除
DELETE FROM dbo.Employees WHERE HireDate < '2020-01-01';

-- 关联删除
DELETE e
FROM dbo.Employees e
INNER JOIN dbo.Departments d ON e.DepartmentID = d.DepartmentID
WHERE d.DepartmentName = '已撤销部门';

-- 输出删除的行（审计用）
DELETE FROM dbo.Employees
WHERE EmployeeID = 10
OUTPUT DELETED.*;
```

## 注意事项
- `UPDATE` 和 `DELETE` 务必带 `WHERE` 条件，否则会影响全表
- 大批量删除建议分批进行，避免锁表和日志爆满
- `OUTPUT` 子句可用于审计和归档删除的数据
- 插入 `IDENTITY` 列时不需要手动赋值

## 相关参考
- [[ddl]] - 数据定义语言
- [[select]] - 查询语句
