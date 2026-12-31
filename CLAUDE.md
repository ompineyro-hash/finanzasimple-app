# Ingasto — guía para trabajar en este repositorio

Este archivo lo lee Claude al empezar cada sesión. Si lo cambiás, que quede claro y corto.

## Qué es
Ingasto (ingasto.com) es una app web instalable (PWA) de finanzas personales: movimientos, cuentas, categorías, pendientes ("Situación"), análisis y carga por voz. Cuesta $4.000 ARS por mes (Mercado Pago) y tiene 30 días de prueba (cambiado a 30 el 22/12/2026: app, panel, venta, Términos y `trial_vigente()` en Supabase; antes 25). Edu lidera la app y toma las decisiones. Marcelo es el dueño de las cuentas (a su nombre), participa y puede ver y opinar cuando quiera.

## Cómo está armada
- Sitio estático: HTML, CSS y JavaScript sin framework. Se publica con GitHub Pages desde la rama `main` (dominio en `CNAME`).
- Base de datos, usuarios y funciones: Supabase (Postgres con RLS, Auth, Edge Functions). Plan gratuito.
- Archivos que SÍ se usan: `index.html`, `css/styles.css`, `css/pendientes.css`, `js/supabaseClient.js`, `js/auth.js`, `js/data.js`, `js/app.js`, `js/importar.js`, `sw.js`, `manifest.json`. Páginas aparte: `antesala.html` (entrada/login), `panel.html`, `terminos.html`, `privacidad.html`.
- Textos en tres idiomas (es, pt, en): objeto `TRADUCCIONES` en `js/app.js`, usando `t("clave")`. Todo texto nuevo va en los tres.
- Edge Function en el repo: `supabase/functions/verificar-pago`. `supabase/functions/mp-webhook` (activa planes al recibir el aviso de Mercado Pago) ya está en el repo (17/11, sin claves; las lee con `Deno.env.get`). Mejora futura: verificar la firma del aviso.

## Datos importantes
- Tablas principales: `movimientos`, `cuentas`, `categorias`, `monedas`, `profiles`.
- Monedas: cada movimiento se guarda en la moneda de su cuenta, con la cotización del día (`cotizacion` = cuántas unidades de la moneda base vale 1 de la moneda extranjera). Los totales usan `montoBase(m)`. La moneda base está en `profiles.moneda_base`.
- Pagos pendientes: `estado` pendiente/pagado y `fecha_pago`. Cuotas = un movimiento pendiente por mes.

## Cómo se publica (importante)
1. Probar antes: abrir la página en local y revisar en pantalla de celular.
2. Subir el número de versión en `sw.js` (`CACHE_NAME = "finanzasimple-vNN"`) en CADA cambio de la app. Si no, los celulares siguen viendo la versión vieja.
3. Commit con un mensaje claro de qué cambió y por qué, y push a `main`.
4. GitHub Pages tarda 1–2 minutos. Para ver lo nuevo hay que cerrar la app del todo y abrirla otra vez (a veces dos veces).

## Reglas de trabajo (las definió Marcelo, y Edu puede ajustarlas)
- Un paso por vez. Explicar en español, simple, nombrando las pestañas y pantallas por su nombre.
- Investigar a fondo, contrastar con fuentes confiables, no inventar. Si no se sabe algo, decirlo.
- Cuestionar y marcar riesgos; no adular ni dar la razón sin más.
- No publicar ningún cambio de la app sin un "sí" explícito de Edu (quien lidera). Mostrar capturas antes. Marcelo no tiene que aprobar cada cambio.
- Cambios de precio, plan, textos legales o titularidad de cuentas: avisarle a Marcelo, que sigue siendo el dueño.
- NUNCA pedir ni aceptar contraseñas, claves, tokens o códigos por el chat. Cada uno entra con su propia cuenta.
- En el DNS de Namecheap no borrar ni cambiar registros; no tocar "Change Ownership" ni "Transfer Out".

## Para no pisarse entre dos personas
1. Publica una sola persona a la vez. Avisar antes de empezar.
2. Antes de trabajar: traer lo último (`git pull`).
3. Cada commit con una nota clara de qué cambió; no mezclar temas.

## Estado (nov 2026)
Hecho y publicado: movimientos, cuentas, categorías (con ícono por nombre), pendientes/Situación, "Tengo" (saldos + Ajustar), transferencias entre cuentas, gastos e ingresos fijos, presupuesto, análisis, voz, foto de comprobante, importar Excel/CSV (incluye Mercado Pago, solo moneda base), clasificar varios, cotización sugerida del dólar (Banco Nación, venta), bienvenida de 5 pantallas, textos legales (Privacidad y Términos).
- Cobro: Mercado Pago, suscripción mensual. Probado con renovación automática real (el panel muestra "Pago activo hasta…"). El usuario no debe avisar que pagó.
- Contacto de soporte: solo ingastosoporte@gmail.com. NO poner WhatsApp personal de nadie en la app (el WhatsApp de ayuda queda para cuando haya un número propio).
- Botón de Baja y Botón de Arrepentimiento (Disp. 954/2025): página `solicitud.html` (sin login), links en antesala (arriba y pie), pantalla de entrada, prueba vencida y tarjetas en Ajustes. Los pedidos se guardan en la tabla `solicitudes` (solo se pueden cargar, no leer desde la app; se ven en Supabase → Table Editor). SQL en `supabase/sql/solicitudes.sql`. Hay que atender cada pedido dentro de las 24 hs: cancelar la suscripción en Mercado Pago, devolver la plata si es arrepentimiento, y responder por mail con el código. Arrepentimiento: una sola vez, 10 días corridos desde el primer pago. Baja: sin devolución, sigue usando hasta fin del mes pago.
- Aviso por mail de cada pedido: Database Webhook `aviso_solicitud` (INSERT en `solicitudes`) → Edge Function `aviso-solicitud` → Resend (cuenta de ingastosoporte@gmail.com, plan gratis, solo puede mandar a esa dirección) → mail a ingastosoporte@gmail.com. Secreto `RESEND_API_KEY` en Supabase. Probado y funcionando (13/11/2026).
- OJO: en este proyecto las tablas nuevas NO reciben permisos solas: hay que hacer `grant` para anon/authenticated/service_role.
- OJO: "Eliminar mi cuenta" NO cancela la suscripción en Mercado Pago (aclarado en Términos).
- `panel.html`: panel del dueño (usuarios, estado de plan). Solo cantidades y fechas, nunca el contenido de los movimientos.
- Videos tutoriales: 5 videos en es/pt/en en un artifact "Videos de Ingasto" de Claude (compartido con Edu). Faltan: primeros pasos, voz, Tengo, transferir, fijos, Situación, importar, clasificar varios.
- Seguridad: Supabase y GitHub con verificación en dos pasos (Marcelo y Edu, hecho 17/11). No prometer en la app que "nadie puede ver los datos": se guardan en Supabase y quien administra podría verlos.

## Captcha (17/11/2026)
- Cloudflare Turnstile en registro, ingreso, reenvío de confirmación y recuperar clave (`js/auth.js`, Site Key pública en `TURNSTILE_SITE_KEY`; la Secret Key solo está en Supabase → Authentication → Attack Protection). Si falla, el cartel rojo muestra un código entre paréntesis (diagnóstico). La cajita flota (`position:fixed`) para no mover el botón Entrar. Si hay que apagarlo: desactivarlo en Supabase (la app sigue andando sin token).

