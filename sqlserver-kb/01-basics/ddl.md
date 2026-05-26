# DDL（数据定义语言）

## 简介
用于创建、修改和删除数据库对象（表、列、索引等）的 SQL 语句。

## 核心语法

### 创建表

```sql
CREATE TABLE [dbo].[Employees] (
    EmployeeID    INT            NOT NULL IDENTITY(1,1),
    FirstName     NVARCHAR(50)   NOT NULL,
    LastName      NVARCHAR(50)   NOT NULL,
    Email         NVARCHAR(100)  NULL,
    HireDate      DATE           NOT NULL DEFAULT GETDATE(),
    Salary        DECIMAL(10,2)  NULL,
    DepartmentID  INT            NULL,
    CONSTRAINT PK_Employees PRIMARY KEY CLUSTERED (EmployeeID),
    CONSTRAINT FK_Employees_Departments FOREIGN KEY (DepartmentID)
        REFERENCES dbo.Departments(DepartmentID)
);
```

### 修改表

```sql
-- 添加列
ALTER TABLE dbo.Employees ADD PhoneNumber NVARCHAR(20) NULL;

-- 修改列类型
ALTER TABLE dbo.Employees ALTER COLUMN Email NVARCHAR(150) NOT NULL;

-- 删除列
ALTER TABLE dbo.Employees DROP COLUMN PhoneNumber;

-- 添加约束
ALTER TABLE dbo.Employees ADD CONSTRAINT CK_Salary CHECK (Salary >= 0);
```

### 删除表

```sql
-- 删除表（有外键依赖时先删子表）
DROP TABLE IF EXISTS dbo.Employees;

-- 截断表（快速清空，不可回滚）
TRUNCATE TABLE dbo.Employees;
```

### 创建/删除索引

```sql
CREATE NONCLUSTERED INDEX IX_Employees_LastName
    ON dbo.Employees(LastName) INCLUDE (FirstName, Email);

DROP INDEX IX_Employees_LastName ON dbo.Employees;
```

## 注意事项
- `IDENTITY(1,1)` 表示从 1 开始，每次递增 1
- `NVARCHAR` 用于存储 Unicode 字符（中文等），`VARCHAR` 只支持 ASCII
- `DROP TABLE` 会删除数据和结构，`TRUNCATE` 只清空数据但保留结构
- 修改有数据的列类型时，如果存在不兼容数据会报错

## 相关参考
- [[constraints]] - 约束详解
- [[dml]] - 数据操作语言
