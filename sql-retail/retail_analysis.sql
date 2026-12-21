-- Retail performance case | SQLite 3.25+ | Synthetic data
-- Run in a new in-memory database: sqlite3 :memory: < retail_analysis.sql
-- Grain: one product line. Amounts are integer cents; no taxes or shipping.
-- A refunded line is fully refunded in its order month. Cancelled lines are excluded.
-- This small fixture demonstrates logic, not a real company's performance.
CREATE TABLE demo_lines (order_id INTEGER, order_date TEXT, customer_id TEXT, product TEXT, quantity INTEGER, unit_price_cents INTEGER, status TEXT);
INSERT INTO demo_lines VALUES
(1001,'2025-01-05','A','Mug',2,1000,'completed'),
(1001,'2025-01-05','A','Kit',1,3000,'completed'),
(1002,'2025-01-12','B','Mug',1,1000,'completed'),
(1003,'2025-02-02','A','Kit',1,3000,'completed'),
(1004,'2025-02-06','C','Bag',2,2000,'completed'),
(1005,'2025-02-20','B','Mug',1,1000,'refunded'),
(1006,'2025-03-01','B','Bag',1,2000,'completed'),
(1007,'2025-03-02','C','Kit',1,3000,'cancelled'),
(1008,'2025-03-12','A','Mug',3,1000,'completed'),
(1008,'2025-03-12','A','Bag',1,2000,'completed');
-- Monthly bookings: orders include fully refunded orders; cancelled lines are excluded.
WITH monthly AS (
  SELECT substr(order_date,1,7) AS month, COUNT(DISTINCT order_id) AS orders,
  SUM(quantity*unit_price_cents) AS gross_cents,
  SUM(CASE WHEN status='refunded' THEN quantity*unit_price_cents ELSE 0 END) AS refunds_cents,
  SUM(CASE WHEN status='completed' THEN quantity*unit_price_cents ELSE 0 END) AS net_cents
  FROM demo_lines WHERE status <> 'cancelled' GROUP BY 1
  )
SELECT month, orders, gross_cents/100.0 AS gross, refunds_cents/100.0 AS refunds,
net_cents/100.0 AS net, ROUND(net_cents/100.0/orders,2) AS net_per_order
FROM monthly ORDER BY month;
-- Repeat = a customer with completed activity in an earlier month.
WITH first_month AS (
  SELECT customer_id, MIN(substr(order_date,1,7)) AS first_month
  FROM demo_lines WHERE status='completed' GROUP BY customer_id
  ), activity AS (
  SELECT DISTINCT substr(order_date,1,7) AS month, customer_id
  FROM demo_lines WHERE status='completed'
  )
SELECT a.month, COUNT(*) AS active_customers,
SUM(CASE WHEN f.first_month < a.month THEN 1 ELSE 0 END) AS repeat_customers
FROM activity a JOIN first_month f ON a.customer_id=f.customer_id
GROUP BY a.month ORDER BY a.month;
-- Product contribution based on completed lines only.
WITH products AS (
  SELECT product, SUM(quantity) AS units, SUM(quantity*unit_price_cents) AS net_cents
  FROM demo_lines WHERE status='completed' GROUP BY product
  )
SELECT product, units, net_cents/100.0 AS net,
ROUND(100.0*net_cents/NULLIF(SUM(net_cents) OVER (),0),2) AS share_pct,
DENSE_RANK() OVER (ORDER BY net_cents DESC) AS value_rank
FROM products ORDER BY value_rank, product;
