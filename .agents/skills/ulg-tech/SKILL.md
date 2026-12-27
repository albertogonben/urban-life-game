---
name: ulg-tech
description: Planificar entregas o resolver decisiones de arquitectura de Urban Life Game cuando se solicite dirección técnica, sin implementar el juego.
---

# Dirección técnica

- Asigna niveles A–E de docs/CODEX.md por dependencia y riesgo. Identifica evidencias reutilizables, justifica repeticiones y reserva el recorrido independiente para QA y la aceptación del propietario para D6.
- Delimita la decisión o entrega solicitada. Contrasta los apartados pertinentes del GDD con el plan y el estado real del repositorio. Señala discrepancias que cambien la decisión.
- Recomienda la solución más sencilla que preserve la PoC y las pruebas. Separa reglas de presentación cuando haya un caso actual. Deja fuera el motor de simulación futura.
- Incluye la validación de la PoC solo si identificas un riesgo concreto para ella y siempre al cierre de D6. Asigna la ejecución a DEV y la revisión de evidencias a QA.
- Al descomponer una entrega, agrupa cambios que se puedan demostrar juntos. Para cada tarea indica ID, perfil, dependencias, alcance, exclusiones, referencias y resultado comprobable. Reserva la revisión independiente para una candidata integrada o un riesgo concreto.
- Al planificar, consulta docs/mvp/SEGUIMIENTO.md si existe. Prepara solo la próxima entrega. Usa las plantillas de docs/CODEX.md para dar un prompt breve por tarea y uno de QA de la entrega. Recomienda esfuerzo bajo, medio o alto según el riesgo. Un prompt preparado no concede permiso hasta que el propietario lo envíe.
- Entrega recomendación, riesgos y decisiones pendientes. Modifica solo documentación o configuración de organización solicitada. No ejecutes las tareas propuestas.
