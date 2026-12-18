# QA · PoC 0.0.3

18/12/2026 · Windows · Godot 4.8.stable.official.6b1d9928d · Compatibility · NVIDIA GeForce GTX 1650 · 1280 × 720.

## Regresión de cierre · 18 de diciembre de 2026

El propietario aprobó la PoC. En una carpeta nueva extraída con git checkout-index, sin cachés ni builds previos, Windows PowerShell 5.1 ejecutó Export-Web.ps1 con Validate.ps1 incluido. Pasaron 41 comprobaciones de integración y 15 de movimiento. Godot 4.8 generó la web sin hilos. Package-Itch y Verify-Delivery comprobaron ambos GLB y los 15 archivos del ZIP local. Google Chrome 159.0.8154.112 visible a 1280 × 720 pasó 17 comprobaciones WebGL 2 sin errores ni avisos. [Registro del cierre](art/validation/poc-v0.0.3/chrome-closure.json).

La prueba de cierre no repitió las sesiones largas ni la inspección gráfica nativa. A continuación se conserva la evidencia de la entrega aprobada.

## Motor, física y entrega

- Importación y carga de main, BarrioBrisa, Player, CameraRig y HUD. tools/Validate.ps1 pasó en Windows PowerShell 5.1. [Registro](art/validation/poc-v0.0.3/physics.txt) con 41 comprobaciones de integración, tres posiciones de referencia y 15 verificaciones adicionales de movimiento sin fallos. Se incluyeron las cuatro colisiones de la extensión, los dos sentidos del bordillo, gravedad, capas, edificios, límite, animación de pierna, aceleración, diagonal, frenada, inversiones, deslizamiento lateral, cámara y pausa al liberar el cursor. Headless con --fixed-fps 60 determina pasos de simulación, no mide FPS gráficos.
- El ensayo de [apoyo](art/validation/poc-v0.0.3/support.txt) muestreó 20 fases en cada uno de tres clips. Los mínimos de los dos pies no son negativos al redondear a milímetros. En carrera hay fases aéreas. Esto no descarta deslizamiento horizontal ni desviaciones durante transiciones.
- tools/Export-Web.ps1 ejecutó validación y exportación release sin hilos. Se repitió en builds/repro003, copia de prueba sin .godot previo, art_lab, Rivermont, residente, modelos anteriores ni generadores Blender. Pasaron las mismas pruebas y se generó la web. No se usa esa copia para jugar.
- Package-Itch.ps1 y Verify-Delivery.ps1 verificaron index.html en raíz, separadores, motor, PCK, créditos y 15 ficheros por SHA-256. El listado de exportación contiene las dos escenas GLB importadas y los scripts, incluido rivermont_assets.gdc. No incluye modelos históricos.
- Al importar por primera vez el entorno restringido denegó el guardado seguro de Godot. Repetición con permisos normales correcta. El primer servidor aislado tampoco era accesible desde Chrome. Se repitió el servicio local en 8068 y se verificó HTTP 200.

## Regresiones y observación gráfica

Los recuentos de ocho edificios, 19 piezas, residente y 22 huesos eran específicos de 0.0.2. Se sustituyeron por comprobaciones de Street, Mercado, ausencia de NPC, Lu con 19 huesos y deformación de Canela_E. Las coordenadas de farmacia y terraza se adaptaron a los locales y jardineras de esta escena. Se conserva la prueba original en la copia previa. El borde de la jardinera detiene al jugador antes que el tronco. La vista inicial tiene una farola detrás. Se gira hacia un tramo despejado para exigir el zoom completo tras comprobar el mínimo. La retracción y recuperación se prueban también en física.

En Chrome visible 159.0.8154.112 con ANGLE D3D11 y WebGL 2, [17 verificaciones](art/validation/poc-v0.0.3/chrome-browser.json) correctas sin errores ni avisos. Incluyen clic, Escape, recaptura, bloqueo del desplazamiento de página con rueda, zoom, R, marcha, carrera, giro, F3 y [medición F8 descargada con F9](art/validation/poc-v0.0.3/session.txt). El portapapeles nativo no se sobrescribió como prueba.

