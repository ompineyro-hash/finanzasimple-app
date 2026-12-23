-- Acceso libre (23/12/2026): cuentas del equipo que nunca se bloquean y tienen todo lo pago.
-- Lo prenden y apagan los dos dueños desde panel.html. Los usuarios NO pueden editar esta columna
-- (en profiles solo se puede actualizar moneda, idioma y moneda_base; ver profiles-permisos.sql).
-- Un cobro de Mercado Pago no la toca (a diferencia de plan_vence, que se pisa en cada pago).
-- Ejecutar una vez en Supabase -> SQL Editor. Es seguro volver a ejecutarlo.

alter table public.profiles add column if not exists acceso_libre boolean not null default false;

-- Por las dudas: nadie con sesión puede escribirla directamente.
revoke update (acceso_libre) on public.profiles from authenticated, anon;

-- La función que decide si se puede guardar ahora también acepta el acceso libre.
CREATE OR REPLACE FUNCTION public.trial_vigente()
RETURNS boolean
LANGUAGE sql
STABLE SECURITY DEFINER
SET search_path TO 'public'
AS $function$
select
coalesce((select acceso_libre from profiles where id = auth.uid()), false)
or coalesce((select plan_activo and (plan_vence is null or plan_vence > now()) from profiles where id = auth.uid()), false)
or coalesce((select now() - greatest(created_at, timestamptz '2026-12-15 03:00:00+00') <= interval '30 days' from auth.users where id = auth.uid()), true);
$function$;

-- Lista de cuentas con acceso libre (solo mails). Solo los dos dueños.
create or replace function public.panel_acceso_libre_lista()
returns table (a_email text)
language plpgsql
security definer
set search_path to 'public', 'auth'
as $function$
begin
  if lower(coalesce(auth.jwt() ->> 'email', '')) not in ('ompineyro@gmail.com', 'edusosa84@gmail.com') then
    raise exception 'sin_permiso' using errcode = '42501';
  end if;
  return query
  select u.email::text from auth.users u
  join public.profiles p on p.id = u.id
  where p.acceso_libre order by u.email;
end;
$function$;

-- Prende o apaga el acceso libre de un mail. Devuelve true si encontró la cuenta.
create or replace function public.panel_acceso_libre(p_email text, p_valor boolean)
returns boolean
language plpgsql
security definer
set search_path to 'public', 'auth'
as $function$
declare n integer;
begin
  if lower(coalesce(auth.jwt() ->> 'email', '')) not in ('ompineyro@gmail.com', 'edusosa84@gmail.com') then
    raise exception 'sin_permiso' using errcode = '42501';
  end if;
  update public.profiles p set acceso_libre = p_valor
  where p.id = (select u.id from auth.users u where lower(u.email) = lower(trim(p_email)) limit 1);
  get diagnostics n = row_count;
  return n > 0;
end;
$function$;

revoke all on function public.panel_acceso_libre_lista() from public, anon;
revoke all on function public.panel_acceso_libre(text, boolean) from public, anon;
grant execute on function public.panel_acceso_libre_lista() to authenticated;
grant execute on function public.panel_acceso_libre(text, boolean) to authenticated;

-- Para verificar: select email, acceso_libre from auth.users u join profiles p on p.id=u.id where acceso_libre;
