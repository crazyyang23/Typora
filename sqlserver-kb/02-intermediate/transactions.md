# 事务（Transactions）

## 简介
事务是一组要么全部成功、要么全部失败的 SQL 操作，保证数据的 ACID 特性。

## 基本事务

```sql
BEGIN TRANSACTION;

INSERT INTO dbo.Orders (CustomerID, OrderDate) VALUES (1, GETDATE());
DECLARE @OrderID = SCOPE_IDENTITY();

INSERT INTO dbo.OrderDetails (OrderID, ProductID, Quantity)
VALUES (@OrderID, 101, 5);

COMMIT TRANSACTION;
```

## 带错误处理的事务

```sql
BEGIN TRY
    BEGIN TRANSACTION;

    UPDATE dbo.Accounts SET Balance = Balance - 1000 WHERE AccountID = 1;
    UPDATE dbo.Accounts SET Balance = Balance + 1000 WHERE AccountID = 2;

    COMMIT TRANSACTION;
    PRINT '事务提交成功';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    PRINT '事务回滚';
    PRINT '错误: ' + ERROR_MESSAGE();
END CATCH;
```

## 隔离级别

```sql
-- 设置隔离级别
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;   -- 默认
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;  -- 脏读（不推荐）
SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;   -- 防止脏读和不可重复读
SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;      -- 最高级别，防止幻读
SET TRANSACTION ISOLATION LEVEL SNAPSHOT;          -- 基于行版本，不阻塞

BEGIN TRANSACTION;
SELECT * FROM dbo.Employees WITH (NOLOCK);  -- 脏读（READ UNCOMMITTED 简写）
COMMIT;
```

| 隔离级别 | 脏读 | 不可重复读 | 幻读 | 性能 |
|----------|------|-----------|------|------|
| READ UNCOMMITTED | 可能 | 可能 | 可能 | 最高 |
| READ COMMITTED | 不会 | 可能 | 可能 | 高（默认） |
| REPEATABLE READ | 不会 | 不会 | 可能 | 中 |
| SERIALIZABLE | 不会 | 不会 | 不会 | 低 |
| SNAPSHOT | 不会 | 不会 | 不会 | 中 |

## 保存点

```sql
BEGIN TRANSACTION;

INSERT INTO dbo.Table1 VALUES (1);
SAVE TRANSACTION PointA;

INSERT INTO dbo.Table2 VALUES (2);
-- 回滚到保存点（Table1 的插入不受影响）
ROLLBACK TRANSACTION PointA;

INSERT INTO dbo.Table3 VALUES (3);
COMMIT TRANSACTION;
```

## 注意事项
- `@@TRANCOUNT` 表示当前嵌套事务级别，大于 0 才有事务需要回滚
- SQL Server 的嵌套事务 `BEGIN TRANSACTION` 只增加计数器，`COMMIT` 才真正提交
- 长事务会导致锁持有时间变长，影响并发性能
- `SNAPSHOT` 隔离需要先在数据库级别启用：`ALTER DATABASE db SET ALLOW_SNAPSHOT_ISOLATION ON`

## 相关参考
- [[stored-procedures]] - 存储过程
- [[locking-blocking]] - 锁与阻塞
