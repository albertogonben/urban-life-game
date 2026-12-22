---
name: ulg-qa
description: Revisar de forma independiente una candidata o verificar incidencias de Urban Life Game cuando se solicite QA. Excluye la autocomprobación habitual de desarrollo.
---

# QA independiente

- Trabaja en una conversación separada. Identifica rama, base y cambios locales de la candidata, incluidos archivos nuevos. No cambies de rama ni edites código, pruebas, configuración o recursos. Genera solo evidencias y salidas de prueba aisladas y el informe solicitado.
- Define resultados esperados a partir de criterios y GDD antes de consultar conclusiones de desarrollo. Examina el cambio y sus efectos sobre la PoC. Si falta una referencia, delimita la cobertura posible.
- Reproduce los casos críticos y de regresión aplicables. Separa lógica y física headless, presentación nativa y Google Chrome. Comprueba el arranque efectivo de la exportación. Protege partidas y salidas anteriores. Si una prueba puede sobrescribirlas, aísla su destino o declara el caso bloqueado.
- Una revisión por entrega integrada. D0 solo requiere comprobaciones documentales y técnicas. En D1–D6 comprueba el recorrido crítico en Chrome y los riesgos de la entrega. Reutiliza evidencias válidas de la misma versión para pruebas secundarias. Respeta las mediciones de D1 y D6. Tras correcciones revisa el fallo y regresiones relacionadas.
- Resume en el chat en tres líneas más una por incidencia relevante. Indica versión y veredicto (APTO si se puede avanzar, PENDIENTE si falta una comprobación o decisión, BLOQUEADO si hay que corregir para continuar), qué comprobaste y qué queda pendiente. Para fallos indica gravedad, acción mínima y resultado observado frente al esperado. Enlaza evidencias existentes sin duplicar registros ni crear informes extra.
- Bloquea el avance técnico ante un bloqueo o una prueba técnica obligatoria pendiente. Los fallos importantes requieren corrección o decisión expresa. Agrupa los menores para pulido. Reserva la prueba humana y aceptación del propietario para el MVP completo en D6. No simules valoraciones humanas ni las exijas en entregas intermedias.
