# 执行计划（Execution Plans）

## 简介
执行计划是 SQL Server 优化器生成的查询执行策略，理解它是性能调优的关键。

## 查看执行计划

```sql
-- 图形执行计划（SSMS）
-- Ctrl + M 开启 "包含实际执行计划"，然后执行查询

-- 文本执行计划
SET SHOWPLAN_TEXT ON;
GO
SELECT * FROM dbo.Employees WHERE DepartmentID = 3;
GO
SET SHOWPLAN_TEXT OFF;

-- 实际执行计划（XML）
SET STATISTICS XML ON;
SELECT * FROM dbo.Employees WHERE DepartmentID = 3;
SET STATISTICS XML OFF;

-- 预估执行计划
SET SHOWPLAN_ALL ON;
GO
SELECT * FROM dbo.Employees WHERE DepartmentID = 3;
GO
SET SHOWPLAN_ALL OFF;
```

## 常见操作符解读

| 操作符 | 说明 | 性能影响 |
|--------|------|----------|
| Clustered Index Seek | 通过聚集索引精确查找 | 最优 |
| Nonclustered Index Seek | 通过非聚集索引查找 | 优 |
| Index Scan | 扫描整个索引 | 中（数据量大时有问题） |
| Table Scan | 扫描堆表（无聚集索引） | 差 |
| Key Lookup | 通过聚集索引键回表查其他列 | 差（应使用 INCLUDE 消除） |
| RID Lookup | 通过 RID 回表查堆表 | 差 |
| Nested Loops Join | 嵌套循环连接 | 小表驱动大表时好 |
| Hash Match Join | 哈希连接 | 大数据量时常见 |
| Merge Join | 归并连接 | 两表已排序时好 |
| Sort | 排序操作 | 可能导致溢出到磁盘 |
| Spool | 暂存中间结果 | 递归或重复计算时出现 |

## 常见问题与优化

### Key Lookup 消除

```sql
-- 问题：有 Key Lookup，说明索引没覆盖 SELECT 的所有列
-- 解决：添加 INCLUDE 列
CREATE NONCLUSTERED INDEX IX_Employees_Department
    ON dbo.Employees(DepartmentID)
    INCLUDE (FirstName, LastName, Email, Salary);
```

### 隐式类型转换

```sql
-- 问题：列是 VARCHAR，参数是 NVARCHAR，导致索引失效
-- 解决：确保参数类型与列类型一致
SELECT * FROM dbo.Employees WHERE EmployeeName = N'张三';  -- 如果列是 VARCHAR 则隐式转换
```

### 函数导致索引失效

```sql
-- 问题
SELECT * FROM dbo.Employees WHERE YEAR(HireDate) = 2024;

-- 解决：用范围查询
SELECT * FROM dbo.Employees
WHERE HireDate >= '2024-01-01' AND HireDate < '2025-01-01';
```

## 开销分析

```sql
-- 查看查询的 IO 和 CPU 消耗
SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT * FROM dbo.Employees WHERE DepartmentID = 3;

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;

-- 关注指标：
-- 逻辑读取（logical reads）: 从内存页读取的次数，越低越好
-- 物理读取（physical reads）: 从磁盘读取，应尽量避免
-- CPU 时间 vs 已用时间: CPU 高说明计算密集，已用时间高说明在等待
```

## 注意事项
- 实际执行计划的行数/次数是真实执行的，预估是基于统计信息
- 执行计划缓存会被重用，参数变化可能触发重新编译
- 复杂查询可能有多个执行计划分支，关注最耗时的部分
- 定期更新统计信息：`UPDATE STATISTICS 表名`

## 相关参考
- [[indexing]] - 索引
- [[performance-tuning]] - 性能调优
