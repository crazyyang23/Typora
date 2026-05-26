# 触发器（Triggers）

## 简介
触发器是在表上执行 INSERT、UPDATE、DELETE 操作时自动执行的存储过程。

## DML 触发器

### AFTER 触发器

```sql
CREATE TRIGGER trg_AuditEmployeeUpdate
ON dbo.Employees
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    -- 记录变更
    INSERT INTO dbo.AuditLog (TableName, Action, EmployeeID, OldValue, NewValue, ChangedAt)
    SELECT
        'Employees',
        'UPDATE',
        d.EmployeeID,
        'Salary: ' + CAST(d.Salary AS VARCHAR),
        'Salary: ' + CAST(i.Salary AS VARCHAR),
        GETDATE()
    FROM deleted d
    JOIN inserted i ON d.EmployeeID = i.EmployeeID
    WHERE d.Salary <> i.Salary;
END;
GO
```

### INSTEAD OF 触发器

```sql
CREATE TRIGGER trg_InsteadOfDelete
ON dbo.Employees
INSTEAD OF DELETE
AS
BEGIN
    SET NOCOUNT ON;

    -- 软删除：更新状态而非真正删除
    UPDATE e
    SET IsActive = 0
    FROM dbo.Employees e
    JOIN deleted d ON e.EmployeeID = d.EmployeeID;
END;
GO
```

## 常用模式

### inserted 和 deleted 表

```sql
CREATE TRIGGER trg_EmployeeHistory
ON dbo.Employees
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    -- deleted: 更新前的旧行
    -- inserted: 更新后的新行
    INSERT INTO dbo.EmployeeHistory (EmployeeID, OldFirstName, NewFirstName, ChangeDate)
    SELECT d.EmployeeID, d.FirstName, i.FirstName, GETDATE()
    FROM deleted d
    JOIN inserted i ON d.EmployeeID = i.EmployeeID;
END;
GO
```

### 防止批量误操作

```sql
CREATE TRIGGER trg_PreventBatchDelete
ON dbo.Employees
AFTER DELETE
AS
BEGIN
    SET NOCOUNT ON;

    IF (SELECT COUNT(*) FROM deleted) > 10
    BEGIN
        RAISERROR('单次删除超过10条，操作已阻止！', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
END;
GO
```

## 管理触发器

```sql
-- 查看表的所有触发器
SELECT name, is_disabled, create_date, modify_date
FROM sys.triggers
WHERE parent_id = OBJECT_ID('dbo.Employees');

-- 禁用/启用
DISABLE TRIGGER trg_AuditEmployeeUpdate ON dbo.Employees;
ENABLE TRIGGER trg_AuditEmployeeUpdate ON dbo.Employees;

-- 删除
DROP TRIGGER IF EXISTS trg_AuditEmployeeUpdate;
```

## 注意事项
- 触发器中不要用 `RETURN`，它不阻止触发器执行，用 `ROLLBACK` 才行
- 触发器是行级触发的，但 `inserted` 和 `deleted` 是集合，必须按集合处理
- 过多的触发器会影响写性能，调试也困难
- 触发器内不能使用事务控制语句（如 `CREATE DATABASE` 等）

## 相关参考
- [[stored-procedures]] - 存储过程
- [[transactions]] - 事务
