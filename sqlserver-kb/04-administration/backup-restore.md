# 备份与恢复（Backup & Restore）

## 简介
数据库备份是灾备的基础，了解备份类型和恢复策略至关重要。

## 备份类型

| 类型 | 说明 | 适用场景 |
|------|------|----------|
| 完整备份 | 备份整个数据库 | 每周一次基准 |
| 差异备份 | 备份自上次完整备份以来的变更 | 每天一次 |
| 事务日志备份 | 备份事务日志 | 每 15~60 分钟 |
| 文件组备份 | 备份特定文件组 | 超大型数据库 |

## 备份命令

```sql
-- 完整备份
BACKUP DATABASE [MyDatabase]
TO DISK = N'D:\Backups\MyDatabase_Full.bak'
WITH NAME = N'完整备份',
     COMPRESSION,           -- 压缩
     CHECKSUM,              -- 校验
     STATS = 10;            -- 每10%显示进度

-- 差异备份
BACKUP DATABASE [MyDatabase]
TO DISK = N'D:\Backups\MyDatabase_Diff.bak'
WITH DIFFERENTIAL,
     COMPRESSION,
     STATS = 10;

-- 事务日志备份
BACKUP LOG [MyDatabase]
TO DISK = N'D:\Backups\MyDatabase_Log.trn'
WITH COMPRESSION,
     STATS = 10;

-- 仅复制备份（不影响日志链）
BACKUP DATABASE [MyDatabase]
TO DISK = N'D:\Backups\MyDatabase_CopyOnly.bak'
WITH COPY_ONLY;
```

## 恢复命令

```sql
-- 恢复完整备份（NORECOVERY：继续恢复后续备份）
RESTORE DATABASE [MyDatabase]
FROM DISK = N'D:\Backups\MyDatabase_Full.bak'
WITH NORECOVERY,
     REPLACE,
     STATS = 10;

-- 恢复差异备份
RESTORE DATABASE [MyDatabase]
FROM DISK = N'D:\Backups\MyDatabase_Diff.bak'
WITH NORECOVERY,
     STATS = 10;

-- 恢复事务日志到指定时间点（关键点恢复）
RESTORE LOG [MyDatabase]
FROM DISK = N'D:\Backups\MyDatabase_Log.trn'
WITH RECOVERY,
     STOPAT = '2026-05-26 10:30:00',
     STATS = 10;

-- 恢复到不同路径
RESTORE DATABASE [MyDatabase]
FROM DISK = N'D:\Backups\MyDatabase_Full.bak'
WITH
    MOVE 'MyDatabase_Data' TO 'E:\SQLData\MyDatabase.mdf',
    MOVE 'MyDatabase_Log'  TO 'F:\SQLLogs\MyDatabase.ldf',
    RECOVERY;
```

## 备份策略

```sql
-- 查看数据库恢复模式
SELECT name, recovery_model_desc
FROM sys.databases
WHERE name = 'MyDatabase';

-- 设置为完整恢复模式（支持时间点恢复）
ALTER DATABASE [MyDatabase] SET RECOVERY FULL;

-- 查看备份历史
SELECT
    bs.database_name,
    bs.backup_start_date,
    bs.backup_finish_date,
    bs.type,  -- D=完整, I=差异, L=日志
    bs.backup_size / 1024 / 1024 AS SizeMB,
    bmf.physical_device_name
FROM msdb.dbo.backupset bs
JOIN msdb.dbo.backupmediafamily bmf ON bs.media_set_id = bmf.media_set_id
WHERE bs.database_name = 'MyDatabase'
ORDER BY bs.backup_start_date DESC;
```

## 注意事项
- 定期测试恢复！备份不等于能恢复
- 完整恢复模式必须定期备份日志，否则日志文件会无限增长
- 差异备份链依赖最近一次完整备份
- 备份文件应存放到独立存储（异地备份）
- `COPY_ONLY` 备份不会中断日志链

## 相关参考
- [[monitoring]] - 性能监控
- [[maintenance]] - 日常维护
