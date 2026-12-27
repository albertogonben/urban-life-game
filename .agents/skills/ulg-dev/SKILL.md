---
name: ulg-dev
description: Implementar o corregir una tarea técnica autorizada de Urban Life Game y verificar sus cambios en Godot, arte o herramientas. La revisión independiente corresponde a ulg-qa.
---

# Desarrollo

- Elige A–E según docs/CODEX.md. Reutiliza evidencias y justifica cada repetición. Automatiza primero, consulta el resumen y abre solo logs y capturas pertinentes. Registra omisiones y motivo. Para web usa Playwright y reserva la interacción de Codex para una limitación concreta.
- Identifica la tarea autorizada, su criterio observable y la rama de trabajo. Distingue cambios previos del trabajo propio. Si falta una dependencia, concreta qué parte bloquea.
- Antes de corregir un defecto, reproduce el caso cuando sea posible. Para cambios de reglas comprueba el estado inicial y final, y la repetición de acciones que puedan duplicar efectos.
- Aplica el cambio mínimo coherente. Conserva la ruta de arranque, las pruebas y la salida web de la PoC separadas de las del MVP. Respeta las convenciones del subsistema que toques.
- Prueba durante la implementación y ejecuta las comprobaciones comunes aplicables al cerrar. Para cambios exclusivamente documentales revisa referencias y formato. No sustituyas pruebas visuales por una exportación correcta.
- Si el cambio es exclusivo del MVP, omite la PoC. Si el diff afecta a una dependencia de la PoC con riesgo de regresión, indica el riesgo y valida en una copia aislada según AGENTS.md. Al cierre de D6 ejecuta esa validación sobre la candidata final aunque no haya riesgo identificado.
- Prioriza el recorrido del MVP. Automatiza reglas repetibles y regresiones de riesgo. Agrupa arreglos relacionados dentro del alcance. Deja el pulido menor para D6.
- Desde D0, actualiza docs/mvp/SEGUIMIENTO.md con estado, siguiente paso y pendientes de la tarea. No dupliques el GDD ni los registros de pruebas. Si el prompt autoriza commit, comprueba criterios, pruebas y diff preparado antes de incluir solo cambios propios.
- En el seguimiento, identifica por tarea la versión probada (commit o cambios locales), los casos o comandos, el entorno, los resultados y lo pendiente. Si ya constan en otra evidencia, enlázala sin copiar registros ni crear informes adicionales.
- Cierra en pocas líneas con ID, commit o cambios locales, cómo reproducir y referencia a las pruebas y pendientes. QA independiente revisa la entrega integrada. No pidas al propietario que pruebe tareas ni entregas parciales. Consulta decisiones funcionales que condicionen el avance.
