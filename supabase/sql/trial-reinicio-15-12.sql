-- ESTADO: ya corrido en Supabase el 10/12/2026 (Success. No rows returned).
-- Reinicio de la prueba: todos los que se registraron antes del 15/12/2026 03:00 (UTC) cuentan 25 días desde esa fecha
-- (vencen el 9/1/2027). Antes la fecha era 2026-11-18. Debe coincidir con REINICIO_PRUEBA en js/app.js y panel.html.
CREATE OR REPLACE FUNCTION public.trial_vigente()
RETURNS boolean
LANGUAGE sql
STABLE SECURITY DEFINER
SET search_path TO 'public'
AS $function$
select
coalesce((select plan_activo and (plan_vence is null or plan_vence > now()) from profiles where id = auth.uid()), false)
or coalesce((select now() - greatest(created_at, timestamptz '2026-12-15 03:00:00+00') <= interval '25 days' from auth.users where id = auth.uid()), true);
$function$;