## Seguridad (auditoría 17/11/2026)
- Revisado en Supabase: las 9 tablas tienen RLS y reglas `auth.uid() = user_id` (o `= id`); escrituras exigen `trial_vigente()`. `solicitudes` solo permite cargar.
- Arreglado: en `profiles` los usuarios podían editar `plan_activo`/`plan_vence`. Ahora solo `moneda`, `idioma`, `moneda_base` (SQL en `supabase/sql/profiles-permisos.sql`). Si se agrega una columna editable por el usuario a `profiles`, hay que darle `grant update (columna)`.
- Usuarios "Waiting for verification" (ej. amy_drees@rezult.org, defne_vandervelden12@bocah.team): registros sin confirmar mail, no pudieron entrar. Parecen bots. Se ven en Supabase → Authentication → Users. (Borradas el 17/11/2026.)
- Rate limits de Auth revisados: se dejaron como están (muchos usuarios comparten IP de celular; bajarlos puede bloquear gente real). Mails: 30/h.
- **ANTES DE HACER PUBLICIDAD (pendiente de Edu):** (1) captcha: ya activo (17/11); falta confirmar que ande bien en varios celulares; (2) Storage revisado 18/11: depósito `comprobantes` no público, reglas ver/subir/cambiar/borrar solo para `authenticated` y por carpeta = `auth.uid()`; límite por foto HECHO (el depósito tiene tope de 2 MB y solo imágenes); (3) freno a pedidos falsos en `solicitud.html`: HECHO 12/12 con un trigger en la base (`limitar_solicitudes`: 3 por mail por día, 10 por hora y 40 por día en total; SQL en `supabase/sql/solicitudes-limite.sql`); (4) cuentas falsas: borradas 17/11.

## Pendientes (orden sugerido, unificado 14/11/2026)
Regla de diseño para todo: el público es mayormente de 55-60 años o más → letra grande (mínimo 16px en textos importantes), siempre palabra además del ícono, buen contraste (también en modo oscuro), botones grandes. Mantener la bandera 🇦🇷 en el selector de idioma.

A. Para salir al mercado (lo más urgente)
1. Probar el primer pago de alguien que nunca pagó (la renovación ya anda).
2. Delegación de Gmail de ingastosoporte: concedida a ompineyro@gmail.com (aceptada) y a edusosa84@gmail.com (aceptada por Edu, confirmado 20/11). Se usa desde la compu. Falta decidir el acceso de Edu a Mercado Pago para atender bajas y devoluciones.
   Fotos de comprobantes: Edu definió guardarlas 90 días (20/11). Falta implementar el borrado automático y actualizar Privacidad y Términos (avisar a Marcelo).
3. (Hecho 15/11) Filas de prueba borradas de `solicitudes`.
4. Nombre/razón social y CUIT en Términos y Privacidad (consultar contador). Revisión de abogado: OK según Edu (18/11); después se agregaron puntos a los Términos (quedaron completos) y el 18/11 se cambió 15→25 días de prueba. Si se agregan cosas importantes, revisar de nuevo.
5. (Hecho 17/11) Edu: verificación en dos pasos en Supabase y GitHub; `mp-webhook` copiado al repo.

B. Mejoras visuales (vienen del rediseño de Edu, aplicando la regla de diseño)
6. Retoques rápidos en Movimientos: resultado del mes grande con barrita "Gastaste el X%", movimientos agrupados por día (Hoy / Ayer / fecha), montos sin ",00", mejor contraste de "Gastos". Mantener la palabra "Buscar".
7. Modo oscuro: automático según el celular + opción Claro/Oscuro/Automático en Ajustes. Pasar los ~70 colores sueltos de css a variables.
8. Cambio Gasto/Ingreso más claro (dos botones grandes de colores distintos), le costó a Marcelo.
9. Carga rápida: monto primero, cuenta y fecha ya elegidas, categorías más usadas como botones.
10. Íconos de la barra inferior: si se cambian, gruesos y con nombre legible.

C. Más adelante
11. Movimientos con fecha de pago futura (tarjeta que se paga el mes siguiente).
12. Grupo familiar; aviso automático al dueño cuando entra un pago; videos que faltan; WhatsApp con número propio.
13. Verificación en dos pasos para usuarios; cifrado de datos con clave del usuario.
14. Ideas que cuestan plata o mucho trabajo: leer tickets automáticamente (OCR), bloqueo con huella, avisos tipo "gastás 18% más que el mes pasado".
No: conexión con bancos.
## Rediseño (publicado 15/11/2026, sw.js v74)
- El rediseño de Edu ya está en la app normal (`css/tema.css` nuevo; la carpeta `prueba/` se borró). Incluye modo oscuro (Ajustes → Modo oscuro), Movimientos nuevo, carga rápida con teclado propio (teclado y Guardar fijos abajo), Compras en cuotas, gráficos animados.
- Los videos tutoriales grabados antes del rediseño muestran la pantalla vieja de Nuevo movimiento: rehacer los que la muestran.
- Escanear QR de factura (publicado 16/11, sw.js v79): en Agregar → Gasto, botón "Escanear QR". Lector nativo del navegador (BarcodeDetector) y jsQR de respaldo (se baja de jsdelivr al usarlo, no probado en iPhone). Botón "Sacar foto del QR" (el que mejor anda en Android; la cámara en vivo a veces no lee). Lee importe, fecha y número de factura del QR de ARCA/AFIP (`?p=` en base64; ojo con el "+": no usar URLSearchParams). Si no hay QR, carga manual. Avisa si la factura ya está cargada. La línea de cámara/QR en Privacidad ya está publicada (16/11).
- Otros cambios 16/11: cuenta elegible con botones en Nuevo movimiento, cuotas con el total de la compra (la app divide, la última ajusta centavos), Compras en cuotas sigue el mes, avisos (toast) arriba, resumen de Movimientos (celular): la cabecera se pasa adentro de la lista (`main.contenido`) y queda fija solo la fila del mes; el resumen se va con el scroll (sticky; el header pasa a `display:contents`; en pantallas > 640px vuelve a su lugar). Antes se escondía de golpe y daba saltos (17/11), un solo guardado a la vez.
- Faltan (funciones nuevas, decidir con Edu): primer inicio en 3 pasos, leer el texto del ticket cuando no hay QR (OCR, falla con papel térmico).

## Novedades 21–25/11/2026 (sw.js v111)
- Fotos de comprobantes: se borran solas a los 60 días. Edge Function `borrar-fotos-vencidas` + Cron diario 03:00 (Supabase, "Verify JWT" apagado). Verificado el 25/11 (POST 200). Ya está en Privacidad y Términos.
- Nuevo movimiento: orden Monto → Cuenta → Categoría, teclado fijo abajo, categorías en 2 columnas (pasan a 1 si el nombre no entra con letra grande), cartel "Más categorías".
- Ajustes → Tamaño de letra (Normal/Grande/Muy grande), variable `--letra`; todo font-size va como `calc(Npx * var(--letra,1))`. La barra de abajo no escala.
- Paleta de Edu (v110): variables en `css/styles.css` (:root, claro) y `css/tema.css` (oscuro). Acento amarillo `--acento` en botones principales. Violeta solo en préstamos. Contraste medido ≥ 4,6.
- Exportar datos SÍ existe (Ajustes → Exportar mis datos: Excel y CSV).
- Backlog de Edu (PDFs 24/11: pantallas, Movimientos animado, página de venta, voz en una frase): ver chat. Pendiente que Edu responda: palabras junto a íconos, "$ 5,03 M", Baja/Arrepentimiento chicos (consultar abogado), Patrimonio neto, frases de la página de venta (no prometer "nadie ve tus datos"; WhatsApp solo con número propio), voz en una frase (costo/Privacidad).

## Novedades 25–26/11/2026 (sw.js v121) — para Edu y su Claude
- v112–v117 Nuevo movimiento: en celular el modal ocupa toda la pantalla (100dvh); teclado compacto si alto ≤900px; categorías en 2 columnas, pasan a 1 si el nombre no entra (`una-col`, JS en `rapidoHint()`).
- v114 Ojito 👁 en la barra de arriba (`#btnOjo`): oculta montos con blur (`html[data-ocultar]`, `localStorage fs_ocultar`). Si se agrega un monto nuevo, sumarlo al selector en `css/tema.css`.
- v115–v116 Voz en es/pt/en (`LOCALES_POR_IDIOMA`; números en palabras, "dólares con 50 centavos", ayer/ontem/yesterday, cuotas). Botón "Decilo todo junto" (`#vozFrase`): una sola frase llena monto, cuenta, categoría, fecha y cuotas (`fsVozFraseInterpretar`). SOLO probado con frases escritas: falta probar con micrófono real y en iPhone (Edu).
- v118–v119 Login: botones de idioma Español/Português/English. Se guarda en el perfil al entrar (`fs_idioma_eleg`). No se detecta el idioma del navegador a propósito (muchos argentinos tienen el celu en inglés). v121: botones uno debajo del otro (se pisaban con letra grande).
- v120 Pantalla de moneda la primera vez (`#pantallaMoneda`, `elegirMonedaInicial()`): solo usuarios sin cuentas ni categorías. es→ARS, pt→BRL, en→USD preseleccionado; guarda `moneda_base` y crea la primera cuenta en esa moneda (`sembrarDatosInicialesSiHaceFalta(userId, idioma, monedaCuenta)`). Probado con backend falso; falta probar con una cuenta nueva real.
- Pendiente de Marcelo: leer y aprobar `venta.html` (borrador fuera del repo, ya se lo pasó a Edu) antes de publicar. No prometer "nadie ve tus datos".
- Pendiente de Edu: iPhone (voz, pantalla de moneda, idioma); decidir Patrimonio neto (Marcelo duda; en espera), iconos con palabra, Tamaño de letra con vista previa + negrita + más contraste, primeros pasos en 3 pantallas, rediseño de Movimientos/Situación/Análisis/Ajustes.
- Decisiones de Edu: Baja/Arrepentimiento se dejan como están; números enteros = solo se oculta ",00", se mantienen los centavos reales.

