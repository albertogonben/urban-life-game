# Urban Life · Tareas de Codex

Abre una conversación en la copia del proyecto por cada tarea. Sustituye los campos entre corchetes y utiliza una sola plantilla. El identificador puede ser breve, por ejemplo, ORG-02. Una entrega puede reunir varias tareas. Mantén las correcciones menores de la tarea activa en el mismo hilo.

Las [reglas comunes](../AGENTS.md) se aplican a los tres perfiles. Si Codex no muestra la Skill, indica la ruta de su SKILL.md en el prompt. Los perfiles guían el trabajo y comparten los permisos de la sesión. La revisión independiente requiere otra conversación.

## Del plan al juego

1. TECH divide solo la próxima entrega en tareas demostrables. El propietario aprueba el alcance. Basta con una lista breve y el prompt de cada tarea como ficha.
2. Desde la última versión aceptada de `main`, crea una rama por entrega, por ejemplo `codex/d1-primer-reparto`. Reutiliza esa rama y la misma copia local en las conversaciones siguientes. Trabaja en una tarea cada vez.
3. DEV comprueba rama, estado y dependencias antes de editar. Con permiso expreso en el prompt de la tarea, cierra cada tarea implementada con un commit local en inglés, por ejemplo `feat(d1-t03): implement interior transitions`. Revisa lo preparado para commit. Si hay cambios mezclados que no puedes aislar o fallan comprobaciones obligatorias, conserva el trabajo e informa sin hacer commit.
4. QA revisa la entrega integrada en su rama. Reutiliza las pruebas válidas de DEV y prioriza la integración, el recorrido crítico y los escenarios omitidos. DEV agrupa correcciones relacionadas y QA vuelve a comprobar solo lo afectado. En D0–D5 basta el cierre técnico. El propietario interviene en decisiones necesarias y reserva su prueba y aceptación funcional para el MVP completo en D6.
5. Con autorización expresa del propietario para cada operación, sube la rama y abre una PR por entrega hacia `main`. Resume el commit revisado, las pruebas y los problemas conocidos. Facilita el enlace y deja la PR pendiente del propietario. Si cambia la candidata, revisa el impacto. Solo el propietario fusiona manualmente desde GitHub mediante Merge Commit. Codex nunca fusiona PR ni activa la fusión automática.
6. Tras la fusión manual, al preparar la siguiente entrega, Codex puede comprobar el estado local, actualizar la referencia origin/main y sincronizar main solo por avance rápido (`git merge --ff-only origin/main` desde main). Ante divergencia o riesgo de perder cambios, conserva el trabajo e informa.

Prioriza el recorrido jugable del MVP. Documenta en español solo lo necesario para reproducirlo, corregirlo o continuar. Reutiliza el informe de entrega cuando exista.

## Dirección técnica · [ulg-tech](../.agents/skills/ulg-tech/SKILL.md)

```text
$ulg-tech · [ID y título]
Planifica [entrega]. Consulta seguimiento, plan y apartados relevantes del GDD.
Respeta [restricciones]. Queda fuera [exclusiones].
Da prompts listos para DEV y QA con esfuerzo recomendado.
Incluye la PoC solo por riesgo concreto y siempre al cierre de D6.
Limítate a una propuesta en el chat.
```

## Desarrollo · [ulg-dev](../.agents/skills/ulg-dev/SKILL.md)

```text
$ulg-dev · [ID y título]
Autorizo únicamente [cambio delimitado] en [rama específica].
Base y dependencias [referencias, estado previo, apartados del GDD].
Queda fuera [exclusiones]. Verifica [criterios observables y regresiones].
Elige niveles A–E por riesgo, reutiliza evidencias y justifica repeticiones.
Valida la PoC según AGENTS.md solo si el cambio puede afectarla
y siempre al cierre de D6 sobre la candidata final.
Si se cumplen los criterios y pasan las pruebas aplicables, autorizo
un commit local solo con los cambios propios de esta tarea.
Sin push, PR, fusión ni publicación.
Registra o enlaza en el seguimiento la versión probada, casos o comandos,
entorno, resultados y pendientes. Indica el commit o el motivo de no hacerlo
y cómo probar el resultado.
Detente al cerrar esta tarea.
```

