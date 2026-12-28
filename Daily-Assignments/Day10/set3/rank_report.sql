USE InventoryDB;
GO
WITH totals AS (
    SELECT p.category, p.product_name, SUM(s.qty) AS total_qty
    FROM products p JOIN sales s ON s.product_id = p.product_id
    GROUP BY p.category, p.product_name),
ranked AS (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY category
                                 ORDER BY total_qty DESC, product_name) AS rn
    FROM totals)
SELECT category, rn, product_name, total_qty
FROM ranked WHERE rn <= 3
ORDER BY category, rn;

-- Task 4: month-on-month change
SELECT p.product_name, FORMAT(s.sale_month, 'yyyy-MM') AS sales_month, s.qty,
       LAG(s.qty)  OVER (PARTITION BY s.product_id ORDER BY s.sale_month) AS previous_qty,
       s.qty - LAG(s.qty) OVER (PARTITION BY s.product_id
                                ORDER BY s.sale_month) AS change_qty,
       LEAD(s.qty) OVER (PARTITION BY s.product_id ORDER BY s.sale_month) AS next_qty
FROM sales s JOIN products p ON p.product_id = s.product_id
ORDER BY p.product_name, s.sale_month;
