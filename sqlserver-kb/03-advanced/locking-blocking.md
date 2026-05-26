# 锁与死锁（Locking & Blocking）

## 简介
SQL Server 通过锁机制保证并发数据的一致性，理解锁是排查死锁和性能问题的关键。

## 锁类型

| 锁类型 | 缩写 | 说明 |
|--------|------|------|
| 共享锁 | S | 读操作，多事务可同时持有 |
| 排他锁 | X | 写操作，独占，其他事务不能读或写 |
| 更新锁 | U | 准备更新时持有，防止死锁 |
| 意向锁 | IS/IX | 在更高层级表示下层有 S/X 锁 |
| 架构锁 | Sch-S/Sch-M | 编译查询或修改表结构时 |
| 批量更新锁 | BU | 批量导入时使用 |

## 锁粒度

| 粒度 | 说明 |
|------|------|
| ROW | 行级锁 |
| PAGE | 页级锁（8KB） |
| TABLE | 表级锁 |
| DATABASE | 数据库级锁 |

## 死锁排查

```sql
-- 当前阻塞情况
SELECT
    t1.resource_type,
    t1.resource_database_id,
    t1.resource_associated_entity_id,
    t1.request_mode,
    t1.request_status,
    t1.request_session_id,
    t2.blocking_session_id,
    t2.wait_duration,
    (SELECT text FROM sys.dm_exec_sql_text(t3.sql_handle)) AS sql_text
FROM sys.dm_tran_locks t1
JOIN sys.dm_os_waiting_tasks t2 ON t1.lock_owner_address = t2.resource_address
JOIN sys.dm_exec_requests t3 ON t2.session_id = t3.session_id;

-- 查看当前锁信息
SELECT
    OBJECT_NAME(p.object_id) AS 表名,
    i.name AS 索引名,
    tl.request_mode,
    tl.request_status,
    tl.request_session_id
FROM sys.dm_tran_locks tl
JOIN sys.partitions p ON tl.resource_associated_entity_id = p.hobt_id
JOIN sys.indexes i ON p.object_id = i.object_id AND p.index_id = i.index_id
WHERE tl.resource_type = 'OBJECT';
```

## 启用死锁追踪

```sql
-- 方法 1：跟踪标志
DBCC TRACEON(1222, -1);   -- 详细死锁信息到错误日志
DBCC TRACEON(1204, -1);   -- 死锁参与者和资源

-- 方法 2：扩展事件（推荐）
CREATE EVENT SESSION [DeadlockMonitor] ON SERVER
ADD EVENT sqlserver.xml_deadlock_report
ADD TARGET package0.event_file (SET filename = N'Deadlocks');
GO

ALTER EVENT SESSION [DeadlockMonitor] ON SERVER STATE = START;
```

## 减少锁冲突

```sql
-- 1. 保持事务简短
BEGIN TRAN;
UPDATE dbo.Employees SET Salary = 15000 WHERE EmployeeID = 1;
COMMIT TRAN;

-- 2. 固定访问顺序（避免循环等待）
-- 事务 A 和 B 都先更新 Employees 再更新 Departments

-- 3. 使用合适的隔离级别
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

-- 4. NOLOCK（谨慎使用，允许脏读）
SELECT * FROM dbo.Employees WITH (NOLOCK);

-- 5. ROWLOCK 提示（强制行级锁）
UPDATE dbo.Employees WITH (ROWLOCK)
SET Salary = 15000 WHERE EmployeeID = 1;
```

## 注意事项
- 死锁是两个事务互相等待对方释放锁，SQL Server 会自动选择牺牲者回滚
- `NOLOCK` 会读到未提交的数据，不适合金融等场景
- 长时间运行的事务是阻塞的根源，尽量拆分大事务
- 合理的索引可以减少锁升级（从行锁升级到表锁）

## 相关参考
- [[transactions]] - 事务
- [[performance-tuning]] - 性能调优
