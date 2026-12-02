DROP DATABASE IF EXISTS casa_kape;
CREATE DATABASE casa_kape CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE casa_kape;

-- =====================================================================
-- PART 1: SCHEMA (8 tables, 3NF)
-- =====================================================================

CREATE TABLE Branches (
    branch_id     INT AUTO_INCREMENT PRIMARY KEY,
    branch_name   VARCHAR(60)  NOT NULL,
    address       VARCHAR(120) NOT NULL,
    city          VARCHAR(50)  NOT NULL,
    province      VARCHAR(50)  NOT NULL,
    contact_no    VARCHAR(15),
    opening_date  DATE         NOT NULL
) ENGINE=InnoDB;

CREATE TABLE Suppliers (
    supplier_id     INT AUTO_INCREMENT PRIMARY KEY,
    supplier_name   VARCHAR(80)  NOT NULL,
    contact_person  VARCHAR(60),
    contact_no      VARCHAR(15),
    email           VARCHAR(80),
    address         VARCHAR(120)
) ENGINE=InnoDB;

CREATE TABLE Employees (
    employee_id     INT AUTO_INCREMENT PRIMARY KEY,
    branch_id       INT           NOT NULL,
    first_name      VARCHAR(50)   NOT NULL,
    last_name       VARCHAR(50)   NOT NULL,
    position        VARCHAR(30)   NOT NULL,
    email           VARCHAR(80)   UNIQUE,
    contact_no      VARCHAR(15),
    hire_date       DATE          NOT NULL,
    monthly_salary  DECIMAL(10,2) NOT NULL CHECK (monthly_salary >= 0),
    CONSTRAINT fk_emp_branch FOREIGN KEY (branch_id)
        REFERENCES Branches(branch_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE Customers (
    customer_id      INT AUTO_INCREMENT PRIMARY KEY,
    first_name       VARCHAR(50) NOT NULL,
    last_name        VARCHAR(50) NOT NULL,
    email            VARCHAR(80) UNIQUE,
    contact_no       VARCHAR(15),
    loyalty_points   INT         NOT NULL DEFAULT 0 CHECK (loyalty_points >= 0),
    date_registered  DATE        NOT NULL
) ENGINE=InnoDB;

CREATE TABLE Products (
    product_id    INT AUTO_INCREMENT PRIMARY KEY,
    supplier_id   INT           NOT NULL,
    product_name  VARCHAR(80)   NOT NULL,
    category      VARCHAR(30)   NOT NULL,
    unit_price    DECIMAL(8,2)  NOT NULL CHECK (unit_price > 0),
    CONSTRAINT fk_prod_supplier FOREIGN KEY (supplier_id)
        REFERENCES Suppliers(supplier_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- Associative entity: resolves Branches M:N Products
CREATE TABLE Inventory (
    branch_id         INT  NOT NULL,
    product_id        INT  NOT NULL,
    quantity_on_hand  INT  NOT NULL DEFAULT 0 CHECK (quantity_on_hand >= 0),
    reorder_level     INT  NOT NULL DEFAULT 10 CHECK (reorder_level >= 0),
    last_restocked    DATE,
    PRIMARY KEY (branch_id, product_id),
    CONSTRAINT fk_inv_branch FOREIGN KEY (branch_id)
        REFERENCES Branches(branch_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_inv_product FOREIGN KEY (product_id)
        REFERENCES Products(product_id)
        ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Orders (
    order_id        INT AUTO_INCREMENT PRIMARY KEY,
    employee_id     INT         NOT NULL,
    customer_id     INT         NULL,          -- NULL = walk-in customer
    order_date      DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    payment_method  VARCHAR(20) NOT NULL,
    CONSTRAINT fk_ord_employee FOREIGN KEY (employee_id)
        REFERENCES Employees(employee_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_ord_customer FOREIGN KEY (customer_id)
        REFERENCES Customers(customer_id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB;

-- Associative entity: resolves Orders M:N Products
CREATE TABLE OrderDetails (
    order_id      INT          NOT NULL,
    product_id    INT          NOT NULL,
    quantity      INT          NOT NULL CHECK (quantity > 0),
    price_at_sale DECIMAL(8,2) NOT NULL CHECK (price_at_sale > 0),
    PRIMARY KEY (order_id, product_id),
    CONSTRAINT fk_od_order FOREIGN KEY (order_id)
        REFERENCES Orders(order_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_od_product FOREIGN KEY (product_id)
        REFERENCES Products(product_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- =====================================================================
-- PART 2: SAMPLE DATA
-- =====================================================================

INSERT INTO Branches (branch_name, address, city, province, contact_no, opening_date) VALUES
('Casa Kape - Antipolo Main', '12 Sumulong Hwy',      'Antipolo',  'Rizal',  '028-555-0101', '2019-03-15'),
('Casa Kape - Marikina',      '88 Shoe Ave',          'Marikina',  'Metro Manila', '028-555-0102', '2020-07-01'),
('Casa Kape - Tagaytay',      '5 Aguinaldo Hwy',      'Tagaytay',  'Cavite', '046-555-0103', '2021-11-20');

INSERT INTO Suppliers (supplier_name, contact_person, contact_no, email, address) VALUES
('Benguet Highland Beans',  'Maria Santos',   '0917-555-0201', 'sales@benguetbeans.example', 'La Trinidad, Benguet'),
('Golden Crust Bakery',     'Jose Ramirez',   '0918-555-0202', 'orders@goldencrust.example', 'Quezon City'),
('FreshFarm Dairy Co.',     'Ana Villanueva', '0919-555-0203', 'supply@freshfarm.example',   'Laguna'),
('BrewGear Merchandise',    'Paolo Reyes',    '0920-555-0204', 'hello@brewgear.example',     'Pasig City');

INSERT INTO Employees (branch_id, first_name, last_name, position, email, contact_no, hire_date, monthly_salary) VALUES
(1, 'Liza',   'Manalo',    'Branch Manager',    'liza.manalo@casakape.example',   '0917-555-1001', '2019-03-01', 38000.00),
(1, 'Carlo',  'Bautista',  'Barista',           'carlo.bautista@casakape.example','0917-555-1002', '2021-02-10', 18500.00),
(1, 'Jenny',  'Aquino',    'Cashier',           'jenny.aquino@casakape.example',  '0917-555-1003', '2022-06-05', 17500.00),
(2, 'Mark',   'Dizon',     'Branch Manager',    'mark.dizon@casakape.example',    '0917-555-1004', '2020-06-15', 37000.00),
(2, 'Rhea',   'Navarro',   'Cashier',           'rhea.navarro@casakape.example',  '0917-555-1005', '2023-01-12', 17500.00),
(3, 'Ben',    'Castillo',  'Inventory Officer', 'ben.castillo@casakape.example',  '0917-555-1006', '2021-10-01', 24000.00);

INSERT INTO Customers (first_name, last_name, email, contact_no, loyalty_points, date_registered) VALUES
('Angela', 'Cruz',     'angela.cruz@mail.example',  '0927-555-2001', 120, '2023-02-14'),
('Miguel', 'Torres',   'miguel.torres@mail.example','0927-555-2002',  45, '2023-05-30'),
('Sofia',  'Garcia',   'sofia.garcia@mail.example', '0927-555-2003', 310, '2022-11-08'),
('Daniel', 'Lopez',    'daniel.lopez@mail.example', '0927-555-2004',   0, '2024-01-19'),
('Patricia','Mendoza', 'pat.mendoza@mail.example',  '0927-555-2005',  80, '2024-03-02');

INSERT INTO Products (supplier_id, product_name, category, unit_price) VALUES
(1, 'Benguet Arabica 250g',  'Coffee Beans', 380.00),
(1, 'Iced Americano',        'Beverage',      95.00),
(1, 'Caffe Latte',           'Beverage',     125.00),
(1, 'Caramel Macchiato',     'Beverage',     145.00),
(3, 'Iced Matcha Latte',     'Beverage',     150.00),
(2, 'Butter Croissant',      'Pastry',        85.00),
(2, 'Blueberry Muffin',      'Pastry',        95.00),
(2, 'Ube Cheese Pandesal',   'Pastry',        65.00),
(4, 'Casa Kape Tumbler',     'Merchandise',  550.00),
(4, 'Ceramic Mug',           'Merchandise',  320.00);

INSERT INTO Inventory (branch_id, product_id, quantity_on_hand, reorder_level, last_restocked) VALUES
(1, 1, 40, 15, '2026-11-20'), (1, 2, 200, 50, '2026-11-22'), (1, 3, 180, 50, '2026-11-22'),
(1, 6, 8,  20, '2026-11-23'), (1, 9, 25, 10, '2026-11-10'),
(2, 1, 12, 15, '2026-11-18'), (2, 3, 150, 50, '2026-11-21'), (2, 7, 30, 20, '2026-11-23'),
(3, 1, 55, 15, '2026-11-19'), (3, 4, 120, 40, '2026-11-22'), (3, 5, 90, 30, '2026-11-22'),
(3, 10, 14, 10, '2026-11-05');

INSERT INTO Orders (employee_id, customer_id, order_date, payment_method) VALUES
(3, 1,    '2026-11-24 08:15:00', 'GCash'),
(3, NULL, '2026-11-24 09:40:00', 'Cash'),
(5, 3,    '2026-11-24 10:05:00', 'Credit Card'),
(5, 2,    '2026-11-24 14:30:00', 'Cash'),
(3, 4,    '2026-11-25 07:50:00', 'GCash');

INSERT INTO OrderDetails (order_id, product_id, quantity, price_at_sale) VALUES
(1, 3, 2, 125.00), (1, 6, 1, 85.00),
(2, 2, 1, 95.00),
(3, 1, 1, 380.00), (3, 7, 2, 95.00),
(4, 3, 1, 125.00), (4, 6, 2, 85.00),
(5, 4, 1, 145.00), (5, 8, 1, 65.00);

-- =====================================================================
-- PART 3: VIEWS (derived data is computed, never stored)
-- =====================================================================

CREATE VIEW v_order_totals AS
SELECT o.order_id,
       o.order_date,
       b.branch_name,
       CONCAT(e.first_name, ' ', e.last_name) AS served_by,
       COALESCE(CONCAT(c.first_name, ' ', c.last_name), 'Walk-in') AS customer,
       o.payment_method,
       SUM(od.quantity * od.price_at_sale) AS order_total
FROM Orders o
JOIN Employees e      ON e.employee_id = o.employee_id
JOIN Branches b       ON b.branch_id   = e.branch_id
LEFT JOIN Customers c ON c.customer_id = o.customer_id
JOIN OrderDetails od  ON od.order_id   = o.order_id
GROUP BY o.order_id, o.order_date, b.branch_name, e.first_name, e.last_name,
         c.first_name, c.last_name, o.payment_method;

CREATE VIEW v_low_stock AS
SELECT b.branch_name, p.product_name, i.quantity_on_hand, i.reorder_level,
       s.supplier_name
FROM Inventory i
JOIN Branches  b ON b.branch_id  = i.branch_id
JOIN Products  p ON p.product_id = i.product_id
JOIN Suppliers s ON s.supplier_id = p.supplier_id
WHERE i.quantity_on_hand <= i.reorder_level;

-- =====================================================================
-- PART 4: SECURITY - ROLE-BASED ACCESS CONTROL (MySQL 8.0 roles)
-- Run as a privileged account (e.g., root).
-- =====================================================================

DROP ROLE IF EXISTS 'role_admin', 'role_manager', 'role_cashier', 'role_inventory';
CREATE ROLE 'role_admin', 'role_manager', 'role_cashier', 'role_inventory';

-- Administrator: full CRUD on every table
GRANT SELECT, INSERT, UPDATE, DELETE ON casa_kape.* TO 'role_admin';

-- Branch Manager
GRANT SELECT                         ON casa_kape.Branches     TO 'role_manager';
GRANT SELECT, INSERT, UPDATE         ON casa_kape.Employees    TO 'role_manager';
GRANT SELECT, INSERT, UPDATE         ON casa_kape.Customers    TO 'role_manager';
GRANT SELECT                         ON casa_kape.Products     TO 'role_manager';
GRANT SELECT                         ON casa_kape.Suppliers    TO 'role_manager';
GRANT SELECT, UPDATE                 ON casa_kape.Inventory    TO 'role_manager';
GRANT SELECT, UPDATE                 ON casa_kape.Orders       TO 'role_manager';
GRANT SELECT                         ON casa_kape.OrderDetails TO 'role_manager';
GRANT SELECT ON casa_kape.v_order_totals TO 'role_manager';
GRANT SELECT ON casa_kape.v_low_stock    TO 'role_manager';

-- Cashier / Barista (Sales Staff)
GRANT SELECT, INSERT, UPDATE         ON casa_kape.Customers    TO 'role_cashier';
GRANT SELECT                         ON casa_kape.Products     TO 'role_cashier';
GRANT SELECT                         ON casa_kape.Inventory    TO 'role_cashier';
GRANT SELECT, INSERT                 ON casa_kape.Orders       TO 'role_cashier';
GRANT SELECT, INSERT                 ON casa_kape.OrderDetails TO 'role_cashier';

-- Inventory Manager
GRANT SELECT                         ON casa_kape.Branches     TO 'role_inventory';
GRANT SELECT, INSERT, UPDATE         ON casa_kape.Products     TO 'role_inventory';
GRANT SELECT, INSERT, UPDATE, DELETE ON casa_kape.Suppliers    TO 'role_inventory';
GRANT SELECT, INSERT, UPDATE, DELETE ON casa_kape.Inventory    TO 'role_inventory';
GRANT SELECT                         ON casa_kape.Orders       TO 'role_inventory';
GRANT SELECT                         ON casa_kape.OrderDetails TO 'role_inventory';
GRANT SELECT ON casa_kape.v_low_stock TO 'role_inventory';

-- Demo accounts (replace passwords before real use)
DROP USER IF EXISTS 'admin_user'@'localhost', 'manager_user'@'localhost',
                    'cashier_user'@'localhost', 'inventory_user'@'localhost';

CREATE USER 'admin_user'@'localhost'     IDENTIFIED BY 'Adm!n#2026Kape';
CREATE USER 'manager_user'@'localhost'   IDENTIFIED BY 'Mgr!n#2026Kape';
CREATE USER 'cashier_user'@'localhost'   IDENTIFIED BY 'Csh!r#2026Kape';
CREATE USER 'inventory_user'@'localhost' IDENTIFIED BY 'Inv!n#2026Kape';

GRANT 'role_admin'     TO 'admin_user'@'localhost';
GRANT 'role_manager'   TO 'manager_user'@'localhost';
GRANT 'role_cashier'   TO 'cashier_user'@'localhost';
GRANT 'role_inventory' TO 'inventory_user'@'localhost';