## Novedades 26/11/2026 (sw.js v135) — íconos y pantallas angostas
- Íconos de línea (Lucide, ISC) en vez de emojis: objeto `SVG_ICONOS` al principio de `js/app.js`, `svgIcono(clave)`, `botonAcceso(btn, clave, texto)`, `data-ico="clave"` en el HTML (lo pinta `pintarIconosAjustes()`). Reemplazo automático: `EMOJI_A_ICONO` + `MutationObserver` cambian emojis de cualquier texto (también el que se arma después). Si se agrega un emoji nuevo, sumarlo a `EMOJI_A_ICONO` y a `RE_EMOJI_ICONO`, y el ícono a `SVG_ICONOS`. Solo queda el "+" de Agregar.
- Categorías: `iconoCategoria`/`ICONOS_CATEGORIA` (combustible = surtidor; "sin clasificar" = pregunta).
- Login: selector desplegable de idioma arriba a la izquierda (`#selectIdiomaLogin`); guarda `fs_idioma_eleg`.
- Cabecera: `ajustarMes()` achica el mes si no entra. Buscar/Clasificar junto a Todo/Ingresos/Gastos: `ajustarAccesos()` pasa los botones abajo (`.acc-wrap`) si no entra; se vuelve a medir con `ResizeObserver`, al volver a la app y al cargar fuentes (v134: antes medía una sola vez y las pestañas se pisaban con la letra grande del celu).
- "Cerrar sesión": botón grande al final de Ajustes (`#btnSalir.btn-cerrar-sesion`). Ya no está en la barra de arriba. Falta decidir si va también en Movimientos.
- Voz: se mantienen las DOS formas ("Decilo todo junto" y los 5 pasos) por ahora, hasta ver si la de una frase anda bien (decisión de Marcelo 26/11; Edu pedía sacar los 5 pasos: confirmar con Edu).
- Para probar: ver pantallas a 260–412 px de ancho y con Tamaño de letra Normal/Grande/Muy grande; el celu de Marcelo muestra el texto más grande que las pruebas.

## Novedades 27/11/2026 (sw.js v147) — tareas 3 a 9 de la lista de Edu
- Salir: botón arriba (`#btnSalirTop`, ícono + palabra) junto al ojito; sigue también al final de Ajustes. `ajustarFechaHoy()` achica o acorta la línea "Hoy: …".
- Movimientos: lo que tiene fecha futura va al final bajo "Próximas" (`.proximas-titulo`) y dice "Se debita el …" (`badgeProg*`). **Dónde va "Próximas" está en discusión (Edu/Marcelo).** Ingresos y Gastos van adentro de la tarjeta verde en < 700 px (`ubicarResumen()`). Pendientes: bloque amarillo compacto, números completos (`formatoMonto`: centavos solo si existen, se oculta ",00": decisión de Marcelo 27/11).
- Login: bloque "¿Sos nuevo?" (`#bloqueNuevo`), fondo liso, logo plano en SVG (el ícono de la app instalada sigue siendo el PNG).
- Préstamos en verde (`--prestamo` en `css/pendientes.css`). Pago: "$ 4.000 por mes" + "Pago seguro…" (textos aprobados por Marcelo). Análisis sin datos: `#analisisVacio`. `a.boton` es de ancho completo.
- Situación: tarjeta única "Cuánto tengo realmente" (Tengo + Me deben − Debo); próximo mes resaltado en las barras (los centavos reales se mantienen).
- Análisis: pestañas en una fila (nombres cortos), selectores chicos (`.analisis-selectores`), tabla Balance/Ingresos/Gastos solo en Resumen anual y Acumulado (`#tablaAnalisisCat`).
- Ajustes: lista agrupada (`.config-grupo`, `.config-lista`), encabezado con mail y plan (`pintarCuentaAjustes()`); grupo "Mi cuenta" agregado (Baja, Arrepentimiento, Zona de riesgo).
- Faltan: tarea 10 (letra Inter), 11 (pantallas grandes), 12 (página de venta, primeros pasos, animaciones). Probar con datos reales (cuotas futuras, pendientes, préstamos) lo hace Edu.

## Novedades 27/11/2026 (sw.js v161) — v148 a v161
- Letra **Inter** guardada en el repo (`fonts/*.woff`, subconjunto latino, licencia OFL en `fonts/LICENSE-Inter.txt`; `@font-face` en `css/styles.css`, `css/fuentes.css` para Términos/Privacidad/Solicitud). Ya no se pide a Google Fonts. Si se agrega un peso, sumarlo también al caché de `sw.js`. Números con `font-variant-numeric: tabular-nums`.
- Pantallas grandes: menú lateral desde 700 px, búsqueda siempre visible en Movimientos (≥ 700 px, sin botón Buscar), panel de pendientes a la derecha desde 1440 px (CSS puro: el mismo `#bannerPendientes`, siempre abierto).
- Ajustes: ícono de color por grupo (`--gh`), cartel "Deslizá para ver más" en celular (`#masAbajo`, JS `elScroll()`), botón Salir solo arriba (`#btnSalir` queda oculto en Ajustes porque el de arriba lo usa). ARREGLADO: `.config-menu` tenía `display:block !important` y no se ocultaba al abrir un panel.
- Tamaño de letra: vista previa, "Letra en negrita" (`data-negrita`, familia `InterNegrita` = pesos corridos) y "Más contraste" (`data-contraste`). Escalas siguen en 1,15 y 1,30 (Marcelo probó 1,25/1,45: en su celu, con la letra del sistema grande, se rompía; se descartó).
- Movimientos: íconos de la lista 36–40 px fijos; el mes pasa a dos renglones si no entra; Buscar/Clasificar se apilan con letra muy grande. Restaurant usa ícono de cubiertos. Login: selector de idioma ya no se corta.
- Análisis: tarjeta **"¿Me alcanza hasta fin de mes?"** (`renderAlcanza()`): Tengo (Situación) − pendientes a pagar hasta fin de mes, dividido por los días que quedan (contando hoy). Los cobros se muestran aparte y no se suman. No incluye préstamos ni cuotas de meses próximos. Idea de Marcelo (27/11); falta que Edu la vea.
- Análisis: tarjeta **"Esto cambió"** (`renderCambio()`, v162): gasto del mes contra el mes anterior y la categoría que más subió/bajó. Solo en "Mes actual" y si ambos meses tienen gastos pagados.
- Service worker: ya NO recarga solo en la primera visita (solo al actualizar).
- Pendiente de Edu: capturas del Paso 2 y 3 de los primeros pasos (¿Dónde tenés tu plata? / Cargá tu primer gasto) para armarlos igual a su diseño; decidir "Próximas", "Previsto del mes", voz (sacar los 5 pasos); probar en iPhone y con datos propios (cuotas, pendientes, préstamos, pago).
- Marcelo decidió algunas cosas por Edu mientras estaba enfermo (27/11): colores de Ajustes por grupo, "Próximas" al final, "Previsto del mes" donde está. Contarle a Edu.
- v163: Análisis → tarjeta "Tu mes en una frase" (`renderFrase()`) con botón "Escuchar mi mes" (lee la frase en voz alta con el navegador; `leerFrase`/`detenerLectura`). Falta probar en iPhone.
- v164: tarjetas "¿Me alcanza?" y "Esto cambió" compactas en celular: solo título + frase principal; el detalle va en `alcDetalleHTML()` (`.alc-mas` + botón `.alc-toggle` "Ver detalle ›"). Idea para después: asistente de Claude dentro de la app (Edge Function + límite diario; revisar costo, Privacidad y Términos y avisar a Marcelo). Sin decidir con Edu.

