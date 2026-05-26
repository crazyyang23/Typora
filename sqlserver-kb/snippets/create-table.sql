-- ============================================
-- 常用建表模板
-- ============================================

-- 1. 基础员工表（自增主键 + 外键 + 默认值）
USE [MyDatabase];
GO

CREATE TABLE [dbo].[Employees] (
    [EmployeeID]   INT            NOT NULL IDENTITY(1,1),
    [FirstName]    NVARCHAR(50)   NOT NULL,
    [LastName]     NVARCHAR(50)   NOT NULL,
    [Email]        NVARCHAR(100)  NOT NULL,
    [PhoneNumber]  NVARCHAR(20)   NULL,
    [HireDate]     DATE           NOT NULL DEFAULT GETDATE(),
    [Salary]       DECIMAL(10,2)  NULL,
    [DepartmentID] INT            NULL,
    [IsActive]     BIT            NOT NULL DEFAULT 1,
    [CreatedAt]    DATETIME2      NOT NULL DEFAULT SYSDATETIME(),
    [UpdatedAt]    DATETIME2      NULL,
    CONSTRAINT [PK_Employees] PRIMARY KEY CLUSTERED ([EmployeeID])
);
GO

-- 2. 部门表
CREATE TABLE [dbo].[Departments] (
    [DepartmentID]   INT           NOT NULL IDENTITY(1,1),
    [DepartmentName] NVARCHAR(100) NOT NULL,
    [ManagerID]      INT           NULL,
    [Budget]         DECIMAL(15,2) NULL,
    [IsActive]       BIT           NOT NULL DEFAULT 1,
    CONSTRAINT [PK_Departments] PRIMARY KEY CLUSTERED ([DepartmentID])
);
GO

-- 3. 订单表（带外键 + 计算列）
CREATE TABLE [dbo].[Orders] (
    [OrderID]      INT            NOT NULL IDENTITY(1,1),
    [CustomerID]   INT            NOT NULL,
    [OrderDate]    DATETIME2      NOT NULL DEFAULT SYSDATETIME(),
    [ShipDate]     DATE           NULL,
    [SubTotal]     DECIMAL(12,2)  NOT NULL DEFAULT 0,
    [TaxRate]      DECIMAL(5,4)   NOT NULL DEFAULT 0.13,
    [TaxAmount]    AS ([SubTotal] * [TaxRate]),  -- 计算列
    [TotalAmount]  AS ([SubTotal] + [SubTotal] * [TaxRate]),
    [Status]       TINYINT        NOT NULL DEFAULT 0,  -- 0=待处理 1=已发货 2=已完成
    CONSTRAINT [PK_Orders] PRIMARY KEY CLUSTERED ([OrderID])
);
GO

-- 4. 审计日志表
CREATE TABLE [dbo].[AuditLog] (
    [LogID]        BIGINT         NOT NULL IDENTITY(1,1),
    [TableName]    NVARCHAR(100)  NOT NULL,
    [Action]       NVARCHAR(20)   NOT NULL,  -- INSERT/UPDATE/DELETE
    [RecordID]     INT            NULL,
    [OldValue]     NVARCHAR(MAX)  NULL,
    [NewValue]     NVARCHAR(MAX)  NULL,
    [ChangedBy]    NVARCHAR(100)  NOT NULL DEFAULT SYSTEM_USER,
    [ChangedAt]    DATETIME2      NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT [PK_AuditLog] PRIMARY KEY CLUSTERED ([LogID])
);
GO

-- 5. 多对多关系（员工项目关联表）
CREATE TABLE [dbo].[EmployeeProjects] (
    [EmployeeID]   INT            NOT NULL,
    [ProjectID]    INT            NOT NULL,
    [Role]         NVARCHAR(50)   NULL,
    [StartDate]    DATE           NOT NULL DEFAULT GETDATE(),
    [EndDate]      DATE           NULL,
    CONSTRAINT [PK_EmployeeProjects] PRIMARY KEY CLUSTERED ([EmployeeID], [ProjectID]),
    CONSTRAINT [FK_EP_Employees] FOREIGN KEY ([EmployeeID]) REFERENCES [dbo].[Employees]([EmployeeID]),
    CONSTRAINT [FK_EP_Projects] FOREIGN KEY ([ProjectID]) REFERENCES [dbo].[Projects]([ProjectID])
);
GO
