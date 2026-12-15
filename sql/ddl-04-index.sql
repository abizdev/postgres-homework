select id, user_id, status, created_at, total
from orders
where user_id = $1
order by created_at desc;

select id, user_id, status, created_at, total
from orders
where status = 'pending' and created_at < $1


-- Ревью · Блок 1, №4. Покажи, сможет ли индекс обслужить и фильтр по пользователю, и выдачу заказов от новых к старым. Объяснения выбора индексов в ответе нет.
create index if not exists order_user_id_idx on orders (user_id);
-- Ревью · Блок 1, №4. Объясни, как предложенные индексы обслужат одновременно отбор pending и ограничение по дате.
create index if not exists order_status_idx on orders (status);
-- Ревью · Блок 1, №4. Не показан поиск по внешнему номеру и не задана его уникальность.
create index if not exists order_created_at_idx on orders (created_at);
