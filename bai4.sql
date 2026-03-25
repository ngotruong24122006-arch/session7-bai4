CREATE TABLE customer (
    customer_id SERIAL PRIMARY KEY,
    full_name VARCHAR(100),
    region VARCHAR(50)
);

CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    customer_id INT REFERENCES customer(customer_id),
    total_amount DECIMAL(10,2),
    order_date DATE,
    status VARCHAR(20)
);

CREATE TABLE product (
    product_id SERIAL PRIMARY KEY,
    name VARCHAR(100),
    price DECIMAL(10,2),
    category VARCHAR(50)
);

CREATE TABLE order_detail (
    order_id INT REFERENCES orders(order_id),
    product_id INT REFERENCES product(product_id),
    quantity INT
);

create view v_revenue_by_region as
select 
    c.region,
    sum(o.total_amount) as total_revenue
from customer c
join orders o on c.customer_id = o.customer_id
group by c.region;

select *
from v_revenue_by_region
order by total_revenue desc
limit 3;

create view v_order_detail_updatable as
select 
    order_id,
    customer_id,
    total_amount,
    order_date,
    status
from orders
where status in ('pending', 'processing')
with check option;

update v_order_detail_updatable
set status = 'processing'
where order_id = 1;

update v_order_detail_updatable
set status = 'cancelled'
where order_id = 1;

create view v_revenue_above_avg as
select *
from v_revenue_by_region
where total_revenue > (
    select avg(total_revenue)
    from v_revenue_by_region
);