Las [capturas de Chrome](art/validation/poc-v0.0.3/01-initial.png) y la [vista del panel](art/validation/poc-v0.0.3/02-main-street.png) muestran a Lu, su vestuario, escaparates con estantes visibles tras el vidrio, toldos, pavimento, flores y coche a escala del paseo. Las vistas nativas de [frente](art/validation/poc-v0.0.3/native-front.png), [espalda](art/validation/poc-v0.0.3/native-back.png), [comercios](art/validation/poc-v0.0.3/native-shops.png) y [vegetación](art/validation/poc-v0.0.3/native-vegetation.png) emplean una cámara de inspección en tests/capture.tscn. El [vídeo](art/validation/poc-v0.0.3/motion.webm) muestra entrada programada real del controlador, 300 fotogramas a 30 Hz fijos sin sonido. No sirve para medir fluidez. El propietario aprobó la PoC el 18 de diciembre de 2026.

## Rendimiento

Tres segundos de preparación y tres fases de unos 21 s con el panel oculto. La cuarta recorre ambas aceras y cruza la calzada, alterna marcha y carrera cada siete segundos, orbita y cambia zoom. El ensayo preliminar de 18,17 m se atascó en el banco y se descartó. Se ajustaron los puntos a x = 10,9 y −5 m sin cambiar colisiones. Render indica primitivas, llamadas de dibujo y objetos del fotograma al cierre, no promedios. Tiempos en ms. [Chrome](art/validation/poc-v0.0.3/chrome-bench.json) y [nativo OpenGL 3.3, controlador 555.99](art/validation/poc-v0.0.3/native-bench.txt). El inicio del reposo nativo coincidió con el final del muestreo estacionario de Chrome. Los recorridos de rendimiento se ejecutaron por separado.

| Entorno | Fase | s | m | FPS | P50 | P95 | P99 | Máx | >100 ms | Render |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---|
| Chrome | Reposo | 20.967 | 0.00 | 60.00 | 16.70 | 17.20 | 17.70 | 18.50 | 0 | 808164 / 721 / 722 |
| Chrome | Marcha | 20.998 | 33.36 | 60.01 | 16.70 | 17.10 | 17.70 | 18.60 | 0 | 580882 / 441 / 442 |
| Chrome | Carrera | 20.999 | 87.91 | 60.00 | 16.70 | 17.10 | 17.70 | 18.70 | 0 | 431084 / 301 / 301 |
| Chrome | Recorrido | 120.083 | 350.81 | 60.00 | 16.70 | 17.10 | 17.60 | 18.50 | 0 | 445468 / 312 / 312 |
| Nativo | Reposo | 20.983 | 0.00 | 60.00 | 16.65 | 17.62 | 17.98 | 33.81 | 0 | 808164 / 721 / 722 |
| Nativo | Marcha | 20.999 | 33.36 | 60.00 | 16.66 | 17.50 | 18.06 | 19.57 | 0 | 580882 / 441 / 442 |
| Nativo | Carrera | 20.999 | 87.91 | 60.00 | 16.64 | 17.59 | 18.64 | 19.62 | 0 | 431084 / 301 / 301 |
| Nativo | Recorrido | 120.083 | 350.83 | 60.00 | 16.66 | 17.09 | 17.78 | 26.36 | 0 | 445468 / 312 / 312 |

En la [prueba anterior de Lu](art/validation/lu/lu.json) Chrome registró 60 FPS y P99 de 17,30 / 17,40 / 17,30 ms. En la nueva calle el P99 de las tres fases fue de 17,70 ms, entre 0,30 y 0,40 ms más. Las sesiones de este equipo cumplen la referencia de 60 FPS medios. Una ejecución por fase no permite atribuir esas diferencias a una causa ni garantizar mínimos en otros equipos.

## Repetición

~~~powershell
.\tools\Validate.ps1
& $env:GODOT_PATH --headless --fixed-fps 60 --script res://tests/support.gd
& $env:GODOT_PATH --path . -- --bench
& $env:GODOT_PATH --path . tests/capture.tscn
New-Item -ItemType Directory -Force builds/poc-v0.0.3/movie
& $env:GODOT_PATH --path . --fixed-fps 30 tests/capture.tscn -- --movie
node tests/encode.cjs $env:FFMPEG_PATH
.\tools\Export-Web.ps1
.\tools\Package-Itch.ps1
.\tools\Verify-Delivery.ps1
.\tools\Serve-Web.ps1 -Port 8068
~~~

