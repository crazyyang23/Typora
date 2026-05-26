-- ============================================
-- 备份脚本模板
-- ============================================

-- 1. 完整备份
BACKUP DATABASE [MyDatabase]
TO DISK = N'D:\Backups\MyDatabase_Full_20260526.bak'
WITH
    NAME = N'MyDatabase-Full Backup',
    DESCRIPTION = N'完整数据库备份',
    COMPRESSION,
    CHECKSUM,
    STATS = 10,
    INIT,  -- 覆盖旧备份集
    FORMAT;

-- 2. 差异备份
BACKUP DATABASE [MyDatabase]
TO DISK = N'D:\Backups\MyDatabase_Diff_20260526.bak'
WITH
    DIFFERENTIAL,
    NAME = N'MyDatabase-Differential Backup',
    COMPRESSION,
    CHECKSUM,
    STATS = 10;

-- 3. 事务日志备份
BACKUP LOG [MyDatabase]
TO DISK = N'D:\Backups\MyDatabase_Log_20260526_103000.trn'
WITH
    NAME = N'MyDatabase-Transaction Log Backup',
    COMPRESSION,
    STATS = 10;

-- 4. 完整恢复（从备份恢复）
-- 先恢复完整备份（NORECOVERY 允许后续恢复）
RESTORE DATABASE [MyDatabase]
FROM DISK = N'D:\Backups\MyDatabase_Full_20260526.bak'
WITH NORECOVERY, REPLACE, STATS = 10;

-- 再恢复差异备份（如果有）
RESTORE DATABASE [MyDatabase]
FROM DISK = N'D:\Backups\MyDatabase_Diff_20260526.bak'
WITH NORECOVERY, STATS = 10;

-- 最后恢复日志到指定时间点
RESTORE LOG [MyDatabase]
FROM DISK = N'D:\Backups\MyDatabase_Log_20260526_103000.trn'
WITH RECOVERY,
    STOPAT = '2026-05-26 10:30:00',
    STATS = 10;

-- 5. 查看备份历史
SELECT
    bs.database_name,
    CASE bs.type
        WHEN 'D' THEN 'Full'
        WHEN 'I' THEN 'Differential'
        WHEN 'L' THEN 'Log'
        WHEN 'F' THEN 'File/Filegroup'
    END AS backup_type,
    bs.backup_start_date,
    bs.backup_finish_date,
    DATEDIFF(SECOND, bs.backup_start_date, bs.backup_finish_date) AS duration_sec,
    CAST(bs.backup_size / 1024.0 / 1024.0 AS DECIMAL(10,2)) AS BackupSizeMB,
    CAST(bs.compressed_backup_size / 1024.0 / 1024.0 AS DECIMAL(10,2)) AS CompressedSizeMB,
    bmf.physical_device_name
FROM msdb.dbo.backupset bs
JOIN msdb.dbo.backupmediafamily bmf ON bs.media_set_id = bmf.media_set_id
ORDER BY bs.backup_start_date DESC;

-- 6. 备份数据库到带时间戳的文件名
DECLARE @BackupPath NVARCHAR(256);
DECLARE @FileName NVARCHAR(256);
DECLARE @Fullpath NVARCHAR(512);

SET @BackupPath = N'D:\Backups\';
SET @FileName = N'MyDatabase_Full_' +
    REPLACE(REPLACE(REPLACE(CONVERT(varchar(20), GETDATE(), 120), '-', ''), ' ', '_'), ':', '') +
    N'.bak';
SET @Fullpath = @BackupPath + @FileName;

BACKUP DATABASE [MyDatabase]
TO DISK = @Fullpath
WITH COMPRESSION, CHECKSUM, STATS = 10;

PRINT '备份完成: ' + @Fullpath;
