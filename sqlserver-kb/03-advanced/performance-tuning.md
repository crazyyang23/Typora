# 性能调优（Performance Tuning）

## 简介
通过优化查询、索引、配置等手段提升 SQL Server 的运行效率。

## 查询优化

### 避免 SELECT *

```sql
-- 差
SELECT * FROM dbo.Employees;

-- 好
SELECT EmployeeID, FirstName, LastName, Email FROM dbo.Employees;
```

### 参数嗅探（Parameter Sniffing）

```sql
-- 问题：参数第一次编译时的值影响后续查询计划
CREATE PROCEDURE dbo.GetEmployeesByDept @DeptID INT
AS
    SELECT * FROM dbo.Employees WHERE DepartmentID = @DeptID;

-- 解决 1：本地变量
CREATE PROCEDURE dbo.GetEmployeesByDept @DeptID INT
AS
    DECLARE @LocalDeptID INT = @DeptID;
    SELECT * FROM dbo.Employees WHERE DepartmentID = @LocalDeptID;

-- 解决 2：RECOMPILE
CREATE PROCEDURE dbo.GetEmployeesByDept @DeptID INT
AS
    SELECT * FROM dbo.Employees WHERE DepartmentID = @DeptID
    OPTION (RECOMPILE);
```

### 分页优化

```sql
-- SQL Server 2012+ 推荐写法
SELECT * FROM dbo.Products
ORDER BY ProductID
OFFSET 10000 ROWS FETCH NEXT 20 ROWS ONLY;

-- 深分页优化：先查主键再回表
SELECT p.*
FROM dbo.Products p
INNER JOIN (
    SELECT ProductID
    FROM dbo.Products
    ORDER BY ProductID
    OFFSET 10000 ROWS FETCH NEXT 20 ROWS ONLY
) AS t ON p.ProductID = t.ProductID;
```

## 更新统计信息

```sql
-- 单表
UPDATE STATISTICS dbo.Employees WITH FULLSCAN;

-- 全库
EXEC sp_updatestats;

-- 查看统计信息是否过期
SELECT
    OBJECT_NAME(object_id) AS 表名,
    name AS 统计名,
    last_updated,
    rows,
    rows_sampled,
    modification_counter
FROM sys.dm_db_stats_properties(OBJECT_ID('dbo.Employees'), 1);
```

## 配置优化

```sql
-- 查看当前配置
EXEC sp_configure 'show advanced options', 1;
RECONFIGURE;
EXEC sp_configure;

-- 常用配置
EXEC sp_configure 'max degree of parallelism', 4;      -- 最大并行度
EXEC sp_configure 'cost threshold for parallelism', 50; -- 并行查询阈值（秒）
EXEC sp_configure 'optimize for ad hoc workloads', 1;   -- 优化即席查询缓存
RECONFIGURE;
```

## 常见性能问题排查

```sql
-- 当前正在执行的慢查询
SELECT
    r.session_id,
    r.status,
    r.start_time,
    r.total_elapsed_time / 1000 AS elapsed_sec,
    r.reads,
    r.writes,
    t.text AS sql_text,
    p.query_plan
FROM sys.dm_exec_requests r
CROSS APPLY sys.dm_exec_sql_text(r.sql_handle) t
CROSS APPLY sys.dm_exec_query_plan(r.plan_handle) p
WHERE r.status = 'running'
  AND r.session_id > 50  -- 排除系统会话
ORDER BY r.total_elapsed_time DESC;

-- 最耗 CPU 的查询
SELECT TOP 20
    qs.total_worker_time / qs.execution_count AS avg_cpu,
    qs.execution_count,
    SUBSTRING(t.text, (qs.statement_start_offset / 2) + 1,
        ((CASE qs.statement_end_offset WHEN -1 THEN DATALENGTH(t.text)
          ELSE qs.statement_end_offset END - qs.statement_start_offset) / 2) + 1) AS sql_text
FROM sys.dm_exec_query_stats qs
CROSS APPLY sys.dm_exec_sql_text(qs.sql_handle) t
ORDER BY avg_cpu DESC;

-- 最耗 IO 的查询
SELECT TOP 20
    qs.total_logical_reads / qs.execution_count AS avg_logical_reads,
    qs.execution_count,
    SUBSTRING(t.text, (qs.statement_start_offset / 2) + 1,
        ((CASE qs.statement_end_offset WHEN -1 THEN DATALENGTH(t.text)
          ELSE qs.statement_end_offset END - qs.statement_start_offset) / 2) + 1) AS sql_text
FROM sys.dm_exec_query_stats qs
CROSS APPLY sys.dm_exec_sql_text(qs.sql_handle) t
ORDER BY avg_logical_reads DESC;
```

## 注意事项
- 先找到瓶颈（IO、CPU、锁），再针对性优化
- 执行计划是最可靠的诊断工具，不要盲目猜测
- 定期维护：重建索引 + 更新统计信息
- 大数据量场景考虑分区、归档、读写分离

## 相关参考
- [[execution-plans]] - 执行计划
- [[indexing]] - 索引
- [[monitoring]] - 性能监控
