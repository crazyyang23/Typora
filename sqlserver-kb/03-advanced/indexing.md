# 索引（Indexing）

## 简介
索引是加速查询的数据结构，类似于书的目录。正确设计索引是性能优化的基础。

## 索引类型

### 聚集索引（Clustered Index）
数据行按索引顺序物理存储，每表只有一个。

```sql
-- 创建（主键默认自动创建）
CREATE CLUSTERED INDEX IX_Employees_ID ON dbo.Employees(EmployeeID);
```

### 非聚集索引（Nonclustered Index）
单独的索引结构，指向数据行。

```sql
CREATE NONCLUSTERED INDEX IX_Employees_LastName
    ON dbo.Employees(LastName);
```

### 覆盖索引（含 INCLUDE）

```sql
CREATE NONCLUSTERED INDEX IX_Employees_Department
    ON dbo.Employees(DepartmentID)
    INCLUDE (FirstName, LastName, Email, Salary);
-- INCLUDE 列不参与排序/过滤，只用于 SELECT 返回，避免回表
```

### 复合索引

```sql
-- 多列索引，顺序很重要：等值列在前，范围列在后
CREATE NONCLUSTERED INDEX IX_Orders_Customer_Date
    ON dbo.Orders(CustomerID, OrderDate DESC)
    INCLUDE (TotalAmount);
```

### 过滤索引

```sql
-- 只对活跃员工建索引，节省空间
CREATE NONCLUSTERED INDEX IX_Employees_Active_Email
    ON dbo.Employees(Email)
    WHERE IsActive = 1;
```

### 唯一索引

```sql
CREATE UNIQUE NONCLUSTERED INDEX IX_Employees_Email
    ON dbo.Employees(Email);
```

## 索引分析

```sql
-- 查找缺失索引（DMV）
SELECT
    migs.avg_total_user_cost * migs.avg_user_impact * (migs.user_seeks + migs.user_scans) AS improvement_measure,
    mid.statement AS table_name,
    mid.equality_columns,
    mid.inequality_columns,
    mid.included_columns
FROM sys.dm_db_missing_index_group_stats migs
JOIN sys.dm_db_missing_index_groups mig ON migs.group_handle = mig.index_group_handle
JOIN sys.dm_db_missing_index_details mid ON mig.index_handle = mid.index_handle
ORDER BY improvement_measure DESC;

-- 查找未使用的索引
SELECT
    OBJECT_NAME(s.object_id) AS 表名,
    i.name AS 索引名,
    s.user_seeks,
    s.user_scans,
    s.user_lookups,
    s.user_updates
FROM sys.dm_db_index_usage_stats s
JOIN sys.indexes i ON s.object_id = i.object_id AND s.index_id = i.index_id
WHERE s.database_id = DB_ID()
  AND s.user_seeks = 0 AND s.user_scans = 0 AND s.user_lookups = 0
  AND i.type > 0  -- 排除堆
ORDER BY s.user_updates DESC;
```

## 索引碎片与维护

```sql
-- 检查索引碎片
SELECT
    OBJECT_NAME(ips.object_id) AS 表名,
    i.name AS 索引名,
    ips.avg_fragmentation_in_percent,
    ips.page_count
FROM sys.dm_db_index_physical_stats(DB_ID(), NULL, NULL, NULL, 'LIMITED') ips
JOIN sys.indexes i ON ips.object_id = i.object_id AND ips.index_id = i.index_id
WHERE ips.page_count > 100
ORDER BY ips.avg_fragmentation_in_percent DESC;

-- 重建索引（碎片 > 30%）
ALTER INDEX ALL ON dbo.Employees REBUILD;

-- 重组索引（碎片 5%~30%）
ALTER INDEX ALL ON dbo.Employees REORGANIZE;
```

## 注意事项
- 聚集索引的选择：最好是自增、唯一、经常被范围查询的列
- 索引不是越多越好，每个索引都会增加写操作的开销
- `LIKE '%xxx'`、`!=`、函数包裹列（如 `YEAR(CreateDate)`）都会导致索引失效
- 定期维护索引：重建/重组 + 更新统计信息

## 相关参考
- [[performance-tuning]] - 性能调优
- [[execution-plans]] - 执行计划
