# 常用函数

## 简介
SQL Server 内置的标量函数和聚合函数，用于数据处理和计算。

## 聚合函数

```sql
SELECT
    COUNT(*)          AS 总行数,
    COUNT(Email)      AS 有邮箱的人数,  -- 忽略 NULL
    COUNT(DISTINCT DepartmentID) AS 部门数,
    SUM(Salary)       AS 薪资总和,
    AVG(Salary)       AS 平均薪资,
    MAX(HireDate)     AS 最晚入职,
    MIN(HireDate)     AS 最早入职
FROM dbo.Employees;
```

## 字符串函数

```sql
SELECT
    LEN(FirstName)                  AS 长度,               -- 字符数
    DATALENGTH(N'中文') / 2         AS 字节长度,            -- NVARCHAR 字节数
    UPPER(LastName)                 AS 大写,
    LOWER(Email)                    AS 小写,
    LTRIM(RTRIM('  空格  '))       AS 去两端空格,
    TRIM('  空格  ')               AS 去两端空格(SQL2017+),
    LEFT(Email, CHARINDEX('@', Email) - 1) AS 用户名,      -- 提取 @ 前部分
    RIGHT(Email, LEN(Email) - CHARINDEX('@', Email)) AS 域名,
    SUBSTRING(Email, 1, 5)          AS 截取,
    REPLACE(Email, '@old.com', '@new.com') AS 替换,
    CONCAT(FirstName, ' ', LastName) AS 全名,              -- NULL 安全
    FirstName + ' ' + LastName      AS 全名(拼接);          -- NULL 会传播
```

## 日期函数

```sql
-- 当前时间
SELECT GETDATE()     AS 当前时间;
SELECT SYSDATETIME() AS 高精度当前时间;

-- 提取部分
SELECT
    YEAR(GETDATE())    AS 年,
    MONTH(GETDATE())   AS 月,
    DAY(GETDATE())     AS 日,
    DATEPART(WEEKDAY, GETDATE()) AS 星期几;

-- 加减时间
SELECT
    DATEADD(YEAR, 1, GETDATE())      AS 一年后,
    DATEADD(MONTH, -3, GETDATE())    AS 三个月前,
    DATEADD(DAY, 7, GETDATE())       AS 七天后;

-- 日期差
SELECT DATEDIFF(DAY, HireDate, GETDATE()) AS 入职天数 FROM dbo.Employees;

-- 日期格式化
SELECT FORMAT(GETDATE(), 'yyyy-MM-dd HH:mm:ss')  AS 标准格式;
SELECT FORMAT(GETDATE(), 'yyyy年MM月dd日')       AS 中文格式;

-- 月初/月末
SELECT
    DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()), 0)               AS 本月第一天,
    DATEADD(DAY, -1, DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()) + 1, 0)) AS 本月最后一天;
```

## 数学与转换函数

```sql
SELECT
    ABS(-100)          AS 绝对值,
    CEILING(3.14)      AS 向上取整,   -- 4
    FLOOR(3.14)        AS 向下取整,   -- 3
    ROUND(3.14159, 2)  AS 四舍五入,   -- 3.14
    RAND()             AS 随机数;

-- 类型转换
SELECT
    CAST(Salary AS INT)           AS 转整数,
    CONVERT(VARCHAR(10), GETDATE(), 120) AS 转字符串(yyyy-MM-dd),
    TRY_CAST('abc' AS INT)        AS 安全转换(失败返回NULL),
    TRY_CONVERT(INT, '123')       AS 安全转换;

-- CASE 表达式
SELECT
    FirstName,
    Salary,
    CASE
        WHEN Salary >= 20000 THEN '高薪'
        WHEN Salary >= 10000 THEN '中等'
        ELSE '低薪'
    END AS 薪资等级
FROM dbo.Employees;

-- IIF / ISNULL / NULLIF / COALESCE
SELECT
    IIF(Salary > 15000, '高', '低')      AS 高低,
    ISNULL(PhoneNumber, '未填写')        AS 电话,
    NULLIF(Salary, 0)                    AS 薪资(0转NULL),
    COALESCE(Email, PhoneNumber, '无联系方式') AS 联系方式;
```

## 注意事项
- `COUNT(*)` 包含 NULL 行，`COUNT(列名)` 忽略 NULL
- 字符串拼接 `+` 遇到 NULL 结果为 NULL，用 `CONCAT()` 更安全
- `FORMAT()` 性能较差，高频调用场景用 `CONVERT()` + 样式码
- `TRY_CAST` / `TRY_CONVERT` 是 SQL Server 2012+ 引入的

## 相关参考
- [[select]] - 查询语句
- [[window-functions]] - 窗口函数
