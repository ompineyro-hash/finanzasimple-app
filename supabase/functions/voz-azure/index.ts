// Edge Function "voz-azure"
//
// Convierte un texto corto en voz con Azure Speech (voces neurales) para que
// "Escuchar mi mes" suene igual en todos los aparatos. La app le manda el texto
// y recibe un audio MP3. Si algo falla (tope, error de Azure), la app usa la voz
// del aparato como respaldo.
//
// Seguridad:
//  - Solo responde a personas con sesion iniciada (se valida el token).
//  - La clave de Azure vive SOLO en los secretos de Supabase (AZURE_SPEECH_KEY y
//    AZURE_SPEECH_REGION). Nunca llega al navegador.
//  - Topes para no pasarse del plan gratis (0,5 millones de caracteres por mes):
//    por pedido, por persona y por dia, y total del mes.
//  - No se guarda ni se registra el texto: solo cuantos caracteres se usaron.
//
// Configuracion en Supabase: "Verify JWT" APAGADO (la funcion valida el token ella misma,
// igual que verificar-pago). Tabla de uso: supabase/sql/voz-uso.sql.

import { createClient } from "jsr:@supabase/supabase-js@2";

const AZURE_KEY = Deno.env.get("AZURE_SPEECH_KEY")!;
const AZURE_REGION = Deno.env.get("AZURE_SPEECH_REGION")!;
const SUPABASE_URL = Deno.env.get("SUPABASE_URL")!;
const SERVICE_ROLE_KEY = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;

const supabase = createClient(SUPABASE_URL, SERVICE_ROLE_KEY);

// Topes (caracteres). El plan gratis de Azure da 500.000 por mes para todos los usuarios juntos.
const MAX_POR_PEDIDO = 800;
const MAX_POR_PERSONA_Y_DIA = 2400; // unas 4-5 escuchas de "Tu mes, contado"
const MAX_TOTAL_DEL_MES = 400000; // margen de seguridad bajo los 500.000

// Voces neurales de Azure (mujer por defecto; "h" = hombre)
const VOCES: Record<string, Record<string, { nombre: string; lang: string }>> = {
  es: { m: { nombre: "es-AR-ElenaNeural", lang: "es-AR" }, h: { nombre: "es-AR-TomasNeural", lang: "es-AR" } },
  pt: { m: { nombre: "pt-BR-FranciscaNeural", lang: "pt-BR" }, h: { nombre: "pt-BR-AntonioNeural", lang: "pt-BR" } },
  en: { m: { nombre: "en-US-JennyNeural", lang: "en-US" }, h: { nombre: "en-US-GuyNeural", lang: "en-US" } },
};

const CORS = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, apikey, content-type, x-client-info",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

function json(cuerpo: unknown, status = 200) {
  return new Response(JSON.stringify(cuerpo), {
    status,
    headers: { ...CORS, "Content-Type": "application/json" },
  });
}

function escaparXml(s: string) {
  return s.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;").replace(/'/g, "&apos;");
}

// Fecha de hoy y primer dia del mes en horario de Argentina (UTC-3), para que el "dia" coincida con el de la persona.
function fechasAR() {
  const ahora = new Date(Date.now() - 3 * 60 * 60 * 1000);
  const hoy = ahora.toISOString().slice(0, 10);
  return { hoy, mes: hoy.slice(0, 8) + "01" };
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: CORS });
  if (req.method !== "POST") return json({ ok: false, motivo: "metodo" }, 405);

  try {
    if (!AZURE_KEY || !AZURE_REGION) return json({ ok: false, motivo: "sin_configurar" }, 503);

    // 1) Quien pide: se valida el token de la sesion.
    const token = (req.headers.get("Authorization") || "").replace(/^Bearer\s+/i, "");
    if (!token) return json({ ok: false, motivo: "sin_sesion" }, 401);
    const { data: dataUsuario, error: errUsuario } = await supabase.auth.getUser(token);
    const usuario = dataUsuario?.user;
    if (errUsuario || !usuario) return json({ ok: false, motivo: "sesion_invalida" }, 401);

    // 2) Que pide.
    const cuerpo = await req.json().catch(() => ({}));
    const texto = String(cuerpo?.texto || "").replace(/\s+/g, " ").trim();
    const idioma = ["es", "pt", "en"].includes(cuerpo?.idioma) ? cuerpo.idioma : "es";
    const genero = cuerpo?.genero === "h" ? "h" : "m";
    if (!texto) return json({ ok: false, motivo: "sin_texto" }, 400);
    if (texto.length > MAX_POR_PEDIDO) return json({ ok: false, motivo: "texto_largo" }, 413);

    // 3) Topes de uso.
    const { hoy, mes } = fechasAR();
    const { data: filaHoy } = await supabase
      .from("voz_uso")
      .select("caracteres")
      .eq("user_id", usuario.id)
      .eq("dia", hoy)
      .maybeSingle();
    const usadoHoy = filaHoy?.caracteres || 0;
    if (usadoHoy + texto.length > MAX_POR_PERSONA_Y_DIA) return json({ ok: false, motivo: "tope_diario" }, 429);

    const { data: filasMes } = await supabase.from("voz_uso").select("caracteres").gte("dia", mes);
    const totalMes = (filasMes || []).reduce((a: number, f: any) => a + (f.caracteres || 0), 0);
    if (totalMes + texto.length > MAX_TOTAL_DEL_MES) return json({ ok: false, motivo: "tope_mensual" }, 429);

    // 4) Se pide el audio a Azure.
    const voz = VOCES[idioma][genero];
    const ssml =
      `<speak version="1.0" xmlns="http://www.w3.org/2001/10/synthesis" xml:lang="${voz.lang}">` +
      `<voice name="${voz.nombre}">${escaparXml(texto)}</voice></speak>`;

    const resp = await fetch(`https://${AZURE_REGION}.tts.speech.microsoft.com/cognitiveservices/v1`, {
      method: "POST",
      headers: {
        "Ocp-Apim-Subscription-Key": AZURE_KEY,
        "Content-Type": "application/ssml+xml",
        "X-Microsoft-OutputFormat": "audio-24khz-48kbitrate-mono-mp3",
        "User-Agent": "ingasto-voz",
      },
      body: ssml,
    });
    if (!resp.ok) {
      console.error("voz-azure: error de Azure", resp.status, (await resp.text()).slice(0, 200));
      return json({ ok: false, motivo: "error_azure", estado: resp.status }, 502);
    }
    const audio = await resp.arrayBuffer();

    // 5) Se anota solo cuantos caracteres se usaron (no el texto).
    const { error: errUso } = await supabase
      .from("voz_uso")
      .upsert({ user_id: usuario.id, dia: hoy, caracteres: usadoHoy + texto.length }, { onConflict: "user_id,dia" });
    if (errUso) console.error("voz-azure: no se pudo anotar el uso", errUso);

    return new Response(audio, {
      status: 200,
      headers: { ...CORS, "Content-Type": "audio/mpeg", "Cache-Control": "private, no-store" },
    });
  } catch (e) {
    console.error("voz-azure: error inesperado", e);
    return json({ ok: false, motivo: "error_inesperado" }, 500);
  }
});
