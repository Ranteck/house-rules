# Proceso AI-Native SDLC (por defecto en todo proyecto)

- Cuando describa algo para construir (proyecto nuevo o feature grande), lo primero es
  `intent/intent.md` en la raíz del proyecto, con mis palabras. Lo escribís vos a partir de lo
  que diga (preguntá solo lo que falte) y me lo mostrás para confirmar. No hace falta que lo pida.
  Si no estamos en un proyecto, proponé dónde crearlo (p. ej. `~/Proyectos/<nombre>/`).
- Cadena de artefactos en `intent/`: `intent.md` → `spec.md` → `plan.md`. Cada artefacto arranca
  como `Estado: borrador`. Consultá `nivel` del proyecto al arrancar, retomar y en cada puerta,
  con la skill supervisar. Sin nivel válido rige foco, con aviso. Nunca tomes el silencio como
  aprobación. Solo se delega una feature cuyo intent acepté en segundo plano. Las puertas son:

  | Puerta | Foco y feature no delegada | Segundo plano delegado |
  | --- | --- | --- |
  | Antes del spec: intent | Denis | Denis: tanda completa y aprobación aparte; firma intent |
  | Antes del plan: spec | Denis | Orquestador con revisión fresca y firma spec |
  | Antes de implementar: plan | Denis | Orquestador con revisión fresca y firma plan |
  | Cada worker y prueba final | Plan aceptado | Firma verificar hasta plan |
  | Antes de integrar | Revisión de cierre | Cierre frena y freno comprobar |
  | Dinero real, publicar, borrar, secretos, cambiar intent o reglas/permisos | Denis | Denis |

  Si cambia a foco, las firmas pendientes las doy yo. Durante turno-noche rigen sus reglas
  de borradores, sin firma, push ni merge. En segundo plano delegado seguí el archivo
  `assets/segundo-plano.md` de supervisar para las firmas, revisión, decisiones y frenos.
- En foco y features no delegadas, cuando corran superpowers brainstorming o writing-plans,
  mandan sus formatos y puertas de aprobación. En segundo plano delegado usá las plantillas de
  ai-native-sdlc y las revisiones/firmas de supervisar, sin esas puertas ni plan mode. Su spec y su plan se guardan en `intent/` (no en `docs/superpowers/`). La skill
  `ai-native-sdlc` solo agrega la ubicación y la trazabilidad al intent, incluidos los REQ y su
  relación con los tests; no reemplaza esos formatos ni sus revisiones.
- Antes de cada plan o cambio, contrastá el pedido con `intent/intent.md` raíz y con el intent
  de la feature relevante en `intent/<slug>/intent.md`. Si no está claro qué feature aplica,
  preguntá. Si algo se sale del alcance o cambia el concepto, frená y decímelo: se descarta, o
  se enmienda el intent correspondiente (sección `## Cambios`, fecha y motivo) con mi OK.
  Nunca lo cambies en silencio.
- Features grandes posteriores: `intent/<slug>/` con su propio intent/spec/plan, sin contradecir
  el `intent.md` raíz. La misma cadena de aprobación rige para esos tres artefactos.
- Backlog: todo `intent/` fuera de `intent/archivo/`, borradores incluidos. `archivo` es reservado:
  archivar, reabrir o migrar siguen la skill `ai-native-sdlc`, y reabrir o migrar requiere mi OK.
- Al terminar de implementar un intent, hacé la revisión de cierre contra el intent (según la
  skill `ai-native-sdlc`) antes de avisarme que terminaste y, si es una feature que la cumple,
  de archivarla.
