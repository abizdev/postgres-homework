create table if not exists users (
  id bigint generated always as identity primary key,

  first_name varChar(255) not null,
  last_name varChar(255) not null,

  created_at timestamptz not null default now()
);

create table if not exists products (
  id bigint generated always as identity primary key,

  name text not null,
  description text,
  price integer not null check(price >= 0),

  created_at timestamptz not null default now()
);

create table if not exists orders (
  id bigint generated always as identity primary key,

  -- Ревью · Блок 1, №1. Сейчас заказ может существовать без клиента. Где объяснён выбор первичных и внешних ключей?
  user_id bigint references users(id) on delete restrict,
  -- Ревью · Блок 1, №1. В эту строку помещается только один товар. Как представить заказ с несколькими позициями и проверить, что у заказа есть хотя бы одна позиция?
  product_id bigint references products(id) on delete restrict,
  count integer check (count > 0),
  -- Ревью · Блок 1, №1. Количество и цена на момент покупки могут остаться NULL. Обязательные данные позиции сейчас не гарантированы.
  product_price integer check (product_price >= 0),

  created_at timestamptz not null default now()
);

