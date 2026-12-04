
-- =====================================================================
-- 5. SAMPLE DATA
-- =====================================================================
INSERT INTO person VALUES (1,  'Rahim',   'Ahmed',    DATE '1995-05-12', 'rahim@gmail.com');
INSERT INTO person VALUES (2,  'Karim',   'Hasan',    DATE '1990-08-20', 'karim@gmail.com');
INSERT INTO person VALUES (3,  'Nusrat',  'Jahan',    DATE '2001-02-15', 'nusrat@gmail.com');
INSERT INTO person VALUES (4,  'Sadia',   'Islam',    DATE '1998-11-10', 'sadia@gmail.com');
INSERT INTO person VALUES (5,  'Tanvir',  'Hossain',  DATE '1993-04-22', 'tanvir@gmail.com');
INSERT INTO person VALUES (6,  'Mim',     'Akter',    DATE '2002-07-18', 'mim@gmail.com');
INSERT INTO person VALUES (7,  'Fahim',   'Rahman',   DATE '1997-09-05', 'fahim@gmail.com');
INSERT INTO person VALUES (8,  'Rafi',    'Uddin',    DATE '1999-01-25', 'rafi@gmail.com');
INSERT INTO person VALUES (9,  'Sumaiya', 'Khan',     DATE '2000-06-14', 'sumaiya@gmail.com');
INSERT INTO person VALUES (10, 'Arif',    'Chowdhury',DATE '1994-03-30', 'arif@gmail.com');

INSERT INTO person_phone VALUES (1, '01711111111');
INSERT INTO person_phone VALUES (1, '01811111111');
INSERT INTO person_phone VALUES (2, '01722222222');
INSERT INTO person_phone VALUES (3, '01733333333');
INSERT INTO person_phone VALUES (4, '01744444444');
INSERT INTO person_phone VALUES (5, '01755555555');
INSERT INTO person_phone VALUES (6, '01766666666');
INSERT INTO person_phone VALUES (7, '01777777777');
INSERT INTO person_phone VALUES (8, '01788888888');
INSERT INTO person_phone VALUES (9, '01799999999');

-- Branches first (manager_id is set after the employees exist)
INSERT INTO branch VALUES (1, 'Sweet Treats Dhanmondi', 'Dhaka',      NULL);
INSERT INTO branch VALUES (2, 'Sweet Treats Uttara',    'Dhaka',      NULL);
INSERT INTO branch VALUES (3, 'Sweet Treats Chattogram','Chattogram', NULL);

INSERT INTO employee VALUES (1, DATE '2020-01-10', 45000, 'MANAGER',  1);
INSERT INTO employee VALUES (2, DATE '2021-03-15', 35000, 'MANAGER',  2);
INSERT INTO employee VALUES (3, DATE '2022-06-01', 25000, 'BAKER',    1);
INSERT INTO employee VALUES (4, DATE '2022-08-12', 22000, 'CASHIER',  1);
INSERT INTO employee VALUES (5, DATE '2023-02-20', 20000, 'DELIVERY', 1);
INSERT INTO employee VALUES (6, DATE '2023-05-05', 26000, 'BAKER',    2);
INSERT INTO employee VALUES (7, DATE '2023-07-10', 23000, 'CASHIER',  2);
INSERT INTO employee VALUES (8, DATE '2024-01-15', 21000, 'DELIVERY', 2);

UPDATE branch SET manager_id = 1 WHERE branch_id = 1;
UPDATE branch SET manager_id = 2 WHERE branch_id = 2;

INSERT INTO customer VALUES (9,  DATE '2024-01-10', 'House 12, Road 5',  'Dhanmondi', 'Dhaka');
INSERT INTO customer VALUES (10, DATE '2024-02-15', 'House 20, Road 3',  'Uttara',    'Dhaka');
INSERT INTO customer VALUES (3,  DATE '2024-03-20', 'House 8, Road 7',   'Mirpur',    'Dhaka');
INSERT INTO customer VALUES (4,  DATE '2024-04-12', 'House 15, Road 2',  'Banani',    'Dhaka');

INSERT INTO category VALUES (1, 'Cakes');
INSERT INTO category VALUES (2, 'Breads');
INSERT INTO category VALUES (3, 'Pastries');
INSERT INTO category VALUES (4, 'Cookies');
INSERT INTO category VALUES (5, 'Donuts');

INSERT INTO product VALUES (1, 'Chocolate Cake',   850, 'Y', 1);
INSERT INTO product VALUES (2, 'Vanilla Cake',     750, 'Y', 1);
INSERT INTO product VALUES (3, 'Milk Bread',        80, 'Y', 2);
INSERT INTO product VALUES (4, 'Garlic Bread',     150, 'Y', 2);
INSERT INTO product VALUES (5, 'Chocolate Pastry', 120, 'Y', 3);
INSERT INTO product VALUES (6, 'Butter Cookies',   200, 'Y', 4);
INSERT INTO product VALUES (7, 'Chocolate Donut',  100, 'Y', 5);
INSERT INTO product VALUES (8, 'Red Velvet Cake',  950, 'N', 1);