Con el servidor activo, en otra consola con Node y Playwright disponibles ejecutar node tests/browser-smoke.cjs y node tests/browser-smoke.cjs --bench por separado. PLAYWRIGHT_MODULE admite la ruta local del módulo. Dejar Chrome en primer plano y HEADLESS sin definir. La comprobación de navegador usa Google Chrome instalado. No se han probado otros navegadores, hardware, iframe remoto ni publicación.

---

# Histórico QA · PoC V0.0.2

Validación del 18/12/2026 en feature/poc-v0.0.2-artistic-improvements. La sección actual sustituye las cifras anteriores para el contenido V0.0.2; el resto se conserva como historial.

- Generación Blender 4.5.9 LTS: 19 recursos y catálogo editable; personaje v5 idéntico por SHA-256.
- Godot 4.8: importación correcta; Validate.ps1 y Export-Web.ps1 completados. **36 comprobaciones de física, 0 fallos**: movimiento, animación esquelética real, suelo, edificio, farmacia, mercado, tronco, coche, banco, farola, terraza, pizarra y límites; retracción, recuperación, zoom mínimo/máximo, conservación del zoom ante obstáculo, reset y clamps. Estas pruebas son headless, sin valoración gráfica.
- **Google Chrome 159.0.8154.112 con ventana: 16/16 comprobaciones**, 0 errores y 0 avisos: carga WebGL, v5, pointer lock, rueda y ambos límites, ausencia de scroll con captura, R, F3, WASD, Shift, giro real, Escape y recaptura. Prueba opcional tests/browser-smoke.cjs; ningún otro navegador ejecutado.
- FPS finales del motor: 60/60/60 (mínimo/media/máximo), 30 muestras a intervalos de 500 ms tras calentamiento y recorrido, fecha 2026-12-18T13:05:36.722Z. Canvas 1280×720, ANGLE (NVIDIA, NVIDIA GeForce GTX 1650 (0x00001F82) Direct3D11 vs_5_0 ps_5_0, D3D11). Medición breve en reposo tras explorar; no certifica estabilidad de toda la ciudad ni otros equipos. Pasada previa: 57/59.8/60.
- Se inspeccionaron seis capturas reales finales: inicial, calle, comercio, vista elevada y ambos extremos de zoom. Una pasada de refinamiento corrige losas demasiado claras. Evidencias conservadas en [art/validation/poc-v0.0.2](art/validation/poc-v0.0.2/01-initial.png), con JSON y resultado de integración.
- Web 35 172 992 bytes; ZIP 12 366 086 bytes. Empaquetado con Windows PowerShell 5.1 correcto, index.html en raíz y licencias incluidas. SHA-256: 48f802152100f4d3c69d0446c41677e94e338fb7fc59dca5eb65d29ccfc5e1ba. Logs en builds/qa/.

Incidencias iniciales resueltas: permisos de guardado seguro del motor (repetición autorizada sin cambiar seguridad); ensayo de rueda que enviaba un solo paso enorme (se reemplaza por pasos individuales). Puerto 8060 ya servido: se reutiliza el servidor existente. Limitaciones: sin medición prolongada/memoria/frame times, sin ensayo nativo gráfico adicional ni iframe itch.io; faltan recorrido manual completo, pérdida de foco web y aceptación artística/ergonómica del propietario. Consulte [changelog](POC_V0.0.2_CHANGELOG.md) para diagnóstico, decisiones y comparativa. No hay push, merge ni publicación.

---

## Historial previo a V0.0.2

# Informe QA · PoC 0.0.1

Estado: implementación PoC completada, validaciones de motor y Chrome aprobadas; validación del propietario pendiente. Alcance actual de navegador: exclusivamente Google Chrome por indicación del propietario.

Entorno: Windows, Godot 4.8.stable.official.6b1d9928d; plantillas 4.8.stable instaladas. Rama feature/poc-v0.0.1; base e50e29f. Referencia 1280×720. Presupuesto adicional cero.

