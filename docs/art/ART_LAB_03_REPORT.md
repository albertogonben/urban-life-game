# ART LAB 03 · Character Showcase

18 de diciembre de 2026 · codex/art-lab-03 · 0 € · candidato para revisión del propietario

[Comparativa interactiva](validation/art-lab-03/comparativa.html) · [Movimiento](validation/art-lab-03/motion.webm) · [Modelo editable](../../art_lab/character_showcase/blender/Brisa.blend) · [GLB](../../art_lab/character_showcase/exports/Brisa.glb)

![Arranque real en Google Chrome](validation/art-lab-03/09-browser.png)

## Cómo probarlo

Desde D:\Desarrollo\urban-life-game en Windows PowerShell, con Google Chrome de escritorio para la web. El paquete local está en builds/character/character-web.zip con index.html en la raíz. No se ha publicado. La web generada ya está disponible para Serve. En una copia limpia ejecutar Export primero.

~~~powershell
.\art_lab\character_showcase\Lab.ps1 Serve
~~~

Abrir http://127.0.0.1:8063/ y hacer clic en el juego. Ctrl+C detiene el servidor. WASD se orienta con la cámara, Mayús corre, el ratón orbita y la rueda ajusta la distancia. R centra detrás del personaje, Escape libera el cursor y frena. F3 alterna las estadísticas. F8 comienza o termina la medición incluso con el panel oculto. F9 descarga el último resultado en web o lo copia al portapapeles en escritorio. Cerrar DevTools para evitar que capture las teclas. La página previene la búsqueda de F3. El resultado permanece hasta la siguiente medición.

Para probar sin automatización, esperar unos segundos tras cargar, activar F3 y F8, alternar acera y calzada en ambos sentidos durante un minuto, girar alrededor del coche, parar con F8 y descargar con F9. Mantener el foco y anotar resolución y otras aplicaciones abiertas.

~~~powershell
.\art_lab\character_showcase\Lab.ps1 Run
.\art_lab\character_showcase\Lab.ps1 Test
.\art_lab\character_showcase\Lab.ps1 Export
.\art_lab\character_showcase\Lab.ps1 Shots
.\art_lab\character_showcase\Lab.ps1 Bench
.\art_lab\character_showcase\Lab.ps1 Movie
node .\art_lab\character_showcase\encode.cjs "$HOME\AppData\Local\ms-playwright\ffmpeg-1011\ffmpeg-win64.exe"
~~~

Cada comando es independiente salvo la codificación, que requiere Movie. Añadir -Original a Run, Shots, Bench, Export o Serve para el control en builds/control y puerto 8064. El proyecto editable generado está en builds/character/project. Los cambios persistentes se hacen en art_lab/character_showcase. Para regenerar la fuente y el GLB experimentales, el script siguiente vuelve a escribir ambos a partir del v5 local. Conservar aparte cualquier edición manual.

~~~powershell
$b = '.\Rivermont\.tools\blender-4.5.9-windows-x64\blender.exe'
& $b -b --factory-startup --python-exit-code 1 -P .\art_lab\character_showcase\blender\build.py
& $b -b --factory-startup --python-exit-code 1 -P .\art_lab\character_showcase\audit.py
~~~

## Diagnóstico y elección

[Estado y huellas iniciales](validation/art-lab-03/initial.txt). Se partió de codex/art-lab-02 y se creó la rama local desde el mismo HEAD. Ya había cambios en docs/ASSET_LICENSES.md, entregas de Rivermont, experimentos y documentación sin seguimiento. La escena reutiliza street.glb y conserva luz, cielo, materiales, cajas y cámara. No se ha integrado el candidato en la PoC.

[Auditoría de Blender y GLB](validation/art-lab-03/audit.json). Mensajero_v5_cuello.blend corresponde a la entrega v5. El GLB activo es assets/characters/rivermont/mensajero_v5.glb. Una cápsula de radio 0,30 m y altura 1,80 m con centro a 0,90 m, capa 2, máscara 1 y ajuste al suelo de 0,35 m es común a ambos. Frente −Z, vertical +Y. En reposo v5 va de 8 mm a 1,823 m. Brisa va de cero a 1,835 m incluyendo pelo. La cápsula queda ligeramente por debajo de la coronilla.

| Recurso | Triángulos | Materiales | Imágenes | Bytes |
|---|---:|---:|---:|---:|
| v5 | 65 010 | 19 | 0 | 2 808 452 |
| Brisa | 51 706 | 18 | 0 | 2 403 040 |

