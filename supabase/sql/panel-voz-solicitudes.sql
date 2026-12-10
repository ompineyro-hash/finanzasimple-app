-- Panel del dueño, parte 2 (10/12/2026): uso de la voz por persona y pedidos de baja/arrepentimiento por día.
-- Solo devuelve cantidades y fechas: nunca el texto de la voz ni el comentario de los pedidos.
-- Mismo control de dueño que panel_dueno(): solo los dos mails dueños; cualquier otro recibe "sin_permiso".
-- Ejecutar una vez en Supabase -> SQL Editor. Es seguro volver a ejecutarlo (create or replace).

create or replace function public.panel_voz()
returns table (v_email text, v_hoy integer, v_mes integer, v_dias integer)
language plpgsql
security definer
set search_path to 'public', 'auth'
as $function$
declare
  hoy date := (now() at time zone 'America/Argentina/Buenos_Aires')::date;
begin
  if lower(coalesce(auth.jwt() ->> 'email', '')) not in ('ompineyro@gmail.com', 'edusosa84@gmail.com') then
    raise exception 'sin_permiso' using errcode = '42501';
  end if;
  return query
  select u.email::text,
         coalesce(sum(vu.caracteres) filter (where vu.dia = hoy), 0)::integer,
         coalesce(sum(vu.caracteres), 0)::integer,
         count(*)::integer
  from public.voz_uso vu
  join auth.users u on u.id = vu.user_id
  where vu.dia >= date_trunc('month', hoy)::date
  group by u.email
  order by 3 desc;
end;
$function$;

create or replace function public.panel_solicitudes()
returns table (s_dia date, s_tipo text, s_total integer, s_pendientes integer, s_mails integer)
language plpgsql
security definer
set search_path to 'public', 'auth'
as $function$
begin
  if lower(coalesce(auth.jwt() ->> 'email', '')) not in ('ompineyro@gmail.com', 'edusosa84@gmail.com') then
    raise exception 'sin_permiso' using errcode = '42501';
  end if;
  return query
  select (s.creado_en at time zone 'America/Argentina/Buenos_Aires')::date,
         s.tipo::text,
         count(*)::integer,
         (count(*) filter (where s.estado = 'pendiente'))::integer,
         count(distinct lower(s.email))::integer
  from public.solicitudes s
  where s.creado_en >= now() - interval '30 days'
  group by 1, 2
  order by 1 desc, 2;
end;
$function$;

-- Solo usuarios con sesión pueden llamarlas (y además la propia función exige ser dueño).
revoke all on function public.panel_voz() from public, anon;
revoke all on function public.panel_solicitudes() from public, anon;
grant execute on function public.panel_voz() to authenticated;
grant execute on function public.panel_solicitudes() to authenticated;
