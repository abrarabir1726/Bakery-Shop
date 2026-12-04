-- =====================================================================
-- 1. SAFE RESET  (no errors on first run, drops only this project's objects)
-- =====================================================================
BEGIN
    FOR t IN (SELECT table_name
              FROM   user_tables
              WHERE  table_name IN ('REVIEW','DELIVERY','PAYMENT','ORDER_ITEM','ORDERS',
                                    'INGREDIENT_SUPPLIER','RECIPE','PRODUCT','CATEGORY',
                                    'SUPPLIER','INGREDIENT','CUSTOMER','EMPLOYEE',
                                    'BRANCH','PERSON_PHONE','PERSON'))
    LOOP
        EXECUTE IMMEDIATE 'DROP TABLE ' || t.table_name || ' CASCADE CONSTRAINTS PURGE';
    END LOOP;

    FOR v IN (SELECT view_name FROM user_views WHERE view_name = 'V_ORDER_TOTAL')
    LOOP
        EXECUTE IMMEDIATE 'DROP VIEW ' || v.view_name;
    END LOOP;
END;
/


-- =====================================================================
-- 2. TABLES  (every constraint is named, so error messages are readable)
-- =====================================================================

-- ---------- PERSON (supertype for employees and customers) ----------
CREATE TABLE person (
    person_id   NUMBER(10)     CONSTRAINT pk_person PRIMARY KEY,
    first_name  VARCHAR2(50)   NOT NULL,
    last_name   VARCHAR2(50)   NOT NULL,
    birth_date  DATE,
    email       VARCHAR2(100)  NOT NULL CONSTRAINT uq_person_email UNIQUE
);

-- ---------- PERSON_PHONE (multi-valued attribute) ----------
CREATE TABLE person_phone (
    person_id  NUMBER(10)    NOT NULL,
    phone      VARCHAR2(20)  NOT NULL,
    CONSTRAINT pk_person_phone PRIMARY KEY (person_id, phone),
    CONSTRAINT fk_phone_person FOREIGN KEY (person_id)
        REFERENCES person (person_id) ON DELETE CASCADE
);

-- ---------- BRANCH ----------
CREATE TABLE branch (
    branch_id    NUMBER(10)    CONSTRAINT pk_branch PRIMARY KEY,
    branch_name  VARCHAR2(80)  NOT NULL,
    city         VARCHAR2(50)  NOT NULL,
    manager_id   NUMBER(10),
    CONSTRAINT uq_branch_manager UNIQUE (manager_id)
);

-- ---------- EMPLOYEE ----------
CREATE TABLE employee (
    person_id  NUMBER(10)    CONSTRAINT pk_employee PRIMARY KEY,
    hire_date  DATE          NOT NULL,
    salary     NUMBER(10,2)  NOT NULL,
    emp_role   VARCHAR2(20)  NOT NULL,
    branch_id  NUMBER(10)    NOT NULL,
    CONSTRAINT fk_emp_person FOREIGN KEY (person_id) REFERENCES person (person_id),
    CONSTRAINT fk_emp_branch FOREIGN KEY (branch_id) REFERENCES branch (branch_id),
    CONSTRAINT ck_emp_salary CHECK (salary >= 0),
    CONSTRAINT ck_emp_role   CHECK (emp_role IN ('BAKER','CASHIER','DELIVERY','MANAGER')),
    -- target for the composite manager FK below
    CONSTRAINT uq_emp_person_branch UNIQUE (person_id, branch_id)
);

-- A branch manager must be an employee OF THAT SAME BRANCH.
-- (Composite FK; it is skipped automatically while manager_id is NULL.)
ALTER TABLE branch ADD CONSTRAINT fk_branch_mgr
    FOREIGN KEY (manager_id, branch_id)
    REFERENCES employee (person_id, branch_id);

-- ---------- CUSTOMER ----------
CREATE TABLE customer (
    person_id  NUMBER(10)    CONSTRAINT pk_customer PRIMARY KEY,
    join_date  DATE          DEFAULT SYSDATE NOT NULL,
    street     VARCHAR2(100) NOT NULL,
    area       VARCHAR2(50),
    city       VARCHAR2(50)  NOT NULL,
    CONSTRAINT fk_cust_person FOREIGN KEY (person_id) REFERENCES person (person_id)
);

-- ---------- CATEGORY ----------
CREATE TABLE category (
    category_id    NUMBER(10)   CONSTRAINT pk_category PRIMARY KEY,
    category_name  VARCHAR2(50) NOT NULL CONSTRAINT uq_category_name UNIQUE
);

-- ---------- PRODUCT ----------
CREATE TABLE product (
    product_id    NUMBER(10)    CONSTRAINT pk_product PRIMARY KEY,
    product_name  VARCHAR2(100) NOT NULL,
    price         NUMBER(8,2)   NOT NULL,
    is_available  CHAR(1)       DEFAULT 'Y' NOT NULL,
    category_id   NUMBER(10)    NOT NULL,
    CONSTRAINT fk_prod_category FOREIGN KEY (category_id) REFERENCES category (category_id),
    CONSTRAINT ck_prod_price    CHECK (price >= 0),
    CONSTRAINT ck_prod_avail    CHECK (is_available IN ('Y','N'))
);

-- ---------- INGREDIENT (reorder_level replaces the hard-coded "< 50") ----------
CREATE TABLE ingredient (
    ingredient_id    NUMBER(10)    CONSTRAINT pk_ingredient PRIMARY KEY,
    ingredient_name  VARCHAR2(80)  NOT NULL CONSTRAINT uq_ingredient_name UNIQUE,
    unit             VARCHAR2(10)  NOT NULL,
    stock_qty        NUMBER(10,2)  DEFAULT 0  NOT NULL,
    reorder_level    NUMBER(10,2)  DEFAULT 10 NOT NULL,
    CONSTRAINT ck_ing_unit    CHECK (unit IN ('KG','G','LITER','ML','PCS')),
    CONSTRAINT ck_ing_stock   CHECK (stock_qty >= 0),
    CONSTRAINT ck_ing_reorder CHECK (reorder_level >= 0)
);

-- ---------- RECIPE (product <-> ingredient) ----------
CREATE TABLE recipe (
    product_id     NUMBER(10),
    ingredient_id  NUMBER(10),
    qty_needed     NUMBER(8,2) NOT NULL,
    CONSTRAINT pk_recipe PRIMARY KEY (product_id, ingredient_id),
    CONSTRAINT fk_recipe_product    FOREIGN KEY (product_id)    REFERENCES product (product_id),
    CONSTRAINT fk_recipe_ingredient FOREIGN KEY (ingredient_id) REFERENCES ingredient (ingredient_id),
    CONSTRAINT ck_recipe_qty CHECK (qty_needed > 0)
);

-- ---------- SUPPLIER ----------
CREATE TABLE supplier (
    supplier_id    NUMBER(10)    CONSTRAINT pk_supplier PRIMARY KEY,
    supplier_name  VARCHAR2(100) NOT NULL,
    phone          VARCHAR2(20)
);

-- ---------- INGREDIENT_SUPPLIER ----------
CREATE TABLE ingredient_supplier (
    ingredient_id  NUMBER(10),
    supplier_id    NUMBER(10),
    unit_cost      NUMBER(8,2) NOT NULL,
    CONSTRAINT pk_ing_supplier PRIMARY KEY (ingredient_id, supplier_id),
    CONSTRAINT fk_isup_ingredient FOREIGN KEY (ingredient_id) REFERENCES ingredient (ingredient_id),
    CONSTRAINT fk_isup_supplier   FOREIGN KEY (supplier_id)   REFERENCES supplier (supplier_id),
    CONSTRAINT ck_isup_cost CHECK (unit_cost >= 0)
);

-- ---------- ORDERS ----------
CREATE TABLE orders (
    order_id     NUMBER(10)   CONSTRAINT pk_orders PRIMARY KEY,
    customer_id  NUMBER(10)   NOT NULL,
    branch_id    NUMBER(10)   NOT NULL,
    order_date   DATE         DEFAULT SYSDATE NOT NULL,
    order_type   VARCHAR2(10) NOT NULL,
    status       VARCHAR2(15) NOT NULL,
    CONSTRAINT fk_ord_customer FOREIGN KEY (customer_id) REFERENCES customer (person_id),
    CONSTRAINT fk_ord_branch   FOREIGN KEY (branch_id)   REFERENCES branch (branch_id),
    CONSTRAINT ck_ord_type   CHECK (order_type IN ('PICKUP','DELIVERY')),
    CONSTRAINT ck_ord_status CHECK (status IN ('PLACED','BAKING','READY','DELIVERED','CANCELLED'))
);

-- ---------- ORDER_ITEM (unit_price is a deliberate price snapshot) ----------
CREATE TABLE order_item (
    order_id    NUMBER(10),
    line_no     NUMBER(3),
    product_id  NUMBER(10)  NOT NULL,
    quantity    NUMBER(4)   NOT NULL,
    unit_price  NUMBER(8,2) NOT NULL,
    CONSTRAINT pk_order_item PRIMARY KEY (order_id, line_no),
    CONSTRAINT fk_oi_order   FOREIGN KEY (order_id)   REFERENCES orders (order_id) ON DELETE CASCADE,
    CONSTRAINT fk_oi_product FOREIGN KEY (product_id) REFERENCES product (product_id),
    CONSTRAINT ck_oi_qty   CHECK (quantity > 0),
    CONSTRAINT ck_oi_price CHECK (unit_price >= 0)
);

-- ---------- PAYMENT ----------
CREATE TABLE payment (
    payment_id  NUMBER(10)   CONSTRAINT pk_payment PRIMARY KEY,
    order_id    NUMBER(10)   NOT NULL,
    amount      NUMBER(10,2) NOT NULL,
    method      VARCHAR2(15) NOT NULL,
    paid_at     DATE,
    CONSTRAINT uq_payment_order UNIQUE (order_id),
    CONSTRAINT fk_pay_order     FOREIGN KEY (order_id) REFERENCES orders (order_id),
    CONSTRAINT ck_pay_amount CHECK (amount >= 0),
    CONSTRAINT ck_pay_method CHECK (method IN ('CASH','CARD','BKASH','NAGAD'))
);

-- ---------- DELIVERY ----------
CREATE TABLE delivery (
    delivery_id       NUMBER(10)    CONSTRAINT pk_delivery PRIMARY KEY,
    order_id          NUMBER(10)    NOT NULL,
    employee_id       NUMBER(10),
    delivery_address  VARCHAR2(200) NOT NULL,
    status            VARCHAR2(15)  NOT NULL,
    delivered_at      DATE,
    CONSTRAINT uq_delivery_order UNIQUE (order_id),
    CONSTRAINT fk_del_order    FOREIGN KEY (order_id)    REFERENCES orders (order_id),
    CONSTRAINT fk_del_employee FOREIGN KEY (employee_id) REFERENCES employee (person_id),
    CONSTRAINT ck_del_status CHECK (status IN ('ASSIGNED','ON_THE_WAY','DELIVERED','FAILED')),
    -- delivered_at is filled if, and only if, the delivery is DELIVERED
    CONSTRAINT ck_del_done CHECK (
        (status = 'DELIVERED' AND delivered_at IS NOT NULL) OR
        (status <> 'DELIVERED' AND delivered_at IS NULL))
);

-- ---------- REVIEW ----------
CREATE TABLE review (
    customer_id  NUMBER(10),
    product_id   NUMBER(10),
    rating       NUMBER(1)     NOT NULL,
    review_text  VARCHAR2(500),
    review_date  DATE          DEFAULT SYSDATE NOT NULL,
    CONSTRAINT pk_review PRIMARY KEY (customer_id, product_id),
    CONSTRAINT fk_rev_customer FOREIGN KEY (customer_id) REFERENCES customer (person_id),
    CONSTRAINT fk_rev_product  FOREIGN KEY (product_id)  REFERENCES product (product_id),
    CONSTRAINT ck_rev_rating CHECK (rating BETWEEN 1 AND 5)
);