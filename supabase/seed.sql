insert into public.habit_categories (id, name)
values
  ('health', 'Здоровье'),
  ('sport', 'Спорт'),
  ('study', 'Учёба'),
  ('productivity', 'Продуктивность'),
  ('development', 'Развитие')
on conflict (id) do update
set name = excluded.name;