## Novedades 28/11/2026 (sw.js v173)
- v165 Análisis → Resumen anual: tarjeta "Tu año" (`renderAnio()`, resultado de cada mes ene–dic). Botón "Ver mi año" abre el **anuario** (`abrirAnuario()`, pantallas que se pasan con un toque, overlay `#anuario`): 1 Tu año en Ingasto, 2 Tu año en números, 3 Tu categoría estrella (sin "Sin clasificar"; si es ≥50% de los gastos avisa que clasifiquen), 4 El año de las cuotas (cuenta detalle "Cuota k/n"), 5 Tu mejor mes, 6 Mi año en números + botón Compartir (imagen PNG por canvas, solo porcentajes, `compartirPerfilAnuario()`; menú de compartir del celular NO probado). En compu va centrado (≥700 px). Falta: "gasto hormiga" (definir regla), etiqueta de perfil (Previsor…, definir reglas).
- v172 Ajustes: íconos con más color, plan como etiqueta (`.plan-ok` verde / `.plan-prueba` amarillo), sin el ojito en Ajustes.
- v173 Situación: atajos "Me prestaron plata"/"Presté plata" con borde completo y más chicos.
- Pendiente de decidir con Edu (ideas): mail mensual con resumen (desvíos y mejoras con reglas fijas, no IA) y avisos de vencimientos (mail o push). Hoy la app NO envía notificaciones ni mails a usuarios. Para mails a usuarios hay que verificar ingasto.com en Resend (solo AGREGAR registros en Namecheap), hacerlo opcional, actualizar Privacidad y Términos y avisar a Marcelo. Sin bot de preguntas (costo y privacidad): decisión de Edu.
- Pendiente de Edu: pasos de bienvenida 1 a 3 (moneda, dónde tenés tu plata, primer gasto) con las capturas que mandó.
- v174 (28/11): primer inicio en 3 pasos: Paso 1 moneda, Paso 2 ¿Dónde tenés tu plata? (crea las cuentas tildadas: Efectivo, Mercado Pago, Banco, Tarjeta de crédito; `elegirCuentasIniciales()`), Paso 3 Cargá tu primer gasto (voz / a mano / después; `elegirPrimerGasto()`). Quien los hace no ve la bienvenida de 5 pantallas. Falta probar con una cuenta nueva real; falta el video de 1 minuto del Paso 3.
- v175 (28/11): decisión de Marcelo: se SACARON los 5 pasos de la carga por voz. Queda solo "decilo todo junto" (`fsVoiceFrase`); lo que no se entiende se completa en el formulario ("Cambiar en el formulario"). `fsVozDibujar()` nuevo; el viejo quedó como `fsVozDibujarPorPasos()` (sin uso, se puede borrar). Probado solo con voz simulada: falta micrófono real y iPhone. CONFIRMADO por Edu (3/12): queda solo "Decilo todo junto".
- v176 (28/11): "Modo oscuro" pasa a llamarse "Apariencia" (clave `tituloTema`).
- v177 (28/11): Análisis → Categorías: selector Dona · Barras · Lista (`#segmentadoVistaCat`, se guarda en `localStorage fs_vista_cat`) y aviso amarillo si ≥20% de los gastos está "Sin clasificar" (botón lleva a Movimientos con Clasificar activado). Idea siguiente: filtrar Análisis por cuenta o categoría, y más períodos (últimos 3 meses, desde–hasta).
- v178 (28/11): ARREGLO. `sw.js` había quedado VACÍO desde la v166 (error al subir la versión con un script: nunca abrir el archivo en modo escritura antes de leerlo). Restaurado desde la v165. Antes de publicar, comprobar que `sw.js` no esté vacío y que `grep CACHE_NAME sw.js` muestre la versión nueva.

## Novedades 30/11/2026 (sw.js v190)
- v186–v190: "¿Me alcanza?" (último día: "Hoy podés gastar hasta"; pendientes sin fecha cuentan como a pagar), color fijo por categoría (`coloresDeCategorias()`), Pendientes en 2 renglones, guía "¡Bien hecho!" con flechas, Ajustes con valor debajo del nombre (probar SIEMPRE con letra Grande/Muy grande), PC: cabecera al ancho del contenido y flechas del mes a los dos lados.
- ENTRADA NUEVA (30/11, pedido de Marcelo): `antesala.html` ahora es la página de venta nueva (Inter propia, claro/oscuro automático, instalable con manifest y service worker; Entrar → `./?entrar=1`, Empezar gratis → `./?entrar=1&registro=1`). `venta.html` quedó como redirección a `antesala.html`. `index.html` sigue mandando a `antesala.html` a quien no tiene sesión. La página vieja ya no existe.
- `venta.html` publicada (30/11): Inter propia (`css/fuentes.css`), sigue el modo claro/oscuro del teléfono (`prefers-color-scheme`). Frases ajustadas para no prometer de más (sin "no pagás nada", sin "te avisamos"). La entrada de la app pasa por `antesala.html`, que ahora ES la página de venta nueva (ver ENTRADA NUEVA arriba). Faltan: banderas PT/EN (la página está solo en español) y nombre/CUIT en Términos.
- Pendiente: Edu revisa en su cuenta de pruebas por qué le aparecieron movimientos en dólares (Ajustes → Cuentas / Moneda); la pantalla de moneda del primer inicio viene marcada según el idioma (en→USD).

## Novedades 30/11/2026 (sw.js v196)
- v191 "Escuchar mi mes": `elegirMejorVoz()` puntúa las voces del aparato (naturales/online ganan a las robóticas).
- v192 Ajustes → Preferencias → **Voz** (`configPanelVoz`, `renderVocesConfig()`): lista las voces del aparato para el idioma, tocar una la prueba y la guarda en `localStorage fs_voz`; "Automática" = puntaje. Cada aparato tiene voces distintas.
- v193 Ajustes → Preferencias → **Mi nombre** (`configPanelNombre`): se guarda en `auth.updateUser({data:{nombre}})` (user_metadata, sin SQL ni grant). `nombreUsuario()`; se muestra en la tarjeta de arriba de Ajustes en vez del mail.
- v194–v195 Análisis: la tarjeta pasa a llamarse **"Tu mes, contado"** (`renderFrase()`), texto en tono de charla, con "Hola {nombre}, …" si hay nombre. Si ≥50% de los gastos está sin clasificar avisa eso (en vez de "lo que más pesó fue Sin clasificar"); si gastó ≥200% de lo ingresado dice "más del doble".
- v196 `numeroParaVoz()`: los importes se pasan a la voz sin puntos de miles ("27000 pesos", centavos con palabras). Antes "27.000,00" se leía "27" en algunas voces. Falta confirmar en el aparato donde fallaba (Marcelo/Edu).
- Voz igual en todos los aparatos: idea = Azure Speech plan gratis F0 (0,5 M caracteres/mes, verificado en la página de Azure) vía Edge Function; la clave la carga Marcelo/Edu directo en Supabase (nunca por el chat). Requiere actualizar Privacidad y Términos (el texto sale a un tercero) y avisar a Marcelo. Sin decidir: crear la cuenta de Azure (puede pedir tarjeta). La voz del aparato queda de respaldo.
- Saludo "Hola, nombre" en Movimientos: NO hecho (la barra de arriba está justa con letra grande). Decidir con Edu.
- Pendiente de Edu: dólares en su cuenta de pruebas (Ajustes → Cuentas / Moneda; pantalla de moneda preselecciona según idioma); letras chicas 11–13 px a 14–16 px (propuesta sin aprobar); banderas PT/EN en la entrada; nombre/CUIT en Términos; panel sin datos opcional.
- Limpieza pendiente: borrar `fsVozDibujarPorPasos` (sin uso) y el `app.js`/`styles.css` viejos de la raíz.