Primera pasada de física: importación aprobada; gravedad, 8 edificios, NPC, idle/walk/run, distancia al caminar, correr, colisiones contra edificio, tronco, coche, banco, farola y límite y retracción/recuperación del brazo aprobadas. Dos comprobaciones de pitch fallaron porque el driver headless no captura el ratón; se corrigió el ensayo para llamar al cálculo de órbita compartido con el manejador, conservando la captura real como prueba de navegador. No se oculta el fallo inicial ni se considera equivalente a una prueba gráfica.


## Resultado final observado · 18/12/2026

| Prueba | Resultado real | Evidencia local |
|---|---|---|
| Importación Godot 4.8 headless | Sin errores bloqueantes | builds/qa/import.log |
| Integración, física real a 60 Hz | 19 comprobaciones, 0 fallos | tests/integration.gd; builds/qa/integration.log |
| Arranque gráfico nativo | Exit 0; OpenGL 3.3 NVIDIA 555.99, GTX 1650 | builds/qa/native.log |
| Exportación Web release | Exit 0; sin hilos, Compatibility | builds/qa/export.log; export_presets.cfg |
| HTTP local PowerShell 5.1 | Carga completa de HTML/JS/WASM/PCK en Chrome | tools/Serve-Web.ps1; prueba real en http://127.0.0.1:8060/ |
| Chrome con ventana, 159.0.8154.112 | 11/11 comprobaciones aprobadas, sin errores ni avisos de consola | builds/qa/chrome-browser.json |
| Inspección visual | Ciudad, personaje y HUD visibles; se corrigió exceso de luz detectado en primera captura | builds/qa/chrome-initial.png; chrome-exploration.png |
| ZIP itch.io | index.html en raíz, recursos y avisos incluidos | builds/urban-life-game-poc-0.0.1-web.zip |

Las comprobaciones de Chrome validan carga WebGL 2 y reposo, clic y pointer lock, F3 encendido, W con desplazamiento y animación walk, Shift con desplazamiento y animación run, giro de cámara por ratón, Escape y liberación, movimiento detenido con ratón libre, clic y recaptura, F3 apagado y ausencia de errores. Se ejecutaron dos pasadas; la evidencia guardada corresponde al acabado final.

## Métricas de navegador

- Resolución real del canvas: 1280 × 720; escala de dispositivo 1.
- Navegador: Chrome 159.0.8154.112, ejecución gráfica con ventana y aceleración disponible.
- GPU / backend reportado por WebGL: ANGLE (NVIDIA, NVIDIA GeForce GTX 1650 (0x00001F82) Direct3D11 vs_5_0 ps_5_0, D3D11).
- FPS de Engine.get_frames_per_second(): mínimo 60, media 60, máximo 60; 30 muestras cada 500 ms, aproximadamente 15 segundos después del calentamiento y de un recorrido corto. Medición final: 2026-12-18T08:15:00.165Z.
- No equivale a estabilidad garantizada en toda la ciudad, otras GPU, sesiones largas o todos los navegadores. No se midieron percentiles de tiempos de frame ni consumo de memoria.
- Distribución web sin comprimir: 32481341 bytes (32.48 MB decimales).
- ZIP: 9718953 bytes (9.72 MB decimales). Ambos por debajo del objetivo orientativo de 50 MB.
- SHA-256 del ZIP: 4ca96ced93e3e649f91abe0c7d3319ed1bcf8e1fb58a80e554778f21548709fb.

## Incidencias resueltas y límites

