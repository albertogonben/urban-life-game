# Lu Arantes en Character Showcase · 18/12/2026

[Juego en Chrome](validation/lu/09-browser.png) · [Frente](validation/lu/final-front.png) · [Perfil](validation/lu/final-side.png) · [Espalda](validation/lu/final-back.png) · [Vídeo](validation/lu/motion.webm)

## Ejecución desde la raíz en Windows PowerShell 5.1

```powershell
.\art_lab\character_showcase\Lab.ps1 Serve
```

Con la entrega local disponible, abrir http://127.0.0.1:8065/ en Google Chrome. Clic para capturar el ratón, WASD para desplazarse, Mayús para correr, ratón para orbitar, rueda para acercar o alejar, R para centrar y Escape para soltar el cursor. F3 muestra el panel, F8 inicia o cierra la medición y F9 descarga el resultado. Ctrl+C detiene el servidor.

Para regenerar con Godot 4.8 y plantillas web instaladas, usar los siguientes comandos. Se admite -Godot con la ruta del ejecutable. Run abre la versión nativa. Los modificadores -Brisa y -Original recuperan las variantes anteriores en directorios independientes. Los comandos históricos de ART LAB 03 para Brisa requieren ahora -Brisa.

```powershell
.\art_lab\character_showcase\Lab.ps1 Test
.\art_lab\character_showcase\Lab.ps1 Stride
.\art_lab\character_showcase\Lab.ps1 Export
.\art_lab\character_showcase\Lab.ps1 Shots
.\art_lab\character_showcase\Lab.ps1 Movie
node .\art_lab\character_showcase\encode.cjs "$HOME\AppData\Local\ms-playwright\ffmpeg-1011\ffmpeg-win64.exe" --lu
$env:NODE_PATH="$HOME\.cache\codex-runtimes\codex-primary-runtime\dependencies\node\node_modules"
node .\art_lab\character_showcase\chrome.cjs lu --input
node .\art_lab\character_showcase\chrome.cjs lu
```

## Integración y QA

Se verificó la huella del [original CC0](../ASSET_LICENSES.md) y se leyó el JSON del GLB 2.0 y la cabecera PNG. Coinciden los 1.726 triángulos, un material, 19 articulaciones, atlas de 256 × 512 y diez clips del [inventario](research/character-casting/inventario.json). La escena lu.tscn configura el GLB, los nombres de clip, la zancada y los ajustes de altura. lu.gd gira el modelo 180° de +Z a −Z, conserva la altura de 1,688 m y aplica filtrado de vecino más próximo con mipmaps. Se mantienen motion.gd, la cámara, la cápsula y Street Showcase. La huella del GLB de calle coincide con la fuente de ART LAB 02.

Se emplean parado, andar y correr. Los siete gestos y acciones restantes no representan locomoción continua. Las mezclas duran 110 ms al salir o entrar en reposo y 130 ms entre marcha y carrera con transferencia de fase. La velocidad efectiva y los recorridos estimados de 1,65 y 2,42 m por ciclo gobiernan la cadencia. El tobillo izquierdo avanza respecto al cuerpo en el eje Z unos 333 mm entre las fases 20 y 40 % de marcha y 240 mm entre 20 y 30 % de carrera.

[Apoyo](validation/lu/support.txt) · Se aplicaron los pesos y matrices de piel a los vértices inferiores en 20 fases por clip. Cada fila indica índice, mínimos de ambos lados y Z del tobillo izquierdo en mm. La pista vertical añadida en memoria compensa penetraciones originales de hasta 40 mm en marcha y 30 mm en carrera. En las fases medidas la suela inferior queda a 0 mm redondeados al caminar y se conserva el vuelo al correr. El muestreo en plano no garantiza contacto continuo entre claves, en bordillos o durante mezclas. Puede quedar deslizamiento en giros bruscos.

[Física sin ventana](validation/lu/physics.txt) · Cero fallos en tres recorridos contra obstáculos, bordillo sin pasos en el aire, ejes y diagonal, marcha a 1,6 m/s, carrera a 4,5 m/s, frenada, órbita, tres inversiones y deslizamiento y parada contra pared. [Regresión](validation/lu/export.txt) · Export-Web.ps1 ejecutó Validate.ps1 en la copia de trabajo, con 36 comprobaciones de la base superadas. La exportación usa Compatibility sin hilos. Se cotejaron los 16 archivos de builds/lu/lu-web.zip con builds/lu/project/builds/web, con index.html en raíz, rutas portables y avisos de Lu, Street y MakeHuman. Sin publicación.

[Prueba interactiva en Chrome](validation/lu/lu-input.json) · Sin errores registrados. Se observaron reposo, marcha, carrera, parada, giro de cámara, zoom de 3,2 a 2,8 m, recentrado, liberación del cursor y [descarga de métricas](validation/lu/session.txt). Las vistas de inspección y el vídeo proceden de Godot nativo. El vídeo usa 300 fotogramas a reloj fijo de 30 Hz y no mide rendimiento.

## Rendimiento en Chrome visible

[Mediciones](validation/lu/lu.json) · Chrome 159.0.8154.112, 1280 × 720, GTX 1650 mediante ANGLE D3D11, ventana con foco. Intervalos de _process durante unos 21 s por estado, con panel cerrado y sin errores de consola.

| Estado | FPS medios | P95 ms | P99 ms | Máximo ms | Intervalos >33,3 ms |
|---|---:|---:|---:|---:|---:|
| Reposo | 60,00 | 17,00 | 17,30 | 18,60 | 0 |
| Marcha | 60,00 | 17,00 | 17,40 | 19,60 | 0 |
| Carrera | 60,00 | 17,00 | 17,30 | 19,50 | 0 |

Las tres pasadas alcanzaron el objetivo de 60 FPS. La prueba interactiva independiente de 6,298 s con panel y capturas dio 59,70 FPS y un intervalo de 56,70 ms. No se garantiza un mínimo sostenido de 30 FPS en todas las condiciones. Chrome también abrió el WebM de 10 s a 1280 × 720 y se comprobó el avance de reproducción sin error.
