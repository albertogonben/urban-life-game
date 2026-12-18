 > Archivo de pruebas de 0.0.2. Para la entrega actual consultar [QA](QA_REPORT.md).

# Especificación PoC 0.0.2

| ID | Criterio observable | Implementación / comprobación |
|---|---|---|
| POC-01 | Calle urbana con 6–10 edificios, aceras, pasos y mobiliario | 8 edificios del kit Rivermont con escaparates y rótulos, vía secundaria visual, 2 pasos, árboles, bancos, farolas, papeleras, jardineras y 2 coches; biblioteca Blender → GLB |
| POC-02 | Humanoide Low Poly con reposo, caminar y correr | Rivermont v5, 22 huesos y AnimationPlayer con idle/walk/run importados |
| POC-03 | WASD relativo a cámara, Shift, gravedad, orientación, Escape y clic | CharacterBody3D; aceleración y frenada; pruebas de distancia y entrada |
| POC-04 | Órbita horizontal, vertical limitada, seguimiento y protección | SpringArm3D con esfera, margen 0.22 m, near 0.12 m; retracción comprobable junto a fachada |
| POC-05 | Obstáculos y límites sólidos | Capa de mundo 1; cajas/cilindros/cápsula; pruebas de edificio, coche, árbol, banco, farola, límite y suelo |
| POC-06 | Un NPC estático coherente | Escena reutilizable, sin IA ni diálogo |
| POC-07 | Ambiente diurno compatible con web | Cielo procedural, luz direccional y ambiente; sin ciclo temporal |
| POC-08 | Nombre, versión, controles y FPS con interruptor | HUD en español; F3 alterna FPS |
| POC-09 | Godot 4.8, Compatibility, GDScript, web sin hilos, ZIP raíz | Preset Web y scripts export/package/serve |

Aceptación técnica: importación sin errores, pruebas de movimiento y colisión aprobadas, exportación completa, HTTP local y ZIP verificables. Validación gráfica: navegador real, carga WebGL, ratón, Escape/recaptura, caminar/correr, interfaz. Objetivos orientativos 1280×720, 60 FPS deseados y mínimo 30 estables; preferiblemente <50 MB. No se declaran logrados sin medición.

Fuera de alcance: todas las mecánicas de MVP, interiores, sistemas de progresión o persistencia, servicios y futuras versiones. La valoración estética, ergonomía y sensación de juego pertenece al propietario.

## Ampliación visual VIS-01 a VIS-18

Cámara próxima, rueda entre 1.8 y 6 m, R para restablecer y SpringArm esférico; se conserva WASD/Shift/Escape/clic/F3. Cuatro tipologías y comercios decorativos, tres árboles, losas, registro de carretera, terraza, pizarra y skyline. Mismo mapa, un NPC en reposo y dos vehículos estáticos. Luz diurna cálida única; HUD compacto V0.0.2. Todos los modelos visibles proceden de Blender → GLB. No se implementan sistemas del MVP. Evidencias y límites en QA_REPORT.md y POC_V0.0.2_CHANGELOG.md.
