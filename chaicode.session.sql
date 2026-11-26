-- ? Start a postgres server
-- ! docker run -d --name sql_cc -e POSTGRES_PASSWORD=postgres -p 5432:5432 postgres:18
-- ? Enter psql terminal
-- ! docker exec -it sql_cc psql -U postgres
-- ? Create a database
-- ! CREATE DATABASE chaicode_ecom_db;

CREATE TABLE departments (
    department_id SERIAL PRIMARY KEY, -- value cannot be NULL and it must be unique
    department_name VARCHAR(50) NOT NULL
); 

-- ! DDL (Data Definition language)

INSERT INTO departments (department_name) VALUES
('Sales'),('Support'),('Warehouse');

INSERT INTO departments (department_id, department_name) 
VALUES
(4,'Tech');  

delete from departments where department_id = 9;
 select * from departments;

insert into departments (department_id, department_name) values (9, 'AI');
insert into departments (department_id, department_name) values (1, null);

create table employees(
    employee_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    bio TEXT,
    phone_number VARCHAR(20),
    job_title VARCHAR(50) NOT NULL,
    salary INT CHECK (salary > 0) NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    hire_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    last_login TIMESTAMP,
    employee_status VARCHAR(20) NOT NULL DEFAULT 'active' CHECK (employee_status IN ('active', 'inactive', 'terminated')),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    department_id INT REFERENCES departments(department_id),
    manager_id INT REFERENCES employees(employee_id)
)

INSERT INTO employees (first_name,last_name,email,bio,phone_number,job_title,salary,is_active,hire_date,last_login,employee_status,department_id,manager_id) VALUES
('Rahul', 'Sharma','rahul.sharma@company.com','Experienced backend developer specializing in Node.js.','9876543210','Backend Developer',65000,TRUE,'2024-01-15 09:00:00','2026-11-10 10:30:00','active',NULL,NULL),
('Priya', 'Verma','priya.verma@company.com','Frontend developer with expertise in React.','9876543211','Frontend Developer',55000,TRUE,'2024-03-20 09:00:00','2026-11-09 15:20:00','active',NULL,1),
('Amit', 'Kumar','amit.kumar@company.com','Database administrator with PostgreSQL experience.','9876543212','Database Administrator',75000,TRUE,'2023-06-10 09:00:00','2026-11-08 12:00:0<PASSWORD>','active',NULL,1),
('Sneha', 'Gupta','sneha.gupta@company.com','UI/UX designer focused on user experience.','9876543213','UI UX Designer',4800<PASSWORD>,TRUE,'2<PASSWORD>-<PASSWORD> <PASSWORD>:<PASSWORD>','2<PASSWORD>-<PASSWORD>  <PASSWORD>:45:<PASSWORD>','active',NULL,1),
('Vikash', 'Singh','vikash.singh@company.com','Software engineer working on enterprise applications.','9876543214','Software Engineer',85000,FALSE,'2022-08-15 09:00:00','2026-10-20 14:00:00','inactive',NULL,1),
('Anjali','Mishra','anjali.mishra@company.com','HR professional specializing in recruitment.','9876543215','HR Manager',70000,TRUE,'2023-11-05 09:00:00','2026-11-10 09:15:00','active',NULL,NULL);

INSERT INTO employees (first_name,last_name,email,bio,phone_number,job_title,salary,is_active,hire_date,last_login,employee_status,department_id,manager_id) VALUES
('Piyush','Mishra','piyush.mishra@company.com','AI professional specializing in computer vision.','9876543215','AI AGENT',48000,TRUE,'2026-11-10 09:15:00','2026-11-10 09:15:00','active',8,1);

alter table employees add column feedback varchar(100) not null default 'N/A' ;
alter table employees rename column employee_feedback to hr_note;

alter table employees drop column hr_note;

-- 1. CATEGORIES - product categories, the "parent" side of a one-to-many
-- relationship with products.
CREATE TABLE categories (
    category_id   SERIAL PRIMARY KEY,
    category_name VARCHAR(50) NOT NULL UNIQUE,
    description   TEXT
);

-- 2. PRODUCTS - everything TechBazaar sells. Each belongs to exactly one
-- category (many-to-one via category_id).
CREATE TABLE products (
    product_id     SERIAL PRIMARY KEY,
    category_id    INT NOT NULL REFERENCES categories(category_id),
    product_name   VARCHAR(100) NOT NULL,
    price          NUMERIC(10, 2) NOT NULL CHECK (price > 0),
    stock_quantity INT NOT NULL DEFAULT 0 CHECK (stock_quantity >= 0),
    is_active      BOOLEAN NOT NULL DEFAULT TRUE,   -- FALSE = discontinued, kept for order history
    created_at     DATE NOT NULL DEFAULT CURRENT_DATE
);

