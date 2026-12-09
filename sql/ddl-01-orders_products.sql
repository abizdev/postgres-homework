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

  user_id bigint references users(id) on delete restrict,
  product_id bigint references products(id) on delete restrict,
  count integer check (count > 0),
  product_price integer check (product_price >= 0),

  created_at timestamptz not null default now()
);

