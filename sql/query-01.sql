-- task 1
select u.name as user_name,
       count(o.id) as order_count
from users as u
left join orders as o on o.user_id = u.id
group by u.name;

-- 2. Выведи пользователей, у которых нет ни одного заказа.
select u.id, u.name, u.email, u.created_at
from users as u
left join orders as o on u.id = o.user_id
where o.id is null;

-- 3. Для каждого пользователя посчитай сумму только завершённых заказов. Пользователи без завершённых заказов должны остаться в результате с суммой `0`.
select
    u.name as user_name,
    coalesce(sum(
    case
        when o.status = 'completed' then o.total
        else 0
    end), 0) as orders_total
from users as u
left join orders as o on o.user_id = u.id
group by u.id, u.name
order by u.id;


-- 4. Выведи категории товаров и количество проданных единиц по каждой категории. Учитывай только завершённые заказы.
select
    p.category as product_category,
    sum(oi.quantity) as units_sold
from products as p
join order_items as oi on oi.product_id = p.id
join orders as o on o.id = oi.order_id
where o.status = 'completed'
group by p.category;

-- 5. Найди пользователей, у которых больше одного заказа.
select
    u.name as user_name,
    count(o.id) as total_orders
from users as u
join orders as o on o.user_id = u.id
group by u.id, u.name
having count(o.id) > 1;

-- 6. Для каждого заказа выведи его фактическую стоимость по позициям: `quantity * unit_price`. Не используй `orders.total`.
select
    oi.order_id,
    sum(oi.quantity * oi.unit_price) as total
from order_items as oi
group by oi.order_id;

-- 7. Найди товары, которые ни разу не встречались в позициях завершённых заказов.
select p.name as product_name
from products as p
where not exists(
    select
    from order_items as oi
    join orders as o on oi.order_id = o.id
    where oi.product_id = p.id and o.status = 'completed'
);

-- 8. Выведи последний заказ каждого пользователя. Если даты совпали, выбери заказ с большим `id`.
select
    o.user_id,
    max(o.id) as order_id,
    max(o.created_at) as order_created_at
from orders as o
group by o.user_id
order by o.user_id;

-- 9. Найди второй по величине завершённый заказ. Если несколько заказов имеют такую сумму, верни их все.
with ranked_orders as (
    select
        *,
        dense_rank() over(order by o.total desc) as order_rank
    from orders as o
    where o.status = 'completed'
)

select *
from ranked_orders
where order_rank = 2;

-- 10. Выведи топ-2 пользователей по сумме завершённых заказов. При равенстве суммы верни всех пользователей на граничном месте.
with user_totals as (
    select u.id, u.name,
           sum(o.total) as completed_total
    from users as u
             join orders as o on o.user_id = u.id
    where o.status = 'completed'
    group by u.id, u.name
),
     ranked_users as (
         select ut.*,
                rank() over (order by ut.completed_total desc) as rnk
         from user_totals as ut
     )
select id, name, completed_total, rnk
from ranked_users
where rnk <= 2
order by rnk, id;

-- 11. Для каждого пользователя выведи дату первого завершённого заказа и дату последнего завершённого заказа.
select
    o.user_id,
    u.name,
    min(o.created_at) as first_order_date,
    max(o.created_at) as last_order_date
from orders as o
left join users as u on u.id = o.user_id
where o.status = 'completed'
group by o.user_id, u.name
order by o.user_id