## Revisión independiente · [ulg-qa](../.agents/skills/ulg-qa/SKILL.md)

```text
$ulg-qa · [ID de revisión]
Evalúa [entrega o corrección] en [rama, base y cambios locales incluidos].
Define lo esperado según [criterios y apartados del GDD].
Antes de probar, revisa el seguimiento y reutiliza las evidencias válidas de DEV.
Prioriza [integración, escenarios omitidos y riesgos de regresión].
En D1–D6 verifica con Playwright el arranque y el recorrido crítico en Google Chrome.
Exige pruebas de la PoC solo por riesgo concreto o al cierre de D6.
Reutiliza las de DEV si cubren la candidata, también en ese cierre.
Justifica las repeticiones según $ulg-qa. Tras una corrección limita
la revisión al fallo y las regresiones relacionadas.
Usa [destino aislado para evidencias si procede].
Resume en el chat en tres líneas más una por incidencia relevante.
Indica versión y veredicto (APTO, PENDIENTE o BLOQUEADO),
pruebas ejecutadas, evidencias reutilizadas y pendientes.
Conserva la candidata sin cambios.
```

## Correcciones

```text
$ulg-dev · [ID y rama]
Corrige solo [incidencias de QA]. Reproduce los fallos, comprueba
la solución y las regresiones relacionadas. Aplica la regla de AGENTS.md
para la PoC solo por riesgo concreto o al cierre de D6. Registra o enlaza en el
seguimiento la versión probada, casos, entorno, resultados y pendientes.
Si se cumplen los criterios y pasan las pruebas aplicables, autorizo
un commit local exclusivo de esta tarea. Sin push, PR, fusión ni publicación.
Resume resultado, pruebas y commit.
```

## Selección de pruebas del MVP

Elige por dependencias y riesgo. Los niveles se combinan según el caso. Antes de ejecutar, contrasta versión, cambios posteriores, entorno y criterios con el seguimiento. Prohibido repetir sin indicar qué evidencia falta, qué cambió, qué regresión se teme o qué recorrido verifica QA de forma independiente.

Desde la raíz en Windows PowerShell 5.1 con `GODOT_PATH` configurado, usa `.\tools\Mvp.ps1` seguido de los argumentos de la tabla.

| Nivel | Cuándo y cómo |
|---|---|
| A · Lógica y física headless | `Validate -Scope Rules` comprueba MIS-001 y las reglas de inventario. `Validate -Scope Storage` cubre autoguardado de resultados, puntos anteriores, ranuras, recuperación y migración en memoria. Ambos evitan la importación 3D. `Validate -Scope Route` importa y comprueba física y recorrido con Lu, o añade `-Nico` o `-Diego`. |
| B · Integración | Para mundo, cámara, puertas, interacción y sesión usa Route. Si cambian reglas y guardado junto a la escena, hay dependencias transversales o dudas, usa `Validate` completo. Con varios modelos cubre los casos comunes una vez y añade solo Route por modelo afectado. |
| C · Gráficos nativos | Ante cambios visuales usa `Run` y revisa las vistas afectadas. Para el ensayo de movimiento y capturas usa por ejemplo `Run -Diego -QuitAfter 1050`. Mantén las comparaciones artísticas exigidas. |
| D · Web | Playwright con Google Chrome visible por riesgo web o entrega integrada. QA en conversación independiente ejecuta arranque y recorrido crítico en D1–D6 y cubre los criterios adicionales de la entrega. |
| E · Interacción de Codex | Solo si la automatización no resuelve una necesidad concreta. Identifica el límite y restringe la intervención en Chrome al caso pendiente. |

### Web y evidencias

Reutiliza la salida compatible. Para reconstruir usa `Export` directamente. Incluye importación, Validate completo, paquete y avisos. `Export -StorageProbe` genera una variante instrumental separada para ranuras y migración. Cada variante valida su propia copia. Evita encadenar Validate con Export sin motivo. Conserva los comandos directos de Node si procede.