## Novedades 1/12/2026
- Marcelo reinició sus datos (Ajustes → Zona de riesgo → Reiniciar todos mis datos; no toca usuario, clave ni plan) para empezar diciembre de cero. Los 3 pasos del primer inicio funcionaron con cuenta real (moneda ARS, cuentas Efectivo/Mercado Pago/Banco, sin Tarjeta de crédito a propósito: la paga desde Banco/MP). Capturas guardadas en la carpeta `primer-inicio` (outputs).
- Su plan figura "Plan mensual $ 4.000 · Pago activo hasta el 30/12": decidió seguir pagando por ahora. Pendiente: lugar sin cobro para dueños (dejar plan activo sin `plan_vence` en `profiles` desde Supabase; `planVigente()` lo acepta).
- En Nuevo movimiento el botón "Otra…" solo abre la lista de categorías; no crea. Categorías nuevas: Ajustes → Categorías. Idea: que "Otra…" permita crear una categoría al momento.
- Mañana/pendiente: guardar el primer ingreso (efectivo, alquiler), crear categoría "Alquileres", cargar gastos/ingresos fijos (alquileres, pagos habituales por MP).

## Novedades 2/12/2026 (sw.js v199) — lista de Edu, puntos 5, 2 y 1
- v197 Fijos: al editar un fijo (monto, día, nombre) también se actualiza el pendiente de este mes que no se pagó (`actualizarPendienteDeFijo` en `js/data.js`; el movimiento no guarda de qué fijo salió, se busca por tipo/cuenta/categoría/detalle anteriores). Probado en la cuenta de Marcelo.
- v198 "¿Me alcanza?": con Tengo negativo dice "Hoy tenés saldo negativo. Si cobrás los $X que te deben, podrías gastar unos $Y por día" (en rojo). Idea de Marcelo: ellos pagan el último día y los cobros regularizan. Sin probar con un caso negativo real.
- v199 Movimientos: lo que vence más adelante va en "Próximas" por su fecha de vencimiento; lo que se paga en el mes va en su día de pago; la fila "↪" de algo ya pagado no se repite. Probado en la cuenta de Marcelo.
- v200 (publicado 3/12): Situación → "Tengo" en coral si es negativo. Falta probarlo con una cuenta en negativo.
- Cuenta de Marcelo (diciembre): cargados saldos (BPN, Mercado Pago, USD), tarjetas como gasto provisorio "Tarjeta" (resumen final todavía no llegó: corregir el monto), cobro parcial del Lavadero ($1.000.000 cobrado, $1.200.000 pendiente 03/12). Falta ajustar el saldo de Mercado Pago ($1.625.777,87 pesos al 2/12 20:14; reservas $100.115,82 y US$23,26 aparte) y cargar pagos habituales.
- Para Edu / pendientes: cargar montos con el teclado en la compu (hoy solo con los botones de pantalla; no deja pegar). La categoría "Otra…" abre la lista pero hay que mirar abajo del modal. Quedan de la lista de Edu: 3 (banderas SVG en Windows), 4, 6, 7, 9 y prioridad baja.

## Novedades 3/12/2026 (sw.js v212) — lista de Edu "Pendientes para Marcelo (03-12)"
- v201 banderas SVG en el selector de idioma (Windows no dibuja emojis de bandera). v202 `marcarMovimientoPagado(id, fechaReal, fechaMovimiento)`: si la fecha del movimiento es posterior a la real, pasa a la real (evita el error "fecha de pago anterior"). v203 se puede pegar el monto con Ctrl+V en Nuevo movimiento (PC). v204 "Otra…" sube la lista de categorías al medio.
- v205–v206 color fijo por categoría: `coloresDeCategorias` se calcula sobre TODAS las categorías del usuario (ordenadas por nombre); `colorDeCategoria(nombre, esGasto)`; ícono de Movimientos (`--cat-c`), Anuario y Análisis usan el mismo color. Pendiente de Edu: Alquileres (ingreso) sale rosa, parecido a gastos; Tarjeta/Alimentos/Vivienda en tonos amarronados parecidos.
- v207–v210 Ajustes → Preferencias → Voz: `vocesParaLista` (Elena/Tomás AR, Valentina/Mateo UY primero; resto en "Más voces" por país; sin Helena/Laura/Pablo viejas ni Guinea Ecuatorial), detalle "Idioma · País" (`idiomaYPaisDeVoz`; es-US = "Español latinoamericano"), nombres sin "Online (Natural)", "Tomás" con tilde. v210: la voz elegida fija también `u.lang` y hay 120 ms de pausa tras `cancel()` (Chrome/Edge a veces ignoraban la elegida). En Chrome de PC y en Android solo hay voces de Google (Elena y compañía son de Edge/Windows): para la misma voz en todos hace falta Azure (decide Edu).
- v211–v212 modo claro: arreglada la franja blanca del celular bajo la fila del mes (`.topbar-resumen{display:flow-root}`: el margen de las tarjetas se salía del bloque verde); tilde en la opción elegida (`.tema-opcion.activo::after`); ícono de Zona de riesgo en coral.
- Lista de Edu que sigue abierta: nombre y CUIT en Términos (Edu); probar ¿Me alcanza?/Tengo coral con cuenta en negativo; voz con micrófono e iPhone; decisiones de Edu (Azure, voz por defecto, captura de pago); aviso de fijos el día del vencimiento; anillo vacío de Análisis y "Gastaste menos del 1%"; ícono violeta de la página de venta; 22 vs 23 casillas del anuario; cierre de primeros pasos (🎉, tarjetas tocables); panel sin datos oculta filtros; confirmar Inter en botones y campos; animaciones cortas y "reducir movimiento".
- Confirmado por Edu: voz = solo "Decilo todo junto".

## Novedades 3/12/2026 (sw.js v219) — v213 a v219
- v213 Análisis: "Gastaste menos del 1%" (`barraGastoMenos1`), sin anillo si no hay datos; ícono violeta de la venta arreglado; Zona de riesgo en coral.
- v214 Escanear QR siempre en la fila de arriba de Nuevo movimiento (`#rapQR2` oculto).
- v215–v217 `antesala.html` (venta) en es/pt/en (diccionario en el mismo archivo, banderas, guarda `fs_idioma` y `fs_idioma_eleg`) y sigue el tema elegido en la app (`fs_tema` → `data-forzar` en html).
- v216 "¿Me alcanza?": textos "Con lo que tenés en tus cuentas…" y línea `alcCubre` ("Este mes sale más de lo que entra…"). Préstamos en coral dentro de "Debo" (`sit-pres-debo`).
- v218 Movimientos sin datos del mes: se ocultan filtros, buscador y Clasificar (clase `sin-datos` en `#vistaMovimientos`).
- v219 Inter también en `panel.html`; línea del gráfico 1,1 s; "reducir movimiento" apaga TODAS las animaciones (regla global en `css/tema.css`). El "latido" del botón + (3,2 s, repetido) se dejó: preguntar a Edu.
- Abierto: nombre y CUIT en Términos (Edu); 22 vs 23 casillas del anuario (hace falta captura de Edu); probar ¿Me alcanza?/Tengo coral/"cubriendo" con cuenta en negativo; voz con micrófono e iPhone; Azure (decide Edu); aviso de fijos el día del vencimiento; colores Alquileres (rosa) y tonos marrones parecidos; frase "Si no, no pagás nada" en la FAQ de venta (Marcelo decide); revisar PT/EN con alguien que hable portugués.

## Novedades 3/12/2026 (sw.js v220) — cierre del día
- v220 venta (`antesala.html`): FAQ "¿Qué pasa cuando terminan los 25 días?" ahora dice "Si no activás el plan, la prueba termina y no se cobra nada." (es/pt/en). Elegido por Edu (opción 2), publicado.
- Bitácora de Edu leída a las 19:23: sin notas nuevas; todo lo escrito ya está hecho.
- Azure para voz igual en todos los aparatos: confirmado en la página de Azure que el plan F0 da 0,5 M caracteres/mes de voz neural (compartido entre todos los usuarios, ~1.000 escuchas de "Tu mes, contado"). Hace falta tope diario por usuario, actualizar Privacidad y Términos (el texto sale a Microsoft) y avisar a Marcelo. Cuenta puede pedir tarjeta. La clave se carga directo en Supabase, nunca por chat. SIN DECIDIR: quién crea la cuenta (Marcelo o Edu).
- Para mañana: Azure (quién crea la cuenta); nombre y CUIT en Términos; captura del anuario (22 vs 23 casillas); probar con cuenta en negativo; voz con micrófono e iPhone; cargar en la cuenta de Marcelo los fijos de Mercado Pago, corregir totales de tarjetas, marcar cobros/pagos del 9 y 10/12 y el Lavadero 500.000/700.000.

