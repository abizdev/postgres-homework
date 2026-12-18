select id, user_id, status, created_at, total
from orders
where user_id = $1
order by created_at desc;

select id, user_id, status, created_at, total
from orders
where status = 'pending' and created_at < $1;


create index if not exists order_user_id_idx on orders (user_id);
create index if not exists order_status_idx on orders (status);
create index if not exists order_created_at_idx on orders (created_at);