Frente y espalda muestran mangas anchas, hombros horizontales, capucha poco legible y zapatillas rectangulares. En perfil el brazo descansa casi recto. El primer plano muestra cejas, iris, labios y dedos ya modelados. El cuello se ve largo desde atrás. No encontré base para sustituir la cara o atribuir la rigidez a la cámara. El clip original flexiona bastante las rodillas al correr. El controlador aceleraba cada eje por separado, interpolaba la orientación y reiniciaba el clip al cambiar de marcha. Input.get_vector ya normalizaba la diagonal de teclado.

| Opción | Imagen, proporciones y coherencia | Animación e integración | Web y reutilización |
|---|---|---|---|
| A · adaptar v5 | Conserva escala humana, identidad y rojo reconocible del concepto. Permite corregir la silueta vista desde atrás. | Control directo de pies y cadencia en los 22 huesos existentes. | GLB medido y contrato de tres ciclos reutilizable. Elegida. |
| B · [Ultimate Animated Character Pack](https://quaternius.com/packs/ultimatedanimatedcharacter.html) | Catálogo de 52 modelos. Ninguna mejora demostrada sobre el rostro y la ropa ya disponibles. | Habría que comprobar escala, pesos y ciclos de un modelo distinto. | CC0, reutilizable. Coste gráfico sin medir. |
| C · v5 y [Universal Animation Library](https://quaternius.itch.io/universal-animation-library) | Mantiene anatomía y requiere el mismo ajuste de ropa que A. | Rig humanoide para retargeting. Pendiente comprobar equivalencia de clavículas, manos, apoyo y arranques, paradas y giros de la edición gratuita. | CC0, reutilizable. Sin medición de clips convertidos. |

Las tres vías permiten investigar sin gasto. B y C quedaron en revisión de catálogo. Los enlaces permiten consultar las referencias del autor. Solo A se prototipó y comparó en juego. [Procedencia y licencias experimentales](../../art_lab/character_showcase/LICENSES.md). Sin nuevos recursos externos.

## Modelo, rig y movimiento

La sudadera se estrecha y cae hacia los extremos, con puños y bajo oscuros, capucha más ancha y pliegues posteriores. Pantalón azul carbón, suela marfil, talón rojo y puntera rebajada. Pelo lateral con flequillo facetado. Colores mate sin mapas adicionales. Se preserva la anatomía de MakeHuman y se simplifican mechones y piezas oculares. El detalle del bolsillo sigue siendo geométrico y su separación merece revisión en primer plano.

Se conserva la cadena pelvis, columna, pecho, cuello y cabeza, las clavículas y las cadenas de extremidades hasta manos y dedos de los pies. Hasta cuatro influencias por vértice, cero vértices sin asignar y error máximo de suma inferior a 0,0001 en las fuentes. Las piezas nuevas siguen pecho, cabeza y pies. La IK analítica mueve rodilla y tobillo al hornear en Blender. Sin IK en tiempo real. La caída de hombros acompaña el nuevo patrón de la prenda. El reposo desplaza ligeramente el peso y mueve el pecho. En carrera aumenta la inclinación y flexión de codos.

Los ciclos in situ a 30 Hz duran 2, 1 y 2/3 s. En v5 AnimationPlayer mezclaba 0,18 s y multiplicaba por 1,45 al caminar y 1,29 al correr. Brisa usa ciclos de 1,28 y 2,40 m, multiplicadores 1,25 en ambas marchas a 1,6 y 4,5 m/s. actor.gd calcula la reproducción con la distancia por ciclo, conserva fase entre marchas, mezcla durante 0,13 s entre ellas y 0,11 s con reposo. Umbrales de carrera de 2,48 y 2,12 m/s al acelerar y frenar. Se eligió AnimationPlayer por los tres ciclos y el control explícito de fase. Arranque, frenada y giro se resuelven sin clips adicionales.

motion.gd acelera el vector a 18 m/s² y frena a 29 m/s², gira hasta 16 rad/s y comunica velocidad horizontal efectiva después de colisionar. candidate.tscn separa cápsula y cámara del modelo exportado configurable en actor.gd. Para cambiar el visual se requiere un GLB orientado y escalado igual con Skeleton3D, AnimationPlayer y clips idle, walk y run, y recalibrar las dos distancias. No hay selector.

Una ronda conjunta tras el [prototipo](validation/art-lab-03/prototype.png) corrigió el desfase de brazos, el apoyo de carrera que levantaba la suela 13,6 mm, el tono de la sudadera y el exceso de geometría en ojos y pelo. El encuadre del mercado se desplazó para evitar el techo del coche. En las muestras de apoyo del pie izquierdo en Blender, el máximo de la base de la suela al caminar pasa de 27,6 mm a menos de 0,01 mm en valor absoluto. No se extrapola a giros o bordillos.

## QA de motor y navegador

[Regresión de la PoC copiada](validation/art-lab-03/regression.txt) con 36 verificaciones sin fallos. [Física experimental](validation/art-lab-03/physics.txt) en Godot 4.8 headless. Se alcanzaron fachada, coche y calzada manteniendo suelo. Subida de bordillo de 6 cm en x=6 sin pasos en el aire. Avance, retroceso, laterales y diagonal a 1,6 m/s, carrera a 4,5, retorno a marcha y parada. Tres inversiones con máximo de 0,267 rad por paso y cambio de eje al rotar cámara. La [primera prueba de pared](validation/art-lab-03/physics-initial.txt) alcanzó la jardinera en x=−5,22, compatible con centro −4, semiancho 0,92 y radio 0,30. En el tramo libre desde −7,5 avanzó 1,07 m lateralmente y dio velocidad visual cero al empujar de frente.

Medición adicional en Godot a 60 pasos/s con reloj fijo, recorrido recto desde x=−8 y tres ciclos de marcha. Excursión longitudinal del hueso foot.L en coordenadas mundiales durante el apoyo estimado, máximo menos mínimo por ventana. [v5](validation/art-lab-03/stride-control.txt) dio 5,53–8,44 mm a pie y 2,11–2,48 mm en carrera. [Brisa](validation/art-lab-03/stride-character.txt) dio 4,50–4,51 y 1,53 mm respectivamente. Los intervalos se delimitan por la fase diseñada para cada clip. Es una aproximación al deslizamiento del pie izquierdo en régimen estable. No se midió cada punto de la suela ni el pie derecho.

[Entradas en Chrome](validation/art-lab-03/character-input.json) con Playwright, sin errores registrados. Clic, W, Mayús, ratón, rueda de 3,2 a 2,8 m, R a 3,2 m, Escape y liberación del puntero. F3, F8 y F9 funcionaron en la ventana de prueba. [Panel](validation/art-lab-03/10-performance.png) y [resultado descargado](validation/art-lab-03/session.txt). Las demás direcciones se probaron por vectores en física. Recorrido grabado en Godot nativo con 300 fotogramas a reloj fijo, 10 s de reposo, marcha, carrera, parada, órbita y cambio de dirección junto al mobiliario. Las vistas individuales proceden del motor con cámara de inspección y poses de marcha y carrera congeladas a 0,10 s. No hay renders de Blender presentados como juego ni pruebas de otros navegadores.

## Rendimiento

Godot 4.8 Compatibility, GTX 1650, 1280 × 720, WebGL 2 sin hilos, Google Chrome 159.0.8154.112 con ventana, ANGLE D3D11. Una pasada por variante y plataforma con tres tramos de 21 s tras 3 s de calentamiento. Misma escena, encuadre y luz, ida y vuelta por la acera, inversión en x ±6, reinicio de posición al cambiar de tramo. Las diferencias de distancia reflejan las rampas y el tiempo de simulación. Se usaron entradas internas reproducibles y consulta espaciada de Playwright sin capturas durante estas pasadas. No se hizo otra prueba web sin ventana.

| Plataforma y modelo | Tramo | FPS medios | P95 ms | P99 ms | Máx ms | >33,3 / 50 / 100 ms |
|---|---|---:|---:|---:|---:|---|
| [Nativo v5](validation/art-lab-03/native-original.txt) | Quieto | 59,95 | 17,23 | 18,34 | 31,93 | 0 / 0 / 0 |
| Nativo v5 | Marcha | 60,01 | 16,85 | 17,59 | 33,28 | 0 / 0 / 0 |
| Nativo v5 | Carrera | 60,00 | 16,85 | 17,06 | 24,59 | 0 / 0 / 0 |
| [Nativo Brisa](validation/art-lab-03/native-final.txt) | Quieto | 60,00 | 17,15 | 17,49 | 17,91 | 0 / 0 / 0 |
| Nativo Brisa | Marcha | 60,00 | 17,09 | 17,52 | 33,47 | 1 / 0 / 0 |
| Nativo Brisa | Carrera | 60,00 | 17,12 | 17,89 | 35,16 | 1 / 0 / 0 |
| [Chrome v5](validation/art-lab-03/control.json) | Quieto | 60,00 | 17,10 | 17,50 | 18,50 | 0 / 0 / 0 |
| Chrome v5 | Marcha | 59,96 | 17,20 | 17,80 | 29,50 | 0 / 0 / 0 |
| Chrome v5 | Carrera | 60,01 | 17,80 | 18,20 | 20,30 | 0 / 0 / 0 |
| [Chrome Brisa](validation/art-lab-03/character.json) | Quieto | 60,00 | 17,00 | 17,60 | 20,60 | 0 / 0 / 0 |
| Chrome Brisa | Marcha | 59,91 | 17,30 | 18,00 | 54,40 | 1 / 1 / 0 |
| Chrome Brisa | Carrera | 59,96 | 17,70 | 18,50 | 36,00 | 1 / 0 / 0 |

La ventana nativa de Brisa perdió el foco parte de la marcha y gran parte de la carrera. Chrome informó foco en prácticamente todas las muestras de las pasadas finales. La [sesión inicial de control](validation/art-lab-03/control-concurrent.json), con otros trabajos de validación en curso, dio 15,85 FPS detenido y una pausa de 900,8 ms caminando. Al repetir por separado con el mismo navegador, GPU y escena se recuperó la cadencia. Esto sugiere variabilidad por carga o planificación. No aísla la causa de ART LAB 02. La versión anterior también evaluaba JavaScript cada fotograma en QA. Aquí el reloj es interno. No se recortaron sombras ni recursos ambientales. La cercanía de las medias a 60 no acredita un mínimo estable, una ventaja de GPU ni compatibilidad universal.

meter.gd mide intervalos entre llamadas a _process mediante Time.get_ticks_usec. Se cuentan intervalos completos, sin el parcial inicial y final. FPS medios = intervalos / segundos observados. Percentiles por rango superior en la serie ordenada al detenerse. Umbrales estrictos, acumulativos. Distancia horizontal acumulada por paso de física. Panel cada 300 ms, media y mínimo sobre hasta 120 intervalos, último tiempo y FPS del motor. El contador de primitivas incluye pasadas de render y no distingue triángulos únicos. Se muestran llamadas, objetos y memoria estática del motor si está disponible, N/D en caso contrario. Sin envío de datos. La serie de tiempos ocupa memoria hasta la siguiente sesión. La pausa de ordenar o descargar queda fuera de la medición.

### Repetición

~~~powershell
.\art_lab\character_showcase\Lab.ps1 Stride -Original
.\art_lab\character_showcase\Lab.ps1 Stride
.\art_lab\character_showcase\Lab.ps1 Export -Original
.\art_lab\character_showcase\Lab.ps1 Export
$env:NODE_PATH="$HOME\.cache\codex-runtimes\codex-primary-runtime\dependencies\node\node_modules"
node .\art_lab\character_showcase\chrome.cjs control
node .\art_lab\character_showcase\chrome.cjs character
node .\art_lab\character_showcase\chrome.cjs character --input
~~~

El script inicia y cierra su servidor loopback y actualiza las evidencias del navegador. Los tiempos se comparan mejor con las demás aplicaciones gráficas en reposo. Export utiliza las copias de tools/Validate.ps1 y tools/Export-Web.ps1 en builds, sin tocar las exportaciones previas del juego.

## Decisión pendiente

Revisar el peinado y cuello en primer plano, la separación de brazos y torso, la lectura del rojo en sombra, la cadencia de carrera y el giro de 180° con teclado. No se observaron separaciones graves en las vistas muestreadas. Sigue siendo posible el contacto entre mano y ropa o el patinaje al invertir el sentido. El giro no tiene pivote de pie bloqueado. La cámara mantiene el comportamiento de Street Showcase, incluido el acortamiento cerca de obstáculos. La aceptación artística, la comodidad de control y la certificación manual de rendimiento corresponden al propietario.

## Cierre de la entrega local

La exportación definitiva se generó con Windows PowerShell 5.1. El cambio posterior a los recorridos cronometrados fue corregir en el GLB la etiqueta informativa de velocidad de carrera de 3,9 a 3,6 m/s. Se verificó byte a byte que el resto del GLB es idéntico. La reproducción de juego ya usaba 2,40 m por ciclo. La comprobación de regresión volvió a dar 36 aciertos. El ZIP de 16 760 625 bytes superó CRC y la comparación de todos sus archivos con la web generada. Google Chrome cargó las dos vistas de perfil y reprodujo el WebM de 10 s de la comparativa. Las trece huellas iniciales de recursos y scripts se conservaron.
