create database ecommerce_db;
use ecommerce_db;

create table categories (
    category_id int primary key auto_increment,category_name varchar(100) unique,description varchar(250) not null
);

create table customers (
    customer_id int primary key auto_increment,customer_name varchar(100) not null,email VARCHAR(150) unique,phone varchar(15) unique,
    city varchar(100),state varchar(100),registration_date date
);
create table products (
    product_id int primary key auto_increment ,product_name varchar(100) not null,category_id int not null,price decimal(10,2) not null check(price>0),
    stock_quantity int default 0,product_status varchar(20) default 'active',
foreign key(category_id) references categories(category_id)
);

create table orders(
   order_id int primary key auto_increment,customer_id int not null,order_date date not null,order_status varchar(50) default 'Pending',shipping_address varchar(250),
   foreign key(customer_id) references customers(customer_id)
);

create table order_items (
order_item_id int primary key auto_increment,order_id int not null,product_id int not null,quantity int check(quantity > 0),unit_price decimal(10,2) check(unit_price > 0),
foreign key (order_id)references orders(order_id),
foreign key (product_id)references products(product_id)
);

create table payments (
payment_id int primary key auto_increment,order_id int not null,payment_date date,payment_method varchar(50),payment_status varchar(30),
amount decimal(10,2) not null check(amount > 0),
foreign key(order_id)references orders(order_id)
);
create table shipments (
shipment_id int primary key auto_increment,order_id int not null,shipment_date date,delivery_date date,shipping_company varchar(100),
tracking_number varchar(100) unique,shipment_status varchar(30),
foreign key(order_id)references orders(order_id)
);

create table reviews (
    review_id int primary key auto_increment,customer_id int not null,product_id int not null,rating int not null check(rating between 1 and 5),
    review_text varchar(500),review_date date,
foreign key(customer_id)references customers(customer_id),
foreign key(product_id)references products(product_id)
);


select * from categories;
select * from customers;
select * from orders;
select * from order_items;
select * from payments;
select * from products;
select * from reviews;
select * from shipments;

select * from order_items;

# inner join
select o.order_id,o.order_date ,c.customer_name,c.city from orders o inner join customers c on o.customer_id=c.customer_id;

# left join

select o.order_id,o.order_date,o.order_status,s.shipment_status,s.shipping_company,s.delivery_date from  orders o
left join shipments s on o.order_id = s.order_id;

select p.product_id,p.product_name,r.review_text,r.review_date from products p left join reviews r on p.product_id = r.product_id
order by p.product_id;

# multi join

select c.customer_name, o.order_id, p.product_name from customers c
join orders o on c.customer_id = o.customer_id
join order_items oi on o.order_id = oi.order_id
join products p on oi.product_id = p.product_id;

# aggerate function
# count:
select count(*) as total_products from products;
select order_status,count(*) as total_orders from orders group by order_status;

# sum
select sum(quantity) as total_quantity_sold from order_items;

select sum(quantity * unit_price) as total_sales from order_items;
select product_id,sum(quantity * unit_price) as total_sales from order_items
group by product_id;

# average
select avg(price) as average_product_price from products;
select avg(rating) as average_rating from reviews;

# min and max 
select min(price) as minimum_price, max(price) as maximum_price from products;

## Customer Order History

select c.customer_name,o.order_id,o.order_date,o.order_status from customers c
left join orders o on c.customer_id = o.customer_id
order by c.customer_id;

## Product Performance
select p.product_name, sum(oi.quantity) as total_quantity_sold, sum(oi.quantity * oi.unit_price) as total_sales from products p
join order_items oi on p.product_id = oi.product_id
group by p.product_id, p.product_name order by total_sales desc;

## Category Performance

select c.category_name,sum(oi.quantity) as total_quantity_sold,sum(oi.quantity * oi.unit_price) as total_sales from categories c
join products p on c.category_id = p.category_id
join order_items oi on p.product_id = oi.product_id
group by c.category_id, c.category_name
order by total_sales desc;

## Payment Analysis
select payment_method,count(*) as total_payments,sum(amount) as total_amount from payments
group by payment_method order by total_amount desc;

select payment_status,count(*) as total_payments,sum(amount) as total_amount from payments
group by payment_status;

## Shipment Analysis
select shipment_status,count(*) as total_shipments from shipments
group by shipment_status;

## Relationship-based retrieval
select c.customer_name,p.product_name,cat.category_name,oi.quantity,oi.unit_price from customers c
join orders o on c.customer_id = o.customer_id
join order_items oi on o.order_id = oi.order_id
join products p on oi.product_id = p.product_id
join categories cat on p.category_id = cat.category_id;


