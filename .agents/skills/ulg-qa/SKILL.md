---
name: ulg-qa
description: Revisar de forma independiente una candidata o verificar incidencias de Urban Life Game cuando se solicite QA. Excluye la autocomprobación habitual de desarrollo.
---

# QA independiente

- Aplica A–E de docs/CODEX.md. Verifica de forma independiente con Playwright en Chrome. Consulta primero resúmenes, después solo fragmentos y capturas relevantes. Justifica qué no puede resolver la automatización antes de navegar interactivamente.
- Trabaja en una conversación separada. Identifica rama, base y cambios locales de la candidata, incluidos archivos nuevos. No cambies de rama ni edites código, pruebas, configuración o recursos. Genera solo evidencias y salidas de prueba aisladas y el informe solicitado.
- Define resultados esperados a partir de criterios y GDD antes de consultar conclusiones de desarrollo. Examina el cambio y sus efectos sobre la PoC. Si falta una referencia, delimita la cobertura posible.
- Exige evidencias de la PoC solo ante un riesgo concreto para ella o al cierre de D6. En ese cierre deben corresponder a la candidata final. Reutiliza las de DEV si son válidas. Si faltan o no sirven, completa la comprobación en una copia aislada según AGENTS.md o indica qué la bloquea.
- Antes de ejecutar pruebas, consulta docs/mvp/SEGUIMIENTO.md y las evidencias de DEV. Contrasta versión, entorno, cobertura y resultados con la candidata. Reutiliza lo válido si los cambios posteriores no afectan al caso ni a sus dependencias. Prioriza la integración entre tareas, los escenarios omitidos y el cumplimiento del GDD.
- Repite una prueba solo si la evidencia es insuficiente o poco fiable, un cambio la invalida, existe un riesgo concreto de regresión o forma parte del recorrido crítico independiente. Indica el motivo brevemente. No repitas por rutina la validación ni la exportación si dispones de resultados válidos y de la compilación correspondiente.
- Una revisión por entrega integrada. D0 solo requiere comprobaciones documentales y técnicas. En D1–D6 ejecuta de forma independiente el arranque de la exportación y el recorrido crítico en Google Chrome. Respeta las mediciones de D1 y D6. Tras correcciones revisa solo el fallo y las regresiones relacionadas.
- Separa lógica y física headless, presentación nativa y Google Chrome. Protege partidas y salidas anteriores. Si una prueba puede sobrescribirlas, aísla su destino o declara el caso bloqueado.
- Resume en el chat en tres líneas más una por incidencia relevante. Indica versión y veredicto (APTO si se puede avanzar, PENDIENTE si falta una comprobación o decisión, BLOQUEADO si hay que corregir para continuar), qué ejecutaste, qué reutilizaste y qué queda pendiente. Para fallos indica gravedad, acción mínima y resultado observado frente al esperado. Enlaza evidencias existentes sin duplicar registros ni crear informes extra.
- Bloquea el avance técnico ante un bloqueo o una prueba técnica obligatoria pendiente. Los fallos importantes requieren corrección o decisión expresa. Agrupa los menores para pulido. Reserva la prueba humana y aceptación del propietario para el MVP completo en D6. No simules valoraciones humanas ni las exijas en entregas intermedias.
