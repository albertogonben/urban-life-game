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
En D1–D6 verifica el arranque y el recorrido crítico en Google Chrome.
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

## Seguimiento y consumo

Desde D0, DEV mantiene un único `docs/mvp/SEGUIMIENTO.md` con entrega, rama, próximo paso, tareas y estado, incidencias abiertas y decisiones relevantes. El veredicto de QA queda en el chat y se recoge en el siguiente cambio documental o en la PR. Evita un commit solo para copiar el informe.

El GDD recoge decisiones funcionales aprobadas. El plan recoge propuestas técnicas. Conserva los originales históricos de la PoC. Actualiza solo lo afectado y mantén las licencias en `ASSET_LICENSES.md`.

Lee por apartado o identificador. Resume los logs y reutiliza pruebas válidas para la candidata, incluso de tareas anteriores si los cambios posteriores no afectan al caso ni a sus dependencias. Recomienda esfuerzo bajo para ajustes simples, medio para desarrollo y QA habituales, alto cuando haya riesgo de pérdida de partidas, arquitectura compleja o fallos difíciles de reproducir.

## Cierre

DEV cierra la tarea cuando el resultado se puede reproducir, pasan las pruebas aplicables y quedan registrados los pendientes. QA emite APTO si el recorrido y los criterios obligatorios están verificados sin bloqueos, PENDIENTE si falta comprobar o decidir algo y BLOQUEADO si hay que corregir para continuar. Los fallos importantes requieren corrección o decisión expresa. Deja los menores para D6.

En D6 el propietario prueba el MVP completo antes de la integración definitiva. Valora controles, orientación, progresión, guardado, rendimiento y ganas de repetir.

Al cerrar, usa el informe existente o conserva en el chat un resumen con ID, rama y base, archivos relevantes incluidos los nuevos, pruebas y pendientes. En la siguiente tarea cita el informe o copia solo los datos necesarios. Sin un commit, la rama por sí sola no identifica el contenido probado. Si cambia la candidata, identifica qué debe volver a verificarse.

El cierre técnico y la aceptación funcional no conceden permisos para operaciones Git.
