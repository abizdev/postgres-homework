create table if not exists students (
  id bigint generated always as identity primary key,

  first_name varChar(255) not null,
  last_name varChar(255) not null,
  email varChar(255) unique not null,

  created_at timestamptz not null default now()
);

create table if not exists courses (
  id bigint generated always as identity primary key,

  title text not null,
  description text,


  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists student_courses (
  course_id bigint not null references courses(id) on delete restrict,
  student_id bigint not null references students(id) on delete restrict,
  enrolled_at timestamptz not null default now(),

  primary key (course_id, student_id)
);