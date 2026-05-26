-- ============================================
-- 死锁检测与排查
-- ============================================

-- 1. 查看当前阻塞情况
USE [MyDatabase];
GO

SELECT
    t1.resource_type AS resource_type,
    t1.resource_database_id,
    OBJECT_NAME(t1.resource_associated_entity_id) AS table_name,
    t1.request_mode,
    t1.request_status,
    t1.request_session_id AS blocked_session,
    wt.blocking_session_id,
    wt.wait_duration_ms / 1000 AS wait_seconds,
    st.text AS blocked_sql,
    st2.text AS blocker_sql
FROM sys.dm_tran_locks t1
JOIN sys.dm_os_waiting_tasks wt ON t1.lock_owner_address = wt.resource_address
JOIN sys.dm_exec_requests r ON wt.session_id = r.session_id
CROSS APPLY sys.dm_exec_sql_text(r.sql_handle) st
LEFT JOIN sys.dm_exec_requests r2 ON wt.blocking_session_id = r2.session_id
LEFT JOIN sys.dm_exec_sql_text(r2.sql_handle) st2 ON r2.session_id IS NOT NULL
WHERE t1.request_status = 'WAIT'
ORDER BY wt.wait_duration_ms DESC;

-- 2. 查看当前所有锁信息
SELECT
    tl.request_session_id,
    tl.request_mode,
    tl.request_status,
    tl.request_owner_type,
    OBJECT_NAME(p.object_id) AS table_name,
    i.name AS index_name
FROM sys.dm_tran_locks tl
LEFT JOIN sys.partitions p ON tl.resource_associated_entity_id = p.hobt_id
LEFT JOIN sys.indexes i ON p.object_id = i.object_id AND p.index_id = i.index_id
WHERE tl.resource_type = 'OBJECT'
ORDER BY tl.request_session_id;

-- 3. 查看当前活跃事务
SELECT
    t.transaction_id,
    t.name,
    s.login_name,
    s.host_name,
    s.program_name,
    t.transaction_begin_time,
    DATEDIFF(SECOND, t.transaction_begin_time, GETDATE()) AS duration_sec,
    CASE t.transaction_type
        WHEN 1 THEN 'Read/Write'
        WHEN 2 THEN 'Read-Only'
        WHEN 3 THEN 'System'
        WHEN 4 THEN 'Distributed'
    END AS transaction_type,
    CASE t.transaction_state
        WHEN 0 THEN 'Not initialized'
        WHEN 1 THEN 'Not started'
        WHEN 2 THEN 'Active'
        WHEN 3 THEN 'Ended'
        WHEN 4 THEN 'Commit initiated'
        WHEN 5 THEN 'Prepared'
        WHEN 6 THEN 'Committed'
        WHEN 7 THEN 'Rolling back'
        WHEN 8 THEN 'Rolled back'
    END AS transaction_state
FROM sys.dm_tran_active_transactions t
JOIN sys.dm_tran_session_transactions s ON t.transaction_id = s.transaction_id;

-- 4. 启用扩展事件追踪死锁（SQL Server 2012+）
-- 创建会话（如果尚未创建）
IF NOT EXISTS (SELECT 1 FROM sys.server_event_sessions WHERE name = 'DeadlockMonitor')
BEGIN
    CREATE EVENT SESSION [DeadlockMonitor] ON SERVER
    ADD EVENT sqlserver.xml_deadlock_report
    ADD TARGET package0.event_file (
        SET filename = N'Deadlocks',
        max_file_size = (5),
        max_rollover_files = (4)
    );
    ALTER EVENT SESSION [DeadlockMonitor] ON SERVER STATE = START;
END

-- 5. 查看最近死锁事件（扩展事件）
-- 需要先读取扩展事件文件
SELECT
    XEvent.value('(event/@timestamp)[1]', 'datetime2') AS DeadlockTime,
    XEvent.value('(event/data/value)[1]', 'varchar(max)') AS DeadlockGraph
FROM (
    SELECT CAST(event_data AS XML) AS XEvent
    FROM sys.fn_xe_file_target_read_file(
        'Deadlocks*.xel', NULL, NULL, NULL
    )
) AS src
ORDER BY DeadlockTime DESC;

-- 6. 查看历史死锁（SQL Server Error Log）
-- 启用跟踪标志（重启后失效，永久有效加 -1）
DBCC TRACEON(1222, -1);

-- 查看错误日志
EXEC sp_readerrorlog;
-- 或查看 SQL Server 日志中死锁记录:
-- EXEC sp_readerrorlog 0, 1, 'deadlock';