- Con Node, Playwright (`PLAYWRIGHT_MODULE` si procede) y el origen estable `http://127.0.0.1:8070/`, ejecuta una suite cada vez. Para `Web -Suite Journey` inicia antes `Serve` en otra consola con la exportación correspondiente. Comprueba el recorrido, captura y liberación del ratón y foco. `Web -Suite Nico` o `Diego` también necesitan Serve y FFmpeg para la evidencia visual.
- Con puerto libre, `Web -Suite Persistence` comprueba cierre y reapertura real, `Faults` fallos web y `Performance` mediciones de D1 y D6. Con la variante instrumental usa `Saves` para recuperación y concurrencia entre pestañas y `Migration` para migración. Estas suites gestionan su servidor. Conserva los reinicios y pestañas que exige cada caso.
- Para las ranuras usa `Run -Games` en Godot y `Web -Suite Games` sobre la exportación ordinaria con puerto libre. Añade `-Captures` a la prueba web para revisar las fichas. Para comprobar el paso de la edición al control del jugador ejecuta por separado `node tests/mvp/games.cjs --focus` con el mismo PCK y el puerto libre.
- Para inventario y catálogo usa `Run -Stock` y `Web -Suite Stock`. La prueba en Chrome necesita `Serve` y revisa las pantallas, el foco y el regreso al juego sin recargar la partida.
- Para MIS-002 usa `Run -Boxes` para la mochila llena y el cierre forzado. Con `Serve`, `Web -Suite Boxes` recorre las dos misiones, comprueba los puntos manual y automático tras reabrir Chrome y verifica que una pestaña con progreso anterior no los sobrescriba.
- Para MIS-003 usa `Run -ListMission` para comprobar los diálogos, el crédito, el adelanto y la caducidad en Godot nativo. Con `Serve`, `Web -Suite ListMission` recorre el tutorial, comprueba la compra y reabre su resultado en Chrome. Añade `-Captures` para revisar la oferta, el objetivo y el aviso final.
- Para el ciclo diario usa `Run -Daylight` para comparar la plaza, las ventanas y el cierre de Mercado Brisa en Godot. `Web -Suite Daylight -Captures` inicia su servidor y comprueba el recorrido nocturno, el foco, el guardado real, la concurrencia y la recarga en Chrome. Usa un puerto libre.
- Para MIS-004 usa `Run -Mail` para revisar la oferta, el destinatario, la recompensa y la espera en Godot. `Web -Suite Mail -Captures` inicia su servidor y comprueba el reparto nocturno por una ruta medida, la pausa, el guardado y la reapertura de Chrome. Usa un puerto libre.
- Para MIS-005 usa `Run -Urgent` para revisar las ofertas del repartidor, los cuatro puntos y los avisos de entrega y caducidad. `Web -Suite Urgent -Captures` inicia su servidor en un puerto libre y recorre el encargo nocturno con la mochila llena al aceptar. Comprueba el foco, el ratón, el guardado, la concurrencia y la reapertura de Chrome.
- Para MIS-006 usa `Run -Weekly` para revisar la oferta de la vecina, la elección del importe del préstamo, la compra y la entrega. `Web -Suite Weekly -Captures` inicia su servidor en un puerto libre y comprueba la compra parcial, el foco, el ratón, el guardado, la concurrencia y la espera al reabrir Chrome.
- Para la población de 07F usa `Run -District` y revisa mercado y exteriores. Tras `Export`, `Web -Suite District -Captures` prueba 10 decorativos durante la guía y 20 de día y noche. `Web -Suite Map -Captures` comprueba el mercado y la vecina con 15. Ambas suites levantan su servidor. En el navegador de QA usa `?qa=1&population=10`, `15` o `20`. Sin ajuste se usan 15.
- Para el mapa y el minimapa usa `Run -Map` para comprobar los destinos de los seis encargos, el trazado, la pausa y las vistas de día y noche. `Web -Suite Map -Captures` inicia su servidor en un puerto libre y recorre el primer reparto con los controles del mapa, el foco, la captura y liberación del ratón, el guardado, la concurrencia y la reapertura.
- Para el teléfono usa `Run -Phone` para comprobar las cuatro apps y la navegación entre la mochila, la ficha y el mapa. `Web -Suite Map -Captures` cubre además los dos accesos al mapa desde el teléfono, el regreso a la pantalla de origen y el control al cerrar.
- Para GDD-145, usa `Run -Menu` y `Run -Pause` en Godot nativo y `Web -Suite Menu -Captures` y `Web -Suite Pause -Captures` en Chrome visible. Menu comprueba Esc de Chrome mediante una pulsación de Windows, con Chrome en primer plano. En Configuración, Arriba y Abajo seleccionan, Izq. y Der. ajustan, Intro alterna la pantalla completa y Esc vuelve al origen.
- Para 07H usa `Export` con [la prueba de integración](../tests/mvp/audio_route.gd) incluida y después `node tests/mvp/games.cjs --audio --port=8079`. El [ensayo](../tests/mvp/audio.cjs) levanta Serve y registra la salida estéreo de Web Audio en Chrome visible. Permite aislar un caso con `--case=parcel`, `list`, `mute`, `garden` o `expiry`. El último espera el plazo real de la recogida. El volumen general se ajusta en Configuración y se comparte durante la sesión de aplicación.
- Ningún nivel sustituye criterios obligatorios. Verifica exportación, persistencia real, concurrencia, puntero, foco y recorrido en la candidata correspondiente. No abras Chrome solo para repetir reglas en memoria. Los cambios visuales web requieren también revisión web.
- Lee primero la línea final y `builds/mvp/qa/runs/<ejecución>/summary.json`. Contrasta el hash del PCK con la exportación, confirma servidor y versión, y precisa en seguimiento los cambios locales o la base de copias sin Git. Distingue selección, ejecución y omisiones. Un fallo obliga a revisar el paso interrumpido. Consulta solo el fragmento relevante del log local. Para automatización externa usa `powershell.exe -NoProfile -File .\tools\Mvp.ps1 ...` y comprueba el código de salida.
- Journey, Persistence y Faults omiten capturas rutinarias. Añade `-Captures` cuando aporten evidencia. Se mantienen las de diagnóstico de persistencia y los ensayos visuales específicos. Inspecciona solo vistas clave o anomalías. Los logs por ejecución se conservan aparte de las rutas históricas. Aísla las salidas si necesitas proteger capturas, vídeos o builds previos.

