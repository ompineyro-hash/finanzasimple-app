-- Uso de la voz de Azure (Edge Function "voz-azure"): cuantos caracteres uso cada persona por dia.
-- Sirve para los topes (por persona y por dia, y total del mes) y para no pasarse del plan gratis.
-- No guarda ningun texto, solo cantidades.
-- Ejecutar una vez en Supabase -> SQL Editor.
create table if not exists public.voz_uso (
  user_id uuid not null references auth.users(id) on delete cascade,
  dia date not null,
  caracteres integer not null default 0 check (caracteres >= 0),
  primary key (user_id, dia)
);

-- Solo la funcion (service_role) la usa. Con RLS activado y sin reglas, ningun usuario puede leerla ni cambiarla desde la app.
alter table public.voz_uso enable row level security;

-- OJO: en este proyecto las tablas nuevas NO reciben permisos solas.
grant select, insert, update on public.voz_uso to service_role;
