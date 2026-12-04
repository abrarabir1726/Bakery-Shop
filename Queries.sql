
-- =====================================================================
-- 6. REPORT QUERIES
--    Cancelled orders are excluded from every money / sales figure.
-- =====================================================================

-- 6.1 Products on sale
SELECT p.product_id, p.product_name, c.category_name, p.price
FROM   product p
JOIN   category c ON c.category_id = p.category_id
WHERE  p.is_available = 'Y'
ORDER  BY c.category_name, p.product_name;

-- 6.2 Products never ordered  (NOT EXISTS is NULL-safe, unlike NOT IN)
SELECT p.product_id, p.product_name
FROM   product p
WHERE  NOT EXISTS (SELECT 1 FROM order_item oi WHERE oi.product_id = p.product_id);

-- 6.3 Sales per branch  (LEFT JOIN: branches with zero sales still appear)
SELECT b.branch_id,
       b.branch_name,
       NVL(SUM(t.order_total), 0) AS total_sales
FROM   branch b
LEFT   JOIN orders o        ON o.branch_id = b.branch_id AND o.status <> 'CANCELLED'
LEFT   JOIN v_order_total t ON t.order_id  = o.order_id
GROUP  BY b.branch_id, b.branch_name
ORDER  BY total_sales DESC;

-- 6.4 Customers who never wrote a review
SELECT p.first_name, p.last_name, p.email
FROM   customer c
JOIN   person p ON p.person_id = c.person_id
WHERE  NOT EXISTS (SELECT 1 FROM review r WHERE r.customer_id = c.person_id);

-- 6.5 Ingredients at or below their own reorder level
SELECT ingredient_id, ingredient_name, stock_qty, reorder_level, unit
FROM   ingredient
WHERE  stock_qty <= reorder_level
ORDER  BY stock_qty - reorder_level;

-- 6.6 Deliveries not completed  (LEFT JOIN: unassigned deliveries are not lost)
SELECT d.delivery_id, d.order_id, d.status,
       p.first_name AS driver_first_name,
       p.last_name  AS driver_last_name,
       d.delivery_address
FROM   delivery d
LEFT   JOIN person p ON p.person_id = d.employee_id
WHERE  d.status <> 'DELIVERED';

-- 6.7 Orders not paid yet  (also catches orders with no payment row at all)
SELECT o.order_id, o.order_date, o.status
FROM   orders o
LEFT   JOIN payment pay ON pay.order_id = o.order_id
WHERE  o.status <> 'CANCELLED'
  AND  (pay.order_id IS NULL OR pay.paid_at IS NULL);

-- 6.8 Current orders (kitchen queue)
SELECT o.order_id, o.order_date, b.branch_name, o.status
FROM   orders o
JOIN   branch b ON b.branch_id = o.branch_id
WHERE  o.status IN ('PLACED', 'BAKING')
ORDER  BY o.order_date;

-- 6.9 Money received per method + grand total  (ROLLUP replaces the UNION ALL)
SELECT CASE WHEN GROUPING(method) = 1 THEN 'ALL METHODS' ELSE method END AS method,
       COUNT(*)    AS total_payments,
       SUM(amount) AS total_received
FROM   payment
WHERE  paid_at IS NOT NULL
GROUP  BY ROLLUP (method)
ORDER  BY GROUPING(method), method;

-- 6.10 Employees earning more than the average salary
SELECT e.person_id, p.first_name, p.last_name, e.emp_role, e.salary
FROM   employee e
JOIN   person p ON p.person_id = e.person_id
WHERE  e.salary > (SELECT AVG(salary) FROM employee)
ORDER  BY e.salary DESC;

-- 6.11 Employee details
SELECT e.person_id, p.first_name, p.last_name, e.emp_role, e.salary, e.hire_date, b.branch_name
FROM   employee e
JOIN   person p ON p.person_id = e.person_id
JOIN   branch b ON b.branch_id = e.branch_id
ORDER  BY b.branch_name, e.emp_role;

