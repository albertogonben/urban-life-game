# Urban Life Game · entrega 0.0.3

18 de diciembre de 2026 · aprobada por el propietario · 0 € adicionales

![Vista inicial en Google Chrome](art/validation/poc-v0.0.3/01-initial.png)

## Resultado

La raíz ejecutaba la PoC 0.0.2 con mensajero Rivermont y residente. La calle, la locomoción de laboratorio y Lu requerían ensamblar copias en builds. Ahora project.godot inicia un único Barrio Brisa con Lu, movimiento relativo a cámara, zoom, colisiones y medición local. Se mantienen los exteriores de una calle de unos 37 × 18 m entre fachadas y límites. No se ha comenzado el MVP.

## Integración y conservación

- [Auditoría, rutas originales, recuperación y huellas](WORKSPACE_AUDIT.md). Los originales siguen en su ubicación. Las dos copias promovidas al juego se verificaron byte a byte por SHA-256. No se reexportó a Lu ni se generó arte nuevo.
- [Arquitectura](TECHNICAL_DESIGN.md). Main reúne luz de Street, escena BarrioBrisa, Player y HUD. Se conservan las rutas y UID existentes. La configuración de Lu se guarda en Visual. motion.gd, lu.gd y meter.gd del laboratorio se consolidaron en player.gd, humanoid.gd y hud.gd. La cámara base se conserva. Sólo hay un controlador por responsabilidad en el juego.
- [Producción](ART_PRODUCTION_PIPELINE.md). El escenario mantiene el GLB compuesto. La extensión del recorrido de ±12,5 a ±18,5 m aprovecha fachadas ya modeladas, con dos árboles, dos farolas, un banco y un segundo coche mediante instancias de grupos completos. El horizonte es decorativo y los extremos tienen límites invisibles. No hay interiores. El coste de conservar el conjunto es menor granularidad para variar comercios y ocultar partes del escenario.
- [Licencias](ASSET_LICENSES.md). Kayque Rotondo, Quaternius, Poly Pizza y Poly Haven documentados junto al kit local y los avisos del motor. El PCK excluye las alternativas descartadas. El ZIP conserva los avisos históricos MakeHuman por instrucción del proyecto.
- Los experimentos y pruebas antiguas son recuperables. No borrar builds en bloque. Las copias generadas, temporales y JPG de codificación son candidatos a revisión, excluidos de Git.

## Ejecución y entrega local

Desde D:\Desarrollo\urban-life-game en Windows PowerShell 5.1, con GODOT_PATH configurada según [README](../README.md).

~~~powershell
.\tools\Run.ps1
.\tools\Validate.ps1
.\tools\Export-Web.ps1
.\tools\Package-Itch.ps1
.\tools\Serve-Web.ps1 -Port 8068
~~~

- [Proyecto](../project.godot) y [escena](../scenes/main/main.tscn).
- [Juego por HTTP local](http://127.0.0.1:8068/) con el servidor iniciado. [HTML](../builds/poc-v0.0.3/web/index.html) para servir por HTTP.
- [ZIP para itch.io](../builds/poc-v0.0.3/urban-life-game-poc-v0.0.3-web.zip). 14.638.269 bytes comprimidos y 37.564.265 bytes en web. SHA-256 e79f1199a2ab7b9528a7928bb321a4c787d8a28a1ecc3805d517390fd0221b83. 15 entradas cotejadas con los archivos servidos. Sin publicación ni prueba en iframe de itch.io.
- [Capturas y mediciones](art/validation/poc-v0.0.3/) · [vídeo nativo](art/validation/poc-v0.0.3/motion.webm) · [mercado](art/validation/poc-v0.0.3/native-market.png) · [panorámica](art/validation/poc-v0.0.3/native-panorama.png).

## QA y rendimiento

[Detalle, incidencias y mediciones](QA_REPORT.md). 41 comprobaciones de integración, tres posiciones, 15 verificaciones adicionales de movimiento y 17 de Chrome, sin fallos finales. La importación y exportación también pasaron sin caché ni laboratorios. Se corrigieron los puntos del recorrido bloqueado por un banco y la orientación del ensayo de zoom junto a una farola. Se incluyó explícitamente la dependencia de colisiones en el preset. Sin errores bloqueantes observados.

GTX 1650 a 1280 × 720, Chrome visible 159 y Godot 4.8 nativo. Tiempos en ms y contadores de primitivas / llamadas / objetos al cierre.

| Entorno | Fase | s | m | FPS | P50 | P95 | P99 | Máx | >100 ms | Render |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---|
| Chrome | Recorrido | 120.083 | 350.81 | 60.00 | 16.70 | 17.10 | 17.60 | 18.50 | 0 | 445468 / 312 / 312 |
| Nativo | Recorrido | 120.083 | 350.83 | 60.00 | 16.66 | 17.09 | 17.78 | 26.36 | 0 | 445468 / 312 / 312 |

La referencia de laboratorio en Chrome alcanzaba 60 FPS en reposo, marcha y carrera con P99 entre 17,30 y 17,40 ms. Ahora las medias de esas tres fases se mantienen entre 60,00 y 60,01 FPS y el P99 es de 17,70 ms. Sin extrapolar a otros equipos, navegadores ni distritos.

## Propuesta histórica previa al [cierre oficial](CIERRE_003.md)

Rama local codex/poc-v0.0.3 desde 9007a69. Sin commit, push, fusión, publicación ni cambios preparados en el índice. La lista de git ls-files -co --exclude-standard suma aproximadamente 157,6 MB antes de compresión, incluyendo histórico y copias idénticas. Unos 79,4 MB corresponden a docs, 30,5 a Rivermont, 27,8 a art_lab y 15,9 a assets. La copia de street.glb es el mayor archivo individual con 8,49 MB. Git puede compartir el mismo blob para ambas rutas. No hace falta Git LFS en esta entrega. Vigilar el crecimiento al revisar binarios, especialmente vídeos y .blend, porque cada revisión puede aumentar el historial.

| Destino | Contenido |
|---|---|
| Versionar | Configuración de raíz, escenas, GDScript, UID, GLB activos, texturas extraídas, .import activos, icono, .gdignore, avisos, pruebas, herramientas y documentación con evidencias seleccionadas. Conservar lo ya versionado de Rivermont. |
| Revisar antes de incluir | Fuentes Blender y GLB de producción, licencias y scripts de laboratorio. Separar las copias con derechos documentados de renders, capturas de terceros, investigación y referencias personales. Revisar rutas personales en los Lab.ps1 históricos. |
| Excluir | .godot, builds, recuperaciones, herramientas .tools, node_modules, instaladores, cachés, .env, credenciales, logs, respaldos de Blender y metadatos de capturas. No filtrar .import activos por extensión. |
| Conservar fuera del repositorio | Segunda copia en soporte del propietario de recovery-003, Character Casting, originales completos, materiales cuya redistribución esté por decidir y entregas antiguas. Antes de limpiar verificar su manifest. |

La inspección de nombres sensibles y patrones habituales de claves no encontró coincidencias en los candidatos. No sustituye una revisión de contenido privado, metadatos binarios y permisos de redistribución. Tras aprobación, respaldar los originales, revisar por rutas, separar historial y licencias del cambio de juego y de las evidencias, probar una copia limpia, revisar el diff preparado y sólo con autorización subir la rama para revisión. No contratar servicios.
