# PoC V0.0.2 · Entrega visual y jugable

Fecha: 18/12/2026. Proyecto: D:\Desarrollo\urban-life-game. Rama: feature/poc-v0.0.2-artistic-improvements. Base funcional: 6b89f9e (integración Rivermont v5 y restricción a Chrome), descendiente de 064f694. Auditoría remota de lectura: HEAD e50e29fa5beb6b2db6bcf05a8b97b9ab75d6894a; no se hace fetch, push, merge ni publicación. Se conservan todos los archivos ajenos sin versionar de Rivermont/.

## Diagnóstico y decisiones

Se inspeccionaron las dos capturas WEBP y el concepto PNG aprobados en art/references/. La cámara anterior (5.6 m, FOV 66°, pitch -0.22) reducía la presencia del mensajero; edificios con idéntica geometría y colores distintos, árboles uniformes, suelo liso y horizonte vacío reforzaban la sensación de maqueta. Se conservan arquitectura de escenas, mapa, personaje, control, licencias y herramientas. Se priorizan cámara y cuatro composiciones arquitectónicas compactas, sin ampliar el área jugable de 64 × 84 m.

## Cambios por bloque

| Bloque | Resultado |
|---|---|
| Cámara | 3.2 m iniciales, FOV 70°, objetivo de torso a 1.30 m y pitch -0.10. Rueda 1.8–6 m con interpolación exponencial; R restablece y orienta detrás del cuerpo. SpringArm esférico conserva máscara 1 y exclusión del jugador; un obstáculo no cambia el zoom solicitado. La rueda cancela desplazamiento web sólo con pointer lock. |
| Personaje, animaciones y movimiento | V5 protegido por comparación de bytes/SHA-256. Se revisan y conservan mezcla AnimationPlayer 0.18 s, orientación interpolada, reproducción ligada a velocidad, caminar 1.6 m/s, correr 4.5 m/s, aceleración 16 m/s² y frenada. No se altera cara, malla, rig ni clips. |
| Arquitectura | Café terracota alto con balcones y vegetación; farmacia salvia más estrecha con contraventanas; mercado ocre bajo con linterna y cubierta inclinada; librería tostada con huecos anchos y ático retranqueado. Ocho instancias, cuatro tipologías y rótulos congruentes. |
| Urbanismo y detalles | Mismo recorrido, terraza asimétrica y pizarra junto al café; juntas de losas en un módulo compartido 5 × 4 m; dos registros en asfalto. Se conservan cruces, bancos, farolas, papeleras, jardín, dos coches y un NPC sin IA. Colisiones simples para mobiliario y proyecciones de fachadas. |
| Vegetación | Tres siluetas de árbol: redonda, vertical y extendida; jardineras y plantas en balcones. Sin viento, navegación ni simulación. |
| Horizonte | Dos instancias de una silueta GLB con alturas y retranqueos variados fuera de los límites sólidos; zona no accesible. |
| Materiales y luz | Materiales del kit local, cuatro colores de comercio, paneles de exposición sobre cristal opaco, sol cálido a -43° y ambiente 0.38. Una pasada de refinamiento reduce la claridad excesiva de losas detectada en Chrome. Sin efectos incompatibles ni cambio de renderizador. |
| Interfaz | Marca conservada, cabecera más pequeña, controles compactos, versión 0.0.2, rueda/R/Escape/F3 explícitos. |
| Construcción | Generador Blender conserva originales y comprueba identidad del personaje; 19 GLB y catálogo editable. ZIP renombrado a V0.0.2 con avisos MakeHuman. Prueba de navegador restringida por código a Chrome. |

## Recursos y optimización

Se conservan mensajero v5, NPC, banco original, materiales Rivermont y escenas/metadatos UID. Se sustituyen únicamente las cuatro mallas de edificio; el resto de objetos se regenera desde la misma fuente, sin modificaciones intencionales de su diseño. Siete recursos nuevos: paving, tree_1, tree_2, terrace, shop_board, drain, skyline. Todos los modelos 3D visibles siguen Blender → GLB; los rótulos mantienen Label3D nativo. No hay recursos externos nuevos ni coste. Investigación y procedencia en ASSET_LICENSES.md.

Blender 4.5.9 LTS; Godot 4.8.stable.official.6b1d9928d, Compatibility, MSAA 2×, exportación web sin hilos. Mallas agrupadas por material; PackedScene, recursos GLB y materiales de pavimento reutilizados. Edificios: 13 212 / 8 988 / 5 592 / 7 368 triángulos frente a 17 460 por variante anterior. Catálogo completo: 19 recursos, 46224 triángulos (una copia de cada recurso, no suma de instancias en escena). Personaje intacto: 65 010 triángulos/22 huesos.

## Comparación visual real

| Antes | V0.0.2 observada |
|---|---|
| Personaje pequeño y cámara elevada | En 01-initial.png el personaje ocupa aproximadamente 40 % de la altura; cámara más baja y cercana. |
| Misma fachada cambiando color | Alturas, ancho, huecos, balcones, contraventanas y cubiertas distintos. |
| Acera lisa y final vacío | Losas con juntas y edificios de fondo; límites físicos todavía visibles desde algunos ángulos. |
| Paneles grandes de UI | Cabecera y ayuda más compactas. |

