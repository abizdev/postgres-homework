create table if not exists users (
  id bigint generated always as identity primary key,

  first_name varChar(255) not null,
  last_name varChar(255) not null,
  email varChar(255) unique not null,
  age integer check(age >= 18),

  created_at timestamptz not null default now()
);
