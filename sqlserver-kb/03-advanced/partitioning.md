# 表分区（Partitioning）

## 简介
将大表按某个列的值范围拆分成多个物理存储单元，逻辑上仍是一张表。

## 创建分区

### 1. 创建分区函数

```sql
-- 按年份分区
CREATE PARTITION FUNCTION pf_OrderDate (DATE)
AS RANGE RIGHT FOR VALUES (
    '2022-01-01',
    '2023-01-01',
    '2024-01-01',
    '2025-01-01'
);
-- 分区: [2022前] [2022] [2023] [2024] [2025后]
```

### 2. 创建分区方案

```sql
CREATE PARTITION SCHEME ps_OrderDate
AS PARTITION pf_OrderDate
TO (
    [PRIMARY],   -- 2022年之前
    [PRIMARY],   -- 2022年
    [PRIMARY],   -- 2023年
    [PRIMARY],   -- 2024年
    [PRIMARY]    -- 2025年之后
);
-- 实际生产中应分配到不同文件组
```

### 3. 创建分区表

```sql
CREATE TABLE dbo.Orders (
    OrderID INT IDENTITY(1,1),
    CustomerID INT,
    OrderDate DATE,
    TotalAmount DECIMAL(10,2)
) ON ps_OrderDate(OrderDate);

-- 分区表必须有分区键在聚集索引中
CREATE CLUSTERED INDEX IX_Orders_OrderDate
    ON dbo.Orders(OrderDate);
```

## 分区操作

```sql
-- 查看分区信息
SELECT
    OBJECT_NAME(p.object_id) AS 表名,
    p.partition_number,
    pf.name AS 分区函数,
    rv.value AS 边界值,
    p.rows,
    fg.name AS 文件组
FROM sys.partitions p
JOIN sys.indexes i ON p.object_id = i.object_id AND p.index_id = i.index_id
JOIN sys.partition_schemes ps ON i.data_space_id = ps.data_space_id
JOIN sys.partition_functions pf ON ps.function_id = pf.function_id
LEFT JOIN sys.partition_range_values rv ON pf.function_id = rv.function_id
    AND p.partition_number = rv.boundary_id
JOIN sys.allocation_units au ON p.hobt_id = au.container_id
JOIN sys.filegroups fg ON au.data_space_id = fg.data_space_id
WHERE p.object_id = OBJECT_ID('dbo.Orders')
ORDER BY p.partition_number;

-- 添加新分区（新增边界值）
ALTER PARTITION FUNCTION pf_OrderDate()
SPLIT RANGE ('2026-01-01');

-- 合并分区
ALTER PARTITION FUNCTION pf_OrderDate()
MERGE RANGE ('2022-01-01');

-- 切换分区（快速归档）
ALTER TABLE dbo.Orders SWITCH PARTITION 1 TO dbo.Orders_Archive PARTITION 1;
```

## 注意事项
- 分区键必须是聚集索引的一部分
- `RANGE RIGHT` 表示边界值属于右侧分区
- 分区切换（SWITCH）要求目标表结构和索引完全一致
- 不是所有场景都需要分区，通常单表超过千万行才考虑

## 相关参考
- [[indexing]] - 索引
