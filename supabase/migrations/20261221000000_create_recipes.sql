-- Tabla de recetas. Cada usuario solo puede ver y modificar las suyas
-- (Row Level Security). Ejecútalo en Supabase: SQL Editor → pegar → Run,
-- o con la CLI: supabase db push.

create table public.recipes (
  id            uuid primary key default gen_random_uuid(),
  user_id       uuid not null default auth.uid()
                  references auth.users (id) on delete cascade,
  title         text not null check (length(trim(title)) > 0),
  description   text,
  ingredients   text[] not null default '{}',
  steps         text[] not null default '{}',
  servings      integer check (servings > 0),
  total_minutes integer check (total_minutes >= 0),
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);

create index recipes_user_id_created_at_idx
  on public.recipes (user_id, created_at desc);

-- updated_at se actualiza solo en cada modificación.
create function public.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create trigger recipes_set_updated_at
  before update on public.recipes
  for each row execute function public.set_updated_at();

-- Seguridad: sin estas políticas, cualquiera con la clave pública podría
-- leer todas las recetas.
alter table public.recipes enable row level security;

create policy "Ver mis recetas" on public.recipes
  for select to authenticated
  using ((select auth.uid()) = user_id);

create policy "Crear mis recetas" on public.recipes
  for insert to authenticated
  with check ((select auth.uid()) = user_id);

create policy "Editar mis recetas" on public.recipes
  for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy "Borrar mis recetas" on public.recipes
  for delete to authenticated
  using ((select auth.uid()) = user_id);

-- Permiso para usar la tabla desde la API: Supabase ya no lo da por defecto a
-- las tablas nuevas. Qué filas ve cada usuario lo deciden las políticas.
grant select, insert, update, delete on public.recipes to authenticated;
