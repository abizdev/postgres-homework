-- task 1
select u.name as user_name,
       count(o.id) as order_count
from users as u
left join orders as o on o.user_id = u.id
-- Ревью · Блок 2, №1. Два пользователя с одинаковым именем попадут в одну группу, и их заказы будут посчитаны вместе.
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
-- Ревью · Блок 2, №6. Схема допускает заказ без позиций. Такой заказ пропадёт из результата, хотя условие просит вывести каждый заказ.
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
    -- Ревью · Блок 2, №8. Максимальный id и максимальная дата могут принадлежать разным заказам. Проверь случай, когда у более старого заказа id больше.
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
-- Ревью · Блок 2, №11. Вера отсутствует в результате. По условию нужна строка для каждого пользователя.
from orders as o
left join users as u on u.id = o.user_id
where o.status = 'completed'
group by o.user_id, u.name
order by o.user_id;

-- 12. Посчитай число заказов каждого статуса по дням. Включи только дни, в которые есть заказы.
select
    o.status as order_status,
    o.created_at::date as order_date,
    count(o.status) as status_count
from orders as o
group by o.status, o.created_at::date
order by order_date;

-- 13. Выведи пользователей, у которых есть завершённый заказ, но нет ни одного отменённого.
select
    u.id as user_id,
    u.name as user_name
from users as u
where exists (
    select 1
    from orders as o
    -- Ревью · Блок 2, №13. Пользователь с единственным заказом в статусе pending попадёт в результат, хотя завершённых заказов у него нет.
    where o.user_id = u.id and o.status in ('completed', 'pending')
) and not exists (
    select 1
    from orders as o
    where o.user_id = u.id and o.status = 'cancelled'
)
order by u.id;

-- 14. Найди заказы, в которых сумма позиций не совпадает с `orders.total`.
with item_total as (
    select
        oi.order_id,
        sum(oi.quantity * oi.unit_price) as items_total
    from order_items as oi
    group by oi.order_id
    order by oi.order_id
)
select
    o.id as order_id,
    o.total,
    it.items_total
from orders as o
left join item_total as it on it.order_id = o.id
-- Ревью · Блок 2, №14. Заказ без позиций с ненулевой суммой не будет отмечен как расхождение. Проверь, чему равно условие сравнения при NULL.
where o.total != it.items_total
order by o.id;

-- 15. Для каждого пользователя посчитай накопительную сумму завершённых заказов по дате создания.
select
    o.user_id,
    o.id          as order_id,
    o.created_at,
    o.total,
    sum(o.total) over (
        partition by o.user_id
        order by o.created_at, o.id
        rows between unbounded preceding and current row
        )             as running_total
from orders as o
where o.status = 'completed'
order by o.user_id, o.created_at, o.id;

-- 16. Выведи по одному самому дорогому товару в каждой категории. При равенстве цены верни все такие товары.
with ranked_products as (
    select
        p.id,
        p.name,
        p.category,
        rank() over (partition by p.category order by p.price desc) as category_most_expencive
    from products as p
)
select *
from ranked_products as rp
where rp.category_most_expencive = 1
order by rp.category;

-- 17. Найди пользователей, у которых сумма завершённых заказов выше средней суммы завершённых заказов по всем пользователям.
with user_totals as (
    select
        o.user_id,
        sum(o.total) as user_total
    from orders as o
    -- Ревью · Блок 2, №17. Среднее берётся только по пользователям с завершёнными заказами. Вера должна учитываться в среднем по всем пользователям.
    where o.status = 'completed'
    group by o.user_id

),
with_avarage as (
    select
        ut.user_id,
        ut.user_total,
        avg(ut.user_total) over () as avg_user_total
    from user_totals as ut
)
select
    wa.user_id,
    wa.user_total,
    wa.avg_user_total
from with_avarage as wa
where wa.user_total > wa.avg_user_total
order by wa.user_id;

-- 18. Для каждого заказа выведи количество уникальных товаров и общее количество единиц товара.
with unique_items as (
    select
        oi.order_id,
        count(distinct oi.product_id) as unique_products,
        sum(oi.quantity) as total_quantity
    -- Ревью · Блок 2, №18. Заказ без позиций пропадёт из результата, хотя условие просит вывести каждый заказ.
    from order_items as oi
    group by oi.order_id
    order by oi.order_id
)
select
    ui.order_id,
    ui.unique_products,
    ui.total_quantity
from unique_items as ui
order by ui.order_id;

-- 19. Выведи пользователей, которые покупали товары как минимум из двух разных категорий в завершённых заказах.
with categories_count as (
    select
        o.user_id,
        u.name as user_name,
        count(distinct  p.category) as user_categories
    from order_items as oi
             join products as p on p.id = oi.product_id
             join orders as o on o.id = oi.order_id
             join users as u on u.id = o.user_id
    where o.status = 'completed'
    group by o.user_id, u.name
)
select *
from categories_count as cc
where cc.user_categories >= 2;

-- 20. Покажи список пользователей с числом завершённых заказов за февраль 2025 года. Пользователей без заказов в этом месяце тоже включи.
select
    u.id as user_id,
    u.name as user_name,
    count(o.id) as completed_orders
from users as u
left join orders as o
    on u.id = o.user_id
    and o.status = 'completed'
    and o.created_at >= date '2025-02-01'
    and o.created_at <  date '2025-03-01'
group by u.id, u.name