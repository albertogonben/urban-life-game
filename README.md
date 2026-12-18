# Urban Life Game · PoC 0.0.2

Barrio Brisa: una pequeña calle urbana original en 3D Low Poly. Godot 4.8, GDScript, Compatibility, WebGL 2 / WebAssembly sin hilos. Esta entrega valida exploración, personaje animado y cámara; no desarrolla el MVP.

## Jugar en Windows

Desde la raíz del repositorio, en Windows PowerShell 5.1:

~~~powershell
$env:GODOT_PATH = 'D:\Desarrollo\Godot\4.8\Godot_v4.8-stable_win64_console.exe'
.\tools\Run.ps1
~~~

Alternativa: importar project.godot en Godot 4.8 y pulsar F6 en main.tscn o F5.

WASD: movimiento relativo a cámara; Shift: correr; ratón: mirar; rueda: zoom 1,8–6 m; R: restablecer detrás del personaje; Escape: liberar ratón y detener movimiento; clic: capturar de nuevo; F3: FPS. Al cambiar de aplicación se libera el ratón. Sin salto; caminar y correr sobre calles y aceras.

## Validar y construir

~~~powershell
.\tools\Validate.ps1
.\tools\Export-Web.ps1
.\tools\Package-Itch.ps1
.\tools\Serve-Web.ps1 -Port 8060
~~~

Abrir http://127.0.0.2:8060/ con Google Chrome con WebGL 2 habilitado; hacer clic en el juego. No abrir index.html con file://. Ctrl+C detiene el servidor. El servidor escucha sólo en loopback y no requiere administrador. Puede pasarse -Godot a Run/Validate/Export-Web en lugar de la variable de entorno.

Exportación: builds/web/index.html y archivos adyacentes. Paquete: builds/urban-life-game-poc-0.0.2-web.zip. Logs: builds/qa/. Los builds no se versionan.

## Publicación manual en itch.io

El propietario crea un proyecto de tipo HTML, carga el ZIP, marca que se reproduce en navegador y configura 1280 × 720, con opción de pantalla completa. No activar soporte de SharedArrayBuffer/hilos. Previsualizar, probar captura del ratón, Escape y recaptura dentro del iframe. Publicar sólo tras validación y autorización del propietario; esta entrega no publica ni utiliza credenciales.

## Arquitectura y pruebas

scenes/: escenas reutilizables; scripts/: mundo, geometría, humanoide articulado, jugador, cámara, HUD; tests/integration.gd: pruebas reales de física; tools/: automatización Windows PowerShell 5.1. Los recursos 3D se importan de GLB generados en Blender con la fuente Rivermont; Godot ensambla sus instancias y colisiones.

Ver docs/POC_SPECIFICATION.md, docs/TECHNICAL_DESIGN.md, docs/ASSET_LICENSES.md y docs/QA_REPORT.md. Las pruebas headless no acreditan calidad visual ni rendimiento web. El alcance del MVP se validará después de esta PoC.


## Repetir prueba opcional de Chrome

Con el servidor encendido y Playwright disponible en el entorno de herramientas (no se instala para ejecutar el juego):

~~~powershell
# Opcional: $env:PLAYWRIGHT_MODULE = "ruta a una instalacion existente de playwright"
$env:BROWSER_CHANNEL = "chrome"
node .\tests\browser-smoke.cjs
~~~

Se abre Chrome, se ejecutan entradas reales y se escriben capturas y mediciones de FPS en builds/qa/. Mantener la ventana visible durante la medición. Resultado actual con Rivermont en el equipo de prueba: consulte docs/QA_REPORT.md para las comprobaciones y métricas de esta versión. Por indicación del propietario, las validaciones en navegador se limitan temporalmente a Google Chrome; consulte el informe de QA para las condiciones y límites.

## Actualización Rivermont

Personaje activo: mensajero v5, idéntico al GLB aprobado de Rivermont/entrega_personaje_v5, con idle/walk/run y esqueleto de 22 huesos. Jugador y NPC comparten fuente. Edificios y mobiliario siguen el mismo flujo Blender → GLB y materiales del kit Rivermont. No es necesario tener Blender para jugar ni exportar los recursos existentes.

Para regenerar la biblioteca desde los originales locales sin modificarlos:

~~~powershell
.\tools\Build-Rivermont.ps1
# Alternativa: .\tools\Build-Rivermont.ps1 -Blender "ruta\blender.exe"
.\tools\Export-Web.ps1
.\tools\Package-Itch.ps1
~~~

El catálogo generado se puede abrir en art/rivermont/Rivermont_biblioteca.blend. Guarda ediciones manuales con otro nombre: regenerar sustituye sólo ese catálogo y los GLB generados, nunca la entrega original del personaje. Origen y permisos en docs/ASSET_LICENSES.md. Las métricas anteriores a esta integración no se atribuyen al modelo nuevo; ver la última sección de docs/QA_REPORT.md.

## Entrega V0.0.2

Cámara inicial a 3.2 m, zoom con rueda y R, cuatro tipologías y comercios, tres árboles, losas, terraza y horizonte. Personaje v5 intacto. [Cambios y comparativa](docs/POC_V0.0.2_CHANGELOG.md); [captura inicial real de Chrome](docs/art/validation/poc-v0.0.2/01-initial.png). Validación final: 36 comprobaciones físicas y 16 de Chrome aprobadas; muestra breve de 60 FPS a 1280×720 en GTX 1650. La aceptación artística y el recorrido manual largo siguen pendientes del propietario.
