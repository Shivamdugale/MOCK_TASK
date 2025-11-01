CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR,
    city VARCHAR
);

INSERT INTO customers (customer_id, customer_name, city) VALUES
(1, 'Aarav Mehta', 'Delhi'),
(2, 'Riya Sharma', 'Mumbai'),
(3, 'Kabir Jain', 'Delhi'),
(4, 'Neha Verma', 'Pune');


CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    customer_id INT REFERENCES customers(customer_id),
    order_date DATE,
    total_amount INT,
    status VARCHAR
);

INSERT INTO orders (order_id, customer_id, order_date, total_amount, status) VALUES
(1001, 1, '2023-06-01', 4500, 'Delivered'),
(1002, 1, '2023-06-03', 5200, 'Delivered'),
(1003, 2, '2023-06-02', 3000, 'Delivered'),
(1004, 2, '2023-06-10', 3000, 'Cancelled'),
(1005, 3, '2023-06-03', 5200, 'Delivered'),
(1006, 3, '2023-06-06', 7000, 'Delivered'),
(1007, 4, '2023-06-09', 4000, 'Delivered');

CREATE TABLE payments (
    payment_id VARCHAR PRIMARY KEY,
    order_id INT REFERENCES orders(order_id),
    payment_date DATE,
    payment_amount INT
);

INSERT INTO payments (payment_id, order_id, payment_date, payment_amount) VALUES
('P01', 1001, '2023-06-02', 4500),
('P02', 1002, '2023-06-01', 5200),
('P03', 1003, '2023-06-05', 3000),
('P04', 1006, '2023-06-08', 7000),
('P05', 1007, '2023-06-10', 4000);

select *  from payments
select * from orders
select * from  customers

--Find orders where payment was done before the order date.

select  o.order_id,o.customer_id,o.order_date,p.payment_date, 
p.payment_amount FROM orders as o
JOIN  payments as p
ON o.order_id = p.order_id
WHERE  p.payment_date < o.order_date;

--Show orders that have the same total_amount but belong to different customers.
SELECT o1.order_id AS order_id_1, c1.customer_name AS customer_1,
    o2.order_id AS order_id_2,c2.customer_name AS customer_2, o1.total_amount
FROM  orders o1
JOIN customers c1 ON o1.customer_id = c1.customer_id
JOIN orders o2 ON o1.total_amount = o2.total_amount 
    AND o1.customer_id <> o2.customer_id 
    AND o1.order_id < o2.order_id
JOIN customers c2 ON o2.customer_id = c2.customer_id;



--Show customer name, order date, total amount, and payment amount (include NULL if no payment).
select *  from payments
select * from orders
select * from  customers

select c.customer_name,o.order_date,o.total_amount ,p.payment_amount from customers as c
join orders as o on c.customer_id = o.customer_id
join payments as p on o.order_id = p.order_id
order by customer_name


--Show customers who made payment but order was cancelled.

select c.customer_name from customers as c
left join  orders as o
on c.customer_id = o.customer_id
left join payments as p
on o.order_id = p.order_id
where o.status ='Cancelled' 


--Find customers who spent more than the average of all customers.
select c.customer_name,sum (o.total_amount) as total_spent from customers c
join orders o on c.customer_id = o.customer_id
group by c.customer_name
having
    sum(o.total_amount) > (select avg(customer_total)
    from (select sum(total_amount) as customer_total
            from orders
            group by customer_id
        ) as avg_table
    )

--Find customers whose total spending is greater than Riya Sharma’s spending.
select c.customer_name,sum (o.total_amount) as total_spent from customers c
join orders o on c.customer_id = o.customer_id
group by c.customer_name
having   sum(o.total_amount) > (
        select sum(o2.total_amount)
        from orders as o2
        Join customers as c2 on o2.customer_id = c2.customer_id
        where c2.customer_name = 'Riya Sharma'
    )

--7.Show difference between each order and previous order of same customer.
select c.customer_name,
    o.order_id,
    o.order_date,
    o.total_amount,
    lag(o.total_amount) over (partition by c.customer_id order by o.order_date) as previous_total,
    o.total_amount 
        - lag(o.total_amount) over (partition by c.customer_id order by o.order_date) as difference
from 
    orders o
join 
    customers c on o.customer_id = c.customer_id
order by 
    c.customer_name, 
    o.order_date;




--8.Show next order date for each customer.

select c.customer_name,o.order_date,
    lead(o.order_date) over (partition by c.customer_id order by o.order_date) as next_order_date
from orders o
join customers c on o.customer_id = c.customer_id
order by 
    c.customer_name, 
    o.order_date;


-- 9. Rank customers within city by total amount.
select c.city,c.customer_name,
    sum(o.total_amount) as total_spent,
    rank() over (partition by c.city order by sum(o.total_amount) desc) as city_rank
from customers c
join orders o on c.customer_id = o.customer_id
group by c.city, c.customer_name
order by c.city, city_rank;


--10.Find biggest drop in amount between 2 consecutive orders (per customer).
