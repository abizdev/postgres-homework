-- Ревью · Блок 1, №2. Если users уже существует, этот скрипт не добавит ограничения и значение по умолчанию.
create table if not exists users (
  id bigint generated always as identity primary key,

  first_name varChar(255) not null,
  last_name varChar(255) not null,
  -- Ревью · Блок 1, №2. Проверь, можно ли сохранить Anna@example.com и anna@example.com одновременно. Условие требует считать их одним адресом.
  email varChar(255) unique not null,
  age integer check(age >= 18),

  created_at timestamptz not null default now()
);