## Novedades 3–4/12/2026 (sw.js v223, publicado 4/12)
- v221 "Tu mes, contado": mes sin año; si gastó más de lo que entró dice cuánto más (`fraConIngMas`). v222 Ajustes → Voz: las voces de Google se nombran "Español · Latinoamérica" / "Voz de Google".
- Azure Speech (4/12, lo armó Marcelo con su cuenta Microsoft; USD 200 de crédito, vence 3/1/2027): recurso `ingasto-voz-marcelo`, grupo `ingasto-voz`, región East US, plan **Gratis (F0)**: 0,5 M caracteres/mes para todos los usuarios juntos. Alerta de costo `alerta-ingasto` (5 USD): falta confirmar con captura que existe. Mantener SIEMPRE F0.
- Secretos ya cargados en Supabase (Edge Functions → Secrets): `AZURE_SPEECH_KEY`, `AZURE_SPEECH_REGION` (= eastus). La clave nunca pasó por el chat.
- v223 (en el repo, sin publicar): función `supabase/functions/voz-azure` (valida sesión, topes: 800 caracteres por pedido, 2.400 por persona y día, 400.000 en total por mes; no guarda el texto) + `supabase/sql/voz-uso.sql` (tabla `voz_uso`, con grant a service_role). La app: `leerFrase()` pide el audio a la función (`pedirAudioIngasto`, caché en memoria, `desbloquearAudio()` para iPhone) y si falla o hay tope lee con la voz del aparato (`leerConVozAparato`). Ajustes → Voz: "Voz de Ingasto" (por defecto, id vacío) y "Voz de tu aparato" (id `aparato`) arriba de la lista.
- Privacidad: agregado el punto de Microsoft Azure (voz) y fecha 4/12. **Avisar a Marcelo y que Edu lo revise** (texto legal; el abogado ya había revisado la versión anterior).
- Para publicar v223, en este orden: (1) correr `voz-uso.sql` en Supabase → SQL Editor; (2) crear la función `voz-azure` en Supabase con el código del repo y "Verify JWT" APAGADO; (3) probar; (4) recién ahí commit + push. Si se publica la app antes que la función, no se rompe: lee con la voz del aparato.
- Sin probar con Azure real (la clave solo está en Supabase) ni en iPhone. Voz fija: Elena (es-AR), Francisca (pt-BR), Jenny (en-US); la función acepta `genero: "h"` (Tomás, Antonio, Guy) pero la app todavía no lo ofrece.
- 4/12 (noche): tabla `voz_uso` creada y función `voz-azure` desplegada en Supabase ("Verify JWT" apagado, confirmado). v223 publicada con el "sí" de Marcelo. Falta: probar la voz real (Ajustes → Voz → "Voz de Ingasto" y Análisis → "Escuchar mi mes"), probar en iPhone, que Edu lea el punto nuevo de Privacidad, confirmar la alerta de costo `alerta-ingasto` en Azure.

## Novedades 8–12/12/2026 (sw.js v226)
- v224 Anuario: singular con 1 movimiento/1 mes; si todo el gasto es de una sola categoría lo dice con una frase (`anCatTodo`); la pantalla final con "Compartir" sale siempre. Las pantallas del anuario cambian según los datos de cada persona (es a propósito).
- **Reinicio de pruebas (10/12, v225):** `REINICIO_PRUEBA` pasó de 18/11 a **15/12/2026** (siguen siendo 25 días: todas las pruebas actuales vencen el **9/1/2027**). Hay que cambiarlo en 3 lugares a la vez: `trial_vigente()` en Supabase (SQL en `supabase/sql/trial-reinicio-15-12.sql`, ya corrido), `js/app.js` y `panel.html`. Los textos siguen diciendo 25 días (login, venta, Términos); el paso a 30 va con el plan gratis.
- **Panel (`panel.html`, no se cachea con sw.js: no hace falta subir versión):** caja "Señales a revisar" (heurísticas: mails descartables, sin confirmar, ráfagas de registros; son pistas, no pruebas); filtros por estado y uso; columnas ordenables; columna "Uso" (Activo ≤14 días, Flojo ≤60, Inactivo, Sin uso); exportar CSV; caja "Voz de Ingasto" (`panel_voz()`, uso de Azure por mail contra los topes); caja "Pedidos de baja y arrepentimiento" (`panel_solicitudes()`, solo cuenta); "Movimientos por semana" sin semanas futuras. SQL en `supabase/sql/panel-voz-solicitudes.sql` (ya corrido). Siempre solo cantidades y fechas, nunca contenido. Si las funciones fallan, las cajas quedan ocultas.
- **Cobro:** cada pago aprobado deja el plan 35 días (`DIAS_POR_PAGO = 35` en `mp-webhook` y `verificar-pago`) y MP cobra cada ~30: hay 5 días de margen. Un cobro rechazado no cambia nada; si no entra otro pago, el plan vence. Caso Laura (cuenta Hotmail): cobros rechazados por saldo el 5, 6, 8 y 10/12, plan vencido el 11/12; sigue con acceso por la prueba reiniciada. Ideas sin decidir: aviso en la app cuando falla el cobro; usar la fecha de próximo cobro de MP (verificar que exista en su documentación).
- **Azure (voz):** alerta de costo `alerta-ingasto` confirmada (5 USD, aviso al 50 %). Mantener SIEMPRE plan F0. El crédito de USD 200 vence el 3/1/2027: si no se pasa a pago por uso, Azure se corta y la voz cae a la del aparato. Decidir con Edu (y confirmar que haya tarjeta cargada en Azure → Cost Management + Billing). Topes de voz DECIDIDOS por Edu (11/12): se dejan como están (2.400 por persona y día, 400.000 por mes; el gratis de Azure da 500.000).
- Captcha (Turnstile): probado por Edu en varios celulares, anda. Logs de Auth revisados el 11/12 (24 h): sin intentos raros. Supabase gratis guarda solo ~24 h de logs.
- **PROPUESTO, SIN DECIDIR (10/12): plan gratis y plan pago.** Gratis: cargar (también por voz con micrófono), Movimientos del mes, Resultado del mes, Gastos por categoría. Pago ($ 4.000): ¿Me alcanza?, Situación, cuotas y "Se viene", préstamos, "Tu mes, contado" con voz de Azure, anuario. Prueba nueva de 30 días y luego pasa al gratis sin perder datos. Puntos a resolver antes de armarlo: `trial_vigente()` y RLS exigen prueba/plan para escribir; la voz de Azure debe bloquearse en `voz-azure` (servidor) y no solo en pantalla; definir fotos, QR, importar y Análisis; Exportar datos siempre gratis; no prometer "gratis para siempre"; Términos y venta pasan de nuevo por el abogado. Toca precio y plan: avisar a Marcelo y decide Edu. Detalle en la bitácora.
- Idea descartada por ahora: que el plan cierre siempre el día 30 (febrero, proporcionales, MP, no resuelve cobros rechazados).
- Pendientes: nombre y CUIT en Términos (Edu con contador); (hecho 11/12: bot `keano…` borrado; el panel ya no marca señales) (hecho 12/12: tope de fotos y freno a pedidos falsos) (hecho 12/12, v226: se borraron el código de voz viejo `fsVozDibujarPorPasos` y los `app.js`/`styles.css` de la raíz; el código de la app vive solo en `js/` y `css/`).
- Aviso de gastos fijos el día del vencimiento: sin decidir (Edu). Hoy la app no manda notificaciones. Opción simple: cartel dentro de la app al abrirla; la completa (push o mail) pide servicios nuevos, Privacidad/Términos y avisar a Marcelo.

