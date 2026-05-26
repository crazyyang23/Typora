# 存储过程

## 简介
预编译的 SQL 代码块，可接受参数、返回值，提高代码复用性和执行性能。

## 创建存储过程

```sql
CREATE PROCEDURE dbo.GetEmployeeInfo
    @DepartmentID INT = NULL,        -- 可选参数，默认 NULL
    @MinSalary DECIMAL(10,2) = 0,
    @EmpCount INT OUTPUT             -- 输出参数
AS
BEGIN
    SET NOCOUNT ON;                  -- 不返回影响行数

    SELECT EmployeeID, FirstName, LastName, Email, Salary, HireDate
    FROM dbo.Employees
    WHERE (@DepartmentID IS NULL OR DepartmentID = @DepartmentID)
      AND Salary >= @MinSalary
    ORDER BY Salary DESC;

    SET @EmpCount = @@ROWCOUNT;      -- 设置输出参数
END;
GO
```

## 执行存储过程

```sql
-- 全部默认参数
EXEC dbo.GetEmployeeInfo;

-- 指定参数
EXEC dbo.GetEmployeeInfo @DepartmentID = 3, @MinSalary = 10000;

-- 带输出参数
DECLARE @Count INT;
EXEC dbo.GetEmployeeInfo @DepartmentID = 3, @EmpCount = @Count OUTPUT;
SELECT @Count AS ResultCount;
```

## 带事务的存储过程

```sql
CREATE PROCEDURE dbo.TransferMoney
    @FromAccount INT,
    @ToAccount INT,
    @Amount DECIMAL(10,2)
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        UPDATE dbo.Accounts
        SET Balance = Balance - @Amount
        WHERE AccountID = @FromAccount AND Balance >= @Amount;

        IF @@ROWCOUNT = 0
        BEGIN
            RAISERROR('余额不足或账户不存在', 16, 1);
        END

        UPDATE dbo.Accounts
        SET Balance = Balance + @Amount
        WHERE AccountID = @ToAccount;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;

        THROW;  -- 抛出异常
    END CATCH
END;
GO
```

## 修改与删除

```sql
-- 修改
ALTER PROCEDURE dbo.GetEmployeeInfo
    @DepartmentID INT
AS
BEGIN
    -- 新逻辑
END;

-- 删除
DROP PROCEDURE IF EXISTS dbo.GetEmployeeInfo;
```

## 注意事项
- `SET NOCOUNT ON` 是必须的，否则返回的影响行数会干扰客户端
- 输出参数必须用 `OUTPUT` 关键字
- 用 `TRY...CATCH` 处理错误，事务要确保正确回滚
- 存储过程名建议统一前缀（如 `usp_` 或 `sp_`，但避免用 `sp_` 开头，那是系统存储过程）

## 相关参考
- [[transactions]] - 事务
- [[views]] - 视图
