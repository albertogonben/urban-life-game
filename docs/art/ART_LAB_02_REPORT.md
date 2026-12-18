# ART LAB 02 · Street Showcase

18 diciembre 2026 · Rama codex/art-lab-02 · Coste adicional 0 € · Pendiente de revisión del propietario.

[Abrir la comparativa y las tres rondas](validation/art-lab-02/comparativa.html) · [Biblioteca](../../art_lab/street_showcase/) · [Licencias](../../art_lab/street_showcase/licenses/CC0.md)

![Google Chrome, captura real](validation/art-lab-02/09-browser-final.png)

## Ejecución local

Desde D:\Desarrollo\urban-life-game en PowerShell, ejecutar la línea correspondiente. La exportación ya está preparada en builds/street/project/builds/web. Serve necesita esa carpeta. En una copia nueva ejecutar Export antes de Serve.

~~~powershell
.\art_lab\street_showcase\Lab.ps1 Run
.\art_lab\street_showcase\Lab.ps1 Export
.\art_lab\street_showcase\Lab.ps1 Serve
~~~

Con el servidor activo abrir [Street Showcase en Chrome](http://127.0.0.1:8062/). Ctrl+C lo detiene. Clic para capturar el ratón, WASD para caminar, Mayús para correr, ratón para girar, rueda para acercar, R para centrar y Esc para liberar. Sin HUD en esta prueba artística. El parámetro ?qa=1 habilita las muestras locales que consulta chrome.cjs con Playwright. No se envían a terceros.

La carpeta art_lab lleva .gdignore. Lab.ps1 prepara un proyecto independiente bajo builds/street/project a partir de las escenas, scripts y assets locales. Allí cambia la escena de arranque y el preset, conserva Compatibility sin hilos y ejecuta tools/Export-Web.ps1, que invoca tools/Validate.ps1. Para abrir el editable Godot usar ese project.godot después de Run. Los cambios persistentes se hacen en art_lab/street_showcase. El lanzador vuelve a copiar los archivos al ejecutar. No se requiere Blender para jugar.

## Producción y candidatos para revisión

El eje de la calle discurre por X. Los límites de la franja explorable miden 25 × 18 m entre fachadas, con edificios y fondo fuera del recorrido. La acera del mercado concentra la actividad, la opuesta permite tomar distancia. La copia del mensajero v5 conserva el SHA-256 del activo. Se reutilizan jugador, cámara con barrido sobre capa 1 y colisiones de Rivermont. No hay acceso al comercio.

| Pieza | Decisión y observación visual |
|---|---|
| A1 · Brisa | Del GLB ensamblado se recuperan cuatro cristaleras, dos puertas y dos expositores de nueve productos por cuatro alturas cada uno. Se eliminan los dos expositores traseros, caja, mostrador y atrezo redundante. Fondo a 44 cm del frente, vidrio de alfa 0,115, etiquetas, carteles y emisión cálida. Balcones, flores, toldos, apliques y chimeneas completan la fachada. |
| T1 · alternativa Quaternius | CommonTree_2 tiene huecos y bifurcación visibles frente a la conífera escalonada. Tres instancias con cambios de giro y escala. El tronco original ocupaba demasiado espacio. Recorte alfa y luz transmitida para las hojas. Persisten planos de follaje visibles de cerca. |
| V1 · NormalCar1 | Turismo estacionado, perfil con lunas y pasos de rueda definidos, carrocería azul y altura corregida. Los cristales todavía parecen opacos. |
| D1 · Flower Group | Variación de tamaño en jardineras y balcones. El amarillo se lee bien a distancia pero su repetición es evidente. |
| P1 y S1 | Losas a matajunta biseladas de 89 × 60 cm, UV y grano local. Clean Asphalt reducido a 512 px con contraste limitado y tinte frío. Se distinguen calzada, señalización y acera. |
| M1 y fachadas | Banco, linterna, papelera y pizarra reutilizados. Café y floristería con contraventanas y toldos a rayas. La repetición de módulos y el fondo de ventanas planas son las principales diferencias con el concepto. |

Los enlaces individuales CC0 y SHA-256 están en licenses/. Drive devolvió cuota excedida para FBX y avisos. Se usaron fichas individuales verificadas en Poly Pizza. No se confirma pertenencia del árbol al paquete T1 exacto. Los originales se conservan en sources/. Materiales dentro de [Brisa.blend](../../art_lab/street_showcase/blender/Brisa.blend) y [street.glb](../../art_lab/street_showcase/exports/street.glb). Se agrupan piezas por conjunto y se comparten mallas en las instancias. La oclusión de contacto es una aproximación por vértice sobre losas. No se horneó iluminación global. Se evitó sumar mapas normales a todas las superficies o atlas adicionales sin necesidad medida.

Para reconstruir, textures/bake.py requiere Pillow y NumPy, ya disponibles en el Python de la sesión. Después ejecutar desde la raíz el generador con Blender 4.5.9. Regenera el editable, GLB y vistas de estudio. El personaje se instancia solo en Godot.

~~~powershell
& "$HOME\.cache\codex-runtimes\codex-primary-runtime\dependencies\python\python.exe" .\art_lab\street_showcase\textures\bake.py
& .\Rivermont\.tools\blender-4.5.9-windows-x64\blender.exe -b --factory-startup --python-exit-code 1 -P .\art_lab\street_showcase\blender\build.py -- --review
.\art_lab\street_showcase\Lab.ps1 Shots
.\art_lab\street_showcase\Lab.ps1 Test
~~~

## Evidencias y criterio artístico

Los pares A y [la composición B](validation/art-lab-02/B-blender.png) son renders de Blender. 01 es el arranque en Godot nativo. 02–08 usan cámaras de inspección en la escena ejecutada. 09 procede de Chrome. El concepto IA solo se muestra como referencia. Las perspectivas de las distintas versiones no son idénticas.

1. [Integración inicial](validation/art-lab-02/E0-overview.png) → [ronda 1](validation/art-lab-02/E1-overview.png). Corregidas rotaciones heredadas en fachadas y coche, tronco más estrecho, menor exposición y cámara frontal despejada.
2. [Ronda 1](validation/art-lab-02/E1-initial.png) → [ronda 2](validation/art-lab-02/E2-initial.png). Losas menos claras, contacto en el suelo, escaparates vecinos con productos, mayor distancia al horizonte y luz más alta.
3. [Coche en sombra](validation/art-lab-02/E2-vehicle.png) → [ronda 3](validation/art-lab-02/05-vehicle.png). Cambio de estacionamiento, farola alejada del encuadre, emisión de envases y ajuste de niebla. [Detalle final](validation/art-lab-02/03-shop-detail.png).

Respecto a las capturas 0.0.1 y 0.0.2, la mejora más clara es la lectura de productos detrás de los montantes, seguida de la copa y del firme. El concepto mantiene mejores reflejos, sombras de contacto, diversidad floral y un horizonte más complejo. La luz cálida se simula con materiales. La calle termina en límites físicos invisibles, las colisiones son envolventes simples y las copas no se ajustan rama a rama. Falta la decisión artística del propietario.

## QA

[Regresión headless](validation/art-lab-02/regression.txt) de la PoC copiada, 36 comprobaciones sin fallos. [Prueba de Street Showcase](validation/art-lab-02/headless.txt) en tres recorridos de 180 pasos, suelo confirmado ante puerta, vehículo y paso de peatones. El primer intento hacia el coche encontró el banco, se repitió desde la calzada. Se corrigió la omisión de scripts indirectos del primer paquete web y se reinició el servidor tras un conflicto de puerto. Exportación final de 38.600.453 bytes sin comprimir, con avisos de Godot, MakeHuman y CC0.

### Google Chrome y Playwright

Chrome 159.0.8154.112, 1280 × 720, NVIDIA GeForce GTX 1650 mediante ANGLE D3D11. Sesiones independientes en el mismo equipo. Muestras de performance.now() tomadas desde _process en modo QA local. FPS calculados como intervalos divididos por segundos. Los intervalos incluyen las pausas de ejecución y el coste de instrumentación. No son tiempos exclusivos de GPU.

| Google Chrome | Duración s | FPS medios | Media ms | Mediana ms | P95 ms | Máximo ms |
|---|---:|---:|---:|---:|---:|---:|
| Con ventana, reposo | 10,50 | 40,38 | 24,76 | 16,70 | 16,90 | 818,40 |
| Con ventana, recorrido parcial | 82,33 | 15,13 | 66,08 | 31,70 | 681,90 | 826,30 |
| Sin ventana, reposo | 10,36 | 1,45 | 690,39 | 796,80 | 842,80 | 842,80 |
| Sin ventana, recorrido verificado | 92,40 | 13,11 | 76,30 | 33,80 | 631,60 | 847,10 |

[Primera sesión](validation/art-lab-02/chrome-first.json) y [captura con ventana](validation/art-lab-02/E3-chrome.png). Las últimas muestras repiten posición, por lo que esa sesión no acredita movimiento continuo. [Segunda sesión](validation/art-lab-02/chrome.json) con Google Chrome instalado en modo sin ventana. Diez tramos alternando W y S por la acera, 70 muestras con foco y bloqueo del puntero, cambio de posición en los 69 intervalos y 70,08 m acumulados entre muestras. La captura 09 corresponde a esta sesión antes del movimiento. El recorrido web no cubre todos los ángulos ni toda la calzada. Ninguna de las dos sesiones finales registró errores de página o mensajes de consola de error o aviso.

**No se acreditan 30 FPS estables ni 60 FPS.** Se observan pausas de más de 800 ms incluso parado. La dispersión entre sesiones impide atribuirlas solo al contenido. El GLB contiene 13 mallas, 62 materiales, 9 imágenes y 109.932 triángulos únicos, 273.948 contando instancias antes del descarte de Godot. Conviene aislar primero la planificación de fotogramas de Chrome, la instrumentación y la carga de GPU. Después medir por separado sombras, follaje con recorte y repetición de flores antes de decidir recortes visuales. No se ha certificado otro hardware.

Para repetir la segunda prueba con Serve activo, en otra consola desde la raíz ejecutar lo siguiente. El script actualiza la captura 09 y chrome.json.

~~~powershell
$env:NODE_PATH="$HOME\.cache\codex-runtimes\codex-primary-runtime\dependencies\node\node_modules"
node .\art_lab\street_showcase\chrome.cjs
~~~

El ZIP local builds/street/Street-Showcase-Web.zip pesa 15.826.157 bytes y superó la verificación CRC. Abrir la exportación mediante HTTP local. No se ha publicado ni se han realizado commits.
