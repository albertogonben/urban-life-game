# Urban Life Game

## MVP · Preparación D0

El [GDD 1.45](docs/mvp/Urban_Life_Game_GDD_MVP.md) define los requisitos funcionales. El [plan técnico](docs/mvp/Urban_Life_Plan_Tecnico_MVP.md) propone cómo ejecutarlos. Consulta la [preparación técnica](docs/mvp/D0_PREPARACION.md) y el [seguimiento](docs/mvp/SEGUIMIENTO.md). D0 solo prepara la documentación. Cada tarea posterior requiere autorización expresa.

## PoC histórica · v0.0.3-poc

El arranque, los comandos, los controles y las referencias siguientes corresponden a la PoC integrada en main.

Explora Barrio Brisa con Lu Arantes. Una calle comercial, dos aceras y exteriores sin interacciones. El propietario aprobó la PoC el 18 de diciembre de 2026. La investigación tecnológica y artística queda cerrada. Consulta el [informe de cierre e inventario local](docs/CIERRE_003.md).

![Barrio Brisa](docs/art/validation/poc-v0.0.3/01-initial.png)

### Jugar en Windows

Abre project.godot en Godot 4.8 estable y pulsa F5. Para usar Windows PowerShell 5.1 desde la raíz, configura GODOT_PATH con el ejecutable de consola o pasa -Godot a Run, Validate o Export-Web. La exportación necesita las plantillas 4.8.stable. El juego y la exportación funcionan sin Blender.

~~~powershell
$env:GODOT_PATH = 'D:\Desarrollo\Godot\4.8\Godot_v4.8-stable_win64_console.exe'
.\tools\Run.ps1
.\tools\Validate.ps1
.\tools\Export-Web.ps1
.\tools\Package-Itch.ps1
.\tools\Verify-Delivery.ps1
.\tools\Serve-Web.ps1 -Port 8068
~~~

Tras iniciar el servidor abre [el juego local](http://127.0.0.1:8068/) en Google Chrome. Ctrl+C detiene el servidor. El ZIP de builds/poc-v0.0.3/ contiene index.html en raíz. No abrir el HTML como archivo local.

| Entrada | Acción |
|---|---|
| Clic / Escape | Capturar o liberar puntero y habilitar o suspender movimiento |
| WASD / Mayús | Caminar / correr |
| Ratón / rueda / R | Orbitar / zoom / recuperar vista |
| F3 / F8 / F9 | Panel / iniciar o cerrar sesión / copiar en nativo o descargar en web |

### Mapa del proyecto

- scenes/main/main.tscn reúne mundo, jugador, cámara e interfaz. scripts contiene la lógica y assets los recursos importados.
- tests reúne regresiones y capturas. tools contiene ejecución, exportación y producción histórica.
- art, Rivermont y art_lab conservan producción, originales e investigación. builds contiene salidas locales y también originales de casting que deben respaldarse antes de limpiar.
- [Consolidación](docs/POC_V0.0.3_CONSOLIDATION_REPORT.md) · [QA](docs/QA_REPORT.md) · [Arquitectura](docs/TECHNICAL_DESIGN.md) · [Arte](docs/ART_DIRECTION.md) · [Producción](docs/ART_PRODUCTION_PIPELINE.md) · [Licencias](docs/ASSET_LICENSES.md)
- [Visión](docs/GAME_CONCEPT.md) · [MVP preliminar](docs/MVP_SCOPE.md) · [Fases](docs/ROADMAP.md)
