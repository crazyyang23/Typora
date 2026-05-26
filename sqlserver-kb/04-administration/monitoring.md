# 性能监控（Monitoring）

## 简介
通过 DMV（动态管理视图）和内置工具监控 SQL Server 的运行状态。

## 常用 DMV 查询

### 当前会话和活动请求

```sql
-- 当前所有连接
SELECT
    session_id,
    login_name,
    host_name,
    program_name,
    status,
    cpu_time,
    memory_usage * 8 AS MemoryKB,
    total_elapsed_time,
    reads,
    writes
FROM sys.dm_exec_sessions
WHERE is_user_process = 1
ORDER BY cpu_time DESC;

-- 正在执行的请求
SELECT
    r.session_id,
    r.status,
    r.command,
    r.percent_complete,
    r.total_elapsed_time / 1000 AS ElapsedSec,
    r.cpu_time,
    r.reads,
    r.writes,
    t.text AS SQLText,
    p.query_plan
FROM sys.dm_exec_requests r
CROSS APPLY sys.dm_exec_sql_text(r.sql_handle) t
CROSS APPLY sys.dm_exec_query_plan(r.plan_handle) p
WHERE r.session_id > 50
ORDER BY r.total_elapsed_time DESC;
```

### 等待统计

```sql
-- 当前等待
SELECT
    wt.session_id,
    wt.wait_type,
    wt.wait_duration_ms / 1000 AS WaitSec,
    wt.blocking_session_id,
    wt.resource_description,
    t.text AS SQLText
FROM sys.dm_os_waiting_tasks wt
CROSS APPLY sys.dm_exec_sql_text(wt.sql_handle) t
WHERE wt.session_id > 50
ORDER BY wt.wait_duration_ms DESC;

-- 历史累积等待（找瓶颈）
SELECT
    wait_type,
    wait_time_ms / 1000 AS WaitSec,
    wait_time_ms - signal_wait_time_ms AS ResourceWait,
    signal_wait_time_ms AS SignalWait,
    waiting_tasks_count
FROM sys.dm_os_wait_stats
WHERE wait_type NOT IN (
    'BROKER_EVENTHANDLER', 'BROKER_RECEIVE_WAITFOR', 'BROKER_TASK_STOP',
    'CLR_AUTO_EVENT', 'CLR_MANUAL_EVENT', 'LAZYWRITER_SLEEP',
    'SLEEP_TASK', 'SLEEP_SYSTEMTASK', 'SQLTRACE_BUFFER_FLUSH',
    'WAITFOR', 'FT_IFTS_SCHEDULER_IDLE_WAIT', 'XE_DISPATCHER_WAIT',
    'DBMIRROR_EVENTS_QUEUE', 'HADR_FILESTREAM_IOMGR_IOCOMPLETION',
    'LOGMGR_QUEUE', 'REQUEST_FOR_DEADLOCK_SEARCH'
)
ORDER BY wait_time_ms DESC;
```

### 索引使用情况

```sql
-- 索引使用统计
SELECT
    OBJECT_NAME(s.object_id) AS TableName,
    i.name AS IndexName,
    i.type_desc AS IndexType,
    s.user_seeks,
    s.user_scans,
    s.user_lookups,
    s.user_updates,
    s.last_user_seek,
    s.last_user_scan
FROM sys.dm_db_index_usage_stats s
JOIN sys.indexes i ON s.object_id = i.object_id AND s.index_id = i.index_id
WHERE s.database_id = DB_ID()
  AND OBJECTPROPERTY(s.object_id, 'IsUserTable') = 1
ORDER BY (s.user_seeks + s.user_scans + s.user_lookups) DESC;
```

### 数据库大小

```sql
-- 数据库文件大小
SELECT
    DB_NAME(database_id) AS DatabaseName,
    type_desc,
    SUM(size * 8 / 1024) AS SizeMB
FROM sys.master_files
GROUP BY database_id, type_desc
ORDER BY SUM(size) DESC;

-- 当前数据库表大小
SELECT
    t.name AS TableName,
    p.rows AS RowCounts,
    SUM(a.total_pages) * 8 / 1024 AS TotalMB,
    SUM(a.used_pages) * 8 / 1024 AS UsedMB
FROM sys.tables t
JOIN sys.indexes i ON t.object_id = i.object_id
JOIN sys.partitions p ON i.object_id = p.object_id AND i.index_id = p.index_id
JOIN sys.allocation_units a ON p.partition_id = a.container_id
GROUP BY t.name, p.rows
ORDER BY TotalMB DESC;
```

### CPU 和内存

```sql
-- SQL Server 内存使用
SELECT
    (physical_memory_in_use_kb / 1024) AS MemoryUsedMB,
    (locked_page_allocations_kb / 1024) AS LockedPagesMB,
    (total_virtual_address_space_kb / 1024) AS TotalVASMB,
    process_physical_memory_low,
    process_virtual_memory_low
FROM sys.dm_os_process_memory;

-- 缓存命中率
SELECT
    (SUM(CASE WHEN counter_name = 'Buffer cache hit ratio' THEN cntr_value END * 1.0) /
     SUM(CASE WHEN counter_name = 'Buffer cache hit ratio base' THEN cntr_value END) * 100
    ) AS BufferCacheHitRatio
FROM sys.dm_os_performance_counters
WHERE counter_name IN ('Buffer cache hit ratio', 'Buffer cache hit ratio base');
```

## 注意事项
- `session_id <= 50` 是系统会话，通常不需要关注
- 等待统计是累积值，重启后清零
- 生产环境不要频繁查询所有 DMV，避免额外开销
- 建议建立基线，定期采集数据做对比

## 相关参考
- [[performance-tuning]] - 性能调优
- [[maintenance]] - 日常维护
