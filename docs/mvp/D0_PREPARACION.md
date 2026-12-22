# D0 · Preparación técnica del MVP

Base comprobada en main, `2bcc623` (PR #2). PoC integrada en `74b9881`, etiqueta `v0.0.3-poc`. Se mantiene el [inventario local](../CIERRE_003.md). Presupuesto adicional de 0 €.

## Entorno comprobado

Godot de consola devuelve `4.8.stable.official.6b1d9928d`. Están presentes las plantillas web sin hilos de depuración y producción en `%APPDATA%/Godot/export_templates/4.8.stable`, Chrome y la carpeta de Blender 4.5.9 en `Rivermont/.tools`. Windows PowerShell 5.1 analiza los scripts de tools sin errores de sintaxis.

## Reutilización y separación propuesta para D1

| Base comprobada de la PoC | Cambio propuesto |
|---|---|
| project.godot arranca scenes/main/main.tscn a 1280 × 720 con Compatibility. scripts/main.gd y hud.gd gestionan entrada y métricas. | Conservar F5 y ejecutar scenes/mvp/main.tscn explícitamente. Separar HUD jugable, captura del puntero, pausa y métricas. |
| scenes/player/player.tscn y scripts/player.gd, orbit_camera.gd y humanoid.gd | Reutilizar cápsula, cámara y animación con Lu provisional. Comprobar cámara en interiores y adaptación a otro esqueleto antes de D2. |
| scripts/neighborhood.gd y rivermont_assets.gd | Medir módulos y colisiones en el recorrido vivienda, mercado y plaza. Evitar duplicar obstáculos. |
| export_presets.cfg solo tiene Web sin hilos y selecciona main.tscn y rivermont_assets.gd. | Crear Web MVP con dependencias propias y salida builds/mvp/web/index.html. El perfil por sí solo conserva el arranque de la PoC. Configurar la escena MVP en una copia temporal limpia fuera del árbol importado y verificar el paquete y el inicio real. |
| tests/integration.gd carga la PoC directamente. tools/Export-Web.ps1 valida y escribe en builds/poc-v0.0.3/web. | Conservar comandos y pruebas históricos. Separar pruebas, avisos, registros y salida del MVP. Probar MIS-001 y recarga desde casa sin duplicar la recompensa, con guardado aislado. |

## Validación disponible y pendiente

Desde la raíz, para futuras regresiones de la PoC en Windows PowerShell 5.1. La exportación vuelve a validar y escribe en la salida histórica. Proteger las builds existentes antes de usarla.

~~~powershell
$env:GODOT_PATH = 'D:\Desarrollo\Godot\4.8\Godot_v4.8-stable_win64_console.exe'
.\tools\Validate.ps1
.\tools\Run.ps1
.\tools\Export-Web.ps1
.\tools\Serve-Web.ps1 -Port 8068
~~~

D0 solo incluye inspección y comprobaciones documentales. Quedan pendientes importación y física headless (integration y motion), revisión gráfica nativa, exportación y recorrido en Google Chrome. Node 22.15.0 está disponible, pero no resuelve Playwright en esta sesión. Para usar tests/browser-smoke.cjs, localizar el módulo mediante PLAYWRIGHT_MODULE y aislar las capturas históricas antes de ejecutar. No se han medido FPS.
