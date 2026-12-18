# Cierre oficial de Urban Life Game · PoC 0.0.3

El propietario aprobó la PoC el 18 de diciembre de 2026. Queda cerrada la investigación tecnológica y artística. La versión conserva Barrio Brisa, Street Showcase y Lu Arantes como único personaje jugable. Coste adicional de 0 €. El MVP queda sin iniciar.

## Recuperar la versión

La base remota era main en e50e29f. La rama codex/poc-v0.0.3 conserva los siete commits locales hasta 9007a69 y la consolidación. Para fijar una copia antes de la integración, usar el SHA de la cabecera de la PR. La fusión requiere el visto bueno específico del propietario. Reservar v0.0.3-poc para el commit integrado en main.

Seguir el [README](../README.md) desde una copia nueva con Godot 4.8 y plantillas web de la misma versión. El proyecto necesita project.godot, export_presets.cfg, scenes, scripts, assets con sus importaciones, UID y avisos, art/licenses, tests y tools. Las fuentes de producción de Street incluyen el Blender editable, generador, texturas, originales CC0 y GLB en art_lab/street_showcase. Se conserva la base Rivermont versionada. Consultar [producción](ART_PRODUCTION_PIPELINE.md) y [licencias](ASSET_LICENSES.md). El archivo mayor mide 8.490.984 bytes. No se requiere LFS.

## Inventario fuera de GitHub

| Ruta local | Conservación |
|---|---|
| builds/recovery-003 | 438 de 438 archivos cotejados con manifest.json por SHA-256. Incluye inventory.txt y status.txt como registros adicionales. Misma unidad, sin protección frente a fallo de disco. |
| builds/character-casting/models | Cinco GLB originales del casting. Lu también está íntegra en assets. |
| art_lab/character_showcase y lanzadores, escenas y pruebas de Street | 25 archivos históricos, incluidos Brisa descartada y la copia de laboratorio de Lu. |
| Rivermont | 39 archivos adicionales fuera del índice, entre ellos scripts, módulos, fuentes MakeHuman, renders y validaciones. Se preservan los archivos ya versionados. |
| docs/art/validation/art-lab-02, art-lab-03 y lu | 108 evidencias de laboratorio. Los enlaces históricos a ellas requieren la copia local. |
| docs/art/research | Catálogo HTML y 34 elementos adicionales de casting. Se conservan en Git las fichas de licencia y CC0. |
| builds y Rivermont/.tools | Proyectos de ensayo, entregas previas, capturas, salidas de QA y herramientas descargadas. Preservar recuperación y casting antes de cualquier limpieza. |

Los originales inventariados de arte, Rivermont y casting se contrastaron con el manifiesto sin diferencias de contenido. Véase [auditoría y restauración](WORKSPACE_AUDIT.md). Las cachés, credenciales, temporales e importaciones de capturas quedan excluidos. La revisión de rutas y patrones habituales de secretos no detectó coincidencias en el índice ni en los siete commits previos.

## Aceptación técnica

La [regresión de cierre](QA_REPORT.md) pasó sobre una copia extraída del índice sin caché previa. La exportación y el ZIP son locales. No se ha publicado en itch.io. Las mediciones largas de la [entrega aprobada](POC_V0.0.3_CONSOLIDATION_REPORT.md) corresponden a su sesión original.