-- (id, name, unit, stock_qty, reorder_level)
INSERT INTO ingredient VALUES (1, 'Flour',           'KG',    100,  30);
INSERT INTO ingredient VALUES (2, 'Sugar',           'KG',     80,  20);
INSERT INTO ingredient VALUES (3, 'Butter',          'KG',     40,  15);
INSERT INTO ingredient VALUES (4, 'Eggs',            'PCS',   500, 150);
INSERT INTO ingredient VALUES (5, 'Milk',            'LITER',  60,  20);
INSERT INTO ingredient VALUES (6, 'Cocoa Powder',    'KG',     20,  25);
INSERT INTO ingredient VALUES (7, 'Yeast',           'KG',     10,  12);
INSERT INTO ingredient VALUES (8, 'Vanilla Essence', 'LITER',   5,   6);

-- Chocolate Cake
INSERT INTO recipe VALUES (1, 1, 0.50);
INSERT INTO recipe VALUES (1, 2, 0.30);
INSERT INTO recipe VALUES (1, 3, 0.20);
INSERT INTO recipe VALUES (1, 4, 4);
INSERT INTO recipe VALUES (1, 6, 0.15);
-- Vanilla Cake
INSERT INTO recipe VALUES (2, 1, 0.50);
INSERT INTO recipe VALUES (2, 2, 0.25);
INSERT INTO recipe VALUES (2, 4, 3);
INSERT INTO recipe VALUES (2, 5, 0.20);
INSERT INTO recipe VALUES (2, 8, 0.05);
-- Milk Bread
INSERT INTO recipe VALUES (3, 1, 0.40);
INSERT INTO recipe VALUES (3, 5, 0.15);
INSERT INTO recipe VALUES (3, 7, 0.01);
-- Garlic Bread
INSERT INTO recipe VALUES (4, 1, 0.40);
INSERT INTO recipe VALUES (4, 3, 0.05);
INSERT INTO recipe VALUES (4, 7, 0.01);

INSERT INTO supplier VALUES (1, 'Dhaka Flour Mills',     '01812345678');
INSERT INTO supplier VALUES (2, 'Fresh Dairy Ltd',       '01823456789');
INSERT INTO supplier VALUES (3, 'Golden Sugar Traders',  '01834567890');
INSERT INTO supplier VALUES (4, 'Baking Essentials BD',  '01845678901');

INSERT INTO ingredient_supplier VALUES (1, 1,  65);
INSERT INTO ingredient_supplier VALUES (2, 3, 120);
INSERT INTO ingredient_supplier VALUES (3, 4, 650);
INSERT INTO ingredient_supplier VALUES (4, 4,  12);
INSERT INTO ingredient_supplier VALUES (5, 2,  90);
INSERT INTO ingredient_supplier VALUES (6, 4, 550);
INSERT INTO ingredient_supplier VALUES (7, 4, 300);
INSERT INTO ingredient_supplier VALUES (8, 4, 400);

INSERT INTO orders VALUES (101, 9,  1, DATE '2026-11-20', 'PICKUP',   'READY');
INSERT INTO orders VALUES (102, 10, 2, DATE '2026-11-21', 'DELIVERY', 'DELIVERED');
INSERT INTO orders VALUES (103, 3,  1, DATE '2026-11-22', 'PICKUP',   'PLACED');
INSERT INTO orders VALUES (104, 4,  2, DATE '2026-11-23', 'DELIVERY', 'BAKING');

INSERT INTO order_item VALUES (101, 1, 1, 1, 850);
INSERT INTO order_item VALUES (101, 2, 5, 2, 120);
INSERT INTO order_item VALUES (102, 1, 2, 1, 750);
INSERT INTO order_item VALUES (102, 2, 7, 3, 100);
INSERT INTO order_item VALUES (103, 1, 3, 5,  80);
INSERT INTO order_item VALUES (103, 2, 6, 1, 200);
INSERT INTO order_item VALUES (104, 1, 1, 1, 850);
INSERT INTO order_item VALUES (104, 2, 4, 2, 150);

INSERT INTO payment VALUES (1, 101, 1090, 'CASH',  DATE '2026-11-20');
INSERT INTO payment VALUES (2, 102, 1050, 'BKASH', DATE '2026-11-21');
INSERT INTO payment VALUES (3, 103,  600, 'CARD',  NULL);
INSERT INTO payment VALUES (4, 104, 1150, 'BKASH', NULL);

-- FIX: order 102 is an Uttara (branch 2) order, but it was assigned to employee 5
-- (a Dhanmondi driver). Reassigned to employee 8, the Uttara driver.
INSERT INTO delivery VALUES (1, 102, 8, 'House 20, Road 3, Uttara, Dhaka', 'DELIVERED', DATE '2026-11-21');
INSERT INTO delivery VALUES (2, 104, 8, 'House 15, Road 2, Banani, Dhaka',  'ASSIGNED',  NULL);

INSERT INTO review VALUES (9,  1, 5, 'Excellent chocolate cake!', DATE '2026-11-21');
INSERT INTO review VALUES (9,  5, 4, 'Very tasty pastry.',        DATE '2026-11-21');
INSERT INTO review VALUES (10, 2, 5, 'Loved the vanilla flavor.', DATE '2026-11-22');
INSERT INTO review VALUES (3,  3, 4, 'Fresh and soft bread.',     DATE '2026-11-23');

COMMIT;

-- Refresh optimizer statistics so the new indexes are used sensibly
BEGIN
    DBMS_STATS.GATHER_SCHEMA_STATS(USER);
END;
/