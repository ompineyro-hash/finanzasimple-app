-- PREPARADO, NO EJECUTADO. Prórroga de la prueba gratis moviendo la fecha de reinicio.
-- Propuesta: REINICIO_PRUEBA pasa de 15/12/2026 a 07/01/2027 (3 de la madrugada, hora Argentina).
-- Efecto: las pruebas actuales (que vencen el 14/1/2027) pasan a vencer el 6/2/2027. Quien se registre después del 7/1 no cambia.
-- Los textos siguen diciendo "30 días" y siguen siendo ciertos.
--
-- IMPORTANTE: la fecha hay que cambiarla en los 3 lugares a la vez, o la app y Supabase no coinciden:
--   1) esta función en Supabase (SQL Editor)
--   2) js/app.js  -> const REINICIO_PRUEBA = new Date("2027-01-07T03:00:00Z").getTime();   (y subir sw.js)
--   3) panel.html -> var REINICIO_PRUEBA = new Date("2027-01-07T03:00:00Z").getTime();     (no hace falta subir sw.js)
-- Orden para publicar: (a) correr este SQL (solo alarga, no quita nada a nadie); (b) recién ahí commit + push de la app.
-- Mantiene el acceso libre del equipo (acceso-libre.sql). Es seguro volver a ejecutarlo.
CREATE OR REPLACE FUNCTION public.trial_vigente()
RETURNS boolean
LANGUAGE sql
STABLE SECURITY DEFINER
SET search_path TO 'public'
AS $function$
select
coalesce((select acceso_libre from profiles where id = auth.uid()), false)
or coalesce((select plan_activo and (plan_vence is null or plan_vence > now()) from profiles where id = auth.uid()), false)
or coalesce((select now() - greatest(created_at, timestamptz '2027-01-07 03:00:00+00') <= interval '30 days' from auth.users where id = auth.uid()), true);
$function$;
