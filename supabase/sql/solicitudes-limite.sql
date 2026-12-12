-- Freno a pedidos falsos de Baja/Arrepentimiento (solicitud.html no pide login).
-- ESTADO: ya corrido en Supabase el 12/12/2026 (Success. No rows returned).
-- Límites: 3 pedidos por mail por día, 10 por hora en total, 40 por día en total
-- (el plan gratis de Resend manda 100 mails por día: así un ataque no lo agota).
-- Corre con permisos del dueño (security definer) porque "anon" solo puede insertar, no leer.
create or replace function public.limitar_solicitudes()
returns trigger
language plpgsql
security definer
set search_path to 'public'
as $function$
begin
  if (select count(*) from public.solicitudes
       where lower(email) = lower(new.email) and creado_en > now() - interval '1 day') >= 3 then
    raise exception 'demasiados_pedidos';
  end if;
  if (select count(*) from public.solicitudes where creado_en > now() - interval '1 hour') >= 10 then
    raise exception 'demasiados_pedidos';
  end if;
  if (select count(*) from public.solicitudes where creado_en > now() - interval '1 day') >= 40 then
    raise exception 'demasiados_pedidos';
  end if;
  return new;
end;
$function$;

drop trigger if exists limitar_solicitudes on public.solicitudes;
create trigger limitar_solicitudes
  before insert on public.solicitudes
  for each row execute function public.limitar_solicitudes();
