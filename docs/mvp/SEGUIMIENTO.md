# Seguimiento del MVP

Rama activa `codex/d1-primer-reparto` desde `9aba247`. F5 conserva la PoC.

| Entrega | Estado |
|---|---|
| D0 · Preparación técnica | Integrada por PR #3. Verificados `f4cc432` y los cuatro documentos en `origin/main` (`9aba247`). |
| D1 · Primer reparto | En curso |
| D2 · Partidas y protagonistas | Sin iniciar |
| D3 · Compras y caja | Sin iniciar |
| D4 · Compra guiada y banco | Sin iniciar |
| D5 · Barrio y trabajos | Sin iniciar |
| D6 · Acabado y prueba integral | Sin iniciar |

**D1.** T01 base ejecutable y T02 estudio y exterior completadas por DEV. Pendientes T03 mercado y NPC, T04 MIS-001, T05 persistencia y T06 integración.

**Decisiones.** El [GDD 1.45](Urban_Life_Game_GDD_MVP.md) fija el diseño y el [plan 01](Urban_Life_Plan_Tecnico_MVP.md) propone la secuencia. Preservar la PoC por separado. Solo el propietario fusiona PR desde GitHub. Prueba de juego y aceptación del propietario en D6.

**Próximo paso.** Esperar autorización de T03 en esta rama. QA independiente al integrar D1.

## D1-T01 · Base ejecutable

Una instancia de `scenes/mvp/main.tscn` mantiene una sesión en memoria a las 10:00 y un jugador. Lu y la calle de la PoC son provisionales. Clic para tomar o recuperar control, WASD, Mayús para correr, ratón, rueda y R para cámara. Esc, pérdida de captura o de foco pausan. F3 alterna las métricas. E queda reservada para interacción.

Desde la raíz en Windows PowerShell 5.1, con las plantillas web de Godot 4.8 instaladas.

~~~powershell
$env:GODOT_PATH = 'D:\Desarrollo\Godot\4.8\Godot_v4.8-stable_win64_console.exe'
.\tools\Mvp.ps1 Validate
.\tools\Mvp.ps1 Run
.\tools\Mvp.ps1 Export
.\tools\Mvp.ps1 Serve
~~~