## Novedades 21/12/2026 (sw.js v227)
- v227 Análisis (compu): Gastos/Ingresos quedaba 7px más abajo que Mes actual/Resumen anual/Acumulado (el selector de período tenía `margin-bottom:14px` por `#segmentadoAnalisis` en `css/styles.css`, y la fila centra). Arreglo: `.analisis-selectores{align-items:flex-start}` al final de `css/tema.css`. En celular no cambia nada (medido a 390 px). Pedido de Marcelo; publicado con su "sí".
- Azure: el crédito gratis de USD 200 (sin usar) vence cerca del 3/1/2027; Marcelo decidió no hacer nada por ahora (aviso programado el 28/12). Opciones: pasar "Azure subscription 1" a pago por uso (mantener SIEMPRE F0) o dejar vencer (la voz cae a la del aparato).
- Ideas anotadas en la bitácora para Edu (sin decidir): vista de prueba/demo sin registrarse, plan gratis/pago con precio propuesto por Marcelo de $ 10.000 por mes, escucha de voz de hasta 30 s con texto en vivo, palabras clave de voz ("con tarjeta"). Prueba de voz (16/12, Android): el micrófono corta a ~7 s de silencio al empezar y ~4,7 s después de hablar.

## Novedades 22/12/2026 (sw.js v228)
- Prueba gratis: de 25 a **30 días** (decisión de Marcelo y Edu). Cambiado en `js/app.js` (`DIAS_DE_PRUEBA` y los textos es/pt/en del login), `panel.html`, `index.html`, `antesala.html` (es/pt/en), `terminos.html` y `trial_vigente()` en Supabase (SQL en `supabase/sql/trial-30-dias.sql`). `REINICIO_PRUEBA` sigue en 15/12/2026: las pruebas actuales pasan de vencer el 9/1/2027 a vencer el **14/1/2027**.
- Orden para publicar: (1) correr `trial-30-dias.sql` en Supabase (solo alarga, no quita nada a nadie); (2) recién ahí commit + push. Si la app sale antes que el SQL, la gente en los días 26 a 30 vería días de prueba pero no podría guardar.
- Términos (punto "Prueba gratis") cambió de 25 a 30 días: avisar a Marcelo y que Edu lo tenga presente (revisión de abogado).
- Embudo en el panel (`panel_embudo()`, 21/12): caja nueva en `panel.html`; las cuentas `@ingasto.com` cuentan como del equipo.

## Novedades 23/12/2026 (sw.js v230) — acceso libre del equipo
- Columna `profiles.acceso_libre` (SQL en `supabase/sql/acceso-libre.sql`): cuentas que nunca se bloquean y tienen todo lo pago. Un cobro de Mercado Pago NO la toca (a diferencia de `plan_vence`). Los usuarios no pueden editarla. `trial_vigente()` y `planVigente()` la aceptan; Ajustes muestra "Acceso libre" (`ajAccesoLibre`, es/pt/en).
- Se prende y apaga en `panel.html` → caja "Acceso libre (equipo)" (escribir el mail y tocar Dar/Quitar). Funciones `panel_acceso_libre_lista()` y `panel_acceso_libre(mail, valor)`, solo para los dos dueños; si no existen en Supabase, la caja queda oculta.
- Orden para publicar: (1) correr `acceso-libre.sql` en Supabase → SQL Editor; (2) commit + push. Si la app sale antes que el SQL no se rompe: `perfil.acceso_libre` queda vacío.

## Inicio nuevo (23/12/2026, sw.js v231) — PUBLICADO 23/12 18:40 (el diseño se rehizo en v233)
- Pestaña nueva **Inicio** (primera de la barra; es la pantalla de entrada; el botón Atrás vuelve a Inicio): `#vistaInicio`, `renderInicio()`, `calcularDia()`, `calcularDatosInicio()` en `js/app.js`; estilos `.ini-*` al final de `css/tema.css`; textos `in*` y `navInicio` en es/pt/en. No se sacó nada del menú: Situación y Ajustes siguen (Ajustes tiene Baja/Arrepentimiento, obligatorios).
- Cálculo: disponible = Tengo al empezar el día + cobrado hoy − pendiente hasta fin de mes; número del día = disponible ÷ días que quedan (contando hoy); "queda hoy" = número − gastado hoy. Verde si queda ≥ 40 %, amarillo si menos, rojo si se pasó. Redondeo hacia abajo.
- "Gastado hoy" = gastos pagados con fecha de hoy y SIN `fecha_pago` (lo diferido/pendiente ya se descontó como pendiente). Así pagar hoy una cuota pendiente no cambia el número (probado).
- Probado con backend falso (Playwright): 4 casos de Edu (con sus datos) coinciden; 320 px y letra muy grande sin desborde. NO probado: micrófono real ("Decirlo en voz alta" abre Nuevo movimiento y toca el botón de voz a los 350 ms), iPhone, datos reales, modo oscuro del Inicio.
- Abiertos: "Movimientos" se corta ("Movimie…") con 6 botones a 360 px; "Hoy no gasté nada" solo muestra un aviso (no guarda); falta fijar si el Inicio es para todos o solo para el primer ingreso (pregunta a Edu en la bitácora).

## Barra de 4 botones + Más + voz flotante (23/12/2026, sw.js v232) — PUBLICADO 23/12 18:40
- Pedido de Edu (bitácora 23/12): app más simple y amigable; entrada fácil sin Situación ni Ajustes. Revisada la app AhorrAR (captura de Edu) para tomar ideas.
- Celular (< 700 px): barra Inicio · Movimientos · Agregar · Análisis · **Más**. "Más" (`#btnMas`) abre la hoja `#hojaMas` con Situación y Ajustes (Baja/Arrepentimiento siguen en Ajustes). En PC (≥ 700 px) el menú lateral sigue con todo: Situación y Ajustes llevan `.nav-pc`, Más `.nav-cel`. "Más" queda activo cuando se está en Situación o Ajustes (`irAVista`).
- Botón flotante **Voz** (`#vozFlota`): solo en Movimientos y Análisis; abre Nuevo movimiento y toca el micrófono (igual que "Decirlo en voz alta"). Falta probar con micrófono real e iPhone.
- Inicio: tarjeta **Mis cuentas** (total + cada cuenta, link "Ver todas" a Situación); solo si ya cargó saldos.
- "Movimientos" ya no se corta (flex 1,35 en celular). Probado con backend falso a 390, 360 y 320 px (letra muy grande) y en PC: sin desborde ni errores.
- Sin publicar: falta el "sí" de Edu/Marcelo tras ver capturas. Inicio nuevo (v231) y esto (v232) salen juntos.

## Inicio con el diseño de Edu (24/12/2026, sw.js v233) — PUBLICADO 24/12
- Edu (bitácora 24/12): lo publicado (v231) estaba "muy lejos de lo planteado"; mandó dos pantallas de referencia (con y sin cuentas cargadas). `renderInicio()` rehecho igual: saludo "Hola, {nombre}" (Ajustes → Mi nombre; sin nombre dice "Hola") + etiqueta "N días seguidos"; tarjeta verde "HOY TE QUEDAN $X de $Y por día" con anillo "% usado hoy" y mensaje (amarillo/rojo según el estado; "HOY TE PASASTE" si se pasó; "ESTE MES Faltan $X" si lo pendiente supera lo que hay, con línea de cobros); "Cargá un gasto" con 3 botones (Por voz, Escanear QR, Escribir) y "Hoy no gasté nada" (solo aviso, decisión de Edu); aviso "Ingasto te avisa" del próximo vencimiento (hasta 7 días); "Cuánto tengo realmente" con Tengo / Me deben / Debo (los cuadritos van redondeados al peso); "Se viene" (próximos 15 días, 3 pagos con ícono y "en N días"); "Tu semana" (últimos 7 días contra los 7 anteriores, con barras y "Lo que más pesó"). Sin cuentas cargadas: tarjeta "EMPEZÁ POR ACÁ" con botón "Cargar mis cuentas" (lleva a Situación). Se sacó la tarjeta "Mis cuentas".
- REGLAS QUE ELEGÍ YO (confirmar con Edu): **días seguidos** = días consecutivos con al menos un movimiento no pendiente cargado con fecha ese día (si hoy todavía no cargó, cuenta desde ayer; se muestra desde 2). **"De sobra a fin de mes"** = (Tengo − pendiente hasta fin de mes) − ritmo × días que quedan después de hoy; ritmo = promedio diario de gastos "del día" (sin cuotas ni pagos pendientes) de hasta 14 días antes de hoy, con mínimo 3 días de historia; sin historia muestra "Desde mañana: $X por día". **Esta semana** = últimos 7 días, no lunes a domingo.
- Probado con backend falso (Playwright): casos verde, amarillo, rojo, "Faltan", sin cuentas; 320 px con letra muy grande y 360 px con grande sin desborde; modo oscuro; PC; el botón Escanear QR abre Nuevo movimiento. NO probado: datos reales, micrófono, cámara/QR real, iPhone, portugués e inglés en pantalla.

