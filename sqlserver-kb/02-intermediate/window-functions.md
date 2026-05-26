# 窗口函数

## 简介
在不改变行数的情况下对一组行进行计算，常用于排名、累计、同比等场景。

## 核心语法

```sql
函数() OVER (
    [PARTITION BY 分组列]
    [ORDER BY 排序列]
    [ROWS/RANGE BETWEEN 开始 AND 结束]
)
```

## 排序函数

```sql
SELECT
    EmployeeID,
    FirstName,
    DepartmentID,
    Salary,
    ROW_NUMBER() OVER (PARTITION BY DepartmentID ORDER BY Salary DESC) AS 行号,
    RANK()       OVER (PARTITION BY DepartmentID ORDER BY Salary DESC) AS 排名(并列跳号),
    DENSE_RANK() OVER (PARTITION BY DepartmentID ORDER BY Salary DESC) AS 排名(并列连续),
    NTILE(4)     OVER (ORDER BY Salary DESC) AS 四分位组
FROM dbo.Employees;
```

| 函数 | 100分 | 100分 | 90分 | 说明 |
|------|-------|-------|------|------|
| ROW_NUMBER | 1 | 2 | 3 | 唯一编号 |
| RANK | 1 | 1 | 3 | 并列跳号 |
| DENSE_RANK | 1 | 1 | 2 | 并列连续 |

## 偏移函数

```sql
SELECT
    Month,
    Revenue,
    LAG(Revenue, 1) OVER (ORDER BY Month)           AS 上月收入,
    LEAD(Revenue, 1) OVER (ORDER BY Month)           AS 下月收入,
    FIRST_VALUE(Revenue) OVER (ORDER BY Month)       AS 首月收入,
    LAST_VALUE(Revenue) OVER (ORDER BY Month
        ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) AS 末月收入
FROM dbo.MonthlyRevenue;
```

## 聚合窗口函数

```sql
SELECT
    EmployeeID,
    DepartmentID,
    Salary,
    SUM(Salary) OVER (PARTITION BY DepartmentID)          AS 部门薪资总和,
    AVG(Salary) OVER (PARTITION BY DepartmentID)          AS 部门平均薪资,
    SUM(Salary) OVER (ORDER BY EmployeeID)                AS 累计薪资,
    COUNT(*) OVER (PARTITION BY DepartmentID)             AS 部门人数
FROM dbo.Employees;
```

## 移动平均 & 累计

```sql
-- 7天移动平均
SELECT
    DateKey,
    DailySales,
    AVG(DailySales) OVER (
        ORDER BY DateKey
        ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
    ) AS MovingAvg7Days
FROM dbo.DailySalesReport;

-- 累计求和
SELECT
    OrderDate,
    Amount,
    SUM(Amount) OVER (ORDER BY OrderDate) AS RunningTotal
FROM dbo.Orders;
```

## 注意事项
- 窗口函数在 `WHERE` 和 `GROUP BY` 之后执行，不能直接在 `WHERE` 中使用
- `LAST_VALUE` 默认窗口是 `RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW`，需要改为 `UNBOUNDED FOLLOWING` 才能取到最后
- `ROWS` 按物理行计数，`RANGE` 按值范围计数，有重复值时结果可能不同

## 相关参考
- [[subqueries]] - 子查询
- [[select]] - 查询语句
