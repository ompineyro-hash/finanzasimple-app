-- Panel del dueño, parte 3 (21/12/2026): embudo de usuarios.
-- Devuelve, por persona, SOLO la cantidad de cuentas que tiene (sirve para saber quién terminó el Paso 2 del primer inicio).
-- Nunca devuelve montos, detalles ni categorías.
-- Mismo control de dueño que panel_dueno(): solo los dos mails dueños; cualquier otro recibe "sin_permiso".
-- Ejecutar una vez en Supabase -> SQL Editor. Es seguro volver a ejecutarlo (create or replace).

create or replace function public.panel_embudo()
returns table (e_email text, e_cuentas integer)
language plpgsql
security definer
set search_path to 'public', 'auth'
as $function$
begin
  if lower(coalesce(auth.jwt() ->> 'email', '')) not in ('ompineyro@gmail.com', 'edusosa84@gmail.com') then
    raise exception 'sin_permiso' using errcode = '42501';
  end if;
  return query
  select u.email::text,
         (select count(*) from public.cuentas c where c.user_id = u.id)::integer
  from auth.users u;
end;
$function$;

-- Solo usuarios con sesión pueden llamarla (y además la propia función exige ser dueño).
revoke all on function public.panel_embudo() from public, anon;
grant execute on function public.panel_embudo() to authenticated;
