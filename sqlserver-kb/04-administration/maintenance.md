# 日常维护（Maintenance）

## 简介
定期维护任务，保证数据库性能稳定和数据的完整性。

## 索引维护

```sql
-- 重建所有索引（碎片 > 30%）
ALTER INDEX ALL ON dbo.Employees REBUILD
WITH (ONLINE = ON, SORT_IN_TEMPDB = ON);
-- ONLINE = ON 仅企业版支持，维护期间不阻塞查询

-- 重组索引（碎片 5%~30%）
ALTER INDEX ALL ON dbo.Employees REORGANIZE
WITH (LOB_COMPACTION = ON);

-- 自动化维护脚本（按碎片程度选择操作）
DECLARE @SQL NVARCHAR(MAX) = '';

SELECT @SQL += CASE
    WHEN avg_fragmentation_in_percent > 30
        THEN N'ALTER INDEX ' + QUOTENAME(name) + N' ON ' + QUOTENAME(OBJECT_NAME(object_id)) + N' REBUILD;' + CHAR(13)
    WHEN avg_fragmentation_in_percent > 5
        THEN N'ALTER INDEX ' + QUOTENAME(name) + N' ON ' + QUOTENAME(OBJECT_NAME(object_id)) + N' REORGANIZE;' + CHAR(13)
    ELSE ''
END
FROM sys.dm_db_index_physical_stats(DB_ID(), NULL, NULL, NULL, 'LIMITED')
WHERE page_count > 100 AND avg_fragmentation_in_percent > 5;

EXEC sp_executesql @SQL;
```

## 更新统计信息

```sql
-- 全库更新
EXEC sp_updatestats;

-- 单表全采样
UPDATE STATISTICS dbo.Employees WITH FULLSCAN;

-- 更新所有统计信息（带采样）
EXEC sp_updatestats;
```

## 一致性检查

```sql
-- 数据库完整性检查
DBCC CHECKDB('MyDatabase') WITH NO_INFOMSGS, ALL_ERRORMSGS;

-- 单表检查
DBCC CHECKTABLE('dbo.Employees');

-- 检查标识列（自动重置种子）
DBCC CHECKIDENT('dbo.Employees', RESEED);
```

## 清理历史数据

```sql
-- 分批删除旧数据（避免锁表）
DECLARE @BatchSize INT = 5000;
DECLARE @RowCount INT = @BatchSize;

WHILE @RowCount = @BatchSize
BEGIN
    DELETE TOP (@BatchSize)
    FROM dbo.LogTable
    WHERE CreateDate < DATEADD(MONTH, -6, GETDATE());

    SET @RowCount = @@ROWCOUNT;
    WAITFOR DELAY '00:00:05';  -- 每批次间隔 5 秒
END
```

## 维护计划模板

```sql
-- 推荐的日常维护周期
-- 每天：
--   1. 备份数据库（完整/差异/日志）
--   2. 检查作业失败情况
--   3. 检查磁盘空间

-- 每周：
--   1. 更新统计信息
--   2. 检查缺失索引和未使用索引

-- 每月：
--   1. DBCC CHECKDB 完整性检查
--   2. 重建/重组碎片索引
--   3. 清理归档数据
--   4. 审查安全日志和登录

-- SQL Server Agent 维护作业
USE msdb;
GO
EXEC sp_add_job @job_name = N'Daily_Maintenance';
EXEC sp_add_jobstep
    @job_name = N'Daily_Maintenance',
    @step_name = N'Rebuild Indexes',
    @subsystem = N'TSQL',
    @command = N'EXEC sp_updatestats; ALTER INDEX ALL ON dbo.Employees REBUILD;';
```

## 注意事项
- 维护任务应在低峰时段执行
- `DBCC CHECKDB` 对大数据库可能很耗时，建议先做测试
- 索引重建会产生大量日志，确保日志空间充足
- 定期备份验证：尝试恢复到测试环境确认备份有效

## 相关参考
- [[backup-restore]] - 备份与恢复
- [[monitoring]] - 性能监控
