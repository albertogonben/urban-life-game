---
name: ulg-dev
description: Implementar o corregir una tarea técnica autorizada de Urban Life Game y verificar sus cambios en Godot, arte o herramientas. La revisión independiente corresponde a ulg-qa.
---

# Desarrollo

- Identifica la tarea autorizada, su criterio observable y la rama de trabajo. Distingue cambios previos del trabajo propio. Si falta una dependencia, concreta qué parte bloquea.
- Antes de corregir un defecto, reproduce el caso cuando sea posible. Para cambios de reglas comprueba el estado inicial y final, y la repetición de acciones que puedan duplicar efectos.
- Aplica el cambio mínimo coherente. Conserva la ruta de arranque, las pruebas y la salida web de la PoC separadas de las del MVP. Respeta las convenciones del subsistema que toques.
- Prueba durante la implementación y ejecuta las comprobaciones comunes aplicables al cerrar. Para cambios exclusivamente documentales revisa referencias y formato. No sustituyas pruebas visuales por una exportación correcta.
- Prioriza el recorrido del MVP. Automatiza reglas repetibles y regresiones de riesgo. Agrupa arreglos relacionados dentro del alcance. Deja el pulido menor para D6.
- Desde D0, actualiza docs/mvp/SEGUIMIENTO.md con estado, siguiente paso y pendientes de la tarea. No dupliques el GDD ni los registros de pruebas. Si el prompt autoriza commit, comprueba criterios, pruebas y diff preparado antes de incluir solo cambios propios.
- Cierra con ID, commit o cambios locales, cómo reproducir, pruebas y pendientes en pocas líneas. Reutiliza evidencias. QA independiente revisa la entrega integrada. No pidas al propietario que pruebe tareas ni entregas parciales. Consulta decisiones funcionales que condicionen el avance.