1. Los dos ensayos iniciales de pitch exigían captura del ratón en headless; se corrigió el ensayo, comprobando la función de cálculo usada por el manejador. La entrada real se probó en Chrome.
2. Primera captura con exceso de luz: se redujo sol a 0.85 y ambiente a 0.32 y se usó tonemapping lineal. Se revisó captura final y se repitió Chrome.
3. Las primeras reexportaciones importaban imágenes del propio build: se añadió builds/.gdignore y exclusión explícita builds/* del preset. La salida final no incluye esos recursos recursivos.
4. El exportador no generó automáticamente avisos de licencia: se creó tools/Write-Notices.gd que genera THIRD_PARTY_NOTICES.txt desde el motor realmente instalado; incluido en ZIP.
5. Firefox está instalado y se abrió una ventana local para el ensayo. La herramienta de Computer Use detuvo el acceso porque su control de URL no admite este navegador. No se verificaron renderizado ni controles en Firefox, ni se afirma compatibilidad probada.
6. Edge no está instalado en las rutas habituales inspeccionadas; pendiente. No se instaló software nuevo para resolverlo.
7. El servidor y Godot necesitaron acceso de escritura/ejecución al repositorio autorizado fuera del workspace inicial; se utilizó la revisión de permisos del entorno. No se modificaron ajustes de seguridad.

## Pendiente antes de publicación

- Aceptación artística y de comodidad del propietario; recorrido manual largo con cámara pegada a todas las fachadas, muebles y esquinas, y pérdida de foco del navegador.
- Pruebas completas en Firefox y Edge, equipos de menor potencia y dentro del iframe real de itch.io.
- Medición prolongada del recorrido completo, frame times y memoria. Los 60 FPS observados sólo acreditan la muestra indicada.
- Publicación en itch.io únicamente por el propietario o con su autorización y credenciales. No se ha publicado ni enviado código al remoto.

POC-01 a POC-09 implementados. No quedan funcionalidades del alcance PoC sin código; la matriz de validación señalada y la aprobación subjetiva siguen pendientes. Sistemas de MVP excluidos según especificación. Coste adicional: 0 €.

## Entrega de autoría · mensajero Blender v2 · 18/12/2026

Rama: codex/rivermont-personaje-animado. Salida: Rivermont/entrega_personaje_v2/. La entrega anterior se conserva. No se sustituye el humanoide que usa la PoC; las pruebas del juego verifican regresiones del proyecto existente y no acreditan integración visual del nuevo modelo.

| Comprobación | Resultado observado | Evidencia |
|---|---|---|
| Reapertura del archivo Blender | 22 huesos; sudadera y pantalón con mallas conectadas y pesos suaves | Rivermont/validar_personaje_v2.py; entrega_personaje_v2/validacion_personaje_v2.json |
| GLB final | Una malla con superficies por material; 27086 triángulos; esqueleto de 22 huesos; reimportación aprobada | entrega_personaje_v2/validacion_personaje_v2.json |
| Cierre de ciclos exportados | idle 2 s, walk 1 s, run 0,667 s; inicio en cero; error de pose entre extremos menor de 0,0001 | entrega_personaje_v2/validacion_personaje_v2.json |
| Godot 4.8 headless, proyecto de importación aislado | idle/walk/run presentes, bucles activos, 22 huesos y movimiento real de piernas | builds/qa/rivermont_v2_import/validacion.log; entrega_personaje_v2/validacion_godot_v2.json |
| Regresión de la PoC | tools/Validate.ps1, invocado por Export-Web.ps1: 19 comprobaciones, 0 fallos | builds/qa/integration.log; import.log |
| Exportación web de la PoC | tools/Export-Web.ps1 completado; carpeta de autoría excluida mediante .gdignore | builds/qa/export.log; builds/web/ |
| Vistas de arte | Vistas de frente, espalda y poses revisadas; ciclos MP4 renderizados en Blender | entrega_personaje_v2/*.png y walk.mp4/run.mp4 |

No se repite la prueba gráfica en navegador en esta tarea ni se mide el rendimiento del nuevo personaje. Los resultados de Chrome del informe anterior corresponden a la PoC anterior. Quedan pendientes aceptación artística, integración del GLB con el controlador, ajuste de velocidades, refinado de deformaciones y validación gráfica dentro del juego. No hay animación facial, rig individual de dedos, UV finales, LOD ni colisiones del recurso.

## Revisión incremental v3 · anatomía · 18/12/2026

Se crea Mensajero_v3_trabajo.blend, sin sobrescribir v2, con cabeza y manos derivadas de MakeHuman CC0, UV conservadas y sombreado más suave. Es una primera pasada para revisión del propietario; quedan por afinar unión del cuello y la capucha, cejas y pelo, pliegues, materiales y calzado. No se declara plantilla terminada.

Validación Blender: reapertura del archivo, pesos y continuidad de prendas, una malla exportada, 47610 triángulos, 22 huesos y continuidad de los tres ciclos aprobadas. Evidencia: Rivermont/entrega_personaje_v3/validacion_personaje_v3.json. Importación real Godot 4.8 headless: idle 2 s, walk 1 s y run 0,667 s; bucles activos y movimiento de piernas aprobado. Evidencia: builds/qa/rivermont_v3_import/validacion.log y entrega_personaje_v3/validacion_godot_v3.json.

Se revisan renders Blender de cuerpo y primer plano. No se realizan nuevas mediciones de FPS ni una prueba gráfica en navegador del personaje. La PoC conserva su humanoide anterior; las comprobaciones del juego siguen verificando ese contenido. El nuevo recurso no está integrado en el controlador.

## Revisión v4 · manos y pelo corto · 18/12/2026

Corrección solicitada: manos de v3 con los pulgares hacia atrás y gorra mal ajustada. Se crea entrega_personaje_v4/ partiendo del archivo nativo v3. Se rota cada malla de mano alrededor de su muñeca para orientar los pulgares hacia delante (-Y de Blender) y ligeramente hacia el cuerpo en reposo. El criterio se comprueba con landmarks anatómicos y con vistas de detalle; no se modifican las acciones del esqueleto.

Se retiran las cinco piezas de la gorra y el pelo recortado anterior y se crea un peinado corto castaño sobre la superficie de la cabeza existente. La cara, ojos, pupilas y cejas conservan exactamente vértices, topología y referencias de materiales: SHA-256 antes y después f7e0479933eb457f1319db06ef4e2a14b4ff66b3db5f1e4ad5a3da45986760a1. Evidencia: Rivermont/entrega_personaje_v4/correcciones_v4.json.

Validación del archivo nativo y reimportación GLB aprobadas: una malla exportada, 65010 triángulos, 22 huesos y continuidad de idle/walk/run. Godot 4.8 headless confirma tres animaciones en bucle y movimiento de piernas. Evidencia: entrega_personaje_v4/validacion_personaje_v4.json; validacion_godot_v4.json; builds/qa/rivermont_v4_import/validacion.log. Se revisan renders de frente, espalda, peinado y manos. No hay nueva prueba gráfica en navegador ni medición de rendimiento del recurso; el humanoide de la PoC no se sustituye en esta tarea.

## Revisión v5 · cuello y máscara de retoque · 18/12/2026

Se corrige el borde recortado inferior del cuello que formaba picos sobre la capucha. Se conservan topología, UV y todos los datos de cara, pelo y manos: SHA-256 de geometría protegida antes/después 91a3cf10b3cbf8f5e0700e60f850b9fb44928da82d5285251e3165deb8b0298e. Se modifican 137 vértices del cuello; los 62 del borde se regularizan a Z=1,510 m por debajo del cuello de la prenda. Se ajustan los pesos del borde al hueso neck. Evidencia: Rivermont/entrega_personaje_v5/correccion_cuello_v5.json.

Se prepara el grupo RETOQUE_CUELLO y una máscara .sculpt_mask en la cabeza, con el rostro protegido para retoques manuales. Se incluye LEEME_V5.md con instrucciones para Blender portátil y copia manual. Se revisan renders de frente, espalda, cuello en reposo y cuello en un fotograma de carrera; desaparecen los picos del borde anterior.

Reapertura Blender, pesos y continuidad de prendas, exportación GLB y cierre de idle/walk/run aprobados. Se conservan 22 huesos, una malla exportada y 65010 triángulos. Importación real Godot 4.8 headless confirma tres ciclos en bucle y movimiento de piernas. Evidencia: entrega_personaje_v5/validacion_personaje_v5.json y validacion_godot_v5.json; builds/qa/rivermont_v5_import/validacion.log. No se realiza una prueba gráfica en navegador del nuevo recurso ni se mide su rendimiento. La PoC conserva su humanoide anterior.

## Integración Rivermont — resultados actuales

Esta sección sustituye las cifras de la PoC anterior para el nuevo contenido; conserva las secciones anteriores como historial. Se usa el personaje v5 aprobado sin cambiar sus bytes y doce recursos GLB de entorno exportados por Blender 4.5.9 LTS desde el kit Rivermont. No se modifican las entregas originales.

- Generación Blender: doce recursos, catálogo nativo editable y manifest.json generados correctamente; sin nuevos recursos descargados. Primera ejecución corregida por búsqueda de nodos de material localizada (se usa el tipo BSDF_PRINCIPLED, independiente del idioma de Blender).
- Godot 4.8 importación y exportación web: sin errores bloqueantes. 27 comprobaciones de integración aprobadas, incluyendo 22 huesos del mensajero, tres clips importados, cambio real de pose de pierna, mismo modelo para NPC, todas las mallas 3D de Blender y las doce entradas del catálogo cargadas. Logs: builds/qa/import.log, integration.log y export.log.
- Colisiones: seis obstáculos comprobados con aproximación real y parada cerca del límite esperado; se refuerza el ensayo al reducir la velocidad de caminar. Gravedad, movimiento, correr, retracción/recuperación del brazo y límites de pitch aprobados. Caminar 1.6 m/s, correr 4.5 m/s; ajuste de reproducción al paso del clip importado.
- Arranque gráfico nativo: salida 0, OpenGL 3.3 NVIDIA 555.99, GTX 1650. Evidencia: builds/qa/native-rivermont.log.

- Chrome con ventana 159.0.8154.112: 12/12 comprobaciones aprobadas, incluidas captura real del ratón, WASD, Shift, giro de cámara, Escape, recaptura y F3; sin errores ni avisos de consola. La lectura QA identifica además 22 huesos y clip idle importado. Evidencia: builds/qa/chrome-browser.json, chrome-initial.png y chrome-exploration.png.
- FPS nuevos del motor: mínimo 60, media 60, máximo 60. Muestra de 30 lecturas cada 500 ms tras calentamiento y recorrido corto, a 1280×720. GPU: ANGLE (NVIDIA, NVIDIA GeForce GTX 1650 (0x00001F82) Direct3D11 vs_5_0 ps_5_0, D3D11). Fecha: 2026-12-18T10:15:04.678Z. No es una prueba prolongada ni acredita otros equipos o navegadores.
- Inspección real de capturas: mensajero rojo visible de espaldas en tercera persona; edificios con kit Rivermont, bancos, farolas, árboles de copa facetada y coches biselados. El NPC comparte origen con variante de sudadera. El usuario conserva la valoración artística final.
- Web final: 36264680 bytes (36.26 MB). ZIP: 13361275 bytes (13.36 MB), índice en raíz, avisos MakeHuman y separadores portables '/'. SHA-256: 9738c914124eec765fd32eba9c4b5ed1646d1b16f9f3b9d33c73d22b05c2b5ab. La exportación sin hilos se sirve correctamente por HTTP local.
- Identidad del personaje original y copia integrada: SHA-256 99c78061ea1bdf8695ce5f8f74da0f18a214cf723588a6fa357ce4c496f796e1 en ambos. Los archivos originales de Rivermont no se han sobrescrito.
- Fuente editable del entorno: art/rivermont/Rivermont_biblioteca.blend; generador tools/build_rivermont.py. 12 recursos GLB. Cada edificio: 17 460 triángulos/10 materiales; personaje: 65 010 triángulos/22 huesos. Se priorizó conservar el recurso aprobado; siguen pendientes LOD y medición prolongada si el perfil futuro los necesita.
- Persisten pendientes Firefox, Edge, iframe real de itch.io y validación subjetiva del propietario. No se publica ni se hace push. No se añade ninguna funcionalidad ajena a la PoC. Coste adicional cero.

## Alcance de validacion actualizado por el propietario

Desde el 18/12/2026, validar en navegador exclusivamente con Google Chrome para ahorrar tiempo y recursos, hasta nueva indicacion expresa. Firefox, Edge y otros navegadores quedan fuera del alcance temporal; las menciones anteriores se conservan como historial y no obligan a ejecutarlos. Se mantienen las comprobaciones pertinentes de Godot, fisica, exportacion y empaquetado. Esta actualizacion documental no ha ejecutado nuevas pruebas.
