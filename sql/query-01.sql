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