## Seguimiento y consumo

Desde D0, DEV mantiene un único `docs/mvp/SEGUIMIENTO.md` con entrega, rama, próximo paso, tareas y estado, incidencias abiertas y decisiones relevantes. El veredicto de QA queda en el chat y se recoge en el siguiente cambio documental o en la PR. Evita un commit solo para copiar el informe.

El GDD recoge decisiones funcionales aprobadas. El plan recoge propuestas técnicas. Conserva los originales históricos de la PoC. Actualiza solo lo afectado y mantén las licencias en `ASSET_LICENSES.md`.

Lee por apartado o identificador. Resume los logs y reutiliza pruebas válidas para la candidata, incluso de tareas anteriores si los cambios posteriores no afectan al caso ni a sus dependencias. Recomienda esfuerzo bajo para ajustes simples, medio para desarrollo y QA habituales, alto cuando haya riesgo de pérdida de partidas, arquitectura compleja o fallos difíciles de reproducir.

## Cierre

DEV cierra la tarea cuando el resultado se puede reproducir, pasan las pruebas aplicables y quedan registrados los pendientes. QA emite APTO si el recorrido y los criterios obligatorios están verificados sin bloqueos, PENDIENTE si falta comprobar o decidir algo y BLOQUEADO si hay que corregir para continuar. Los fallos importantes requieren corrección o decisión expresa. Deja los menores para D6.

En D6 el propietario prueba el MVP completo antes de la integración definitiva. Valora controles, orientación, progresión, guardado, rendimiento y ganas de repetir.

Al cerrar, usa el informe existente o conserva en el chat un resumen con ID, rama y base, archivos relevantes incluidos los nuevos, pruebas y pendientes. En la siguiente tarea cita el informe o copia solo los datos necesarios. Sin un commit, la rama por sí sola no identifica el contenido probado. Si cambia la candidata, identifica qué debe volver a verificarse.

El cierre técnico y la aceptación funcional no conceden permisos para operaciones Git.