Capturas reales finales de Google Chrome a 1280 × 720, sin imágenes generadas: [inicial](art/validation/poc-v0.0.2/01-initial.png), [calle](art/validation/poc-v0.0.2/02-main-street.png), [comercio](art/validation/poc-v0.0.2/03-shop.png), [vista elevada con órbita](art/validation/poc-v0.0.2/04-elevated.png), [zoom mínimo](art/validation/poc-v0.0.2/05-zoom-min.png), [zoom máximo](art/validation/poc-v0.0.2/06-zoom-max.png). La vista elevada usa la cámara normal; no es una vista aérea de todo el mapa.

## Validación y métricas

Validate.ps1 ejecutado; Export-Web.ps1 repite importación y pruebas: 36 comprobaciones físicas, 0 fallos. Chrome con ventana 159.0.8154.112: 16/16 comprobaciones, 0 errores y 0 avisos de consola. Medición final 2026-12-18T13:05:36.722Z: FPS mínimo 60, media 60, máximo 60, 30 muestras cada 500 ms tras calentamiento, recorrido y órbita. Canvas 1280 × 720; ANGLE (NVIDIA, NVIDIA GeForce GTX 1650 (0x00001F82) Direct3D11 vs_5_0 ps_5_0, D3D11). Es una muestra estacionaria breve tras explorar, no una garantía de estabilidad prolongada. La pasada anterior midió 57–60 FPS (media 59.8); la final corresponde al pavimento corregido y otra posición.

Web: 35 172 992 bytes (35.17 MB decimales). ZIP: 12 366 086 bytes (12.37 MB), frente a 36.26 MB / 13.36 MB anteriores. SHA-256 ZIP: 48f802152100f4d3c69d0446c41677e94e338fb7fc59dca5eb65d29ccfc5e1ba. Package-Itch.ps1 ejecutado con Windows PowerShell 5.1; verifica índice en raíz, separadores y avisos. Identidad de GLB de personaje: 99c78061ea1bdf8695ce5f8f74da0f18a214cf723588a6fa357ce4c496f796e1 en fuente y copia.

## Incidencias y límites

- Primera importación restringida: Godot emitió Safe save failed por permisos de configuración. Se repitió con ejecución autorizada, sin desactivar guardado seguro ni antivirus; importación final correcta.
- El primer ensayo web enviaba un único evento de rueda enorme; Godot lo interpretó como un paso. Se corrigió el ensayo para enviar pasos individuales; límites y controles reales pasan. Evidencia inicial local builds/qa/chrome-failure.json.
- El puerto 8060 ya estaba servido; un intento de segundo servidor detectó puerto ocupado. Se reutilizó el servidor local existente sin detenerlo.
- Pavimento demasiado claro en primera captura: se ajustó el material, se regeneró y reexportó, y se repitió Chrome. Sólo una pasada adicional de refinamiento artístico.
- El concepto tiene vegetación más orgánica, fachadas e interiores aparentes más ricos, nubes y sombras más suaves. Esta entrega mantiene geometría estilizada simple, cristales opacos con decoración exterior, cielo procedural sin nubes y medianeras simples. No se afirma que iguale la referencia.
- No se midieron memoria, frame times, otros equipos ni sesiones largas. No se realizó una nueva prueba gráfica nativa independiente: la validación gráfica de esta versión es Chrome. Iframe real de itch.io y pérdida de foco del navegador requieren recorrido manual; Firefox/Edge y otros navegadores están fuera del alcance autorizado.
- No se automatizan todas las esquinas ni cada accesorio; pruebas físicas y recorrido gráfico son complementarios. Valoración de comodidad, pies y animaciones durante un recorrido largo pendiente del propietario.

## Entrega y reproducción

Proyecto: D:\Desarrollo\urban-life-game. Ejecutar desde esa carpeta:

~~~powershell
.\tools\Run.ps1 -Godot 'D:\Desarrollo\Godot\4.8\Godot_v4.8-stable_win64_console.exe'
# Web ya generada; usar un puerto libre si el anterior sigue activo:
.\tools\Serve-Web.ps1 -Port 8060
~~~

Abrir http://127.0.0.1:8060/ en Google Chrome y hacer clic. WASD mover, Shift correr, ratón orbitar, rueda zoom, R restablecer, Escape liberar, F3 FPS. ZIP local: D:\Desarrollo\urban-life-game\builds\urban-life-game-poc-0.0.2-web.zip. Capturas y evidencias persistentes: docs/art/validation/poc-v0.0.2/. Logs completos locales: builds/qa/. No se publica ni se hace push o merge.

Pendiente del propietario: aprobación artística frente al concepto, comodidad de cámara y controles y recorrido largo; después, autorización separada para publicación. El alcance del MVP permanece intacto y sin implementar.
