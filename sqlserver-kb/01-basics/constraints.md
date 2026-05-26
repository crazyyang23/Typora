# 约束（Constraints）

## 简介
约束用于限制表中数据的类型和规则，确保数据完整性。

## 五种约束类型

| 约束 | 作用 |
|------|------|
| PRIMARY KEY | 唯一标识每行，不允许 NULL |
| FOREIGN KEY | 维护表间引用完整性 |
| UNIQUE | 列值唯一，允许一个 NULL |
| CHECK | 列值满足指定条件 |
| DEFAULT | 插入时未提供值则使用默认值 |

## 示例

### PRIMARY KEY

```sql
-- 创建时定义
CREATE TABLE dbo.Employees (
    EmployeeID INT NOT NULL IDENTITY(1,1),
    CONSTRAINT PK_Employees PRIMARY KEY (EmployeeID)
);

-- 添加已有表的约束
ALTER TABLE dbo.Employees
ADD CONSTRAINT PK_Employees PRIMARY KEY (EmployeeID);

-- 联合主键
ALTER TABLE dbo.OrderDetails
ADD CONSTRAINT PK_OrderDetails PRIMARY KEY (OrderID, ProductID);
```

### FOREIGN KEY

```sql
-- 创建时定义
CREATE TABLE dbo.Orders (
    OrderID INT IDENTITY(1,1) PRIMARY KEY,
    EmployeeID INT NOT NULL,
    CONSTRAINT FK_Orders_Employees
        FOREIGN KEY (EmployeeID) REFERENCES dbo.Employees(EmployeeID)
);

-- 带级联操作
ALTER TABLE dbo.Orders
ADD CONSTRAINT FK_Orders_Employees
    FOREIGN KEY (EmployeeID) REFERENCES dbo.Employees(EmployeeID)
    ON DELETE CASCADE       -- 删除主表行时自动删除子表行
    ON UPDATE CASCADE;      -- 更新主表键时自动更新子表外键

-- 查看外键依赖
SELECT
    OBJECT_NAME(fk.parent_object_id) AS 子表,
    OBJECT_NAME(fk.constraint_object_id) AS 约束名,
    OBJECT_NAME(fk.referenced_object_id) AS 主表
FROM sys.foreign_keys fk;
```

### UNIQUE

```sql
ALTER TABLE dbo.Employees
ADD CONSTRAINT UQ_Employees_Email UNIQUE (Email);

-- 联合唯一
ALTER TABLE dbo.Users
ADD CONSTRAINT UQ_Users_TenantName UNIQUE (TenantID, UserName);
```

### CHECK

```sql
ALTER TABLE dbo.Employees
ADD CONSTRAINT CK_Salary CHECK (Salary >= 0);

-- 多条件
ALTER TABLE dbo.Employees
ADD CONSTRAINT CK_Age CHECK (Age >= 18 AND Age <= 65);

-- 正则风格检查（LIKE）
ALTER TABLE dbo.Employees
ADD CONSTRAINT CK_Email_Format CHECK (Email LIKE '%@%.%');
```

### DEFAULT

```sql
ALTER TABLE dbo.Employees
ADD CONSTRAINT DF_Employees_HireDate DEFAULT GETDATE() FOR HireDate;

ALTER TABLE dbo.Employees
ADD CONSTRAINT DF_Employees_IsActive DEFAULT 1 FOR IsActive;
```

## 注意事项
- `PRIMARY KEY` 自动创建聚集索引（除非指定 NONCLUSTERED）
- `FOREIGN KEY` 引用的列必须是 `PRIMARY KEY` 或 `UNIQUE`
- `CHECK` 约束插入/更新违反规则的数据时会报错
- 删除约束：`ALTER TABLE 表名 DROP CONSTRAINT 约束名;`

## 相关参考
- [[ddl]] - 数据定义语言
