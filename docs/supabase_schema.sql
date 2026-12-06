-- ============================================================
-- Plusidea: esquema de la base de datos (Supabase / PostgreSQL)
-- ============================================================
-- Tablas:
--   empresas    (maestra)       empresas que contratan al creador
--   locaciones  (maestra)       lugares de grabación
--   proyectos   (transaccional) grabaciones; se relaciona con ambas
--
-- Seguridad:
--   Cada fila pertenece a un usuario (user_id). El servidor lo llena solo
--   con auth.uid(), así que la app nunca lo envía. La seguridad por fila
--   (RLS) hace que cada usuario vea y modifique únicamente lo suyo.
--   El acceso anónimo está bloqueado.
-- ============================================================

create table public.empresas (
  id bigint generated always as identity primary key,
  user_id uuid not null default auth.uid()
    references auth.users(id) on delete cascade,
  nombre text not null check (length(trim(nombre)) > 0)
);

create table public.locaciones (
  id bigint generated always as identity primary key,
  user_id uuid not null default auth.uid()
    references auth.users(id) on delete cascade,
  nombre text not null check (length(trim(nombre)) > 0),
  direccion text not null default ''
);

create table public.proyectos (
  id bigint generated always as identity primary key,
  user_id uuid not null default auth.uid()
    references auth.users(id) on delete cascade,
  titulo text not null check (length(trim(titulo)) > 0),
  tipo_contenido text not null
    check (tipo_contenido in ('REEL','VIDEO_LARGO','FOTO_POST','HISTORIA','UNBOXING')),
  empresa_id bigint not null references public.empresas(id) on delete restrict,
  locacion_id bigint not null references public.locaciones(id) on delete restrict,
  guion text not null default '',
  materiales text not null default '',
  tiempo_estimado text not null default '',
  outfit text not null default '',
  -- La app exige pago > 0 (regla en el caso de uso CrearProyecto).
  -- La base de datos solo exige >= 0.
  pago_acordado numeric(10,2) not null default 0 check (pago_acordado >= 0),
  enlace_inspiracion text not null default '',
  fecha_grabacion date not null,
  -- minutos desde las 00:00 (por ejemplo 600 = 10:00)
  hora_inicio int not null check (hora_inicio between 0 and 1439)
);

-- Índices de las claves foráneas y del dueño
create index on public.empresas (user_id);
create index on public.locaciones (user_id);
create index on public.proyectos (user_id);
create index on public.proyectos (empresa_id);
create index on public.proyectos (locacion_id);

-- Seguridad por fila: cada usuario solo accede a sus propios datos
alter table public.empresas   enable row level security;
alter table public.locaciones enable row level security;
alter table public.proyectos  enable row level security;

create policy "empresas_propias" on public.empresas
  for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy "locaciones_propias" on public.locaciones
  for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy "proyectos_propios" on public.proyectos
  for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

-- Permisos: solo usuarios con sesión iniciada
revoke all on public.empresas, public.locaciones, public.proyectos from anon;
grant select, insert, update, delete
  on public.empresas, public.locaciones, public.proyectos to authenticated;
grant usage, select on all sequences in schema public to authenticated;