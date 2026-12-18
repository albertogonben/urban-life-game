# Urban Life Game · PoC 0.0.1

Barrio Brisa: una pequeña calle urbana original en 3D Low Poly. Godot 4.8, GDScript, Compatibility, WebGL 2 / WebAssembly sin hilos. Esta entrega valida exploración, personaje animado y cámara; no desarrolla el MVP.

## Jugar en Windows

Desde la raíz del repositorio, en Windows PowerShell 5.1:

~~~powershell
$env:GODOT_PATH = 'D:\Desarrollo\Godot\4.8\Godot_v4.8-stable_win64_console.exe'
.\tools\Run.ps1
~~~

Alternativa: importar project.godot en Godot 4.8 y pulsar F6 en main.tscn o F5.

WASD: movimiento relativo a cámara; Shift: correr; ratón: mirar; Escape: liberar ratón y detener movimiento; clic: capturar de nuevo; F3: FPS. Al cambiar de aplicación se libera el ratón. Sin salto; caminar y correr sobre calles y aceras.

## Validar y construir

~~~powershell
.\tools\Validate.ps1
.\tools\Export-Web.ps1
.\tools\Package-Itch.ps1
.\tools\Serve-Web.ps1 -Port 8060
~~~

Abrir http://127.0.0.1:8060/ con Chrome, Edge o Firefox con WebGL 2 habilitado; hacer clic en el juego. No abrir index.html con file://. Ctrl+C detiene el servidor. El servidor escucha sólo en loopback y no requiere administrador. Puede pasarse -Godot a Run/Validate/Export-Web en lugar de la variable de entorno.

Exportación: builds/web/index.html y archivos adyacentes. Paquete: builds/urban-life-game-poc-0.0.1-web.zip. Logs: builds/qa/. Los builds no se versionan.

## Publicación manual en itch.io

El propietario crea un proyecto de tipo HTML, carga el ZIP, marca que se reproduce en navegador y configura 1280 × 720, con opción de pantalla completa. No activar soporte de SharedArrayBuffer/hilos. Previsualizar, probar captura del ratón, Escape y recaptura dentro del iframe. Publicar sólo tras validación y autorización del propietario; esta entrega no publica ni utiliza credenciales.

## Arquitectura y pruebas

scenes/: escenas reutilizables; scripts/: mundo, geometría, humanoide articulado, jugador, cámara, HUD; tests/integration.gd: pruebas reales de física; tools/: automatización Windows PowerShell 5.1. Los recursos visuales originales se generan al cargar la escena y están completos en el código fuente.

Ver docs/POC_SPECIFICATION.md, docs/TECHNICAL_DESIGN.md, docs/ASSET_LICENSES.md y docs/QA_REPORT.md. Las pruebas headless no acreditan calidad visual ni rendimiento web. El alcance del MVP se validará después de esta PoC.


## Repetir prueba opcional de Chrome

Con el servidor encendido y Playwright disponible en el entorno de herramientas (no se instala para ejecutar el juego):

~~~powershell
# Opcional: $env:PLAYWRIGHT_MODULE = "ruta a una instalacion existente de playwright"
$env:BROWSER_CHANNEL = "chrome"
node .\tests\browser-smoke.cjs
~~~

Se abre Chrome, se ejecutan entradas reales y se escriben capturas y mediciones de FPS en builds/qa/. Mantener la ventana visible durante la medición. Resultado observado en el equipo de prueba: 19 ensayos de física y 11 de Chrome aprobados; 60 FPS en la muestra breve. Firefox y Edge siguen pendientes; consulte el informe de QA para las condiciones y límites.
