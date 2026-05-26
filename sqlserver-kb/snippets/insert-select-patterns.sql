-- ============================================
-- INSERT / SELECT 常用模式
-- ============================================

-- 1. 插入并返回自增 ID
USE [MyDatabase];
GO

INSERT INTO dbo.Employees (FirstName, LastName, Email, DepartmentID, Salary)
VALUES ('张三', '李四', 'zhangsan@example.com', 3, 15000);

SELECT SCOPE_IDENTITY() AS NewEmployeeID;

-- 2. 批量插入（从查询结果）
INSERT INTO dbo.Employees_Archive (EmployeeID, FirstName, LastName, Email, Salary, ArchiveDate)
SELECT EmployeeID, FirstName, LastName, Email, Salary, GETDATE()
FROM dbo.Employees
WHERE HireDate < '2023-01-01';

-- 3. UPSERT（存在则更新，不存在则插入）
-- 方式一：MERGE
MERGE INTO dbo.Employees AS target
USING (VALUES (1, '张三', '新邮箱@example.com')) AS source (EmployeeID, FirstName, Email)
    ON target.EmployeeID = source.EmployeeID
WHEN MATCHED THEN
    UPDATE SET Email = source.Email, UpdatedAt = SYSDATETIME()
WHEN NOT MATCHED THEN
    INSERT (FirstName, Email) VALUES (source.FirstName, source.Email);

-- 方式二：IF EXISTS（简单场景）
IF EXISTS (SELECT 1 FROM dbo.Employees WHERE EmployeeID = 1)
BEGIN
    UPDATE dbo.Employees SET Email = '新邮箱@example.com', UpdatedAt = SYSDATETIME()
    WHERE EmployeeID = 1;
END
ELSE
BEGIN
    INSERT INTO dbo.Employees (EmployeeID, FirstName, Email)
    VALUES (1, '张三', '新邮箱@example.com');
END;

-- 4. 带 OUTPUT 的插入/更新/删除
-- 插入时获取新行信息
DECLARE @Inserted TABLE (EmployeeID INT, FullName NVARCHAR(100));

INSERT INTO dbo.Employees (FirstName, LastName, Email)
OUTPUT inserted.EmployeeID, inserted.FirstName + ' ' + inserted.LastName INTO @Inserted
VALUES ('王五', '赵六', 'wangwu@example.com');

SELECT * FROM @Inserted;

-- 删除时保留审计信息
DECLARE @Deleted TABLE (EmployeeID INT, Salary DECIMAL(10,2), DeletedAt DATETIME2);

DELETE FROM dbo.Employees
WHERE EmployeeID = 10
OUTPUT deleted.EmployeeID, deleted.Salary, SYSDATETIME() INTO @Deleted;

INSERT INTO dbo.AuditLog (TableName, Action, RecordID, OldValue, ChangedAt)
SELECT 'Employees', 'DELETE', EmployeeID, CAST(Salary AS NVARCHAR), DeletedAt FROM @Deleted;

-- 5. 按组取最新一条（ROW_NUMBER 去重）
SELECT EmployeeID, FirstName, LastName, DepartmentID, HireDate
FROM (
    SELECT
        EmployeeID,
        FirstName,
        LastName,
        DepartmentID,
        HireDate,
        ROW_NUMBER() OVER (PARTITION BY DepartmentID ORDER BY HireDate DESC) AS rn
    FROM dbo.Employees
) AS ranked
WHERE rn = 1;

-- 6. 分页查询
DECLARE @PageNumber INT = 3;
DECLARE @PageSize INT = 10;

SELECT EmployeeID, FirstName, LastName, Salary
FROM dbo.Employees
ORDER BY EmployeeID
OFFSET (@PageNumber - 1) * @PageSize ROWS
FETCH NEXT @PageSize ROWS ONLY;
