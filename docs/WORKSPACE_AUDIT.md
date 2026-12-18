# Auditoría y conservación · 18 de diciembre de 2026

## Antes de integrar

Inspección previa de git status en codex/lu-arantes, HEAD 9007a69. ART_DIRECTION.md y ASSET_LICENSES.md tenían cambios locales. Sin seguimiento estaban entregas y scripts parciales de Rivermont, art_lab, investigación, informes, comparativas y evidencias de Street, Character Showcase y Lu. Sin cambios preparados. El árbol inicial tenía 6.064 archivos bajo Rivermont (925 MiB con herramientas), 2.006 en builds (580 MiB), 181 en docs (63 MiB), 41 en art_lab (30 MiB), 46 en assets (5 MiB), 103 en .godot (7 MiB), tres en art (8 MiB), cinco escenas, 16 archivos de scripts, tres de pruebas y diez de herramientas.

Se creó codex/poc-v0.0.3 desde el mismo HEAD sin sustituir el trabajo local. builds/recovery-003 conserva inventory.txt con rutas iniciales fuera de .git, status.txt con el detalle de Git, manifest.json con hashes y 438 archivos cotejados después de copiar, incluidos los cinco GLB de builds/character-casting/models. Se omitieron la caché .godot, binarios de .tools y subdirectorios de builds distintos de character-casting. Las antiguas salidas continúan en sus rutas. Es una copia en el mismo disco, no cubre avería de unidad.

Para recuperar, verificar Get-FileHash contra manifest.json y copiar las rutas relativas de interés a una carpeta de revisión nueva. Comparar antes de restaurar, sin sobrescribir la rama actual. Para ejecutar un Lab.ps1 histórico, reconstruir allí el árbol previo con assets, scripts, scenes, tools, tests, art_lab, docs, project.godot y export_presets.cfg de la copia. Los lanzadores históricos copian el proyecto base 0.0.2 y no son compatibles con la raíz consolidada. El núcleo anterior también está en 9007a69. No depender del remoto para archivos sin seguimiento.

## Clasificación

| Grupo | Rutas y tratamiento |
|---|---|
| 1 · Código activo | project.godot, export_presets.cfg, scenes/main, world, player, camera y scripts salvo geometry.gd. Tests de física, movimiento, apoyo, navegador y captura. PowerShell de ejecución y distribución. |
| 2 · Arte activo | assets/environment/street.glb, assets/characters/radio_host_lu.glb, texturas extraídas y .import, assets/ui, art/licenses. |
| 3 · Producción | tools/Build-Rivermont.ps1 y build_rivermont.py para la biblioteca anterior que alimenta Street. art_lab/street_showcase/blender/build.py y textures/bake.py. |
| 4 · Originales | Rivermont/entrega y entrega_personaje_v5, fuentes, scripts, legales y .gdignore. art/rivermont, art_lab/*/blender, sources, exports, licenses. Respaldar también builds/character-casting fuera de builds antes de limpiar. |
| 5 · Histórico | PoC 001 y 002, scenes/npc aislada, scripts/geometry.gd, assets/*/rivermont, ART LAB 01 en docs/art/research, art_lab, informes, renders, vídeos y referencias. Brisa y mensajero descartados. Conservar. |
| 6 · Generado | builds/web, ZIP anteriores, copias de street, control, character y lu, builds/poc-v0.0.3, miniaturas de revisión. Regenerar únicamente en rutas nuevas o específicas. |
| 7 · Cachés | .godot, logs, __pycache__, .blend1 y .blend2, metadatos de importación de capturas bajo docs. Blender descargado está en Rivermont/.tools. |
| 8 · Posible limpieza | Después de respaldar y revisar, valorar copias de proyectos generadas, secuencias JPG intermedias, caché y logs. Sin borrado en esta tarea. |
| 9 · Decisión posterior | Archivo fuera del equipo para originales pesados y recovery-003, revisión de datos personales y redistribución de páginas, referencias y miniaturas antes de compartir. |

## Trazabilidad

| GLB promovido sin reexportar | SHA-256 |
|---|---|
| art_lab/street_showcase/exports/street.glb → assets/environment/street.glb | 10398d0df4d55399cc4ba7dec2938e9dd5162434129a40ade353aa6d685b3c64 |
| art_lab/character_showcase/exports/radio_host_lu.glb → assets/characters/radio_host_lu.glb | 98bacd3987f6e506035f288b6252e3374430b6c02f22cc6cccb6db92a9b01a9b |

Lectura del JSON y del PNG embebido de Lu en GLB 2.0. 1.726 triángulos indexados, un material, 19 articulaciones, diez clips, 256 × 512. La huella coincide con el inventario de Kayque Rotondo. Street contiene 62 materiales y 109.932 triángulos al sumar las mallas del archivo sin multiplicarlas por instancias. Los cuatro SHA-256 de sources coinciden con licenses/SHA256.txt.
