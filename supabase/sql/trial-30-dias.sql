-- Prueba gratis de 30 días (antes 25). Decidido por Marcelo y Edu el 22/12/2026.
-- Debe coincidir con DIAS_DE_PRUEBA en js/app.js y panel.html.
-- La fecha de reinicio no cambia (15/12/2026): las pruebas actuales pasan de vencer el 9/1/2027 a vencer el 14/1/2027.
-- Ejecutar una vez en Supabase -> SQL Editor. Es seguro volver a ejecutarlo (create or replace).
CREATE OR REPLACE FUNCTION public.trial_vigente()
RETURNS boolean
LANGUAGE sql
STABLE SECURITY DEFINER
SET search_path TO 'public'
AS $function$
select
coalesce((select plan_activo and (plan_vence is null or plan_vence > now()) from profiles where id = auth.uid()), false)
or coalesce((select now() - greatest(created_at, timestamptz '2026-12-15 03:00:00+00') <= interval '30 days' from auth.users where id = auth.uid()), true);
$function$;