## Arreglos del Inicio (24/12/2026, sw.js v234) — PUBLICADO 24/12
- Edu avisó (audio 24/12): al entrar se veía un instante la pantalla vieja (encabezado del mes de Movimientos) y recién después saltaba al Inicio. Causa: `#app` se mostraba antes de cargar los datos y `modo-situacion` se ponía recién en `irAVista`. Arreglo: `#app` arranca con la clase `modo-situacion` en `index.html` y, al mostrarla, se ocultan todas las vistas hasta que `irAVista("vistaInicio")` pinte el Inicio.
- Marcelo (celular, letra grande): "Faltan $ 719.583" se partía en dos renglones. `.ini-num2` ahora usa `min(36px*letra, 10vw)` y el importe va en `<span class="nw">` (nunca se corta en medio).

## Centavos en Inicio (25/12/2026, sw.js v235) — PUBLICADO 25/12 (decisión de Marcelo como dueño; Edu todavía debe revisar el cambio a 3 filas)
- Marcelo (25/12): los centavos importan para algunas personas y monedas. Inicio ya no redondea los importes reales: "Faltan", "Tengo", "Me deben", "Debo" y "pasado por" usan `formatoMonto` (centavos solo si existen). Las estimaciones por día (te quedan hoy, por día, de sobra) siguen enteras, salvo que sean montos chicos (< 100: dólares, euros), donde llevan centavos (`calcularDia`: `cent`/`est`).
- "Cuánto tengo realmente": en celular (≤ 540 px) Tengo / Me deben / Debo pasan a 3 filas (con centavos no entran en 3 columnas). El total grande usa `min(36px*letra, 8,6vw)` con `nowrap` para que el signo "−" no quede solo. Diferencia con la pantalla de referencia de Edu: avisarle.

## Arreglo filas "Cuánto tengo realmente" (25/12/2026, sw.js v236) — PUBLICADO 25/12 (decisión de Marcelo como dueño)
- Marcelo (captura del celu, 25/12 20:49): con importes de 7 cifras + centavos ("$ 6.120.492,18") el importe de la fila Tengo se salía del recuadro. Ahora la fila admite `flex-wrap`, el importe va a 16px*letra con `margin-left:auto` y, si no entra junto al nombre, baja a otro renglón. Probado a 320–412 px y letra Normal/Grande/Muy grande.
- Verificado con los números reales de Marcelo: Tengo 6.120.492,18 − Debo 6.840.076,08 = −719.583,90 = "Faltan" del Inicio.

## Notas 27–30/12/2026 (sin cambios en la app; sw.js sigue en v236)
- **Recorrido guiado (prototipo, NO está en la app):** artifact "Recorrido guiado de Ingasto" (Design de Claude), 6 pasos con datos inventados y para tocar: 1 qué es, 2 anotar un gasto, 3 cuánto podés gastar hoy (semáforo verde/amarillo/rojo), 4 cuentas, 5 lo que se viene, 6 crear cuenta. Marcelo probó los pasos 1 a 5 en la compu (28/12) y los números cierran. Amarillo del semáforo: claro con letra oscura (antes se veía marrón). Idea: que corra antes de crear la cuenta, sin guardar nada y sin cargar datos de ejemplo en cuentas reales. Falta: probar en celular, versiones pt/en, y que Edu lo vea (bitácora 28/12). Plan: después de los 3 pasos del primer inicio, "Guiame paso a paso" (lista de tareas en Inicio) o "Ya sé usarla"; primer gasto más corto; video de 1 minuto.
- **Dudas abiertas de Inicio (esperan a Edu):** texto de "Se viene" cuando hay deuda vencida (Debo incluye vencidos y "Se viene" solo lo futuro ≤15 días: hoy dice "No tenés pagos pendientes" aunque Debo sea grande); aviso de datos desactualizados; tarjetas de crédito con fecha de pago futura (punto 11); nombre "Por voz" vs "Decirlo en voz alta".
- **Prórroga de la prueba (preparada, NO ejecutada):** vence el 14/1/2027. Alargarla pide cambiar `REINICIO_PRUEBA` en 3 lugares a la vez: `trial_vigente()` en Supabase, `js/app.js` y `panel.html` (solo con el SQL la app seguiría diciendo "prueba vencida"). SQL listo en `supabase/sql/trial-reinicio-07-01.sql` (propone 7/1/2027: las pruebas pasan a vencer el 6/2/2027). Decidir antes del 7/1 si hay plan gratis o se alarga.
- **Azure:** el crédito gratis de USD 200 vence cerca del 3/1/2027. Marcelo no lo habló con Edu (fiestas). Si vence, la voz cae a la del aparato. Mantener SIEMPRE F0.

## Novedades 30–31/12/2026 (sw.js v240)
- v237 Inicio: "Empezá por acá" solo si no hay plata en ninguna cuenta (antes miraba solo `saldo_inicial`; cuentas con la plata por movimientos lo mostraban mal).
- v238 Inicio: cartel rojo "Ojo, tenés pagos vencidos" (pendientes con `fecha_pago` pasada, botón "Revisar" → Situación; `inVenc*` en es/pt/en). "Se viene" dice "Nada vence en los próximos 15 días" si hay vencidos y nada próximo (cierra la duda de arriba). Faltan: "Hoy no gasté nada" para los días seguidos (decide Edu).
- v239 Al cambiar el idioma se vuelve a pintar Inicio/Situación (antes el contenido quedaba en el idioma anterior hasta cambiar de pantalla): `actualizarTextosDinamicosIdioma()`.
- v240 PC (≥ 700 px): `.contenido` ocupa todo el ancho a la derecha del menú (antes era una columna de 640 px y la rueda no funcionaba sobre el espacio vacío); las tarjetas siguen centradas con el mismo ancho (variable `--cw`, al final de `css/tema.css`). Celular sin cambios (40 capturas idénticas). Publicado por decisión de Marcelo como dueño; Edu debe revisar.
- **Notificaciones (decidido 30/12 por Edu y Marcelo, sin construir):** 1 por día como máximo; hora que elige cada persona en Ajustes (9:00 por defecto); sin importes salvo opción apagada de entrada; no avisar si ya cargó hoy; vencimientos agrupados; corte tras 3 avisos sin respuesta; permiso pedido una sola vez en buen momento. Orden: 1) cartel dentro de la app (hecho en v238), 2) push de utilidad (claves VAPID las carga Marcelo/Edu directo en Supabase, nunca por chat; Privacidad/Términos; iPhone solo con la app instalada en la pantalla de inicio), 3) reactivación (mail pide verificar ingasto.com en Resend y consentimiento).
- `movimientos.creado_en` (timestamptz, UTC) guarda la hora de carga: sirve para aprender el horario de cada persona (restar 3 h; ignorar cargas en bloque: Excel, cuotas, fijos).
- Acceso: a Supabase se entra con GitHub (ompineyro-hash) y además tiene su propia verificación en dos pasos (entrada "Supabase" de Google Authenticator). La contraseña de GitHub se cambió el 30/12; Marcelo guardó los códigos de recuperación en papel.
- Pendiente de Marcelo/Edu: espacio vacío en PC → boceto de Inicio en dos columnas (decide Edu); hoja "Más opciones" del celular (Marcelo tiene una "sensación rara", la explica al final; además la hoja no tiene scroll propio: con letra Muy grande en celulares chicos puede cortarse); revisar sus 3 pagos vencidos ($ 6.840.076,08).
- Antes del 7/1/2027 decidir la prórroga de la prueba (SQL listo en `supabase/sql/trial-reinicio-07-01.sql`, más `REINICIO_PRUEBA` en `js/app.js` y `panel.html`); crédito de Azure vence cerca del 3/1/2027.
