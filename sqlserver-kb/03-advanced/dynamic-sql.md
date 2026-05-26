# 动态 SQL（Dynamic SQL）

## 简介
在运行时构建 SQL 字符串并执行，适用于条件不确定、表名动态变化等场景。

## 执行方式

### EXEC（简单但不安全）

```sql
DECLARE @SQL NVARCHAR(MAX) = 'SELECT * FROM dbo.Employees WHERE DepartmentID = ' + CAST(@DeptID AS NVARCHAR);
EXEC (@SQL);
```

### sp_executesql（推荐，支持参数化）

```sql
DECLARE @SQL NVARCHAR(MAX);
DECLARE @Params NVARCHAR(MAX);

SET @SQL = N'
    SELECT EmployeeID, FirstName, LastName, Salary
    FROM dbo.Employees
    WHERE DepartmentID = @DeptID
      AND Salary >= @MinSalary';

SET @Params = N'@DeptID INT, @MinSalary DECIMAL(10,2)';

EXEC sp_executesql @SQL, @Params,
    @DeptID = 3,
    @MinSalary = 10000;
```

## 动态排序

```sql
DECLARE @SQL NVARCHAR(MAX), @OrderBy NVARCHAR(50) = 'Salary';

SET @SQL = N'
    SELECT EmployeeID, FirstName, Salary
    FROM dbo.Employees
    ORDER BY ' + CASE
        WHEN @OrderBy IN ('FirstName', 'Salary', 'HireDate')
        THEN @OrderBy
        ELSE 'EmployeeID'
    END;

EXEC sp_executesql @SQL;
```

## 动态表名/列名（无法参数化）

```sql
DECLARE @TableName SYSNAME = 'Employees';
DECLARE @SQL NVARCHAR(MAX);

-- 用 QUOTENAME 防止 SQL 注入
SET @SQL = N'SELECT * FROM ' + QUOTENAME(@TableName);
EXEC sp_executesql @SQL;
```

## 动态批量更新

```sql
DECLARE @SQL NVARCHAR(MAX) = N'';

SELECT @SQL += N'
    UPDATE ' + QUOTENAME(s.name) + '.' + QUOTENAME(t.name) + N'
    SET UpdatedAt = GETDATE()
    WHERE IsActive = 1;'
FROM sys.tables t
JOIN sys.schemas s ON t.schema_id = s.schema_id
WHERE t.name LIKE 'Temp_%';

EXEC sp_executesql @SQL;
```

## 获取动态 SQL 的结果

```sql
DECLARE @SQL NVARCHAR(MAX) = N'SELECT @Count = COUNT(*) FROM dbo.Employees WHERE DepartmentID = @DeptID';
DECLARE @Count INT;

EXEC sp_executesql @SQL,
    N'@DeptID INT, @Count INT OUTPUT',
    @DeptID = 3,
    @Count = @Count OUTPUT;

SELECT @Count AS EmpCount;
```

## 注意事项
- **SQL 注入**：永远不要直接拼接用户输入，使用 `sp_executesql` + 参数化
- `QUOTENAME()` 用于安全包裹对象名（表名、列名）
- 动态 SQL 的执行计划会被缓存，相同字符串重用
- `EXEC` 创建的执行计划作用域不同，不如 `sp_executesql` 高效
- 调试动态 SQL 时先用 `PRINT @SQL` 查看完整语句

## 相关参考
- [[stored-procedures]] - 存储过程
- [[performance-tuning]] - 性能调优