-- 3. CUSTOMERS - people who buy from TechBazaar. referred_by is a
-- self-referencing FK, same idea as employees.manager_id above.
CREATE TABLE customers (
    customer_id    SERIAL PRIMARY KEY,
    first_name     VARCHAR(50) NOT NULL,
    last_name      VARCHAR(50) NOT NULL,
    email          VARCHAR(100) NOT NULL UNIQUE,
    phone          VARCHAR(20),                     -- nullable: not every customer gives a phone number
    city           VARCHAR(50),                     -- nullable, on purpose (NULL-handling examples later)
    country        VARCHAR(50) NOT NULL DEFAULT 'USA',
    signup_date    DATE NOT NULL DEFAULT CURRENT_DATE,
    loyalty_points INT NOT NULL DEFAULT 0,
    referred_by    INT REFERENCES customers(customer_id)
);

-- 4. ORDERS - one row per customer order. employee_id is nullable:
-- customers can check out on the website with no sales rep involved.
CREATE TABLE orders (
    order_id      SERIAL PRIMARY KEY,
    customer_id   INT NOT NULL REFERENCES customers(customer_id),
    employee_id   INT REFERENCES employees(employee_id),   -- NULL = self-service web order
    order_date    DATE NOT NULL DEFAULT CURRENT_DATE,
    status        VARCHAR(20) NOT NULL DEFAULT 'pending'
                   CHECK (status IN ('pending', 'processing', 'completed', 'cancelled', 'refunded')),
    shipping_city VARCHAR(50),
    notes         TEXT
);

-- 5. ORDER_ITEMS - the line items of an order: which products, how many,
-- and at what price. unit_price is a snapshot of the price AT THE TIME of
-- the order, since a product's catalog price can change afterwards.
-- ON DELETE CASCADE: delete an order, its line items go with it.
CREATE TABLE order_items (
    order_item_id SERIAL PRIMARY KEY,
    order_id      INT NOT NULL REFERENCES orders(order_id) ON DELETE CASCADE,
    product_id    INT NOT NULL REFERENCES products(product_id),
    quantity      INT NOT NULL CHECK (quantity > 0),
    unit_price    NUMERIC(10, 2) NOT NULL CHECK (unit_price > 0)
);

-- 6. PAYMENTS - money actually collected against an order. Not every
-- order has a payment yet (e.g. still 'pending').
CREATE TABLE payments (
    payment_id     SERIAL PRIMARY KEY,
    order_id       INT NOT NULL REFERENCES orders(order_id) ON DELETE CASCADE,
    payment_date   DATE NOT NULL DEFAULT CURRENT_DATE,
    amount         NUMERIC(10, 2) NOT NULL CHECK (amount > 0),
    payment_method VARCHAR(20) NOT NULL
                   CHECK (payment_method IN ('credit_card', 'debit_card', 'paypal', 'bank_transfer', 'gift_card', 'upi')),
    status         VARCHAR(20) NOT NULL DEFAULT 'success'
                   CHECK (status IN ('success', 'failed', 'refunded'))
);

--INSERT< UPDATE < DELETE are called as DML - Data Manipulation language

insert into customers (first_name, last_name, email, phone, city, country) values
('John', 'Doe', 'john.doe@example.com', '123-456-7890', 'New York', 'USA');
select * from customers; 

insert INTO categories (category_name, description) VALUES
('Electronics', 'Devices and gadgets'),
('Books', 'Printed and digital books'),
('Clothing', 'Apparel for men, women, and children');
select * from categories;


insert into orders (customer_id, employee_id, shipping_city, notes) values
(1, NULL, 'New York', 'Please deliver between 9 AM and 5 PM.');
select * from orders;

insert into order_items (order_id, product_id, quantity, unit_price) values
(1, 2, 1, 999.99);
(1, 1, 100, 19.99),
select * from order_items;

insert into products (category_id, product_name, price, stock_quantity) values
(1, 'Smartphone', 699.99, 50),
(1, 'Laptop', 999.99, 30),
(2, 'Novel', 14.99, 100),
(3, 'T-Shirt', 19.99, 200);
select * from products;

insert into payments (order_id, payment_date, amount, payment_method) values
(1, '2024-06-01', 699.99, 'credit_card');
select * from payments;

--UPDATE product stock quantity

update products set stock_quantity = 100 ;
update products set is_active = false;
update products set price = price + 10000 where product_id = 1;

-- DELETE 
delete from departments where department_name = 'AI';
delete from products where product_id = 3;

select * from orders;

select * from order_items
where order_id = 1;

delete from orders where order_id = 1;

INSERT INTO payments (order_id, amount,payment_date , payment_method, status) VALUES
(2,  1499.00, DEFAULT, 'upi', 'success'),
(3,  2999.50, DEFAULT, 'credit_card', 'success'),
(4,  899.00,  DEFAULT, 'debit_card', 'failed'),
(5,  4500.00, DEFAULT, 'bank_transfer', 'success'),
(6,  1250.75, DEFAULT, 'paypal', 'refunded'),
(7,  3500.00, DEFAULT, 'upi', 'success'),
(8,  1999.99, DEFAULT, 'gift_card', 'failed'),
(9,  750.00,  DEFAULT, 'credit_card', 'success'),
(10, 5200.00, DEFAULT, 'upi', 'success'),
(11, 999.00,  DEFAULT, 'debit_card', 'refunded');