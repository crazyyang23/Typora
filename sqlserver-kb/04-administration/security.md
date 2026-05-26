# 安全（Security）

## 简介
SQL Server 的安全机制包括登录、用户、角色、权限和加密等多个层面。

## 登录与用户

```sql
-- 创建 SQL Server 登录
CREATE LOGIN [app_user] WITH PASSWORD = 'StrongP@ssw0rd!';

-- 创建数据库用户并关联登录
USE MyDatabase;
CREATE USER [app_user] FOR LOGIN [app_user];

-- Windows 身份验证登录
CREATE LOGIN [DOMAIN\username] FROM WINDOWS;
```

## 角色管理

### 固定数据库角色

| 角色 | 权限 |
|------|------|
| db_owner | 数据库所有操作 |
| db_datareader | 读取所有用户表 |
| db_datawriter | 写入所有用户表 |
| db_ddladmin | 执行 DDL 操作 |
| db_securityadmin | 管理权限 |

```sql
-- 添加角色
EXEC sp_addrolemember 'db_datareader', 'app_user';
EXEC sp_addrolemember 'db_datawriter', 'app_user';

-- SQL Server 2012+ 推荐写法
ALTER ROLE db_datareader ADD MEMBER app_user;
```

### 自定义角色

```sql
-- 创建角色
CREATE ROLE [ReportReader];

-- 授予权限
GRANT SELECT ON dbo.vSalesReport TO ReportReader;
GRANT EXECUTE ON dbo.usp_GetReport TO ReportReader;

-- 添加成员
ALTER ROLE ReportReader ADD MEMBER app_user;
```

## 权限管理

```sql
-- 授予权限
GRANT SELECT, INSERT, UPDATE ON dbo.Employees TO app_user;
GRANT EXECUTE ON dbo.usp_GetEmployee TO app_user;

-- 拒绝权限（优先于 GRANT）
DENY DELETE ON dbo.Employees TO app_user;

-- 撤销权限
REVOKE INSERT ON dbo.Employees FROM app_user;

-- 查看用户权限
EXEC sp_helprotect @username = 'app_user';
```

## 行级安全（Row-Level Security）

```sql
-- 创建过滤函数
CREATE FUNCTION dbo.fn_SecurityPolicy(@DepartmentID INT)
RETURNS TABLE
WITH SCHEMABINDING
AS
RETURN SELECT 1 AS Result
WHERE @DepartmentID IN (
    SELECT DepartmentID FROM dbo.UserDeptMapping
    WHERE UserName = USER_NAME()
);
GO

-- 创建安全策略
CREATE SECURITY POLICY dbo.DepartmentFilter
ADD FILTER PREDICATE dbo.fn_SecurityPolicy(DepartmentID) ON dbo.Employees
WITH (STATE = ON);
GO
```

## 数据加密

```sql
-- 创建主密钥
CREATE MASTER KEY ENCRYPTION BY PASSWORD = 'MasterKeyP@ss!';

-- 创建证书
CREATE CERTIFICATE MyCert
WITH SUBJECT = 'Data Encryption';

-- 创建对称密钥
CREATE SYMMETRIC KEY MySymmetricKey
WITH ALGORITHM = AES_256
ENCRYPTION BY CERTIFICATE MyCert;

-- 加密数据
OPEN SYMMETRIC KEY MySymmetricKey
DECRYPTION BY CERTIFICATE MyCert;

UPDATE dbo.Employees
SET SalaryEncrypted = ENCRYPTBYKEY(KEY_GUID('MySymmetricKey'), CAST(Salary AS VARCHAR));

-- 解密
SELECT
    EmployeeID,
    CAST(DECRYPTBYKEY(SalaryEncrypted) AS DECIMAL(10,2)) AS Salary
FROM dbo.Employees;

CLOSE SYMMETRIC KEY MySymmetricKey;
```

## 注意事项
- 最小权限原则：只授予必需的权限
- 不要用 `sa` 账户运行应用程序
- 定期审查登录和用户，清理不活跃账户
- 敏感数据加密后备份密钥！否则数据无法恢复
- `DENY` 优先于 `GRANT`，即使属于 db_owner 也可能被 DENY 阻止

## 相关参考
- [[backup-restore]] - 备份与恢复
