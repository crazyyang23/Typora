# SQL Server 知识库

> 湖南小龙虾整理 — SQL Server 知识速查 + 代码片段，直接复制到 SSMS 就能跑。

## 目录导航

### 基础语法

| 文件 | 内容 |
|------|------|
| [DDL](01-basics/ddl.md) | 建表、修改表、删除表、索引创建 |
| [DML](01-basics/dml.md) | INSERT / UPDATE / DELETE |
| [SELECT](01-basics/select.md) | 查询、WHERE、GROUP BY、分页 |
| [JOIN](01-basics/joins.md) | INNER/LEFT/RIGHT/FULL/CROSS/SELF 连接 |
| [函数](01-basics/functions.md) | 聚合、字符串、日期、数学、类型转换 |
| [约束](01-basics/constraints.md) | PRIMARY KEY、FOREIGN KEY、UNIQUE、CHECK、DEFAULT |

### 中级内容

| 文件 | 内容 |
|------|------|
| [子查询与CTE](02-intermediate/subqueries.md) | 子查询、CTE、递归CTE |
| [窗口函数](02-intermediate/window-functions.md) | ROW_NUMBER、RANK、LAG/LEAD、移动平均、累计求和 |
| [存储过程](02-intermediate/stored-procedures.md) | 参数、返回值、事务、异常处理 |
| [视图](02-intermediate/views.md) | 普通视图、索引视图（物化视图） |
| [事务](02-intermediate/transactions.md) | BEGIN/COMMIT/ROLLBACK、隔离级别、保存点 |
| [触发器](02-intermediate/triggers.md) | AFTER/INSTEAD OF 触发器、inserted/deleted 表 |

### 进阶 + 性能调优

| 文件 | 内容 |
|------|------|
| [索引](03-advanced/indexing.md) | 聚集/非聚集/覆盖/过滤索引、缺失索引、碎片维护 |
| [执行计划](03-advanced/execution-plans.md) | 操作符解读、Key Lookup 消除、IO/CPU 分析 |
| [性能调优](03-advanced/performance-tuning.md) | 参数嗅探、分页优化、统计信息、慢查询排查 |
| [表分区](03-advanced/partitioning.md) | 分区函数、分区方案、分区切换 |
| [锁与死锁](03-advanced/locking-blocking.md) | 锁类型、死锁排查、减少锁冲突 |
| [动态 SQL](03-advanced/dynamic-sql.md) | sp_executesql、参数化、防注入 |

### 运维管理

| 文件 | 内容 |
|------|------|
| [备份与恢复](04-administration/backup-restore.md) | 完整/差异/日志备份、时间点恢复 |
| [安全](04-administration/security.md) | 登录、用户、角色、行级安全、数据加密 |
| [性能监控](04-administration/monitoring.md) | DMV 查询、等待统计、内存/CPU 监控 |
| [日常维护](04-administration/maintenance.md) | 索引维护、一致性检查、历史清理 |

### 代码片段（snippets/）

| 文件 | 内容 |
|------|------|
| [create-table.sql](snippets/create-table.sql) | 常用建表模板 |
| [insert-select-patterns.sql](snippets/insert-select-patterns.sql) | 插入/查询常用模式 |
| [cte-recursive.sql](snippets/cte-recursive.sql) | CTE 和递归查询 |
| [window-functions.sql](snippets/window-functions.sql) | 窗口函数实战 |
| [stored-procedure-template.sql](snippets/stored-procedure-template.sql) | 存储过程模板 |
| [index-analysis.sql](snippets/index-analysis.sql) | 索引分析 DMV |
| [deadlock-detection.sql](snippets/deadlock-detection.sql) | 死锁检测与排查 |
| [backup-script.sql](snippets/backup-script.sql) | 备份脚本模板 |