Abrir [el MVP local](http://127.0.0.1:8070/) en Google Chrome. Ctrl+C detiene el servidor. Usar siempre el script para exportar. El arranque cambia únicamente en una copia limpia de los recursos necesarios en %TEMP%, fuera del proyecto. Export incluye Validate y genera `builds/mvp/web/index.html` sin hilos, con avisos y licencias. Guarda la salida anterior en `builds/mvp/previous-*`. Al añadir recursos, revisar la lista de copia en Mvp.ps1 y las dependencias de Web MVP en export_presets.cfg.

Para repetir la prueba con el servidor activo, en otra consola ejecutar `node tests/mvp/chrome.cjs`. Si Node no resuelve Playwright, asignar a `PLAYWRIGHT_MODULE` la carpeta local del módulo. En esta máquina se encontró en `%LOCALAPPDATA%\npm-cache\_npx\e41f203b7505f1fb\node_modules\playwright`. La prueba usa un contexto nuevo y `?qa=1` para leer el estado local.

### Verificación DEV · 22 de diciembre de 2026

- Windows PowerShell 5.1 y Godot 4.8 estable 6b1d9928d. Export pasó importación limpia y runtime headless a 60 pasos por segundo. Un jugador, misma sesión, suelo, marcha, carrera, pérdida de foco, pausa repetida y hora fija. La prueba física simula la dirección.
- `Run -QuitAfter 90` y revisión de captura nativa a 1280 × 720, Compatibility, GTX 1650. La pausa inicial permite colocar la cámara y mostrar a Lu. Interacción comprobada en Chrome visible 159.0.8154.112 a la misma resolución. Sin evaluación de rendimiento.
- Chrome MVP OK con escena MVP, captura de ratón, giro, zoom, R, F3, marcha, carrera, Esc con teclas mantenidas, reanudación sin desplazamiento residual, liberación del puntero, cambio de pestaña y recuperación. Tras un tiempo de espera al capturar, la prueba comprueba el foco antes del clic. Registros y capturas locales en `builds/mvp/qa`.
- Corregida la omisión inicial del script de sesión en web. Verificados sesión y colisiones en el paquete, Lu y calle, hilos desactivados, avisos del motor y licencias incluidas las históricas de MakeHuman. SHA-256 de Lu coincide con [el registro](../ASSET_LICENSES.md).
- PoC en copia temporal independiente de project.godot, export_presets.cfg, assets, scenes, scripts, tests, tools y art/licenses. `.\tools\Export-Web.ps1` ejecutó `Validate.ps1` con integración y movimiento sin fallos y generó la web con avisos. Salidas y evidencias originales intactas. Sin nueva prueba gráfica de la PoC.

## D1-T02 · Estudio y recorrido exterior · 22 de diciembre de 2026

Base `63061d3`. Reutilizar las órdenes de T01. Al iniciar, clic y W hasta que aparezca **[E] Salir** en la puerta verde. Pulsar E. Seguir la acera hacia el este con las fachadas a la izquierda hasta Mercado Brisa. Pasado el banco de la acera, girar a la derecha hacia el centro del paseo y continuar hacia el este hasta la fuente. Volver por el mismo camino hasta el número 12 y pulsar E ante **[E] Entrar**. El mercado solo tiene acceso exterior preparado.

### Medidas y decisiones

- [Brisa](../../scripts/mvp/brisa.gd) usa metros en X/Z, este y sur positivos. Esquina NO en (−12, −50), barrio de 300 × 300 y núcleo NO de 150 × 150. Solo se construye el paseo de 126 × 18 y su perímetro de fachadas sólidas. El resto del plano queda reservado e inaccesible.
- Puerta en (13,5 / 0,2). Desde la aparición en acera (13,5 / 2,5) hasta el acceso (58,5 / 2,5) hay **45 m**. Desde allí por (64 / 2,5) y (64 / 9) hasta (108 / 9) hay **56 m**. Longitudes de la ruta peatonal por anclajes verificada en física, 101 m de ida y 202 m con regreso. Las propuestas de 44 y 52 m se adaptan al módulo de 9 m y al paso libre entre árboles y bancos.
- Estudio de 6 × 6 m aislado a Y = −20. Un jugador y una sesión, sin recargar la escena. E sin eco, fundido de 0,16 + 0,18 s con recolocación en negro, bloqueo temporal y recuperación según escenario. Zoom interior de 1,8 a 2,8 m y exterior de 1,8 a 6 m con memoria. La cámara puede acercarse más ante obstáculos.
- Lu sigue provisional. [Procedencia y fuente Blender](../ASSET_LICENSES.md#d1-t02--estudio-y-paseo-de-brisa). Se reutilizan las mallas de Street Showcase sin las colisiones de su escena. Fachadas repetidas y fuente estática para D1. Sin interior comercial, NPC funcionales, objetivos de misión ni guardado.

### Verificación DEV

- `Mvp.ps1 Export` con validación limpia. [Física](../../tests/mvp/runtime.gd) a 60 pasos/s con ida y vuelta andando y corriendo, cuatro cruces, eco, alcance, bloqueo, suelo, perímetro, fuente, recuperación, zoom e identidad. Corregidas la posición de una prueba de alcance y la omisión de los GLB en el perfil web.
- `Run -QuitAfter 90` toma vistas nativas en posiciones de control. [Chrome](../../tests/mvp/chrome.cjs) recorre la web mediante teclado y ratón. Revisión nativa con GTX 1650 y Chrome 159.0.8154.112 a 1280 × 720. En `builds/mvp/qa` quedan `native*.png`, `chrome.png`, `exit.png`, `street.png`, `market.png`, `plaza.png`, `home.png`, `return.png`, `runtime.log`, `chrome-t02.log` y `poc-t02.log`. Se apartó el cartel lateral del rótulo principal. Una ejecución perdió la captura del ratón y quedó en pausa. Repetición final completa con Chrome MVP OK, un jugador a las 10:00 dentro del estudio.
- PoC validada y exportada con `Export-Web.ps1` en copia temporal aislada. Integración y movimiento sin fallos, salidas históricas intactas. Sin nueva revisión gráfica de la PoC ni medición de rendimiento.
