# Informe QA · PoC 0.0.1

Estado: implementación PoC completada, validaciones de motor y Chrome aprobadas; validación del propietario y matriz completa de navegadores pendientes.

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