-- 6.12 Top 5 best-selling products  (never-sold products appear last with 0)
SELECT p.product_id, p.product_name,
       NVL(SUM(CASE WHEN o.status <> 'CANCELLED' THEN oi.quantity END), 0) AS total_sold
FROM   product p
LEFT   JOIN order_item oi ON oi.product_id = p.product_id
LEFT   JOIN orders o      ON o.order_id    = oi.order_id
GROUP  BY p.product_id, p.product_name
ORDER  BY total_sold DESC, p.product_name
FETCH FIRST 5 ROWS ONLY;

-- 6.13 Top rated products  (average per product; the old query listed single reviews
--      and sorted rating ASC, so the "top" product came last)
SELECT p.product_id, p.product_name, c.category_name, p.price,
       ROUND(AVG(r.rating), 2) AS avg_rating,
       COUNT(*)                AS review_count
FROM   review r
JOIN   product p  ON p.product_id  = r.product_id
JOIN   category c ON c.category_id = p.category_id
WHERE  p.is_available = 'Y'
GROUP  BY p.product_id, p.product_name, c.category_name, p.price
HAVING AVG(r.rating) >= 4
ORDER  BY avg_rating DESC, review_count DESC, p.product_name;

-- 6.14 Branches with no orders  (employee count via join, not a correlated subquery)
SELECT b.branch_id, b.branch_name, b.city,
       mp.first_name AS manager_first_name,
       mp.last_name  AS manager_last_name,
       COUNT(e.person_id) AS total_employees
FROM   branch b
LEFT   JOIN person mp   ON mp.person_id = b.manager_id
LEFT   JOIN employee e  ON e.branch_id  = b.branch_id
WHERE  NOT EXISTS (SELECT 1 FROM orders o WHERE o.branch_id = b.branch_id)
GROUP  BY b.branch_id, b.branch_name, b.city, mp.first_name, mp.last_name;

-- 6.15 VIP customers (spent more than 1000)
SELECT p.person_id, p.first_name, p.last_name,
       SUM(t.order_total) AS total_spent
FROM   orders o
JOIN   v_order_total t ON t.order_id  = o.order_id
JOIN   person p        ON p.person_id = o.customer_id
WHERE  o.status <> 'CANCELLED'
GROUP  BY p.person_id, p.first_name, p.last_name
HAVING SUM(t.order_total) > 1000
ORDER  BY total_spent DESC;

-- 6.16 Customer details with all phone numbers
--      (replaces "SELECT * FROM users", a table that does not exist in this schema)
SELECT p.person_id, p.first_name, p.last_name, p.email,
       c.join_date, c.street, c.area, c.city,
       LISTAGG(ph.phone, ', ') WITHIN GROUP (ORDER BY ph.phone) AS phones
FROM   customer c
JOIN   person p            ON p.person_id  = c.person_id
LEFT   JOIN person_phone ph ON ph.person_id = p.person_id
GROUP  BY p.person_id, p.first_name, p.last_name, p.email,
          c.join_date, c.street, c.area, c.city
ORDER  BY p.person_id;


-- =====================================================================
-- 7. DATA-QUALITY CHECKS  (each should return 0 rows)
-- =====================================================================

-- 7.1 Payment amount differs from the order total
SELECT pay.payment_id, pay.order_id, pay.amount, t.order_total
FROM   payment pay
JOIN   v_order_total t ON t.order_id = pay.order_id
WHERE  pay.amount <> t.order_total;

-- 7.2 Delivery handled by a non-driver or by a driver from another branch
SELECT d.delivery_id, d.order_id, o.branch_id AS order_branch,
       e.branch_id AS driver_branch, e.emp_role
FROM   delivery d
JOIN   orders o   ON o.order_id   = d.order_id
JOIN   employee e ON e.person_id  = d.employee_id
WHERE  e.branch_id <> o.branch_id
   OR  e.emp_role  <> 'DELIVERY';

-- 7.3 Orders of type DELIVERY that have no delivery record
SELECT o.order_id
FROM   orders o
WHERE  o.order_type = 'DELIVERY'
  AND  NOT EXISTS (SELECT 1 FROM delivery d WHERE d.order_id = o.order_id);