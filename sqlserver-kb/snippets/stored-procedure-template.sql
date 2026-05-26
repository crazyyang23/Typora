-- ============================================
-- 存储过程模板
-- ============================================

-- 1. 基本查询存储过程
USE [MyDatabase];
GO

CREATE OR ALTER PROCEDURE [dbo].[usp_GetEmployeeInfo]
    @DepartmentID INT = NULL,
    @MinSalary DECIMAL(10,2) = 0,
    @PageNumber INT = 1,
    @PageSize INT = 20,
    @TotalCount INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    -- 获取总数
    SELECT @TotalCount = COUNT(*)
    FROM dbo.Employees
    WHERE (@DepartmentID IS NULL OR DepartmentID = @DepartmentID)
      AND Salary >= @MinSalary;

    -- 分页查询
    SELECT
        EmployeeID,
        FirstName,
        LastName,
        Email,
        DepartmentID,
        Salary,
        HireDate
    FROM dbo.Employees
    WHERE (@DepartmentID IS NULL OR DepartmentID = @DepartmentID)
      AND Salary >= @MinSalary
    ORDER BY EmployeeID
    OFFSET (@PageNumber - 1) * @PageSize ROWS
    FETCH NEXT @PageSize ROWS ONLY;
END;
GO

-- 执行示例
DECLARE @Count INT;
EXEC dbo.usp_GetEmployeeInfo @DepartmentID = 3, @PageNumber = 1, @PageSize = 10, @TotalCount = @Count OUTPUT;
SELECT @Count AS TotalCount;

-- 2. 带事务的 CRUD 存储过程
CREATE OR ALTER PROCEDURE [dbo].[usp_TransferMoney]
    @FromAccount INT,
    @ToAccount INT,
    @Amount DECIMAL(10,2)
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- 扣款
        UPDATE dbo.Accounts
        SET Balance = Balance - @Amount, UpdatedAt = SYSDATETIME()
        WHERE AccountID = @FromAccount AND Balance >= @Amount;

        IF @@ROWCOUNT = 0
        BEGIN
            RAISERROR('余额不足或账户不存在，账户ID: %d', 16, 1, @FromAccount);
        END

        -- 入账
        UPDATE dbo.Accounts
        SET Balance = Balance + @Amount, UpdatedAt = SYSDATETIME()
        WHERE AccountID = @ToAccount;

        -- 记录日志
        INSERT INTO dbo.TransactionLog (FromAccount, ToAccount, Amount, TransactedAt)
        VALUES (@FromAccount, @ToAccount, @Amount, SYSDATETIME());

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;

        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrorSeverity INT = ERROR_SEVERITY();
        DECLARE @ErrorState INT = ERROR_STATE();

        RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);
    END CATCH
END;
GO

-- 3. 批量操作存储过程
CREATE OR ALTER PROCEDURE [dbo].[usp_BatchUpdateEmployeeStatus]
    @Status BIT,
    @DepartmentIDs NVARCHAR(MAX)  -- 逗号分隔，如 '1,2,3'
AS
BEGIN
    SET NOCOUNT ON;

    -- 解析逗号分隔的 ID
    ;WITH IDs AS (
        SELECT CAST(value AS INT) AS DepartmentID
        FROM STRING_SPLIT(@DepartmentIDs, ',')
    )
    UPDATE e
    SET IsActive = @Status, UpdatedAt = SYSDATETIME()
    FROM dbo.Employees e
    JOIN IDs i ON e.DepartmentID = i.DepartmentID;

    SELECT @@ROWCOUNT AS AffectedRows;
END;
GO
