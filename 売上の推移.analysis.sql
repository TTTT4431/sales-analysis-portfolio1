-- 月別売上の推移を分析し、前月比と成長率を算出
mysql> SELECT
    ->     store_name,
    ->     year,
    ->     month,
    ->     monthly_sales,
    -> 
    ->     LAG(monthly_sales) OVER (       # 前月の売上を取得
    ->         PARTITION BY store_name       # 店舗ごとにグループ化
    ->         ORDER BY year, month          # 年月で並べ替え
    ->     ) AS prev_month_sales,
    -> 
    ->     monthly_sales - LAG(monthly_sales) OVER (   # 前月との差を計算
    ->         PARTITION BY store_name                  # 店舗ごとにグループ化
    ->         ORDER BY year, month                     # 年月で並べ替え
    ->     ) AS diff_from_prev_month,
    -> 
    ->     ROUND(                                   # 小数点第2位まで四捨五入
    ->         monthly_sales / LAG(monthly_sales) OVER (   # 前月比を計算
    ->             PARTITION BY store_name                  # 店舗ごとにグループ化
    ->             ORDER BY year, month                     # 年月で並べ替え
    ->         ) * 100,
    ->         2
    ->     ) AS growth_rate
    -> 
    -> FROM (                                # 月別売上の集計
    ->     SELECT
    ->         st.store_name,                      # 店舗名
    ->         d.year,                             # 年
    ->         d.month,                            # 月
    ->         SUM(s.sales_amount) AS monthly_sales # 月別売上
    ->     FROM sales s                              # 売上テーブル
    ->     JOIN stores st ON s.store_id = st.store_id # 店舗テーブル
    ->     JOIN dates d ON s.date_id = d.date_id       # 日付テーブル
    ->     GROUP BY st.store_name, d.year, d.month    # 店舗名と年月でグループ化
    -> ) AS store_monthly_sales;                      # 月別売上の集計結果を別名で参照




| store_name | year | month | monthly_sales | prev_month_sales | diff_from_prev_month | growth_rate |
| 大阪店     | 2024 |     1 |     780000.00 |             NULL |                 NULL |        NULL |
| 大阪店     | 2024 |     2 |     790000.00 |        780000.00 |             10000.00 |      101.28 |
| 大阪店     | 2024 |     3 |     800000.00 |        790000.00 |             10000.00 |      101.27 |
| 新宿店     | 2024 |     1 |     900000.00 |             NULL |                 NULL |        NULL |
| 新宿店     | 2024 |     2 |     950000.00 |        900000.00 |             50000.00 |      105.56 |
| 新宿店     | 2024 |     3 |     980000.00 |        950000.00 |             30000.00 |      103.16 |
| 渋谷店     | 2024 |     1 |    1000000.00 |             NULL |                 NULL |        NULL |
| 渋谷店     | 2024 |     2 |    1200000.00 |       1000000.00 |            200000.00 |      120.00 |


