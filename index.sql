
-- =====================================================================
-- 3. INDEXES
--    Oracle does NOT index foreign keys automatically (primary/unique keys
--    are indexed). These cover the JOIN and filter columns used below.
-- =====================================================================
CREATE INDEX ix_employee_branch   ON employee (branch_id);
CREATE INDEX ix_product_category  ON product (category_id);
CREATE INDEX ix_recipe_ingredient ON recipe (ingredient_id);
CREATE INDEX ix_isup_supplier     ON ingredient_supplier (supplier_id);
CREATE INDEX ix_orders_customer   ON orders (customer_id);
CREATE INDEX ix_orders_branch     ON orders (branch_id, order_date);
CREATE INDEX ix_orders_status     ON orders (status);
CREATE INDEX ix_oi_product        ON order_item (product_id);
CREATE INDEX ix_delivery_employee ON delivery (employee_id);
CREATE INDEX ix_review_product    ON review (product_id);


-- =====================================================================
-- 4. VIEW  (one definition of "order total" instead of repeating
--           SUM(quantity * unit_price) in every report)
-- =====================================================================
CREATE OR REPLACE VIEW v_order_total AS
SELECT order_id,
       COUNT(*)                   AS line_count,
       SUM(quantity * unit_price) AS order_total
FROM   order_item
GROUP  BY order_id;