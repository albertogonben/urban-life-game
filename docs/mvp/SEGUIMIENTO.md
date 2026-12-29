# Seguimiento del MVP

Rama activa `codex/d6-acabado-prueba-integral` desde `283818e`. F5 conserva la PoC.

| Entrega | Estado |
|---|---|
| D0 · Preparación técnica | Integrada por PR #3. Verificados `f4cc432` y los cuatro documentos en `origin/main` (`9aba247`). |
| D1 · Primer reparto | QA independiente APTO sobre `af2589d`. Integrada por el propietario mediante PR #4 en `8563e28`. |
| D2 · Partidas y protagonistas | Integrada por el propietario mediante PR #5 en `3e54c7f`. |
| D3 · Compras y caja | Integrada por el propietario mediante PR #6 en `18d5c12`. |
| D4 · Compra guiada y banco | Integrada por el propietario mediante PR #7 en `c7cdc7a`. |
| D5 · Barrio y trabajos | Integrada mediante PR #8 en `283818e`. |
| D6 · Acabado y prueba integral | Cerrada con aceptación funcional definitiva del MVP sobre `ab07e71` y los cambios locales de D6-T08 y D6-T09. QA verificó MIS-003. Las pausas nocturnas quedan en observación sin bloquear el cierre. |

**D1.** T01 base ejecutable, T02 estudio y exterior, T03 mercado y NPC, T04 MIS-001 y T05 persistencia completadas por DEV. Ver la integración en T06.

**Decisiones.** El [GDD 1.45](Urban_Life_Game_GDD_MVP.md) fija el diseño y el [plan 01](Urban_Life_Plan_Tecnico_MVP.md) propone la secuencia. Preservar la PoC por separado. Solo el propietario fusiona PR desde GitHub. Prueba de juego y aceptación del propietario en D6.

**Estado actual.** D6 cerrada. La [candidata aceptada](#cierre-técnico-de-d6) queda local en la rama de la entrega.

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

## D1-T03 · Mercado Brisa, NPC y segundo esqueleto · 22 de diciembre de 2026

Base `d0a6b46`. Usar las órdenes de T01. En el recorrido de T02, girar hacia el rótulo de Mercado Brisa, acercarse y pulsar **E** para entrar. Avanzar al mostrador, pulsar **E** ante **[E] Hablar**, girar hacia la puerta y salir con **E**. La vecina está junto a la fuente, en el lado de llegada desde el mercado. Se puede volver a casa. La tienda permanece abierta con el reloj fijo a las 10:00.

- Tienda de 8 × 7 m a Y = −20 con un comerciante, seis estanterías decorativas, mostrador y paso central. Colisiones en capa 1. La cámara interior arranca a 74° de campo visual. Con el brazo comprimido a 0,85 m o menos se oculta temporalmente la malla del jugador para dejar ver el escenario.
- [Interacción](../../scripts/mvp/main.gd) con un único objetivo disponible en pantalla, delante de la cámara y con línea libre desde jugador y cámara. Alcance hasta el punto de interacción de 1,4 m en puertas y 2,1 m en NPC. Prioridad frontal y desempate por proximidad. Al pulsar E se revalida el objetivo. Para NPC se identifica al interlocutor y se emite `talk_requested(id)` con `merchant` o `neighbor`. Queda pendiente conectar MIS-001. Sin menú, oferta, pago ni guardado.
- [Recursos y fuentes Blender](../ASSET_LICENSES.md#d1-t03--mercado-e-interlocutores-provisionales--22122026). Lu y los dos interlocutores son provisionales. La vecina tiene materiales planos diferentes de los de Lu. El ensayo técnico queda en tests/mvp y fuera de Web MVP. El adaptador original admite los tres clips por configuración.

### Verificación DEV

- `Mvp.ps1 Export` con [física headless](../../tests/mvp/runtime.gd) a 60 pasos/s. Ida y vuelta andando y corriendo, ambas puertas en los dos sentidos, eco, fundido, recuperación, los dos NPC, competencia, empate, objetivo oculto o deshabilitado, barrera interpuesta y pérdida de alcance. PCK con tienda y ambos NPC, sin ensayo. Avisos de motor y licencias comprobados.
- `Mvp.ps1 Run -QuitAfter 180` en Godot 4.8 Compatibility, GTX 1650, 1280 × 720. Inspección de puertas, mostrador, estantes y plaza. Se corrigieron la oclusión de la cámara junto a las estanterías, el recorte de los pies en carrera y el brazo extendido de la vecina.
- [Ensayo nativo](../../tests/mvp/rig_trial.gd) con Man de Quaternius en el estudio y el mercado, 31 huesos frente a 19 de Lu, seis superficies, escala 0,39 y giro de 180° hacia −Z. Altura en reposo de 1,87–1,88 m. Tras corregir hasta 39 mm de hundimiento, el mínimo vertical de la malla deformada en 20 muestras por ciclo fue 0 mm en reposo, de −2 a +1 mm en marcha y de 0 a 219 mm en carrera con dos apoyos y vuelo. Se inyectaron velocidades en el adaptador con la cápsula quieta. No evalúa deslizamiento en desplazamiento ni el arte definitivo.
- [Google Chrome visible](../../tests/mvp/chrome.cjs) 159.0.8154.112 a 1280 × 720, con teclado y ratón. Chrome MVP OK, desde el estudio hasta la tienda, ambos interlocutores y regreso, un jugador a las 10:00. En `builds/mvp/qa` quedan `runtime.log`, `rig.log`, `native*.png`, `chrome-t03.log`, `market-entry.png`, `shop.png`, `merchant.png`, `market-exit.png`, `neighbor.png` y `return.png`. Sin medición de rendimiento.
- PoC en copia temporal aislada como en T01. `Export-Web.ps1` con `Validate.ps1`, 41 comprobaciones de integración y movimiento sin fallos. Exportación sin tienda, NPC ni ensayo de D1. Registro local `poc-t03.log`. Sin nueva revisión gráfica de la PoC.

## D1-T04 · MIS-001 «Bienvenida a Brisa» · 22 de diciembre de 2026

Base `03eeab0`. Usar las órdenes de T01. Seguir el marcador desde el estudio hasta Mercado Brisa por la acera de T02. En el mostrador, **E** abre el menú, **Intro** elige «Primer reparto» y otro **Intro** recibe el paquete. **Tab** muestra los detalles. **Esc** vuelve de los detalles a la oferta o cierra la conversación. Si Chrome libera el puntero o pierde el foco, hacer clic para recuperar el control. Salir del mercado y seguir el marcador hasta la vecina junto a la fuente. **E** entrega y cobra. **Intro** o **Esc** cierran el agradecimiento. El aviso dura siete segundos de control y permite seguir caminando.

- La [sesión](../../scripts/mvp/session/session.gd) contiene las reglas. Solo el paso `DELIVERY` representa un encargo activo y su único paquete protegido. El [HUD](../../scripts/mvp/hud.gd) presenta el paso, los interlocutores y los avisos. F3 sigue separado. Se omiten las interacciones con NPC sin acción disponible.
- El marcador se proyecta sobre el destino inmediato o indica hacia dónde girar. Las distancias son en línea recta. Entrar de nuevo en casa mantiene el objetivo y marca la salida. Los límites temporales de [Brisa](../../scripts/mvp/brisa.gd) ocupan la capa 3, solo para el jugador. Dejan cruzar el paseo entre X = 11 y 68 m, hasta 114 m con paquete. Tras el cobro queda libre todo el espacio de T02. La cámara mantiene el barrido en la capa 1.

### Estado para D1-T05

| Punto en memoria | Paso | Urbanitos / XP | Huecos libres | Progreso |
|---|---|---|---|---|
| Inicio en casa | `EXIT` | 0 / 0 | 10 | Guía desde el estudio. Sin paquete ni desbloqueos. |
| Reparto en curso | `DELIVERY` | 0 / 0 | 9 | Sin punto guardable. |
| Resultado | `COMPLETE` | 20 / 10 | 10 | MIS-001 terminada, sin encargo ni paquete. Exploración, compras y oferta de MIS-002 desbloqueadas. |

Siempre a las 10:00 y con el mercado abierto. T04 solo mantiene la sesión en memoria. Recargar inicia otra partida. Para T05, recuperar en casa el estado inicial o el resultado completo sin reproducir el pago, el aviso ni los diálogos. Las compras y MIS-002 solo tienen indicadores de desbloqueo.

### Verificación DEV

- `Mvp.ps1 Export` con Godot 4.8 estable y PowerShell 5.1. [Reglas y física headless](../../tests/mvp/runtime.gd) a 60 pasos/s con dirección simulada, ambos límites, regreso a casa y al mostrador con paquete, ambas puertas tras completar, interacción repetida y pausa del aviso. Para la interacción prematura se situó al jugador junto a la vecina por detrás del límite de la guía solo en la prueba. Importación limpia y Web MVP sin hilos, con HUD, licencias y avisos, sin ensayo de esqueleto.
- `Mvp.ps1 Run -QuitAfter 180` en Compatibility, GTX 1650. Inspección nativa en posiciones de control y ensayo de esqueleto de T03 completados. Revisión nativa y web a 1280 × 720. Corregidos el ajuste del brazo de cámara durante el diálogo, los símbolos ausentes en la fuente web y el solapamiento de la franja de acciones.
- [Chrome visible](../../tests/mvp/chrome.cjs) 159.0.8154.112 con teclado y ratón automatizados. **59,4 s reales** desde la toma de control en el estudio hasta la entrega, incluyendo carrera, desvío, capturas, pausa, cambio de pestaña y reapertura de menú y oferta. No mide la duración humana orientativa de 2–4 minutos ni el rendimiento de D1. Comprobados los cuatro objetivos, marcadores, E e Intro repetidos y mantenidos, Tab, Esc por capas, captura, F3 y encuadre idéntico durante la conversación y tras recuperar el foco. La comparación parte del menú reabierto para excluir el ajuste de zoom entre conversaciones.
- Resultado en Chrome tras cruzar el antiguo límite oeste y volver a casa a pie con el aviso ya retirado. Un jugador, 10:00, 20 urbanitos, 10 XP, 10 huecos libres, ambos desbloqueos y ninguna misión activa. Evidencias locales en `builds/mvp/qa` con `runtime.log`, `native*.png`, `rig.log`, `chrome-t04.log`, `limit.png`, `offer.png`, `details.png`, `collected.png`, `neighbor.png`, `thanks.png`, `reward.png` y `return.png`.
- PoC en copia aislada bajo `builds/mvp/poc-t04-*`. `Export-Web.ps1` ejecutó `Validate.ps1` con 41 comprobaciones de integración y pruebas de movimiento sin fallos. Paquete sin dependencias MVP y salidas históricas intactas. Registro `poc-t04.log`. Sin nueva revisión gráfica de la PoC.

## D1-T05 · Persistencia del primer reparto · 22 de diciembre de 2026

Base `e7d46e5`. El recorrido y los controles de T04 se mantienen. En [el MVP local](http://127.0.0.1:8070/) se recupera el punto automático antes de mostrar la guía. Si faltan los datos se crea el punto inicial. La carga siempre empieza en pausa en el estudio con Lu, el 1 de enero de 2027 a las 10:00 y el mercado abierto. Clic para tomar el control. Los dos estados recuperables son Inicio y Resultado de la tabla de T04.

### Punto automático y recuperación

- [Almacenamiento](../../scripts/mvp/storage/browser.gd) en `localStorage` de Chrome, por perfil y origen. Prefijo ordinario `ulg.mvp.brisa-d1.auto.` y prefijo `ulg.mvp.qa.brisa-d1.auto.` con `?qa=1`. Cambiar el origen o perfil separa las partidas. Borrar los datos del sitio elimina también la copia. La ejecución nativa solo conserva la sesión en memoria.
- [JSON v1](../../scripts/mvp/storage/checkpoint.gd) compacto con claves ordenadas, identificadores `brisa-d1`, `auto` y `lu_arantes`, instante de escritura Unix, fecha y minutos del barrio, saldo, XP, capacidad y lista de misiones completadas, vacía o con `MIS-001`. Se valida el registro completo frente a los dos estados coherentes. La sesión deriva los desbloqueos y el mundo reconstruye los límites. Cámara, posición, entradas, diálogos, avisos y paquete quedan fuera.
- [Autoguardado](../../scripts/mvp/storage/autosave.gd) al crear la partida y justo después de resolver la entrega, antes del agradecimiento. Se escribe y relee `candidate`, se valida y se conserva en `backup` el punto anterior, inicialmente una copia del primero. Se sustituye `primary` en una operación, se verifica por lectura y se retira el candidato. Un candidato suelto nunca se carga. Puertas, pausa, foco y cierre no guardan. Recargar con paquete descarta el intento.
- Ante un fallo de escritura se conserva el resultado en memoria. **G** con control y sin encargo reintenta el mismo punto pendiente. «Solo esta sesión» sigue visible aunque caduque la tarjeta de recompensa. Si el principal es ilegible se intenta cargar la copia y se avisa. Los datos dañados, desconocidos o incompatibles se protegen frente a escritura, incluso al jugar desde una copia. Sin punto recuperable se juega desde el inicio en memoria.

### Verificación DEV

Usar las órdenes de T01 con PowerShell 5.1 y Godot 4.8. Para las capturas nativas, `.\tools\Mvp.ps1 Run -QuitAfter 180`. Tras Export, ejecutar `node tests/mvp/chrome.cjs` con Serve activo. Detener Serve antes de las dos pruebas siguientes. Cada orden crea su propio perfil persistente desechable y gestiona el servidor de T01.

~~~powershell
node tests/mvp/persistence.cjs
node tests/mvp/persistence.cjs --faults
~~~

- Validate y Export con [reglas y física](../../tests/mvp/runtime.gd) a 60 pasos/s, incluidas interrupciones simuladas al preparar, copiar, promover y verificar el punto. Corregida la falta de scripts de persistencia en Web MVP y añadida su comprobación al exportar. Paquete sin hilos con licencias y avisos.
- Run en Compatibility, GTX 1650. Inspección nativa del estudio, la oferta y la recompensa. Ensayo de esqueleto de T03 completado. En Chrome visible 159.0.8154.112 a 1280 × 720, recorrido de T04 con foco, puntero, encuadre y aviso único de recompensa con «Partida guardada».
- [Persistencia real](../../tests/mvp/persistence.cjs) con teclado y ratón. Cierre completo de Chrome y reinicio de Serve entre tres aperturas con el mismo perfil y origen. Se recuperaron por separado el inicio y el resultado. Recargas en el estudio, la calle y el mercado antes de aceptar. Con paquete, regreso a casa, pausa, cambio de pestaña y recarga sin escrituras. Tras repetir el recorrido, una sola actualización verificada durante el agradecimiento. Tres recargas y visita a ambos NPC después de reabrir, con 20 urbanitos, 10 XP, 10 huecos libres y sin guía ni pago repetido. Comprobada la separación de la partida ordinaria.
- Fallos simulados en otro perfil de Chrome. Se interrumpió la escritura de `primary` tras validar el candidato. El punto inicial permaneció intacto, la recompensa en memoria y el aviso crítico visible tras los siete segundos. G recuperó el guardado exacto sin repetir efectos. También se ensayaron lectura denegada, punto truncado con y sin copia, XP incoherente y versión posterior. Sin pérdida ni sobrescritura de los datos de prueba protegidos.
- PoC aislada en `builds/mvp/poc-t05-*`. `Export-Web.ps1` ejecutó `Validate.ps1`, con 41 comprobaciones de integración y movimiento sin fallos. Exportación sin recursos del MVP. Salidas históricas intactas. Sin revisión gráfica nueva de la PoC.
- Evidencias locales en `builds/mvp/qa` con `runtime.log`, `rig.log`, `chrome-t05.log`, `persistence-t05.log`, `persistence--faults-t05.log`, `poc-t05.log`, `native*.png`, `reward.png` y `save-*.png`. Los perfiles `chrome-d1-*` y las partidas quedan fuera de Git.

**Dependencia para D2.** Ampliar el formato para ranuras y puntos manuales, decidir la migración del punto provisional de Lu y ofrecer gestión y recuperación explícitas. D1 presupone una sola pestaña de juego por partida. No hay sincronización entre sesiones simultáneas.

## D1-T06 · Integración del primer reparto · 23 de diciembre de 2026

DEV en `codex/d1-primer-reparto`, sobre T05 `b8c5aec`. Se mantienen la escala de T02, el estudio, el paseo diurno y el mercado, Lu y los dos NPC provisionales de T03, el HUD y las reglas de T04 y el punto automático v1 de T05. El marcador guía sin mapa. Compras y MIS-002 son desbloqueos internos. El menú, las ranuras y los protagonistas definitivos quedan fuera de D1.

### Reproducción

Desde la raíz en Windows PowerShell 5.1 con `GODOT_PATH` y `PLAYWRIGHT_MODULE` según T01. Mantener Chrome visible y en primer plano. Cada prueba usa un perfil aislado en el origen `http://127.0.0.1:8070/`.

~~~powershell
.\tools\Mvp.ps1 Validate
.\tools\Mvp.ps1 Run -QuitAfter 180
.\tools\Mvp.ps1 Export
.\tools\Mvp.ps1 Serve
# En otra consola con Serve activo
node tests/mvp/chrome.cjs
# Tras detener Serve con Ctrl+C, ejecutar en serie con el puerto libre
node tests/mvp/persistence.cjs
node tests/mvp/persistence.cjs --faults
node tests/mvp/performance.cjs
~~~

### Comprobaciones DEV

Evidencias DEV conservadas en `builds/mvp/qa/d1-t06-b8c5aec/`. Godot 4.8 estable `6b1d9928d`, Compatibility, 1280 × 720, Google Chrome 159.0.8154.113.

- **Headless.** Importación limpia, reglas, autoguardado, física a 60 pasos/s y recorrido de 45 + 56 m andando y corriendo superados. Incluye suelo, límites, puertas, bloqueo por obstáculo, interacción repetida y recuperación. Una prueba nueva verifica que completar y reintentar respeta una copia o candidato de versión posterior. Ver `runtime.log`.
- **Gráficos nativos.** OpenGL 3.3, GTX 1650, controlador 555.99. Revisión de `native*.png` en posiciones de control. El ensayo del segundo esqueleto de T03 pasó en ambos interiores con reposo, marcha y carrera (`rig.log`). La captura junto al estante desactivaba también la ocultación de Lu con el brazo comprimido. Ahora aplica la misma regla de cámara que el juego. Comparar `before-t06-shelves.png` y `native-shelves.png`.
- **Web de producción.** Verificados inicio MVP, hilos desactivados, seis GLB, scripts compartidos y de D1, avisos de Godot, CC0, Street, Lu, NPC y las tres copias históricas de MakeHuman. Sin ensayo, laboratorios, escena de inicio ni barrio de la PoC. SHA-256 de Lu conforme al registro. Ver `export.log`. La conexión al medidor se limita a QA con el instrumento presente para evitar el error de interfaz ausente en el recorrido normal.
- **Chrome visible.** [Recorrido](../../tests/mvp/chrome.cjs) completo por teclado y ratón. **68,21 s** desde el clic inicial hasta el agradecimiento, con carrera, capturas, pausas, desvíos y reapertura de la oferta. Los 2–4 minutos son una referencia humana sin evaluar. Se comprobaron los controles de T01 y T04, pérdida de captura y de foco, tecla mantenida sin movimiento residual, encuadre del diálogo y cierre por capas. E fuera del alcance no cruza la puerta. Al alejarse del estante reaparece Lu. Objetivos, rótulos, marcadores, acciones y condiciones visibles sin solapamientos que impidan el recorrido. Un solo paquete y una tarjeta con la recompensa y el guardado. Regreso al estudio tras cruzar el antiguo límite oeste. Ver `chrome-t06.log`, `chrome.png`, `exit.png`, `limit.png`, `market-entry.png`, `shelves.png`, `offer.png`, `details.png`, `collected.png`, `plaza.png`, `neighbor.png`, `thanks.png`, `reward.png` y `return.png`.

- **Persistencia real.** Tres aperturas del mismo perfil con cierre de Chrome y reinicio de Serve entre ellas. Una creación inicial antes de la guía. Volver a casa durante la guía y visitar el mercado y el estudio con paquete no produjo escrituras. Recargar antes de entregar recuperó el inicio. La única actualización del resultado se verificó con el agradecimiento abierto. Tres recargas desde entonces y reapertura en casa con exploración, ambos desbloqueos, 20 urbanitos, 10 XP, 10 huecos libres, 10:00 y cámara inicial. Sin paquete, diálogos, aviso ni nuevo cobro al visitar ambos NPC. Partida ordinaria separada. Ver `persistence-t06.log`, `save-parcel-home.png`, `save-thanks.png` y `save-reopened.png`.
- **Fallos simulados.** En otro perfil se repitieron los casos de T05 de escritura interrumpida, lectura denegada, truncamiento con y sin copia, XP incoherente y versión posterior. Se conservó el punto válido, sin sobrescribir datos desconocidos ni confirmar un éxito falso. «Solo esta sesión» sobrevivió a la tarjeta temporal. G guardó el mismo resultado sin pagar de nuevo. Ver `faults-t06.log`, `save-interrupted.png`, `save-RECOVERED.png`, `save-INVALID.png` y `save-INCOMPATIBLE.png`.
- **Regresión PoC.** En una carpeta nueva `builds/mvp/poc-t06-*` con copias de project.godot, export_presets.cfg, assets, scenes, scripts, tests, tools y art/licenses se ejecutó `.\tools\Export-Web.ps1`. Incluyó `Validate.ps1`, 41 comprobaciones de integración y movimiento sin fallos. Exportación sin recursos MVP. Coinciden los hashes de los 15 archivos históricos antes y después. Ver `poc-t06.log`. Sin nueva revisión gráfica de la PoC.

### Medición diurna

[Prueba de rendimiento](../../tests/mvp/performance.cjs) en la misma exportación, sin vídeo ni capturas. Excluye la carga y un primer reparto completo de calentamiento hasta que desaparece el aviso. Desde la plaza, caminar al mercado, entrar, acercarse al mostrador, salir, regresar al estudio, entrar y salir, pasar de nuevo por el mercado y volver a la plaza. Incluye giros de ratón, paradas y cuatro transiciones. Sin cambios de velocidad ni posición por la prueba.

Con `?qa=1` y el medidor instalado, [Metrics](../../scripts/mvp/metrics.gd) suma la longitud horizontal del desplazamiento de cada paso de `move_and_slide` con física activa. Excluye los cambios de coordenadas de las puertas. En cada `frame_post_draw` se lee `performance.now()` en Chrome. Los intervalos miden la cadencia de dibujo de Godot, sin acreditar la presentación física en el monitor. Media por número de intervalos dividido por segundos, percentiles por rango superior, sin retirar extremos. La pérdida de foco, visibilidad, contexto gráfico o captura invalida la muestra. `performance.json` conserva tiempos, metros acumulados, zonas e incidencias.

Intel Core i5-13600K, 31,75 GiB de RAM disponibles para el sistema, GTX 1650 mediante ANGLE D3D11 y WebGL 2. Área CSS y búfer de dibujo de 1280 × 720, sin hilos. Ver `performance-t06.log`.

| Duración | Distancia | Intervalos | FPS medios | P95 | P99 | Máximo | Pausas > 100 ms |
|---|---|---|---|---|---|---|---|
| 139,35 s | 204,87 m | 8.361 | 60,00 | 16,9 ms | 17,0 ms | 21,1 ms | 0 (0 ms) |

Sin incidencias de foco, captura o interrupción. Los metros acumulados se mantuvieron constantes en las cuatro transiciones. Ningún intervalo superó 33,33 ms. Muestra estable en este equipo, en torno al objetivo de 60 FPS y por encima de la referencia de 30. Sin optimizaciones justificadas. Quedan fuera la noche y la carga de NPC de D6.

### Cierre de D1

QA independiente emitió **APTO** sobre `af2589d`. El árbol integrado por la [PR #4](https://github.com/albertogonben/urban-life-game/pull/4) coincide con la candidata. **Menor aplazada a D6.** Al entrar en el mercado, el marcador del comerciante tapa parcialmente el rótulo interior. Ajustar su posición vertical. El recorrido sigue siendo practicable.

## D2-T01 · Formato v2 y tres ranuras · 24 de diciembre de 2026

Versión probada por DEV en `codex/d2-partidas-protagonistas`, cambios locales de T01 sobre `8563e28`. Se verificaron la base, `main`, `origin/main` y GitHub antes de editar. El arranque sigue usando el autoguardado v1 de D1. Sin migración, cambios de interfaz ni incorporación de personajes.

- [Formato JSON v2](../../scripts/mvp/storage/slot_v2.gd). Ranuras 1–3, ID propio de partida, modelo, nombre de hasta 18 caracteres y título inicialmente igual al nombre. Límites técnicos de 64 caracteres para el título y 4096 bytes por documento. El modelo identifica la futura miniatura. Solo se admite la referencia existente `lu_arantes`.
- Cada punto `manual` o `auto` conserva su ID, partida, tipo, fecha Unix, segundos jugados, distrito, vivienda, fecha y minutos del juego, saldo, XP, capacidad y misiones resueltas. Se validan los dos estados coherentes de D1. Un borrador sin puntos y una sesión con paquete no se guardan.
- [Almacenamiento](../../scripts/mvp/storage/slots.gd). Un documento por ranura en `localStorage`, con claves `ulg.mvp.slot-N.primary` o `ulg.mvp.qa.slot-N.primary`. La escritura comprueba el contenido anterior y solo actualiza el título o un punto cada vez. Protege registros ilegibles, versiones desconocidas y auxiliares huérfanos. Las claves de D1 permanecen separadas. Se mantiene la premisa de una pestaña por partida.

### Verificación DEV

Desde la raíz, Windows PowerShell 5.1 y Godot 4.8 estable `6b1d9928d`, con la plantilla web sin hilos. En el entorno restringido se usó una copia portátil del mismo ejecutable con perfil y temporales de prueba para evitar escribir en el perfil personal.

~~~powershell
$env:GODOT_PATH = 'D:\Desarrollo\Godot\4.8\Godot_v4.8-stable_win64_console.exe'
.\tools\Mvp.ps1 Export
~~~

- **Correcto.** Importación, [pruebas v2](../../tests/mvp/slots.gd) con almacenamiento simulado, [reglas y física](../../tests/mvp/runtime.gd) a 60 pasos/s y exportación Web MVP con los dos scripts nuevos. Ver `builds/mvp/qa/d2-t01-run.log`. Se probaron tres ranuras exactas, mismo modelo y nombre con IDs distintos, ida y vuelta con tildes, aislamiento de puntos, cambio de título, escrituras obsoletas, tipos, referencias, límites y v3 en principal, copia y candidato. MIS-001 y autoguardado v1 correctos, recorrido andando y corriendo, sin repetir la recompensa.
- **Adaptador.** Dos procesos Node 22.15.0 con `--experimental-webstorage` y el mismo archivo temporal ejecutaron los fragmentos JavaScript de `browser.gd` con JSON generado por Godot. Escritura y reapertura correctas, incluidos Unicode, ambos puntos, rechazo de una escritura obsoleta y conservación de claves de prueba de D1 y personales. Ver `builds/mvp/qa/d2-t01-storage.log`.
- **Pendiente en Chrome.** Chrome 159.0.8154.113 terminó con código `-2147483645` incluso en `about:blank` con perfil desechable. Falta comprobar v2 en el navegador al conectar el guardado. Se reutilizan las evidencias de D1-T05 y T06 para el recorrido web, persistencia v1 y rendimiento. Sin cambios visuales o de física. Se omite la PoC porque solo cambia el preajuste Web MVP y código exclusivo del MVP.

**Cierre local.** Diff revisado sin cambios ajenos. El entorno denegó la creación de `.git/index.lock` durante `git add`. Los cambios quedaron en el árbol de trabajo para su commit local.

**Dependencia de D2-T02.** Usar el formato y la comparación con el valor anterior para integrar guardado manual y automático, conservar la copia válida anterior de cada punto por separado, verificar la promoción y probar interrupciones, recuperación y reapertura en Chrome. T01 no activa esas operaciones de juego.

## D2-T02 · Guardado y recuperación v2 · 24 de diciembre de 2026

Versión probada por DEV en `codex/d2-partidas-protagonistas`, cambios locales de T02 sobre `da8e03c` (T01 consolidada, árbol limpio al comenzar).

- [Servicio](../../scripts/mvp/storage/saves.gd). Una instancia por partida. `await start(borrador)` crea el automático inicial. `await save(tipo, segundos, confirmado)` bloquea ambos tipos con paquete y pide confirmación al reemplazar el manual. Para el resultado, invocar una vez tras resolver la misión. `await retry()` reutiliza las instantáneas pendientes en orden, sin volver a ejecutar efectos. Solo `VALID` confirma la escritura. `session_only` indica el aviso persistente.
- `query(ranura, tipo)` consulta sin cambiar la sesión. `load_point(ranura, tipo)` restaura en memoria el estado elegido sin encargo y conserva la vivienda en el punto. Omitir tipo selecciona el más reciente y omitir ambos busca en las tres ranuras. `usec` opcional ordena escrituras del mismo segundo y permite leer los puntos de T01. En empate exacto se prefiere automático y después menor número de ranura.
- [Persistencia](../../scripts/mvp/storage/slots.gd). Web Locks por prefijo y ranura. Si no se obtiene el bloqueo se conserva la sesión. Se compara el principal con la base cargada, se escribe, relee y valida el candidato, se conserva en `backup` el punto anterior de ese tipo y se promueve y verifica `primary`. La primera copia se crea tras la promoción. Nunca se carga un candidato. Una ranura dañada permite consultar el punto sano (`READ_ONLY`) o recuperar su copia (`RECOVERED`) sin reparar ni sobrescribir datos. El principal de versión posterior queda bloqueado.

### Verificación DEV

Windows PowerShell 5.1, Godot 4.8 estable `6b1d9928d` portátil con perfil temporal, Web MVP sin hilos, Node 22.15.0 y Playwright. Desde la raíz con el puerto 8070 libre y `GODOT_PATH` configurado como en T01. Si hace falta, indicar en `PLAYWRIGHT_MODULE` la instalación local descrita en D1-T01.

~~~powershell
.\tools\Mvp.ps1 Export -StorageProbe
node tests/mvp/saves.cjs
.\tools\Mvp.ps1 Export
~~~

- **Godot headless.** [Pruebas v2](../../tests/mvp/saves.gd) correctas con ocho cortes en creación y doce en actualización, incluidas las cuatro confirmaciones perdidas tras modificar datos. Verificados candidato truncado, recuperación independiente y completa, datos desconocidos y v3, reintento idéntico, compatibilidad T01 y desempate. Validación común con reglas, autoguardado v1, T01 y recorrido físico a 60 pasos/s. Exportación ordinaria con servicio v2 y sin instrumentación de almacenamiento. Registros locales en `builds/mvp/qa/d2-t02-probe.log` y `d2-t02-export.log`.
- **[Google Chrome visible](../../tests/mvp/saves.cjs) 159.0.8154.113 a 1280 × 720.** La opción de prueba instrumenta solo la copia temporal y exporta a `builds/mvp/qa/storage-web`. El script sirve esa web en `127.0.0.1:8070/?qa=1` con perfil nuevo. Tras cierre completo y reapertura se recuperaron tres veces el manual previo y el automático posterior a MIS-001, con 0/0 y 20/10 urbanitos/XP respectivamente, sin repetir pagos. Correctas las tres ranuras, la selección global, la confirmación manual, el bloqueo con paquete, la separación de claves personales, el bloqueo entre pestañas y el rechazo de la base obsoleta. Lectura denegada y cuota agotada simuladas, v3 en las tres claves, daño parcial y total con y sin copia, progreso en memoria y reintento verificado. Ver `builds/mvp/qa/d2-t02-chrome.log`. Cerrada la comprobación web pendiente de T01.
- **Límites.** Se reutilizan las evidencias del recorrido web, persistencia v1 y rendimiento de D1 y las de formato de T01. Sin cambios de control, arte, física ni dependencias de la PoC. No se repitió la PoC. El arranque ordinario continúa en v1. Quedan fuera la migración de Lu, la conexión a las interfaces y el posicionamiento desde ellas. QA independiente al cierre de D2.

**Cierre local.** Diff revisado, 15 archivos propios. El entorno denegó la creación de `.git/index.lock` durante `git add`. Cambios locales sin preparar para commit.

## D2-T03 · Recuperación voluntaria del progreso de Lu · 24 de diciembre de 2026

Versión probada por DEV en `codex/d2-partidas-protagonistas`, cambios locales de T03 sobre `f3d0b79`. T01 (`da8e03c`) y T02 consolidadas, árbol limpio al comenzar. Decisión D2-01, opción C.

- [Migración](../../scripts/mvp/storage/migration.gd). Crear `Migration.new(qa)` y llamar a `inspect()` antes de iniciar el autoguardado v1. Solo lee las claves de D1 del mismo perfil y origen. Devuelve el punto validado y las ranuras libres con `CONFIRM` o `RECOVERED` si usó la copia. Nunca carga un candidato. Una versión posterior bloquea la conversión. `FULL` indica que no hay destino libre. `cancel()` descarta la oferta sin escribir.
- Tras elegir y confirmar, llamar a `await confirm(ranura, modelo, nombre)`. Solo `nico` o `diego`, nombre de 1 a 18 caracteres. Los v2 provisionales con Lu siguen siendo legibles. El título inicial es el nombre confirmado. Se generan IDs de partida y punto, automático en Brisa y estudio, manual vacío, 0 segundos jugados y 0 microsegundos. Se conserva el instante Unix de D1, la fecha y hora del barrio, el saldo, la XP, la capacidad y las misiones. Restaurar Inicio o MIS-001 completada con `Saves.load_point(ranura,"auto")` reconstruye la guía o los desbloqueos sin ejecutar la entrega.
- Una recuperación por perfil, origen y espacio de datos. Web Lock de migración y bloqueo de ranura de T02. `ulg.mvp.migration-d1.candidate` conserva la operación confirmada durante un corte. Ante `PENDING`, ofrecer reintentar con la misma ranura, modelo y nombre de `pending`. Cerrar la oferta mantiene la operación pendiente. Solo tras verificar la escritura y la copia se registra el ID en `migration-d1.primary`. `VALID` confirma el éxito y `MIGRATED` impide otra conversión. Las pruebas usan el prefijo `ulg.mvp.qa.`. El servicio nunca escribe en D1.

### Verificación DEV

Windows PowerShell 5.1, Godot 4.8 estable `6b1d9928d` portátil, perfil temporal, Node 22.15.0 y Playwright. Desde la raíz, configurar `GODOT_PATH` y `PLAYWRIGHT_MODULE` según D1-T01. Puerto 8070 libre, órdenes en serie.

~~~powershell
.\tools\Mvp.ps1 Export -StorageProbe
node tests/mvp/saves.cjs --migration
node tests/mvp/saves.cjs
.\tools\Mvp.ps1 Export
~~~

- **Godot headless.** [Pruebas sintéticas](../../tests/mvp/migration.gd) superadas para los dos estados con ambos modelos, nombres, cancelación, cambio del origen, copia, corrupción, versión posterior, almacenamiento inaccesible, auxiliares huérfanos y tres ranuras ocupadas. 23 cortes simulados con reintento tras reapertura, incluidas confirmaciones perdidas. Misma partida, original intacto y sin pagos repetidos. Validate y ambas exportaciones correctas, reglas de D1, T01–T02 y recorrido físico a 60 pasos/s. Paquete ordinario con migración y sin sonda.
- **[Google Chrome visible](../../tests/mvp/migration.cjs) 159.0.8154.113 a 1280 × 720.** Cinco aperturas del perfil aislado con datos sintéticos. Diego desde copia válida con principal dañado, segunda pestaña obsoleta, cortes antes de promover y antes de registrar el éxito, reintentos tras cierres completos y tres cargas con 20 urbanitos, 10 XP, 10 huecos y ambos desbloqueos. Nico desde Inicio y un único cobro al entregar. Regresión de [T02](../../tests/mvp/saves.cjs) en otro perfil por el cambio del bloqueo asíncrono. Correctos los dos puntos, concurrencia, errores de almacenamiento y recuperación.
- **Evidencias locales** en `builds/mvp/qa/`, registros `d2-t03-probe.log`, `d2-t03-chrome.log`, `d2-t03-saves.log` y `d2-t03-export.log`. Se reutilizan las evidencias del recorrido web de D1-T05 y T06, gráficos y rendimiento. Sin riesgo para la PoC, solo cambia el preajuste Web MVP y código exclusivo del MVP.

**Pendiente de integración.** El arranque ordinario sigue en v1. En T06–T07 conectar la oferta, el selector, la confirmación, los avisos y la carga en el estudio. Sin interfaz definitiva ni modelos nuevos en T03.

**Cierre local.** Diff revisado, 15 archivos propios. El entorno de DEV denegó crear `.git/index.lock` durante `git add`. Cambios sin preparar para commit. Script local de verificación y commit en `builds/mvp/qa/commit-d2-t03.ps1`, fuera de Git.

## D2-T04 · Nico · 24 de diciembre de 2026

DEV en `codex/d2-partidas-protagonistas`, cambios de T04 sobre `a8ab915` (T03 consolidada). Árbol limpio al inicio. GDD-021, 130, 149 y 07E.1–3. [Editable, GLB, atlas, licencias y huellas](../ASSET_LICENSES.md#d2-t04--nico--24122026).

- [Escena reutilizable](../../scenes/mvp/nico.tscn) con identificador v2 `nico`. Al instanciarla, el adaptador de D1 reproduce el reposo. En el MVP de prueba sustituye solo `Player/Visual` antes de inicializar el jugador. El arranque ordinario y el guardado provisional v1 conservan a Lu. La vista web de Nico usa el espacio de prueba `qa=1`.
- Chico de 21 años, complexión estándar, piel morena media, rostro ovalado, afeitado y estático. Pelo negro corto con rizos, sudadera verde azulada con capucha bajada, vaquero negro y zapatillas blancas. Sin accesorios. GLB 2.0, 4.280 triángulos frente a 1.726 en Lu, una superficie, un material, atlas de 256 × 512 y 19 articulaciones. Altura en reposo de 1,703–1,705 m frente a 1,688 m en Lu. Giro de 180° hacia −Z. Reposo de 4 s con desplazamiento lateral de pelvis de −40 a +40 mm. Zancadas de 1,56 y 2,42 m por ciclo.

### Reproducción y evidencias DEV

Windows PowerShell 5.1, Blender 4.5.9 LTS, Godot 4.8 estable `6b1d9928d` portátil con perfil aislado y plantilla web sin hilos. Desde la raíz, configurar `GODOT_PATH` como en D1-T01. Para jugar en nativo, usar `.\tools\Mvp.ps1 Run -Nico`. Para repetir las comprobaciones, ejecutar en serie.

```powershell
.\tools\Mvp.ps1 Validate -Nico
.\tools\Mvp.ps1 Run -Nico -QuitAfter 1050
.\tools\Mvp.ps1 Export
.\tools\Mvp.ps1 Serve
```

En otra consola, `node tests/mvp/nico.cjs` con Playwright y su FFmpeg instalados, Chrome en primer plano y puerto 8070. [Vista local de prueba](http://127.0.0.1:8070/?qa=1&model=nico). Evidencias locales bajo `builds/mvp/qa/`, excluidas de Git.

- **Física headless.** [Recorrido](../../tests/mvp/runtime.gd) a 60 pasos/s con Nico y, durante Export, con Lu. MIS-001, estudio, acera, mercado, plaza, giros, ambas puertas en los dos sentidos andando y corriendo, colisiones y regreso. Pruebas de guardado y migración superadas. Ver `nico-runtime.log` y `runtime.log`. Web MVP incluye escena, malla, atlas, créditos de Nico y avisos previos. Ver `export.log`.
- **Godot nativo.** Compatibility, OpenGL 3.3, GTX 1650, controlador 555.99, 1280 × 720, reloj fijo de 60 Hz. [Ensayo](../../tests/mvp/nico.gd) basado en D1-T03, 48 fases por clip y desplazamiento real mediante el controlador. Se corrigieron hundimientos de hasta 49 mm y un pico de arrastre de 17,91 mm al despegar en carrera. Medida final en recta sobre suelo plano, siguiendo el mismo vértice inferior entre dos fotogramas consecutivos dentro de 6 mm del apoyo y reevaluando el contacto al rodar la suela. Umbral interno de prueba de 12 mm por paso de simulación. Ver `nico.log`, `nico-idle-*.png`, `nico-walk-*.png`, `nico-run-*.png` y `nico-turn-*.png`.

| Estado | Distancia y tiempo | Altura mínima de la malla sobre el suelo | Pico de deslizamiento por fotograma |
|---|---|---|---|
| Reposo | 0 m en 4 s | 0 mm | 0,32 mm |
| Marcha | 3,20 m en 2 s | −2 a +3 mm | 6,15 mm |
| Carrera | 6,75 m en 1,5 s | −1 a +97 mm con vuelo | 7,46 mm |

- **Google Chrome visible** 159.0.8154.113 a 1280 × 720, Node 22.15.0 y Playwright, contexto nuevo. [Teclado y ratón](../../tests/mvp/nico.cjs) desde el estudio, salida, marcha, carrera, parada, giro de cámara, zoom, entrada al mercado, mostrador y vuelta al exterior. Un jugador con `nico`, sin errores de consola. Ver `nico-chrome.log` y `nico-chrome.webm` de 55,16 s, con reproducción comprobada en Chrome.
- **Inspección visual.** Comparar `nico-{front,profile,back,game}.png` y `nico-chrome-{front,profile,back,game}.png`. Vistas a 2 m y cámara habitual a 3,2 m sobre la misma acera. Cuerpo entero y calzado visibles. Se distinguen rostro y rizos de frente, volumen de la capucha de perfil y color y pliegues de espalda al jugar. Se corrigieron la unión de los hombros y una línea de color en la cintura. Ver también las capturas `studio` y `market` de ambas ejecuciones. Persiste la incidencia menor conocida de D1 del marcador sobre el rótulo, aplazada a D6.
- **Límites.** Giro y transiciones revisados visualmente. Las cifras de apoyo en recta no cubren cambios bruscos de dirección, mezclas ni bordillos. Sin medición de rendimiento. Sin cambios en controlador, cápsula, cámara, escenario, GLB de Lu ni preset de la PoC. No se repitió la PoC. Pendientes el segundo protagonista y el selector en sus tareas, QA independiente al cierre de D2 y aceptación en D6.

**Cierre local.** 17 archivos revisados. El entorno de DEV denegó crear `.git/index.lock` durante `git add`. Sin cambios preparados ni commit. Verificador y commit local en `builds/mvp/qa/commit-d2-t04.ps1`, fuera de Git.

## D2-T05 · Diego · 24 de diciembre de 2026

DEV en `codex/d2-partidas-protagonistas`, cambios locales sobre T04 `06fcfc9`. Inicio limpio. GDD-021, 130, 149 y 07E.1–3. [Editable, GLB y licencias](../ASSET_LICENSES.md#d2-t05--diego--24122026). [Escena](../../scenes/mvp/diego.tscn) con identificador v2 `diego`. Solo se sustituye la presentación en la vista de prueba. Se mantienen controlador, cápsula, cámara, interacción y arranque provisional con Lu.

- Blender 4.5.9 LTS, GLB 2.0, 3.140 triángulos, un material, 19 articulaciones y altura en reposo de 1,698 m. Diego, 30 años, complexión estándar, piel clara cálida, rostro angular estático, barba corta y pelo castaño oscuro con raya lateral. Sobrecamisa terracota, camiseta cruda, chino beige y zapatillas marrones. Sin accesorios. En 4 s de `relax` la cabeza recorre un arco de 23,94° y el hombro izquierdo varía 15,27 mm en altura. Pelvis centrada.
- Windows PowerShell 5.1 y Godot 4.8 estable `6b1d9928d` portátil, perfil y temporales aislados. Configurar `GODOT_PATH` como en T04. Ejecutar `.\tools\Mvp.ps1 Validate -Diego`, `.\tools\Mvp.ps1 Run -Diego -QuitAfter 1050`, `.\tools\Mvp.ps1 Export` y `.\tools\Mvp.ps1 Serve`. Con el servidor activo, `node tests/mvp/nico.cjs diego` en otra consola con Playwright y FFmpeg. Vista manual nativa con `.\tools\Mvp.ps1 Run -Diego` y [web de prueba](http://127.0.0.1:8070/?qa=1&model=diego).
- [Física sin gráficos](../../tests/mvp/runtime.gd) a 60 pasos/s. Superados MIS-001, colisiones, puertas de estudio y mercado, ida y vuelta andando y corriendo, guardado y migración. Export comprobó el arranque con Lu y el paquete web con ambos protagonistas y avisos. Se repitió Validate con Nico por el cambio en la selección del modelo de prueba.
- [Godot nativo](../../tests/mvp/nico.gd), Compatibility, GTX 1650, OpenGL 3.3, controlador 555.99, 1280 × 720, paso fijo de 60 Hz. 48 fases por clip y desplazamiento real como en T04. Reposo 4 s sin deslizamiento. Marcha de 3,20 m en 2 s con apoyo de −2 a +3 mm y pico de 6,15 mm por fotograma. Carrera de 6,75 m en 1,5 s con altura mínima de −1 a +97 mm incluido el vuelo y pico de 7,46 mm por fotograma. Coinciden con Nico en recta. Giro de 90° y parada correctos. Una ejecución previa se interrumpió durante la marcha y se descartó. Sin extrapolar las medidas a giros o bordillos ni medir rendimiento.
- [Google Chrome visible](../../tests/mvp/nico.cjs) 159.0.8154.113, Node 22.15.0, 1280 × 720. Un jugador, estudio, salida, marcha, carrera, parada, giro de cámara, zoom, mercado, mostrador y regreso. Sin errores de consola.
- Inspección con las capturas y medidas de T04 bajo la misma iluminación, cámara a 2 y 3,2 m y secuencia de movimiento. Se corrigieron la paleta y las solapas. Frente y perfil distinguen barba y peinado. De espaldas destacan el canesú, las mangas remangadas y la ausencia de capucha. Se mantiene la incidencia del marcador sobre el rótulo para D6.
- Evidencias locales en `builds/mvp/qa/` fuera de Git. Ver `diego-runtime.log`, `diego.log`, `diego-chrome.log`, `diego-chrome.webm`, capturas `diego-*.png`, `t05/comparativa.png` y registros de ejecución en `t05/`. Sin cambios en dependencias de la PoC ni en su preset, se omitió su validación. Pendientes selector en su tarea, QA al cierre de D2 y aceptación en D6.

**Cierre local.** El entorno de DEV denegó crear `.git/index.lock` durante `git add`. Los 15 archivos revisados quedan sin preparar. Verificador de rama, base y contenido para el commit local en `builds/mvp/qa/commit-d2-t05.ps1`, fuera de Git.

## OPT-01 · Pruebas y consumo de IA · 26 de diciembre de 2026

DEV en `codex/d2-partidas-protagonistas`, base `2fc00f9` (D2-T01 a T05). Se aisló la candidata con git archive y solo los cambios técnicos de OPT-01. Los cinco archivos técnicos probados coinciden por hash con el índice. La copia sin Git figura como `unversioned` en los JSON. Trabajo local previo de selector, incluyendo fragmentos en tres archivos compartidos, excluido del commit. Sin avance funcional de D2.

**Auditoría y cambios.** Cada Validate importaba el mundo y repetía reglas y persistencia incluso al cambiar solo el modelo. Export ya valida y Run importa para la presentación. Serve solo sirve la salida. En la PoC Export-Web ya incluye Validate. El recorrido web guardaba 19 imágenes por ejecución y las pruebas de persistencia capturaban estados ya comprobados automáticamente. Se mantienen los reinicios de Chrome para persistencia, la competencia real entre pestañas y las pruebas de puntero y foco. Se evitan aperturas por lógica cubierta sin navegador.

- `tools/Mvp.ps1`, `tools/Mvp-Report.ps1` y `tests/mvp/runtime.gd` seleccionan casos, separan importación y registran resultado, entorno, duración, versión, ejecución, omisiones y logs. `tests/mvp/chrome.cjs` y `persistence.cjs` admiten salida sin capturas rutinarias. Los comandos directos conservan su comportamiento.
- `AGENTS.md`, las tres skills ulg, [CODEX](../CODEX.md#selección-de-pruebas-del-mvp), [plan](Urban_Life_Plan_Tecnico_MVP.md) y este seguimiento fijan A–E, reutilización, QA independiente, aceptación en D6 y pasos futuros para Windows. La prioridad web y el almacenamiento siguen intactos.

**Comprobaciones.** Windows 10.0.26300, PowerShell 5.1, Godot 4.8 estable 6b1d9928d, perfiles y temporales aislados. Evidencia local en `builds/mvp/qa/opt01/`, salidas de consola `baseline.txt`, `full.txt`, `storage.txt`, `route.txt`, `export.txt`, `injected.txt`, `invalid.txt` y resúmenes bajo `builds/mvp/qa/runs/` de esa copia. Una observación por caso con cronómetro externo, incluido arranque de PowerShell. Volumen en caracteres de texto redirigido. Sin estimar tokens, créditos ni mejora estable de tiempo.

| Comando tras `tools/Mvp.ps1` | Tiempo | Líneas | Caracteres | Resultado |
|---|---:|---:|---:|---|
| Validate anterior | 8,901 s | 210 | 13 357 | 0 |
| Validate actual | 8,774 s | 1 | 152 | 0, mismos 12 mensajes de resultados en el log |
| Validate -Scope Rules | 0,924 s | 1 | 130 | 0, sin importación |
| Validate -Scope Storage | 1,056 s | 1 | 132 | 0, sin importación |
| Validate -Scope Route -Diego | 7,381 s | 1 | 138 | 0, marcha y carrera |
| Export | 10,581 s | 2 | 246 | 0, validación incluida, paquete y avisos |

- Rules también pasó desde el repositorio para comprobar versión Git y cambios locales. Los primeros intentos con el temporal cifrado o el perfil restringido fallaron al copiar logs o abrir el log de usuario. Se usaron rutas aisladas escribibles. La primera sustitución negativa no modificó la copia y se contabiliza como Rules normal (`negative.txt`). Con aserción alterada y verificada solo en la copia, Godot registró ERROR con salida 0 y la herramienta devolvió 1. Se restauró el original. `Export -Scope Route` rechazado con 1. Sintaxis PowerShell y Node y diff revisados.
- Riesgo de temporización al suprimir capturas. Playwright, Node 22.15.0 y Google Chrome visible 159.0.8154.113 en 127.0.0.1:8070. `Web -Suite Faults` (75,847 s) y `Serve` con `Web -Suite Journey` (110,739 s) pasaron con código 0, mismo SHA-256 del PCK que Export y cero PNG. Comprobados fallos simulados de almacenamiento, arranque, foco entre pestañas, captura y liberación del ratón, entrega y regreso. Ver `chrome.log` de cada ejecución.
- Reutilizadas las evidencias de D2-T02/T03 para recuperación, concurrencia y migración web y T04/T05 para presentación nativa y visual de modelos en sus respectivas versiones. Sin cambios en esas funciones ni en la PoC. No se repitieron StorageProbe, batería web completa, ensayos gráficos, rendimiento ni PoC. Run y variantes web restantes revisados por código. No se certifica el selector local ni la candidata integrada de D2. Pendientes QA independiente de la entrega y aceptación del propietario en D6. Próxima tarea funcional sujeta a autorización.

## D2-T06 · Selector 3D y miniaturas · 26 de diciembre de 2026

DEV en `codex/d2-partidas-protagonistas`. Inicio limpio en T05 `2fc00f9`. Candidata final con cambios locales de T06 sobre OPT-01 `3332ba7`. [Catálogo](../../scripts/mvp/protagonists.gd) y [selector](../../scripts/mvp/selector.gd) según UX-08B y 07E.1–2. Los IDs de v2 resuelven la misma escena para el jugador, el SubViewport y los retratos de un fotograma. Sin activos nuevos.

- Desde PowerShell 5.1 con GODOT_PATH y PLAYWRIGHT_MODULE según D1-T01, ejecutar `.	oolsMvp.ps1 Run` o `Export` y después `Serve`. Abrir [Chrome local](http://127.0.0.1:8070/). N crea en la primera ranura libre, C continúa el punto más reciente y R ofrece recuperar D1 si procede. La consulta precede a cualquier escritura. Lu y el arranque v1 quedan para ensayos específicos, incluido `?qa=1&legacy=1`.
- Arriba y abajo cambian de protagonista. Izquierda y derecha giran 30°. Intro edita, confirma y finalmente inicia en el estudio. Esc cancela o retrocede. El selector funciona solo con teclado. Clic para capturar el ratón al jugar. La persistencia requiere Chrome. Godot nativo permite una sesión en memoria.

### Verificación DEV · OPT-01

Resúmenes y logs locales en `builds/mvp/qa/runs/20261226-*`. Godot 4.8 estable 6b1d9928d, Windows, Node 22.15.0, Playwright y Google Chrome visible 159.0.8154.113. Los dos ensayos web usaron el PCK de Export, SHA-256 `DCF48F7ADB3AEFE18F8251FE4D788EAAF89B3AC92D38BB746433F128C809C54F`.

- A/B · `Export` (094950-736-Export) PASS con Rules, Storage, Route, paquete sin hilos y avisos. Reexportación necesaria tras corregir tres scripts ausentes en Web MVP, la ayuda de giro ilegible en Chrome y la integración del guardado de MIS-001. Se comprueba la inclusión de scripts al exportar.
- C · [Run -Selector](../../tests/mvp/selector.gd) (095013-198-Run) PASS. Compatibility, OpenGL 3.3, GTX 1650. Revisión del rótulo corregido. Eco de Intro bloqueado. Escala 1 y 0,91 al modificar cada escena solo en memoria, comprobada en vista, retrato y jugador con el mismo GLB.
- D · [Web -Suite Selector -Captures](../../tests/mvp/selector.cjs) (095026-821-Web, puerto 8070 libre) PASS. Teclado, flechas durante edición, cancelación, vacío, espacios, límite de 18, confirmación sin duplicar, controles del mundo inactivos. Dos partidas «Ángel José» con IDs distintos, cierre y reapertura de Chrome para cada modelo. Eventos de tecla con tildes mediante CDP porque insertText no enviaba teclas al canvas. Recuperación voluntaria de Lu con Diego en la tercera ranura, 20 urbanitos y 10 XP, origen intacto.
- C/D · Inspección a 1280 × 720 de frente, perfil, espalda, miniaturas y espalda en el estudio. Cuerpo entero y prendas distinguibles. Capturas locales en `builds/mvp/qa/` con prefijos `selector-` y `web-selector-`, modelo y sufijo `front/side/back/studio.png`.
- D · `Serve` y [Web -Suite Journey](../../tests/mvp/chrome.cjs) (095109-410-Web) PASS. Nuevo arranque con Nico, captura y liberación del ratón, foco, reparto, regreso y recarga v2 con identidad y recompensa conservadas. Sin capturas rutinarias.
- Reutilizadas T02–T03 para concurrencia, fallos y migración del almacenamiento sin cambios en bloqueos ni escrituras, T04–T05 para locomoción y OPT-01 para fallos v1. Sin repetir StorageProbe, rendimiento ni pruebas de arte. Playwright cubrió el recorrido sin nivel E. Sin riesgo para la PoC, cuyo preset y dependencias permanecen intactos. Pendientes gestión completa de partidas, QA de D2 y aceptación en D6.

## D2-T07 · Gestión de las tres ranuras · 26 de diciembre de 2026

DEV en `codex/d2-partidas-protagonistas`, inicio limpio en T06 `e04e8e0` con OPT-01 `3332ba7`. Candidata con los cambios locales de T07 sobre esa base. [Menú](../../scripts/mvp/selector.gd), [fichas](../../scripts/mvp/game_list.gd) y [operaciones v2](../../scripts/mvp/storage/slots.gd). Sin cambios de formato ni de activos.

- Con `.\tools\Mvp.ps1 Serve` tras Export, abrir [Chrome local](http://127.0.0.1:8070/). Arriba y abajo eligen opción e Intro la abre. C continúa, N propone la primera libre y L abre las tres ranuras. R en el menú recupera D1 o reintenta la migración si procede.
- En las fichas, arriba y abajo cambian de ranura. Izquierda y derecha comparan puntos. Intro carga en el estudio o abre el selector. R edita solo el título de hasta 64 caracteres. Supr abre la confirmación en Cancelar. Esc retrocede. Las fechas reales se muestran en UTC. El momento de juego figura junto al estudio.
- La carga comprueba el punto mostrado. Renombrar y eliminar comparan también copia y candidato bajo el bloqueo de la ranura. El borrado confirmado verifica cada retirada y deja el principal para el final. Un fallo puede dejar una retirada parcial de auxiliares. La pantalla relee las tres ranuras y avisa sin dar por hecho el éxito. Los puntos recuperados se juegan en modo de solo lectura.

### Verificación DEV · OPT-01

PowerShell 5.1, Windows 10.0.26300, Godot 4.8 estable `6b1d9928d`, Compatibility, GTX 1650, Node 22.15.0, Playwright y Google Chrome visible 159.0.8154.113 a 1280 × 720. Variables según D1-T01. Pruebas en serie desde la raíz, puerto 8070 libre. Las pruebas web sirven la exportación ordinaria en `/?qa=1` con perfiles aislados. SHA-256 del PCK en Export y ambas comprobaciones web `FCD6BCA926779F80E55183103326459B76238066E09E171FD5C4DE5B2DDFE49E`.

~~~powershell
powershell.exe -NoProfile -File .\tools\Mvp.ps1 Run -Games
powershell.exe -NoProfile -File .\tools\Mvp.ps1 Export
powershell.exe -NoProfile -File .\tools\Mvp.ps1 Web -Suite Games -Captures
node tests/mvp/games.cjs --focus
~~~

Resúmenes y registros locales en `builds/mvp/qa/runs/20261226-*`. Capturas en `builds/mvp/qa/`.

- A/B · `Validate -Scope Storage` en desarrollo (095940-612-Validate) y Export (100502-582-Export) PASS. [Casos nuevos](../../tests/mvp/slots.gd) de título, conflicto por cambio de auxiliar, fallo en cada clave y aislamiento. Export incluyó importación, Rules, Storage, Route, paquete sin hilos y avisos.
- C · [Run -Games](../../tests/mvp/games.gd) PASS (100444-498-Run). Tras corregir el tipo de la métrica y ocultar la ayuda de navegación durante los diálogos se verificaron retratos, cambio de punto, eco de teclas, cancelación y entrada con Diego. Revisadas `games-manual.png` y `games-delete.png`.
- D · [Games](../../tests/mvp/games.cjs) PASS (100521-512-Web). Dos «Alex» creados con teclado, modelos e IDs distintos. Puntos de prueba aislados. Empate exacto resuelto por automático y menor ranura. Fichas y cargas coherentes con 0/0 y 20/10 urbanitos/XP, segundos, fecha, guía o MIS-001 completada, sin paquete ni pago repetido. Renombrado con ambos puntos intactos, tres ocupadas, borrado cancelado y confirmado, dos cierres y reaperturas reales de Chrome. Conflictos al crear, renombrar, borrar y cargar desde dos pestañas. Fallos de escritura y eliminación, versión futura, principal dañado con copia válida y reintento de migración tras fallo del registro final, D1 intacta.
- D · `--focus` PASS en `d2-t07-focus.log`. Tercera ficha y Continuar con manual posterior por un microsegundo. Edición cancelada, Intro repetido, captura y liberación con Esc y pérdida de foco. Tras un WrongDocumentError se repitió solo este caso asegurando antes el foco del lienzo como en Journey. Capturas revisadas `web-games-{home,manual,auto,full-delete,recovery}.png`.
- Reutilizadas T02–T03 para los cortes de promoción, exclusión y migración sin cambios, y T06 (095013-198, 095026-821 y 095109-410) para modelos, selector y recorrido del reparto. Se comprobaron los accesos y la restauración afectados sin repetir StorageProbe, arte, rendimiento ni reparto completo en Chrome. Playwright cubrió el recorrido de T07 sin nivel E. Se omitió la PoC porque solo cambia el preset Web MVP y dependencias exclusivas del MVP.

**Pendientes.** Sin bloqueos de T07. La pausa y el guardado manual desde UX-10 quedan fuera. Pendientes QA independiente al cierre de D2 y aceptación del propietario en D6.

## D2-T08 · Pausa, guardado manual y vuelta al menú · 26 de diciembre de 2026

Candidata local sobre T07 `5a106fd` en `codex/d2-partidas-protagonistas`, con OPT-01 `3332ba7`. Esc retrocede una pantalla. En exploración abre la [pausa](../../scripts/mvp/pause_menu.gd) con Continuar seleccionado. Arriba y abajo eligen, Intro confirma. La reanudación solicita la captura del ratón y limpia las acciones de movimiento. Si Chrome requiere otro gesto, el HUD indica que se haga clic. El panel derecho compara la sesión con el punto de la ranura. La fecha real de escritura se expresa en UTC.

La [sesión v2](../../scripts/mvp/storage/saves.gd) verifica la promoción del manual antes de salir. La confirmación compara también la copia y el candidato observados con los que encuentra bajo el bloqueo de la ranura. Un reintento del mismo manual pendiente conserva su identificador. El formato sigue siendo v2.

### Verificación DEV · OPT-01

Desde la raíz, Windows PowerShell 5.1, Windows 10.0.26300, Godot 4.8 estable `6b1d9928d`, Compatibility, GTX 1650. Node 22.15.0, Playwright y Google Chrome 159.0.8154.113 visible a 1280 × 720, perfil aislado y puerto 8070 libre. Configurar `GODOT_PATH` y `PLAYWRIGHT_MODULE` según D1-T01. Ejecutar en serie.

~~~powershell
powershell.exe -NoProfile -File .\tools\Mvp.ps1 Validate -Scope Storage
powershell.exe -NoProfile -File .\tools\Mvp.ps1 Run -Pause
powershell.exe -NoProfile -File .\tools\Mvp.ps1 Export
powershell.exe -NoProfile -File .\tools\Mvp.ps1 Web -Suite Pause -Captures
~~~

- A/B · Storage en desarrollo PASS (`140658-110-Validate`). Export PASS (`140859-370-Export`) con Rules, Storage, Route, importación, avisos y paquete web ordinario sin hilos. SHA-256 del PCK `A49A9F32608924824F867AE86123C247A66DC7ED352F5FC5742700E994E8285C`.
- B/C · [Run -Pause](../../tests/mvp/pause.gd) PASS (`140729-017-Run`). Primer manual, sobrescritura cancelada y confirmada, automático intacto, paquete protegido, salida sin punto válido y una promoción del principal al guardar y salir. La repetición cubrió el selector que aún recibía entradas durante el fotograma de su retirada. Capturas nativas `pause-studio.png`, `pause-overwrite.png` y `pause-exit.png` en `builds/mvp/qa/`.
- Reutilizadas de T07 las evidencias `100502-582-Export`, `100444-498-Run`, `100521-512-Web` y `d2-t07-focus.log` para fichas, orden de puntos, gestión de tres ranuras y edición. T02–T03 siguen cubriendo cortes de promoción, recuperación y migración. T06 cubre modelos y selector. El recorrido D se repite por la nueva transición entre pausa, escritura, menú y carga. Las dependencias modificadas pertenecen al MVP, incluido su preset de exportación. Se omiten PoC, rendimiento y ensayos de arte.
- D · [Recorrido de pausa en Chrome](../../tests/mvp/pause.cjs), PASS (`141237-065-Web`), misma huella de PCK que Export. Nico guardó antes de recoger el paquete. El manual quedó en 0 urbanitos, 0 XP y guía de salida. El automático tras la entrega quedó en 20 urbanitos, 10 XP, 38 s y exploración libre. Ambas cargas desde fichas, cada una tras cerrar y reabrir Chrome, conservaron identidad, fecha y las 10:00 en el estudio, sin paquete ni segundo pago. Se comprobaron Esc en detalles, pausa sin avance, captura y liberación del puntero, cambio de foco, salida cancelada y salida sin guardar. Capturas `web-games-pause-studio.png`, `web-games-pause-active.png` y `web-games-pause-overwrite.png` a 1280 × 720.
- D · En esa misma ejecución, la inyección de un fallo al escribir el candidato de «Guardar y salir» conservó la pausa, el estado y el principal. El reintento con Intro repetido produjo una sola promoción y volvió al menú. En el intento previo `140921-054-Web` se agotó la espera al introducir el título en la segunda pestaña. Se sincronizó el editor y se repitió solo ese tramo desde una partida real con `node tests/mvp/games.cjs --pause-conflict`. PASS en `builds/mvp/qa/d2-t08-conflict.log`. El renombrado desde otra pestaña se conservó íntegro, el intento obsoleto mostró el conflicto en pausa y solo el descarte explícito abrió el menú. La ejecución integral final confirmó el caso corregido con el perfil ya reabierto y ambos puntos reales.
- Durante el desarrollo se ajustaron la espera de la puerta a la de Journey y la lectura del aviso de recompensa al cierre del diálogo. Se reexportó tras corregir la pérdida del puntero cuando Chrome la comunica antes del evento de desbloqueo. La candidata verificó ese caso también sin enviar una tecla al juego. Playwright cubrió la interacción web y se omitió E.

**Pendientes.** T08 cerrada por DEV. QA independiente de la entrega D2 y aceptación funcional del propietario en D6.

## D2-T09 · Menú principal 3D de Barrio Brisa · 27 de diciembre de 2026

Candidata con los cambios locales de T09 sobre `39d2f77` en `codex/d2-partidas-protagonistas`, con OPT-01 `3332ba7`. La [escena del MVP](../../scenes/mvp/main.tscn) usa una cámara fija frente al mercado de Barrio Brisa. Se aplicó la composición descrita en UX-07 y 07I del GDD con un panel de opciones a la izquierda y el barrio a la vista. La captura original de la maqueta no estaba disponible en el repositorio. Al entrar al estudio vuelve la cámara del jugador y se toma el control según T08.

El [menú](../../scripts/mvp/selector.gd) consulta las ranuras al abrir y al volver desde pausa. Resalta Nueva partida en un perfil vacío y Continuar con el último punto recuperable. Muestra personaje, distrito, día, saldo y XP. Esc desde las fichas o el selector devuelve el foco a la opción utilizada si sigue disponible. El reintento de migración pendiente conserva su flujo de T07.

### Verificación DEV · OPT-01

Windows 10.0.26300, Windows PowerShell 5.1, Godot 4.8 estable `6b1d9928d`, Compatibility, GTX 1650. Node 22.15.0, Playwright y Google Chrome 159.0.8154.113 visible, con perfil persistente aislado para la prueba y puerto 8070 libre. Godot nativo y Chrome a 1280 × 720. Desde la raíz, configurar `GODOT_PATH` y `PLAYWRIGHT_MODULE` según D1-T01 y ejecutar en serie.

~~~powershell
powershell.exe -NoProfile -File .\tools\Mvp.ps1 Run -Menu
powershell.exe -NoProfile -File .\tools\Mvp.ps1 Export
powershell.exe -NoProfile -File .\tools\Mvp.ps1 Web -Suite Menu -Captures
~~~

- A/B · Export PASS, con importación, Rules, Storage, Route, paquete sin hilos y avisos. [Resumen de Export](../../builds/mvp/qa/runs/20261227-211730-845-Export/summary.json). El [ensayo nativo](../../tests/mvp/menu.gd) comprueba foco inicial y restaurado, eco, avisos, resumen, acceso al estudio y vuelta con una ranura que dejó de tener punto. Fue necesario retirar también la copia válida en ese caso de prueba para reproducir una ranura vacía.
- C · Run -Menu PASS. Inspeccionadas [Nueva partida](../../builds/mvp/qa/menu-new.png) y [Continuar](../../builds/mvp/qa/menu-continue.png). [Resumen de Run](../../builds/mvp/qa/runs/20261227-211725-559-Run/summary.json).
- D · Web -Suite Menu -Captures PASS. [Playwright](../../tests/mvp/menu.cjs) crea desde el menú real, abre las fichas y recupera su foco con Esc, carga en el estudio, comprueba el foco del lienzo, la cámara orbital, la captura y liberación del puntero, la reanudación sin movimiento residual y la vuelta desde pausa. Cierra y reabre Chrome, verifica el guardado real y lo carga con Continuar. Inspeccionadas [Nueva partida](../../builds/mvp/qa/web-games-menu-new.png) y [Continuar](../../builds/mvp/qa/web-games-menu-continue.png). Se repitieron C, Export y D al sustituir los símbolos de flecha que Chrome no renderizaba. SHA-256 de la candidata en Export y [Web](../../builds/mvp/qa/runs/20261227-211748-920-Web/summary.json) `68FF0D4558EE153AE7F629C75C4DCDF220771CAB2D95279BB4D3797347A50F95`.
- Evidencia base reutilizada. T08 `140658-110-Validate` para Storage, `140729-017-Run` para pausa nativa, `140859-370-Export` y `141237-065-Web` para el PCK `A49A9F32608924824F867AE86123C247A66DC7ED352F5FC5742700E994E8285C`. Se conservan el reparto, bloqueo con paquete, fallo de escritura, conflicto entre pestañas, escritura única y persistencia de T08. Se volvió a comprobar la reapertura para verificar el foco y la carga desde el nuevo menú. T07 cubre operaciones de ranuras y fichas, T02–T03 recuperación y migración y T06 modelos. Las operaciones v2, la lógica de pausa y los modelos no cambiaron.
- Se omitieron E porque Playwright cubrió la interacción y la PoC porque los cambios afectan solo al MVP. La importación aislada de Godot falló dentro del sandbox y se completó fuera de él.

**Pendientes.** QA independiente de D2 y aceptación funcional del propietario en D6.

## D3-T01 · Inventario y persistencia

Cambios locales sobre `3e54c7f` en `codex/d3-inventario-comercio`. El [inventario](../../scripts/mvp/session/inventory.gd) conserva unidades con ID individual y aplica las acciones y precios del catálogo. La [sesión](../../scripts/mvp/session/session.gd) gestiona compras, hitos de XP y resolución de encargos. MIS-001 usa las mismas reglas para el paquete. La resolución aplica los efectos, actualiza el inventario, ejecuta el paso de cobros aplazados y solicita un automático, también ante fallo sin penalización o caducidad.

Cada punto v2 nuevo incluye las unidades y los dos contadores de ampliación. Los puntos anteriores se leen con la mochila inicial. Se mantienen los puntos manual y automático y sus copias independientes por ranura. La comprobación de misión activa se aplica también a los encargos sin objetos.

- A/B · `powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\tools\Mvp.ps1 Validate` con `GODOT_PATH` de D1-T01. Importación, Rules, Storage y Route superados en Windows 10.0.26300, PowerShell 5.1 y Godot 4.8 estable `6b1d9928d`. [Resumen](../../builds/mvp/qa/runs/20261227-213609-384-Validate/summary.json).
- Las [pruebas](../../tests/mvp/inventory.gd) cubren duplicados, protección parcial, mochila llena, cobros, umbrales de XP, los tres resultados de misión, carga v2 anterior y recuperación con saldo, XP, hora y unidades del mismo punto. Se verifican el aislamiento de ranuras, la recuperación por tipo de punto y dos resultados consecutivos mientras el primero espera el bloqueo. Se repitió Validate tras corregir una lectura de preparación que contaminaba el registro de escrituras de la prueba.
- Se omitieron gráficos nativos e interacción por tratarse de reglas y persistencia. El cambio es exclusivo del MVP. La exportación y comprobación en Chrome del guardado nuevo quedan para D3-T03.

**Continuación.** Las pantallas y el mostrador se incorporan en D3-T02. MIS-002 jugable queda pendiente.

## D3-T02 · Inventario y mostrador

Candidata local sobre `31a48fa` en `codex/d3-inventario-comercio`. **I** abre la [mochila](../../scripts/mvp/stock_panel.gd) durante la exploración. Arriba y abajo eligen una unidad. **Intro** consume o consulta el encargo de una unidad protegida. **Supr** solicita el descarte de una unidad libre y **Espacio** permite ampliar la mochila si hay saldo. Los huecos se compran de uno en uno. Tras entregar MIS-001, **E** ante el comerciante e **Intro** en «Comprar» abren los seis productos. Izquierda y derecha ajustan la cantidad. **Intro** abre la revisión en «Cancelar». Derecha e **Intro** confirman y muestran el recibo. **I** desde el catálogo abre la mochila y **Esc** vuelve al catálogo. En Chrome, estas pantallas liberan el puntero. Al salir a la exploración se solicita la captura y, si Chrome pide otro gesto, el HUD indica que se haga clic.

- A/B · `Mvp.ps1 Export` PASS con importación, Rules, Storage, Route y paquete Web MVP sin hilos. [Resumen de Export](../../builds/mvp/qa/runs/20261227-220047-911-Export/summary.json). [Recorrido integrado](../../tests/mvp/runtime.gd) con Lu y el mostrador antes y después de MIS-001. Comprueba cámara, protección del paquete, cancelaciones, compra de dos unidades, saldo y capacidad insuficientes, consumo, descarte, ampliaciones de 30 y 45 CR con mochila inicialmente llena, repetición de teclas, vuelta al mercado y salida. Se repitió Export al ajustar el recorrido, incluir el panel y el script de inventario en el preset web y corregir la captura del ratón al abrir y cerrar las pantallas.
- C · `Mvp.ps1 Run -Stock` PASS. Vistas a 1280 × 720 de la [unidad protegida](../../builds/mvp/qa/stock-protected.png), la [revisión de compra](../../builds/mvp/qa/stock-review.png), el [recibo](../../builds/mvp/qa/stock-receipt.png) y el [desplazamiento hasta el último hueco de la mochila llena](../../builds/mvp/qa/stock-units.png). [Resumen de Run](../../builds/mvp/qa/runs/20261227-220255-214-Run/summary.json). Se repitió para comprobar el desplazamiento y la candidata final. Windows 10.0.26300, PowerShell 5.1 y Godot 4.8 estable `6b1d9928d`, Compatibility.
- D · Con `Mvp.ps1 Serve`, `Mvp.ps1 Web -Suite Stock` PASS en Google Chrome visible 159.0.8154.113 a 1280 × 720 y Node 22.15.0. [Resumen de Chrome](../../builds/mvp/qa/runs/20261227-220059-198-Web/summary.json). Arranque con Nico, MIS-001, mochila protegida, regreso al mostrador, cancelación, foco del lienzo, compra sin duplicación, consumo, recibo al volver al catálogo, captura y liberación del puntero, y salida del mercado. Revisadas la [compra](../../builds/mvp/qa/web-stock-review.png) y la [mochila](../../builds/mvp/qa/web-stock-units.png). SHA-256 del PCK en Export y Chrome `ECCF7BABAE71592F5FFBC8EE4BE88B576B0F59FAEA819151E40E039CBB853DD2`. Se repitió tras incluir el script de inventario y corregir el manejo del puntero en las pantallas. Playwright cubrió la interacción y se omitió E.

**Pendientes.** MIS-002 jugable. La verificación web del guardado nuevo se reserva para D3-T03. El acceso desde el teléfono corresponde a la entrega que incorpora el teléfono. Se omite la PoC por tratarse de cambios del MVP.

## D3-T03 · Cajas de vuelta

Candidata con los cambios locales de D3-T03 sobre `7dc2675` en `codex/d3-inventario-comercio`. Tras MIS-001, **E** abre el mostrador y **Abajo** e **Intro** permiten consultar «Cajas de vuelta». **Intro** acepta y **Esc** pospone. El marcador conduce a la zona de carga situada frente al café, donde **E** recoge una caja protegida. Si la mochila está llena, **I** permite liberar espacio antes de intentarlo de nuevo. El mostrador ofrece «Entregar caja» y, si el mercado está cerrado desde fuera, el marcador lleva a la recepción exterior. Se usa el horario de prueba de 08:00 a 20:00 del catálogo. El ensayo nativo fuerza el cierre cambiando la hora.

La entrega retira la caja, libera su hueco y abona una sola vez 25 urbanitos y 15 XP. Quedan 45 urbanitos, 25 XP y 10 huecos libres si no se ha comprado nada. El automático v2 registra ambas misiones y conserva el manual previo. El reloj sigue a las 10:00. El progreso habilita MIS-003, cuya oferta jugable pertenece a D4. [Procedencia de los accesorios](../ASSET_LICENSES.md#d3-t03--zona-de-carga-y-recepción-exterior).

En Windows 10.0.26300, PowerShell 5.1 y Godot 4.8 estable `6b1d9928d`, Compatibility. Configurar `GODOT_PATH` y `PLAYWRIGHT_MODULE` según D1-T01. Ejecutar desde la raíz `.\tools\Mvp.ps1 Export`, `.\tools\Mvp.ps1 Run -Boxes` y, con `.\tools\Mvp.ps1 Serve` en otra consola, `.\tools\Mvp.ps1 Web -Suite Boxes -Captures`.

- A/B · [Export](../../builds/mvp/qa/runs/20261227-222739-276-Export/summary.json) PASS por los cambios en reglas, interacción y lector v2. Importación, Rules, Storage, Route y exportación con avisos. [Pruebas de guardado y reglas](../../tests/mvp/inventory.gd) para orden de las misiones, mochila llena, préstamo protegido, pago único, bloqueo de guardado, restauración del manual anterior y rechazo de progreso incoherente.
- C · [Run -Boxes](../../builds/mvp/qa/runs/20261227-222813-182-Run/summary.json) PASS a 1280 × 720. [Ensayo nativo](../../tests/mvp/boxes.gd) del mostrador, la recogida tras liberar un hueco, la reapertura, la entrega exterior única y la entrega interior después del cierre. Inspeccionadas la [oferta](../../builds/mvp/qa/boxes-offer.png), la [zona de carga](../../builds/mvp/qa/boxes-loading.png) y la [recepción exterior](../../builds/mvp/qa/boxes-returns.png). Se repitió para comprobar que la prueba esperaba a la actualización de la indicación de interacción.
- D · [Web -Suite Boxes](../../builds/mvp/qa/runs/20261227-223627-322-Web/summary.json) PASS en Google Chrome 159.0.8154.113 visible a 1280 × 720, con Playwright, Node 22.15.0 y un perfil aislado. [Recorrido desde partida nueva](../../tests/mvp/chrome.cjs) con captura y liberación del puntero, foco, oferta pospuesta y aceptada, guardado bloqueado durante MIS-002 y escritura obsoleta rechazada en otra pestaña. Tras cerrar y reabrir Chrome, el manual recuperó 13 urbanitos, dos aguas y 11 huecos totales. El automático recuperó 45 urbanitos y los 10 huecos libres, sin la caja. Ambos puntos cargaron en el estudio a las 10:00 y con 25 XP, sin repetir el aviso ni el pago. Inspeccionadas la [oferta](../../builds/mvp/qa/web-boxes-offer.png), la [recogida](../../builds/mvp/qa/web-boxes-loading.png) y la [recompensa](../../builds/mvp/qa/web-boxes-reward.png). SHA-256 del PCK en Export y Chrome `24B60CB3A6436733661B6DF62A537280FF5B6B9A05237FD19168E96DDFCAC125`.
- Se repitió Export tras corregir el menú del mostrador y ajustar la validación del progreso v2. En Chrome se ajustó el cambio de foco de la prueba, el itinerario para rodear un banco y la selección de agua. Se reutilizan las evidencias de D3-T02 para el catálogo completo y las de D2 para la gestión de ranuras y la migración. Se omiten la PoC por el alcance exclusivo del MVP y E porque Playwright cubrió la interacción. La importación se completó fuera del sandbox tras el fallo de escritura en la copia temporal.

**Pendientes.** QA independiente de D3. La oferta jugable de «La primera lista» corresponde a D4.

## D4-T01 · Ventanilla, crédito y guardado

Candidata con los cambios locales de D4-T01 sobre `18d5c12`. En el paseo, al este de Mercado Brisa, **E** abre el saludo de la ventanilla exterior. **Intro** abre el [panel](../../scripts/mvp/bank_panel.gd) con el saldo, la deuda con intereses, el límite, el margen y el capital prestable. Arriba y abajo eligen una operación, **Intro** abre el resumen y deja seleccionada la cancelación, y derecha e **Intro** confirman. **Esc** vuelve al listado o cierra la ventanilla. El personaje y la cámara permanecen en la calle. [Procedencia de la fachada y del empleado](../ASSET_LICENSES.md#d4-t01--ventanilla-y-empleado-del-banco).

La [sesión](../../scripts/mvp/session/session.gd) permite conceder 10 urbanitos y devolver 11 cuando el encargo habilita el crédito. La devolución íntegra está disponible también fuera de misión y genera un único automático. Cada punto v2 conserva los importes, el ID, el alta en minutos de juego, el inicio de antigüedad y el estado de avisos y cobro. Al cargar un punto anterior al crédito, la deuda empieza vacía. Se conservan el manual, el automático y sus copias por ranura.

Desde la raíz, configurar `GODOT_PATH` como en D1-T01. Entorno de prueba Windows 10.0.26300, PowerShell 5.1.26100.10248 y Godot 4.8 estable `6b1d9928d`. Gráficos nativos a 1280 × 720 con Compatibility y GeForce GTX 1650. Fachada y empleado preparados con Blender 4.5.9 LTS.

- A/B · `Mvp.ps1 Export` PASS en importación, Rules, Storage, Route y paquete Web MVP sin hilos con avisos. Las [pruebas de crédito](../../tests/mvp/credit.gd) cubren desembolso y devolución únicos, interés redondeado, el límite de 33 más 11 por cada 100 XP actuales, caída de XP, saldo insuficiente, bloqueo de guardado durante misión, aislamiento de ranuras, puntos anteriores, copia previa y automático de la devolución. Route incluye la colisión del mostrador y de la fachada. [Resumen de Export](../../builds/mvp/qa/runs/20261228-090026-535-Export/summary.json).
- C · `Mvp.ps1 Run -Bank` PASS. El [ensayo](../../tests/mvp/bank.gd) fija las 23:00, comprueba el alcance del aviso, el diálogo, la cancelación de ambas operaciones, la confirmación y la reanudación exterior con la misma cámara. Una misión de prueba habilita el crédito. Revisadas [ventanilla](../../builds/mvp/qa/bank-window.png), [solicitud](../../builds/mvp/qa/bank-review.png), [devolución](../../builds/mvp/qa/bank-repay.png) y [recibo](../../builds/mvp/qa/bank-receipt.png). [Resumen de Run](../../builds/mvp/qa/runs/20261228-090037-727-Run/summary.json).
- La primera importación en sandbox falló al escribir la caché temporal. Se ejecutó Export en una copia aislada con acceso de escritura. Se repitieron Export y Run para verificar la fachada y las colisiones ajustadas, los recursos de importación definitivos, la vista de devolución y el caso de saldo insuficiente fuera de misión. El cambio es exclusivo del MVP. La prueba web del crédito se reserva para la integración de D4.

**Pendientes.** Conectar MIS-003 y activar la antigüedad de sus préstamos al entregarla. Aplicar los avisos y los cobros en la tarea de calendario. El icono del banco corresponde al mapa de D5.

## D4-T02 · La primera lista y crédito de la ventanilla

Tras Cajas de vuelta, **E** junto a la vecina de la plaza abre la oferta. **Intro** acepta y **Esc** permite posponerla. Las unidades propias se asignan al pedido. Si falta pan o leche, el objetivo muestra los diez minutos de compra activa. Tras cinco segundos de déficit, señala la ventanilla, donde se pueden pedir 10 urbanitos y devolver 11. Con el crédito agotado, indica la ayuda de la vecina. En el catálogo se eligen y confirman los productos adelantados y su coste se descuenta al entregar. **I** abre la mochila y **Tab** muestra la lista.

Al caducar, el automático libera las unidades propias, retira las adelantadas y conserva saldo, XP y deudas. La vecina vuelve a ofrecer el encargo. Al completar la lista desaparece el contador. La entrega paga 30 urbanitos menos el adelanto efectivo y 20 XP, activa los tres desbloqueos y guarda a las 10:00. El reloj y la antigüedad de los préstamos del tutorial empiezan en ese punto. El aviso final aparece una vez con el control disponible.

### Pruebas de D4-T02

Candidata con los cambios locales de D4-T02 sobre `2706aa9`. Windows 10.0.26300, Windows PowerShell 5.1 y Godot 4.8 estable `6b1d9928d`, Compatibility. Configurar `GODOT_PATH` y `PLAYWRIGHT_MODULE` según D1-T01. Ejecutar desde la raíz.

- A y B · `Mvp.ps1 Export` PASS. Incluye Rules, Storage, Route y exportación web sin hilos. Las [pruebas MIS-003](../../tests/mvp/list_mission.gd) cubren fondos exactos, gasto tras aceptar, productos propios, compra normal, crédito, caducidad, reintento, adelanto, restauración de deudas, puntos manual y automático y avance del reloj. [Resumen de Export](../../builds/mvp/qa/runs/20261228-094646-385-Export/summary.json).
- C · `Mvp.ps1 Run -ListMission` PASS. El [ensayo nativo](../../tests/mvp/list_route.gd) usa el diálogo de la plaza, la ventanilla y el catálogo. Comprueba pausas, cancelación del préstamo, compra, caducidad, oferta de reintento, compra con adelanto y entrega. Revisadas [oferta](../../builds/mvp/qa/list-offer.png), [guía al banco](../../builds/mvp/qa/list-bank-guide.png), [adelanto](../../builds/mvp/qa/list-advance.png), [revisión de compra](../../builds/mvp/qa/list-checkout.png) y [aviso final](../../builds/mvp/qa/list-complete.png). [Resumen de Run](../../builds/mvp/qa/runs/20261228-094605-701-Run/summary.json).
- D · Con `Mvp.ps1 Serve` activo, `Mvp.ps1 Web -Suite ListMission -Captures` PASS. Playwright con Node 22.15.0 y Google Chrome 159.0.8154.113 visible a 1280 × 720, perfil persistente aislado y PCK idéntico al de Export. Recorre las tres misiones, verifica la compra, la pausa con pérdida de foco, la captura del ratón, el aviso final y el automático al cerrar y reabrir Chrome. Una pestaña con progreso anterior no puede sobrescribir el resultado. Revisadas [oferta](../../builds/mvp/qa/web-list-offer.png), [objetivo](../../builds/mvp/qa/web-list-buy.png) y [aviso final](../../builds/mvp/qa/web-list-complete.png). El primer intento se interrumpió por un argumento ausente en Playwright al comprobar el saldo. Se corrigió el ensayo y se repitió sobre el mismo PCK. [Resumen de Web](../../builds/mvp/qa/runs/20261228-095107-619-Web/summary.json).

**Pendientes.** Avisos y cobros por calendario, ambientación de día y noche, ofertas repetibles de D5 y QA independiente de D4. El crédito y el adelanto se verificaron en Godot nativo. En Chrome se recorrió la compra con fondos propios. Se omiten la navegación interactiva de Codex, cubierta por Playwright, y la PoC por cambios exclusivos del MVP. Los intentos de importación restringidos fallaron al guardar archivos temporales de Godot. Las ejecuciones registradas de C y Export usaron una copia aislada con el importador fuera de esa restricción.

## D4-T03 · Calendario bancario

El reloj del barrio inicia la antigüedad de los préstamos del tutorial al entregar MIS-003. Desde entonces, el banco agrupa los avisos que coinciden y destaca el préstamo más antiguo que puede cobrar. Los últimos cuatro recordatorios indican el plazo restante y el riesgo de perder XP. A las 168 horas de juego, el banco cobra en orden de concesión. Si falta saldo para un préstamo, conserva el dinero y cancela la deuda con una pérdida máxima de 5 XP. Los cobros vencidos durante un encargo se resuelven después de su resultado, con un único autoguardado del conjunto. Fuera de misión, el resultado del cobro genera su propio automático.

### Pruebas de D4-T03

Candidata con los cambios locales de D4-T03 sobre `ae1cb1e`. Windows 10.0.26300, Windows PowerShell 5.1 y Godot 4.8 estable `6b1d9928d`, Compatibility. Desde la raíz, configurar `GODOT_PATH` y `PLAYWRIGHT_MODULE` según D1-T01.

- A y B · `Mvp.ps1 Export` PASS. Importación, Rules, Storage, Route y Web MVP sin hilos. Las [pruebas del banco](../../tests/mvp/credit.gd) cubren los 12 hitos con guardado y recarga, avisos agrupados, antigüedades distintas, saldo exacto, superior e insuficiente, pérdida de XP con suelo cero, huecos permanentes, devolución voluntaria durante el aplazamiento, cobros simultáneos de distinto importe y un solo automático al resolver el encargo. [Resumen de Export](../../builds/mvp/qa/runs/20261228-101327-293-Export/summary.json).
- C · `Mvp.ps1 Run -Bank` PASS. [Ensayo nativo](../../tests/mvp/bank.gd) a 1280 × 720 con pausa del reloj en la ventanilla, [aviso de cobro inminente](../../builds/mvp/qa/bank-calendar.png), aplazamiento y resumen bancario integrado en la tarjeta de misión. [Resumen de Run](../../builds/mvp/qa/runs/20261228-101356-282-Run/summary.json).
- D · `Mvp.ps1 Web -Suite BankCalendar -Port 8071 -Captures` PASS. Node 22.15.0 y Google Chrome 159.0.8154.113 visible a 1280 × 720, con perfil persistente aislado y PCK idéntico al de Export. El ensayo prepara dos préstamos un minuto antes del vencimiento del primero. Comprueba foco, captura del ratón, pausa por cambio de pestaña, [recordatorio e impago coincidentes](../../builds/mvp/qa/web-games-bank-calendar.png), escritura automática real, rechazo de la escritura desde una pestaña obsoleta y reapertura de Chrome sin repetir el aviso ni la penalización. [Resumen de Web](../../builds/mvp/qa/runs/20261228-101616-331-Web/summary.json).
- El primer Validate quedó invalidado por la escritura bloqueada del registro de Godot. Export y Run completaron en copia aislada con acceso de escritura. Se usó el puerto 8071 porque el 8070 estaba ocupado. El ensayo de Chrome se repitió sobre el mismo PCK tras corregir el foco del lienzo al reabrir el perfil. Se reutiliza el recorrido completo de D4-T02 y se omiten E y la PoC por cobertura automatizada y alcance exclusivo del MVP, respectivamente.

**Pendientes.** Ambientación de día y noche y QA independiente de D4. El aplazamiento se verificó con un encargo de ensayo. La comprobación con las ofertas repetibles jugables queda para D5.

## D4-T04 · Día y noche en Barrio Brisa

La [ambientación](../../scripts/mvp/daylight.gd) lee el reloj de la sesión. Durante el tutorial mantiene la mañana de las 10:00 y al cargar toma la hora guardada desde el primer fotograma. Las transiciones se centran en las 06:00 y las 18:00. El cielo muestra sol y nubes de día, y luna y estrellas de noche. Las sombras siguen el sol. Las farolas de la calle y de la plaza ganan intensidad al anochecer. Las ventanas de vivienda conservan un patrón por edificio y franja de tres horas, reproducible al cargar.

A las 20:00 se atenúa el escaparate de Mercado Brisa y la fachada conserva luz para leer el rótulo y el horario. La población y el acceso al mercado siguen las reglas de la sesión.

### Pruebas de D4-T04

Candidata con los cambios locales de D4-T04 sobre `5b57cd2`. Windows 10.0.26300, PowerShell 5.1 y Godot 4.8 estable `6b1d9928d`, Compatibility, GTX 1650. Godot nativo y Chrome visible a 1280 × 720. Configurar `GODOT_PATH` y `PLAYWRIGHT_MODULE` según D1-T01.

- A y B · [`Mvp.ps1 Export`](../../builds/mvp/qa/runs/20261228-104958-571-Export/summary.json) PASS. Importación, Rules, Storage, Route y Web MVP sin hilos con avisos. El exportador comprueba que el paquete contiene el controlador y los dos shaders.
- C · [`Mvp.ps1 Run -Daylight`](../../builds/mvp/qa/runs/20261228-104951-414-Run/summary.json) PASS. [Ensayo nativo](../../tests/mvp/daylight.gd) con reloj del tutorial, sombras, farolas, población, ventanas al cruzar medianoche, cierre y carga nocturna. Revisadas la plaza al [amanecer](../../builds/mvp/qa/daylight-dawn.png), [mediodía](../../builds/mvp/qa/daylight-noon.png), [atardecer](../../builds/mvp/qa/daylight-dusk.png) y [de noche](../../builds/mvp/qa/daylight-night.png), el cielo [diurno](../../builds/mvp/qa/daylight-sky-noon.png) y [nocturno](../../builds/mvp/qa/daylight-sky-night.png) y el mercado a las [19:59](../../builds/mvp/qa/daylight-market-open.png) y [20:00](../../builds/mvp/qa/daylight-market-closed.png).
- D · [`Mvp.ps1 Web -Suite Daylight -Port 8071 -Captures`](../../builds/mvp/qa/runs/20261228-105020-049-Web/summary.json) PASS. Playwright, Node 22.15.0 y Google Chrome 159.0.8154.113 con perfil aislado. [Ensayo web](../../tests/mvp/daylight.cjs) desde el menú real con salida del estudio, cierre a las 20:00 y recorrido a la plaza. Verifica foco, captura y liberación del puntero, reloj detenido al perder foco, guardado manual, rechazo de una escritura obsoleta y reapertura de Chrome con la hora y la luz guardadas. Revisadas la calle [de día](../../builds/mvp/qa/web-games-daylight-street-day.png) y [de noche](../../builds/mvp/qa/web-games-daylight-street-night.png), el [mercado cerrado](../../builds/mvp/qa/web-games-daylight-market-night.png) y la [plaza](../../builds/mvp/qa/web-games-daylight-plaza-night.png). SHA-256 del PCK en Export y Web `D5A4672D5F35BDCEA6B493B6EE4BAE62A40CDEC5A6C93BF6440FF81154183767`.
- Se repitió C tras corregir el ensayo de recarga, el moteado de las ventanas y la niebla que ocultaba el cielo. La primera pasada web detectó que faltaba el shader de ventanas en el PCK. Se añadió al preset Web MVP y se verificó la exportación corregida. Los ensayos de Godot usaron copias temporales aisladas. Reutilizadas las pruebas de D4-T02 y D4-T03 para el recorrido completo del tutorial y el cobro bancario. E se omitió por cobertura de Playwright y la PoC por alcance exclusivo del MVP.

**Pendientes.** QA independiente de D4 y medición comparativa de rendimiento diurno y nocturno en D6.

## D5-T01 · Trazado, límites y rutas de Barrio Brisa

Candidata con los cambios locales de D5-T01 sobre `c7cdc7a`. La superficie de 300 × 300 m va de `(-12,-50)` a `(288,250)` en el plano XZ. El núcleo, sus puertas, el banco y los destinos del tutorial mantienen sus posiciones y escala. Al entregar MIS-001 se libera la exploración del paseo. Las vallas de sus dos pasos al este y al sur se retiran tras MIS-003, también al cargar un punto que ya lo incluye.

Los Olmos y Jardines del Este enlazan con el paseo por el este. Se desplazan dos fachadas de cierre para abrir ese paso. Al sur, el paso ocupa el lugar de una fachada residencial sin acceso jugable y conecta las terrazas con el bulevar y los muelles. Las aceras, los cruces y la pasarela están a cota transitable. BR-N termina en el túnel del talud, BR-E ante el puente y la barandilla del río, BR-S junto al vallado ferroviario y BR-O entre tapias. Todos se conservan cerrados y permiten volver por la calle de llegada.

Los [identificadores y coordenadas](../../scripts/mvp/brisa_routes.gd) quedan disponibles para D5. Los buzones y postes son referencias físicas. `loading_yard` identifica la futura salida del repartidor y el acceso a la caja existente. El NPC repartidor y los objetos de MIS-004 a MIS-006 pertenecen a tareas posteriores.

### Itinerarios de referencia

El [ensayo](../../tests/mvp/district_route.gd) mide la distancia horizontal y los segundos de locomoción hasta cada parada a 60 pasos físicos por segundo. Usa marcha de 1,6 m/s y carrera de 4,5 m/s, con aceleraciones y giros. Las curvas recorridas explican la diferencia de distancia entre modos. Se miden 0,37 s de bloqueo por puerta desde **E** hasta recuperar el control. Los tiempos de lectura, decisión y pulsación dependen del jugador.

| Misión | Itinerario | A pie | Corriendo | Interacción o espera por separado |
|---|---|---:|---:|---|
| MIS-001 | Estudio → salida de casa → mostrador → plaza | 108,2 m · 68 s | 109,6 m · 25 s | Tres puertas, 1,11 s. Oferta y recepción del paquete en el mostrador, entrega a la vecina. |
| MIS-002 | Mostrador → zona de carga → mostrador | 74,0 m · 47 s | 77,0 m · 18 s | Dos puertas, 0,74 s. Aceptación, recogida y devolución de caja. La recepción exterior conserva `market_returns`. |
| MIS-003 | Vecina → ventanilla → mostrador → vecina | 117,9 m · 74 s | 120,7 m · 28 s | Dos puertas, 0,74 s. La orientación al banco aparece a los 5 s activos de déficit y puede coincidir con la marcha. Se mantienen la aceptación, el préstamo, la compra y la entrega. |
| MIS-004 | Zona de carga → paseo este → Los Olmos → pasarela → buzón del estanque | 189,5 m · 119 s | 190,7 m · 43 s | Trayecto exterior. Tiempo de oferta y depósito pendiente de implementar. |
| MIS-005 | Zona de carga → soportales → terrazas → bulevar → zona de carga | 650,8 m · 407 s | 656,1 m · 147 s | Trayecto exterior de tres recogidas. Tiempo de recogidas y entrega pendiente de implementar. |
| MIS-006 | Vecina → mostrador → vecina, con saldo propio | 117,9 m · 74 s | 120,7 m · 28 s | Dos puertas existentes, 0,74 s. La ida hasta el mostrador dura 37 s a pie o 14 s corriendo. Tiempo de aceptación, compra y entrega pendiente de calibración con el encargo. |

### Pruebas de D5-T01

Desde la raíz, configurar `GODOT_PATH` y `PLAYWRIGHT_MODULE` según D1-T01. Windows 10.0.26300, Windows PowerShell 5.1, Godot 4.8 estable `6b1d9928d`, Compatibility, GTX 1650 y Blender 4.5.9 LTS. Lu en física headless y Nico en las capturas a 1280 × 720.

- A y B · [`Mvp.ps1 Validate -Scope Route`](../../builds/mvp/qa/runs/20261228-112411-231-Validate/summary.json) PASS. Comprueba el tutorial guiado, las puertas, el acceso a la vecina, las dos vallas del tutorial y su retirada al entregar MIS-003, los seis itinerarios, los destinos secundarios, los bordes, las esquinas y el retorno de los cuatro cierres a pie y corriendo.
- C · [`Mvp.ps1 Run -District`](../../builds/mvp/qa/runs/20261228-141249-897-Run/summary.json) PASS. Revisados cruces, pasarela, destinos y cierres a las 10:00 y a las 23:00. Capturas del [cruce central](../../builds/mvp/qa/district-cruce-dia.png), el buzón [de día](../../builds/mvp/qa/district-buzon-dia.png) y [de noche](../../builds/mvp/qa/district-buzon-noche.png), las [terrazas](../../builds/mvp/qa/district-terrazas-noche.png), los [muelles](../../builds/mvp/qa/district-muelles-noche.png) y el [cierre del río](../../builds/mvp/qa/district-br-e-noche.png).
- D · [`Mvp.ps1 Export`](../../builds/mvp/qa/runs/20261228-113114-838-Export/summary.json) y [`Mvp.ps1 Web -Suite District -Port 8073 -Captures`](../../builds/mvp/qa/runs/20261228-113153-897-Web/summary.json) PASS. Node 22.15.0, Playwright y Google Chrome 159.0.8154.113 visible a 1280 × 720 con perfil aislado. El PCK ordinario sin hilos incluye el GLB, las tres texturas, los scripts del trazado y los avisos. SHA-256 de Export y Web `BFBB14DF235DDC5666BA3680648B4A58BBE42F2523B4434824E6D586850B2BC2`. Desde puntos de control preparados, el ensayo toma el foco y el ratón, comprueba el cierre sur antes de MIS-003 y recorre las dos salidas después. Llega a los [muelles de día](../../builds/mvp/qa/web-games-district-muelles-dia.png) y al [buzón de noche](../../builds/mvp/qa/web-games-district-buzon-noche.png) sin oferta activa. En [BR-E](../../builds/mvp/qa/web-games-district-br-e-noche.png) comprueba contacto, recogida del brazo de la cámara y retorno. Termina con liberación del ratón y guardado manual real.
- Se repitió Route para corregir giros que tocaban el depósito exterior y un banco del paseo, y para despejar el acceso al poste de las terrazas. C se repitió al ajustar las barandillas y mejorar el encuadre de los destinos. La primera exportación detectó dependencias ausentes en el preset. La final incluyó Rules, Storage y Route como pasos incorporados de Export. El [registro por parada](../../builds/mvp/qa/runs/20261228-113114-838-Export/runtime.log) conserva las distancias y tiempos sin el redondeo de la tabla. El importador restringido reintentaba escrituras temporales. Las pruebas válidas usaron las copias aisladas de Mvp.ps1 con permiso de escritura.
- Reutilizadas las pruebas completas de D4-T02 para crédito y compra, de D4-T03 para calendario y concurrencia y de D4-T04 para reapertura de Chrome con hora persistida. Se omitió E por cobertura de Playwright y la PoC por alcance exclusivo del MVP.

**Pendientes.** D5 continúa con los encargos repetibles, el ajuste de importes y plazos, el mapa, el minimapa y el teléfono. QA independiente corresponde a la entrega integrada de D5. La prueba de juego y la medición comparativa de rendimiento quedan para D6.

## D5-T02 · Correo del barrio

El repartidor de la zona de carga ofrece MIS-004 a cualquier hora tras MIS-003. El sorteo incluye a la vecina, la ventanilla exterior y los dos buzones. El destino se mantiene al cerrar y reabrir la oferta y se excluye del siguiente sorteo tras una entrega. Aceptar es gratuito y requiere un hueco para el sobre protegido. El HUD guía al destinatario asignado. Al entregar, se libera el hueco, se pagan 5 XP y los urbanitos pactados y se autoguarda el resultado, incluidos los cobros bancarios aplazados.

La calibración inicial usa rutas cortas de menos de 75 m, medias desde 75 m y largas desde 175 m. El plus del 25 % rige entre las 22:00 inclusive y las 06:00 exclusive. El importe queda fijado al aceptar.

| Destino desde zona de carga | Medición a pie | Tramo | Día | Noche |
|---|---:|---|---:|---:|
| Ventanilla del banco | 15,59 m | Corto | 8 | 10 |
| Vecina de la plaza | 22,05 m | Corto | 8 | 10 |
| Buzón de Los Olmos | 139,00 m | Medio | 12 | 15 |
| Buzón del estanque | 189,51 m | Largo | 16 | 20 |

La espera de 90 segundos avanza con el control recuperado durante la exploración, incluido el regreso al repartidor. Cada punto conserva los milisegundos restantes, el último destino y el número de entregas de correo. Las partidas v2 anteriores arrancan con el correo disponible tras completar el tutorial. El bloqueo de guardado y la salida sin guardar durante el reparto siguen las reglas comunes de misión activa.

### Pruebas de D5-T02

Candidata con los cambios locales de D5-T02 sobre `aa838c5`. Windows 10.0.26300, Windows PowerShell 5.1 y Godot 4.8 estable `6b1d9928d`, Compatibility. Godot nativo y Chrome visible a 1280 × 720. Configurar `GODOT_PATH` y `PLAYWRIGHT_MODULE` según D1-T01.

- A y B · [`Mvp.ps1 Export`](../../builds/mvp/qa/runs/20261228-142504-533-Export/summary.json) PASS. Importación, Rules, Storage, Route y Web MVP sin hilos. Las [pruebas de correo](../../tests/mvp/mail.gd) cubren mochila llena, destino erróneo, cobro único, 90 segundos de espera, el cambio de tarifa a las 06:00 y las 22:00, guardado bloqueado durante el reparto y autoguardado único con un cobro bancario aplazado. La prueba [de rutas](../../tests/mvp/district_route.gd) valida las cuatro distancias y detecta regresiones de paso tras incorporar al repartidor.
- C · [`Mvp.ps1 Run -Mail`](../../builds/mvp/qa/runs/20261228-142448-567-Run/summary.json) PASS. Revisadas la [oferta diurna](../../builds/mvp/qa/mail-oferta-dia.png), la [entrega a la vecina](../../builds/mvp/qa/mail-entrega-dia.png), el [depósito nocturno](../../builds/mvp/qa/mail-destino-noche.png) y la [consulta de espera](../../builds/mvp/qa/mail-espera.png). El ensayo comprueba que la espera se detiene mientras el diálogo está abierto.
- D · [`Mvp.ps1 Web -Suite Mail -Port 8072 -Captures`](../../builds/mvp/qa/runs/20261228-142614-939-Web/summary.json) PASS. Playwright, Node 22.15.0 y Google Chrome 159.0.8154.113 con perfil aislado. Desde un punto v2 anterior al cambio, el [ensayo](../../tests/mvp/mail.cjs) sale del estudio, recoge el sobre con saldo cero y recorre la pasarela hasta el [buzón del estanque](../../builds/mvp/qa/web-games-mail-destino-noche.png). Comprueba puntero, foco, bloqueo de guardado y [pago nocturno de 20 urbanitos y 5 XP](../../builds/mvp/qa/web-games-mail-entrega-noche.png). Guarda la espera reducida, rechaza la escritura de una pestaña obsoleta y recupera ambos puntos al reabrir Chrome. Export y Web usaron el mismo PCK, SHA-256 `FC6AE320FB2D5055DC5DC333A9C3EBD0A230D8F362AB46A4C05B4361CD561949`.
- Los ensayos iniciales se repitieron para redirigir el registro de Godot a un directorio escribible, corregir el orden de medición tras el desbloqueo del este y esperar al siguiente paso físico al reabrir la oferta en la prueba nativa. Se reutilizan las evidencias del tutorial de D5-T01. Se omiten E por cobertura de Playwright y la PoC por alcance exclusivo del MVP.

**Pendientes.** La convivencia con Recogida urgente se cubre en D5-T03. Quedan la QA independiente de D5 y la calibración económica durante la prueba del MVP.

## D5-T03 · Recogida urgente

Tras MIS-003, el repartidor de la zona de carga ofrece Correo del barrio y Recogida urgente. **E** abre Correo y **←/→** alterna las fichas. Se admite una sola misión activa y cada espera afecta a su propio trabajo. MIS-005 sortea de dos a cuatro bolsas entre soportales, terrazas, bulevar y muelles. Se puede aceptar con la mochila llena. Si una bolsa no cabe, permanece en su sitio. Los huecos se liberan desde la mochila con **I**. El HUD enumera los puntos pendientes, guía al más cercano y al repartidor al completar la recogida.

La cotización toma el circuito más corto entre los [diez tramos medidos](../../scripts/mvp/session/urgent.gd). Aplica la fórmula de calibración del GDD y fija el plazo y la recompensa al aceptar. Las once combinaciones dan de 431,31 a 799,02 m y plazos de 219 a 382 s. Para soportales, terrazas y bulevar son 647,22 m, 313 s de plazo, unos 405 s a pie o 146 s corriendo antes de interacciones. Con la calibración actual conviene correr. Si caduca antes de entregar, se retiran solo las bolsas del intento y se pierden hasta 2 XP. Tras éxito o caducidad se autoguarda y comienza una espera de 120 s activos. La pausa y la recarga conservan la espera restante del punto guardado.

### Pruebas de D5-T03

Candidata con los cambios locales de D5-T03 sobre `a05ce71`. Windows 10.0.26300, PowerShell 5.1 y Godot 4.8 estable `6b1d9928d`, Compatibility. Configurar `GODOT_PATH` y `PLAYWRIGHT_MODULE` según D1-T01.

- A y B · [`Mvp.ps1 Export`](../../builds/mvp/qa/runs/20261228-144510-393-Export/summary.json) PASS. Importación, Rules, Storage, Route y Web MVP sin hilos. Las [reglas y persistencia](../../tests/mvp/urgent.gd) cubren mochila llena, recogida en orden inverso, cotizaciones de tres circuitos, pago nocturno tras cruzar las 06:00, exclusión mutua, esperas independientes, caducidad parcial y completa, mínimo de 0 XP y recarga de los puntos manual y automático. El [registro](../../builds/mvp/qa/runs/20261228-144510-393-Export/runtime.log) conserva las diez mediciones a pie y corriendo junto al recorrido de MIS-004.
- C · [`Mvp.ps1 Run -Urgent`](../../builds/mvp/qa/runs/20261228-144613-113-Run/summary.json) PASS. Nico a 1280 × 720. Revisadas la [oferta](../../builds/mvp/qa/urgent-oferta-llena.png), la [recogida bloqueada](../../builds/mvp/qa/urgent-mochila-llena.png), la [entrega](../../builds/mvp/qa/urgent-entrega.png) y la [caducidad](../../builds/mvp/qa/urgent-caducidad.png). El ensayo comprueba acceso a las cuatro bolsas, avance del HUD, pausa del plazo y de la espera, y retirada de bolsas al resolver.
- D · [`Mvp.ps1 Web -Suite Urgent -Port 8074 -Captures`](../../builds/mvp/qa/runs/20261228-144855-406-Web/summary.json) PASS. Node 22.15.0, Playwright y Google Chrome 159.0.8154.113 visible a 1280 × 720, con perfil persistente aislado. Desde un punto v2 anterior al cambio, el [ensayo](../../tests/mvp/urgent.cjs) acepta la [oferta nocturna](../../builds/mvp/qa/web-games-urgent-oferta-llena.png) con la mochila llena, verifica el [bloqueo al recoger](../../builds/mvp/qa/web-games-urgent-bolsa-llena.png), libera espacio y recorre los cuatro puntos. Al [entregar](../../builds/mvp/qa/web-games-urgent-entrega.png) cobra 65 urbanitos y 19 XP, y correo sigue disponible. Comprueba foco, captura del ratón, pausa, bloqueo de guardado activo, rechazo de escritura desde la pestaña obsoleta y reapertura de la partida con la espera del punto manual y conservación del automático. Export y Web usaron el mismo PCK, SHA-256 `600582475CF34B396D2297560031F0B9EE2B4C28337BD4F10FE1DB7F041300E1`.
- Se repitió la importación por el fallo de escritura temporal del entorno restringido y la exportación tras corregir el ensayo de autoguardado y el texto de la oferta. En Chrome se corrigieron el orden canónico del punto v2 de prueba y los giros automatizados al retomar el control. Se reutilizan las evidencias del tutorial y el reparto de D5-T01 y D5-T02. Se omiten E por cobertura de Playwright y la PoC por alcance exclusivo del MVP.

**Pendientes.** Incorporar los puntos al mapa cuando se autorice esa tarea. QA independiente de D5 y calibración de plazos y recompensas durante la prueba del MVP.

## D5-T04 · Pedido de la semana

Tras MIS-003, la vecina de la plaza ofrece una lista fija al presentarla, con 2, 3 o 4 tipos según la XP y de 1 a 3 unidades por tipo. La ficha muestra las unidades propias y las que faltan. Al aceptar se protegen las necesarias y se puede liberar espacio para las restantes. El préstamo requiere confirmación en ventanilla y permite elegir el importe. La compra se evalúa con el saldo y el crédito restante después de asignar las unidades adquiridas. Una lista completa se entrega a la vecina sin plazo.

La comprobación de entrada usa 36 s a pie hasta la puerta según las mediciones de D5-T01. Se estiman 15 s para la ventanilla cuando hace falta crédito y 15 s para la compra dentro del mercado. La visita se mantiene si el cierre ocurre después de entrar. Tras entregar o fallar se autoguarda el resultado y comienza una espera de 180 s de juego activo para MIS-006. Las partidas v2 anteriores admiten el pedido sin espera inicial.

### Pruebas de D5-T04

Candidata con los cambios locales de D5-T04 sobre `0985aa8`. Windows 10.0.26300, PowerShell 5.1 y Godot 4.8 estable `6b1d9928d`, Compatibility. Configurar `GODOT_PATH` y `PLAYWRIGHT_MODULE` según D1-T01.

- A y B · [`Mvp.ps1 Export`](../../builds/mvp/qa/runs/20261228-150549-659-Export/summary.json) PASS. Rules, Storage, Route y exportación web sin hilos. Las [pruebas](../../tests/mvp/weekly.gd) cubren compra parcial y sobrantes, cambios 99→100 y 199→200 XP, pedido de 12 unidades, entrada según horario, capital e intereses, caducidad y entrega fuera del plazo de compra. Verifican un solo resultado y autoguardado ante fondos insuficientes y caducidad simultánea, la espera inicial de 180 s y la conservación del tiempo restante en cada punto.
- C · [`Mvp.ps1 Run -Weekly`](../../builds/mvp/qa/runs/20261228-150646-511-Run/summary.json) PASS. Nico a 1280 × 720. Revisadas la [oferta](../../builds/mvp/qa/weekly-oferta.png), la [confirmación del préstamo](../../builds/mvp/qa/weekly-credito.png), la [lista completa](../../builds/mvp/qa/weekly-lista-completa.png), la [entrega](../../builds/mvp/qa/weekly-entrega.png) y la [espera](../../builds/mvp/qa/weekly-espera.png). El ensayo elige el importe en la ventanilla y confirma un urbanito, compra las dos manzanas pendientes y entrega transcurrido el plazo original.
- D · [`Mvp.ps1 Web -Suite Weekly -Port 8075 -Captures`](../../builds/mvp/qa/runs/20261228-150916-534-Web/summary.json) PASS. Node 22.15.0, Playwright y Google Chrome 159.0.8154.113 visible a 1280 × 720 con perfil aislado. Desde un punto v2 anterior, el [ensayo](../../tests/mvp/weekly.cjs) recorre estudio, plaza, mercado y plaza. En la [entrega](../../builds/mvp/qa/web-games-weekly-entrega.png) cobra 35 urbanitos y 10 XP por un pedido de cinco unidades con 12 urbanitos de compra pendiente. Comprueba foco, captura del ratón, pausa, bloqueo de guardado activo, rechazo de la pestaña obsoleta y reapertura de Chrome con la [espera](../../builds/mvp/qa/web-games-weekly-espera.png) del manual y el automático intacto. Export y Web usaron el mismo PCK, SHA-256 `38A5697839BFD9D4D44376E518E227A811A039BA14771528E995F71285ADAF12`.
- Se repitió Export para dar a la importación un perfil escribible con las plantillas locales y validar el selector de importe del préstamo. Se repitió Web tras corregir la comprobación de reapertura, que apuntaba a la pestaña cerrada. Se reutilizan las mediciones de D5-T01 y las evidencias del tutorial, correo y recogida. Se omiten E por cobertura de Playwright y la PoC por alcance exclusivo del MVP.

**Pendientes.** QA independiente de D5 y calibración de importes, plazos y recorridos durante la prueba del MVP.

## D5-T05 · Mapa y minimapa

M abre el mapa durante la exploración, pausa el movimiento y el reloj y libera el puntero. Esc vuelve al juego. Las flechas seleccionan lugares y el clic permite elegirlos sobre el mapa. +, − y rueda ajustan el zoom. Con la vista ampliada, WASD y el arrastre desplazan el mapa y 0 recupera la vista completa.

El mapa y el minimapa circular conservan el norte fijo y comparten la posición, la orientación y los destinos. La ruta dorada sigue el objetivo vigente del mundo por los accesos peatonales del barrio. MIS-005 muestra las recogidas pendientes, las retira al recoger cada bolsa y guía al repartidor al terminar. Después de MIS-001, Intro permite marcar o quitar un destino libre en turquesa. El destino libre dura durante la sesión y vuelve a aparecer tras resolver el encargo que tuvo prioridad.

### Pruebas de D5-T05

Candidata con los cambios locales de D5-T05 sobre `32d9d14`. Windows 10.0.26300, PowerShell 5.1 y Godot 4.8 estable `6b1d9928d`, Compatibility. Configurar `GODOT_PATH` y `PLAYWRIGHT_MODULE` según D1-T01.

- A y B · [`Mvp.ps1 Export`](../../builds/mvp/qa/runs/20261228-154657-372-Export/summary.json) PASS. Rules, Storage, Route y exportación web sin hilos con los tres scripts de cartografía. Route recorre los itinerarios de los encargos y las salidas del barrio.
- C · [`Mvp.ps1 Run -Map`](../../builds/mvp/qa/runs/20261228-154646-191-Run/summary.json) PASS. [Ensayo](../../tests/mvp/map_route.gd) a 1280 × 720 con Nico. Contrasta los marcadores y los puntos de llegada de MIS-001 a MIS-006, incluidos la recepción exterior con el mercado cerrado, los cuatro destinos de correo y los cuatro puntos de recogida. Revisa la ruta al repartidor tras retirar las bolsas, la prioridad de los encargos, el foco al reabrir, el zoom y el plazo detenido. Revisados el [minimapa nocturno](../../builds/mvp/qa/map-minimapa-noche.png), el [objetivo de cuatro bolsas](../../builds/mvp/qa/map-minimapa-recogidas.png), la [ruta del estanque](../../builds/mvp/qa/map-correo-noche.png) y el [destino libre](../../builds/mvp/qa/map-libre-dia.png).
- D · [`Mvp.ps1 Web -Suite Map -Port 8076 -Captures`](../../builds/mvp/qa/runs/20261228-154851-447-Web/summary.json) PASS. Node 22.15.0, Playwright y Google Chrome 159.0.8154.113 visible a 1280 × 720 con perfil aislado. [Ensayo desde partida nueva](../../tests/mvp/map.cjs) con teclado, clic, rueda y arrastre. Comprueba el foco, la captura y liberación del ratón, la cámara al cerrar, MIS-001 con autoguardado, el guardado manual, el rechazo de la escritura obsoleta y la reapertura real de Chrome. Revisadas la [ficha del mercado](../../builds/mvp/qa/web-games-map-estudio.png), el [destino del reparto](../../builds/mvp/qa/web-games-map-entrega.png) y el [minimapa en exploración libre](../../builds/mvp/qa/web-games-map-minimapa-libre.png). SHA-256 del PCK en Export y Web `B00754C8118AFD47C9EAB61F7C4C7A3E099743D60DFAE7A9AEA91BC1B0E2737A`.
- Se reutilizaron los recorridos medidos de D5-T01 y las pruebas de interacción de D5-T02 a D5-T04. Se repitió la importación con un perfil escribible y una copia aislada tras fallar las escrituras temporales del sandbox. Se repitieron las pruebas afectadas al corregir la triangulación del recorte circular y al enfocar el destino libre al reabrir. Se omitieron E por cobertura de Playwright y la PoC por alcance exclusivo del MVP.

Los accesos desde el teléfono y la ficha de misión se verifican en D5-T06. Queda pendiente QA independiente de D5.

## D5-T06 · Teléfono

T abre el teléfono a la derecha durante la exploración. El perfil muestra la identidad de la partida, el saldo, la salud, la XP y los trabajos completados. La ficha de misión muestra el paso de la guía o el objetivo, el plazo y la recompensa del encargo activo. Inventario abre la misma mochila que I, con sus reglas de consumo, descarte y protección. Desde una unidad protegida se puede consultar el encargo y regresar al mismo hueco.

La app Mapa y el botón «Ver destino en el mapa» de la ficha abren el mapa completo. Esc vuelve a la pantalla de origen y M sigue abriendo el mapa durante la exploración. El reloj, los plazos, el personaje y la cámara permanecen en pausa durante la consulta. T cierra el teléfono fuera de una confirmación de inventario. Los diálogos tienen prioridad sobre el atajo.

Los puntos v2 conservan el número de entregas urgentes y pedidos semanales completados mediante campos opcionales. En partidas anteriores, el perfil recupera los trabajos de la guía y las entregas de correo registradas. El recuento de recogidas urgentes y pedidos semanales empieza con las entregas hechas a partir de esta versión.

### Pruebas de D5-T06

Candidata con los cambios locales de D5-T06 sobre `9e445fc`. Windows 10.0.26300, PowerShell 5.1 y Godot 4.8 estable `6b1d9928d`, Compatibility. Configurar `GODOT_PATH` y `PLAYWRIGHT_MODULE` según D1-T01.

- A y B · [`Mvp.ps1 Export`](../../builds/mvp/qa/runs/20261228-203942-351-Export/summary.json) PASS. Rules, Storage, Route y exportación web sin hilos. Las pruebas de MIS-005 y MIS-006 verifican que el recuento solo sube al entregar y se conserva en los puntos v2.
- C · [`Mvp.ps1 Run -Phone`](../../builds/mvp/qa/runs/20261228-203935-787-Run/summary.json) PASS. [Ensayo nativo](../../tests/mvp/phone_route.gd) con Nico a 1280 × 720. Revisa las cuatro apps, la prioridad de la conversación, el acceso a la ficha desde el paquete protegido, ambos accesos al mapa y el regreso al origen con el juego pausado. Revisadas [la portada](../../builds/mvp/qa/phone-inicio.png), [la ficha](../../builds/mvp/qa/phone-mision.png) y [la mochila](../../builds/mvp/qa/phone-inventario.png).
- D · [`Mvp.ps1 Web -Suite Map -Port 8077 -Captures`](../../builds/mvp/qa/runs/20261228-204135-798-Web/summary.json) PASS. [Ensayo Playwright](../../tests/mvp/map.cjs) con Node 22.15.0 y Google Chrome 159.0.8154.113 visible a 1280 × 720, con perfil aislado. Verifica las apps antes y después de aceptar el reparto, la pausa del reloj y la recuperación del foco y del puntero. Abre el mapa con un clic en la app y con Intro desde la ficha. Completa MIS-001, comprueba los guardados manual y automático, rechaza la escritura de una pestaña obsoleta y recupera la partida al reabrir Chrome. Revisadas [la portada](../../builds/mvp/qa/web-games-phone-inicio.png), [el candado del paquete](../../builds/mvp/qa/web-games-phone-inventario.png) y [la plaza desde la ficha](../../builds/mvp/qa/web-games-phone-mapa-entrega.png). SHA-256 del PCK en Export y Web `FC156EA9FDC2D2DEFEE369A071BDD0916265F49E4D1E89F1B648C63C379B634B`.
- Se repitió la importación con un perfil y una copia aislados fuera del sandbox tras fallar las escrituras temporales. Se repitieron C, Export y D al sustituir el carácter de candado que Chrome no mostraba. Se reutilizan las verificaciones de destinos y rutas de D5-T01 y D5-T05. Se omiten E por cobertura de Playwright y la PoC por alcance exclusivo del MVP.

**Pendientes.** QA independiente de D5 y aceptación funcional del MVP en D6.

## D6-T01 · Habitantes de Barrio Brisa y marcador del comerciante

Cambios locales sobre `283818e`. Se mantienen los cuatro NPC funcionales con sus condiciones de acceso. Los 15 decorativos provisionales se distribuyen en 4 al noroeste, 4 al noreste, 5 al suroeste y 2 al sureste. Las muestras de 10 y 20 usan las primeras posiciones de la misma lista. Ver [configuración en Chrome](../CODEX.md) y [ubicaciones](../../scripts/mvp/brisa.gd).

Se reutilizan Woman Casual y Man de [Quaternius](../ASSET_LICENSES.md) con variaciones de camiseta, orientación y fase del reposo. Los cuerpos fijos tienen colisión y quedan fuera del registro de objetivos. Sin cambios en los GLB, licencias, guardados ni horarios. El [marcador del comerciante](../../scripts/mvp/hud.gd) pasa a un lado del personaje para despejar el [rótulo antes tapado](../../builds/mvp/qa/diego-chrome-market.png).

### Pruebas de D6-T01

Windows 10.0.26300, PowerShell 5.1, Godot 4.8 estable `6b1d9928d`, Compatibility. Variables de entorno según D1-T01.

- B · [`Mvp.ps1 Export`](../../builds/mvp/qa/runs/20261228-205530-917-Export/summary.json) PASS. Rules, Storage, Route, exportación sin hilos y avisos. El [ensayo](../../tests/mvp/district_route.gd) pasa de 15 a 20 para recorrer con todas las colisiones MIS-001 a MIS-006 andando y corriendo. Comprueba los cuatro servicios, reposo, separación de obstáculos y objetivos, ausencia de interacción en las terrazas y exclusión del catálogo de correo. El [registro](../../builds/mvp/qa/runs/20261228-205530-917-Export/runtime.log) incluye los cuatro destinos de MIS-004, los tramos de MIS-005 y los retornos del perímetro. Se repitió Export porque un habitante al norte de la fuente alargaba la ruta del estanque a 189,73 m. Al moverlo al sur recuperó 189,51 m sin modificar la tolerancia de 0,15 m.
- C · [`Mvp.ps1 Run -District`](../../builds/mvp/qa/runs/20261228-205600-056-Run/summary.json) PASS a 1280 × 720 con Nico. Revisados [entrada](../../builds/mvp/qa/district-mercado.png), [mostrador](../../builds/mvp/qa/district-mostrador.png) y las vistas de las 10 y las 23 h de [plaza](../../builds/mvp/qa/district-plaza-dia.png), [jardines](../../builds/mvp/qa/district-jardines-noche.png), [terrazas](../../builds/mvp/qa/district-terrazas-noche.png) y [muelles](../../builds/mvp/qa/district-muelles-dia.png). Se ajustó el encuadre de los muelles porque el jugador ocultaba al habitante. Repetición final tras mover el habitante de la plaza y sincronizar el objetivo de la guía en el ensayo.
- D · [`Mvp.ps1 Web -Suite Map -Port 8077 -Captures`](../../builds/mvp/qa/runs/20261228-205736-381-Web/summary.json) PASS. Playwright con Node 22.15.0 y Google Chrome 159.0.8154.113 visible, 1280 × 720 y perfil aislado. Con 15 decorativos, MIS-001 completa. Rótulo legible al [entrar](../../builds/mvp/qa/web-games-merchant-entry.png) y al [hablar](../../builds/mvp/qa/web-games-merchant-counter.png). Solo [la vecina](../../builds/mvp/qa/web-games-neighbor-group.png) ofrece la entrega junto a la fuente. Foco, captura del ratón, guardados manual y automático, rechazo de pestaña obsoleta y reapertura correctos.
- D · [`Mvp.ps1 Web -Suite District -Port 8078 -Captures`](../../builds/mvp/qa/runs/20261228-210305-488-Web/summary.json) PASS en el mismo entorno. Con 10 se mantiene el límite de la guía. Con 20 se comprueban [muelles de día](../../builds/mvp/qa/web-games-district-muelles-dia.png), pasarela, [buzón de noche](../../builds/mvp/qa/web-games-district-buzon-noche.png), límite este, retorno y guardado. Se repitió District con los giros relativos ya usados en Map tras agotar el tiempo en el paseo nocturno con la cámara girada en sentido contrario. Export y ambas suites usaron el PCK SHA-256 `D7A33FB2CA0C62D173E54E499EED194F43A878D8725CAAC731565A9675718115`.

**Pendientes.** Mantener 15 hasta comparar rendimiento de día y noche con las tres densidades en D6. Siguiente paso según autorización del propietario. QA independiente y aceptación sobre el MVP completo. Se omiten E por cobertura de Playwright y la PoC por cambios exclusivos del MVP, pendiente su validación al cierre de D6.

## D6-T02 · Rendimiento web de la población de Barrio Brisa

Versión del juego `125aaea`. Se reutilizó la exportación de [D6-T01](#pruebas-de-d6-t01) con SHA-256 `D7A33FB2CA0C62D173E54E499EED194F43A878D8725CAAC731565A9675718115`, verificado en `builds/mvp/web/index.pck`.

### Reproducción

Desde la raíz, configurar `PLAYWRIGHT_MODULE` según D1-T01 si Node no resuelve Playwright. Con el puerto 8078 libre y Chrome en primer plano, ejecutar lo siguiente. El ensayo levanta `Mvp.ps1 Serve -Port 8078` y crea su propio perfil de Chrome.

~~~powershell
Get-FileHash builds/mvp/web/index.pck -Algorithm SHA256
node --check tests/mvp/performance.cjs
node --check tests/mvp/games.cjs
node tests/mvp/games.cjs --population-performance --port=8078
~~~

[Ensayo de población](../../tests/mvp/performance.cjs) con el guardado QA posterior al tutorial. Se comprueba la población real y el estado de las farolas al inicio, a las 10:00 y 22:00 del juego. En cada caso se calienta el mismo circuito exterior y se vuelve a recorrer con teclado y giros relativos bajo captura real del ratón. Sale del paseo junto a la plaza, cruza al sur por el eje oeste, llega a las terrazas pasando por los soportales y regresa a la plaza, donde se queda hasta completar la ventana. Se exige completar el circuito dentro de la ventana y superar 375 m de desplazamiento horizontal medido por la física.

Se mide desde el primer `frame_post_draw` hasta el primero que alcanza 120 s. FPS por intervalos de dibujo divididos por tiempo, P95 y P99 por rango superior, máximo y recuento estricto de intervalos mayores de 100 ms. La cadencia corresponde a Godot en Chrome. El ensayo invalida pérdidas de foco, visibilidad, captura o contexto gráfico y cambios de fase o de exterior. Sin grabación ni capturas.

Windows 10.0.26300, Windows PowerShell 5.1, Intel Core i5-13600K, 31,75 GiB de RAM y NVIDIA GeForce GTX 1650 mediante ANGLE D3D11 y WebGL 2. Godot 4.8 estable `6b1d9928d`, Compatibility, exportación sin hilos. Node 22.15.0, Playwright 1.58.2 y Google Chrome 159.0.8154.113 visible, con área CSS y búfer de 1280 × 720 y relación de píxeles 1. Mismo protagonista Nico, distancia de cámara 3,2 m, inclinación −0,08 rad y HUD de FPS oculto.

### Resultados web

Nivel D superado en los seis casos. Se ejecutaron en el orden de la tabla. El [registro](../../builds/mvp/qa/d6-t02-performance.log) y las [series de fotogramas](../../builds/mvp/qa/performance-population-D94Vqz/) conservan los tiempos, los metros acumulados y el estado inicial y final de cada caso. Se volvió a comprobar el SHA-256 del PCK al cerrar la tanda.

| Decorativos | Fase | Duración (s) | Distancia (m) | FPS medios | P95 (ms) | P99 (ms) | Máximo (ms) | Intervalos > 33,33 ms | Pausas > 100 ms |
|---:|:---|---:|---:|---:|---:|---:|---:|---:|---:|
| 10 | Día | 120,00 | 413,22 | 60,00 | 17,3 | 18,3 | 23,3 | 0 | 0 |
| 10 | Noche | 120,00 | 414,35 | 60,00 | 17,4 | 18,4 | 29,3 | 0 | 0 |
| 15 | Día | 120,00 | 414,80 | 60,00 | 17,1 | 17,4 | 36,6 | 2 | 0 |
| 15 | Noche | 120,01 | 413,67 | 59,16 | 18,0 | 19,0 | 484,4 | 5 | 3 |
| 20 | Día | 120,00 | 414,72 | 60,00 | 17,5 | 18,1 | 25,7 | 0 | 0 |
| 20 | Noche | 120,00 | 414,35 | 60,00 | 17,5 | 18,2 | 26,9 | 0 | 0 |

Con 10 y 20 se alcanzó el objetivo de 60 FPS al redondear a dos decimales y todos los intervalos quedaron por debajo de los 33,33 ms de 30 FPS. Con 15, el tramo diurno también promedió 60 FPS, con dos intervalos aislados por encima de 33,33 ms. En la primera noche con 15 hubo tres pausas de 212,7, 484,4 y 106,0 ms durante el regreso desde las terrazas. El P99 de 19,0 ms describe la cadencia habitual de esa pasada, que registró tirones pese a promediar 59,16 FPS. Se verificaron los controles del ensayo en los seis casos, sin pérdidas de foco, captura o fase que invalidaran la comparación.

Por el impacto de esas pausas en la recomendación, se repitió solo el caso nocturno de 15 con el mismo protocolo y un perfil aislado nuevo. La primera pasada se conserva íntegra.

~~~powershell
node tests/mvp/games.cjs --population-performance --port=8078 --case=15-night
~~~

La [repetición](../../builds/mvp/qa/performance-population-dhXy7y/15-night.json) completó 414,65 m en 120,02 s a 60,00 FPS medios, con P95 de 17,5 ms, P99 de 18,3 ms y máximo de 23,2 ms. Registró cero intervalos por encima de 33,33 ms y cero pausas. La causa de los tirones de la primera pasada queda indeterminada. Se recalcularon los indicadores a partir de las series de fotogramas de las dos ejecuciones.

**Recomendación al propietario.** Mantener los 15 decorativos provisionales. La repetición nocturna recuperó la cadencia observada con 10 y 20, y las tres densidades se movieron en el entorno de 60 FPS en este equipo. Conviene conservar las tres pausas de la primera pasada como referencia para la prueba integral. La comparación cubre una máquina y un circuito exterior.

**Pendientes.** Se reutilizan las evidencias de D6-T01 para exportación, recorrido funcional, persistencia, concurrencia y revisión gráfica. El cambio se limita al ensayo web y al seguimiento, por lo que corresponde solo nivel D. Quedan la revisión independiente, la validación obligatoria de la PoC sobre la candidata final de D6 y la aceptación del propietario sobre el MVP integrado.

## D6-T03 · Audio del MVP de Barrio Brisa

Cambios locales sobre `7c34ce6`, rama `codex/d6-acabado-prueba-integral`, 28 y 29/12/2026. Se mantienen los 15 decorativos confirmados. [Selección y procedencia](../ASSET_LICENSES.md#d6-t03--audio-exclusivo-del-mvp) de los 24 Ogg Vorbis a 24 kHz, 1.172.226 bytes en origen y 0 € adicionales.

[Audio del MVP](../../scripts/mvp/audio.gd) usa un reproductor de música. El tema anterior se desvanece antes de cambiar. MIS-001/004 comparten reparto, MIS-002/005 recogida y MIS-003/006 compra. El paseo comienza tras 6 s de exterior activo y deja 45 s entre piezas. Tras un encargo espera 12 s. El ambiente se funde entre estudio, mercado y los cuatro sectores de Brisa. Se usan las 06:00 y 18:00 del reloj de iluminación como límites de día. La fuente 3D comparte posición con la geometría. Las pisadas dependen del desplazamiento real en el suelo. Diálogos en texto.

En inicio y pausa, Izq. / Der. ajustan el mismo volumen de 0 a 100 % en pasos de 10. Arranca al 80 % y se conserva al volver al menú dentro de la aplicación. Recargar restablece el valor inicial. Sin cambios en los puntos guardados. Las tarjetas emiten al aparecer y los errores de escritura se escuchan por separado. El éxito de MIS-003 usa solo el efecto especial.

### Reproducción de 07H

Windows 10.0.26300, Windows PowerShell 5.1.26100.10248, Godot 4.8 estable `6b1d9928d`, Compatibility, GTX 1650. Web MVP sin hilos, Node 22.15.0, Playwright 1.62.1, Google Chrome 159.0.8154.113 visible, 1280 × 720, perfil temporal independiente y puerto libre. Desde la raíz, configurar `GODOT_PATH` como en D1-T01. En esta máquina se usó el módulo indicado abajo.

~~~powershell
$env:PLAYWRIGHT_MODULE = "$HOME/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules/playwright"
.\tools\Mvp.ps1 Export
.\tools\Mvp.ps1 Run -Menu
.\tools\Mvp.ps1 Run -Pause
node --check tests/mvp/games.cjs
node --check tests/mvp/audio.cjs
node tests/mvp/games.cjs --audio --port=8079
Get-FileHash builds/mvp/web/index.pck -Algorithm SHA256
(Get-Item builds/mvp/web/index.pck).Length
~~~

El PCK pasa de 10.128.352 bytes en D6-T02 a 11.411.400 bytes, aumento de 1.283.048 bytes (+12,67 %). SHA-256 `37FC0D9DBD09978A68D334254C20D9776DF1C9D46CACC51012A99F2E12ACDBCB`. La [exportación](../../builds/mvp/qa/runs/20261229-093511-258-Export/export.log) contiene los 24 Ogg y `audio.gdc`. Se comprobó el [crédito web](../../builds/mvp/web/licenses/Audio.txt).

### Pruebas de D6-T03

- B · [Export](../../builds/mvp/qa/runs/20261229-093511-258-Export/summary.json) PASS. Incluye importación, Rules, Storage, [Route](../../builds/mvp/qa/runs/20261229-093511-258-Export/runtime.log), exportación y avisos. El [ensayo 07H](../../tests/mvp/audio_route.gd) comprueba transiciones, intervalos, los seis encargos, entrega repetida, pausa del aviso durante el diálogo, falta de espacio, fallos y caducidades, MIS-003 con error de escritura y reintento sin repetir efectos. La mezcla audible se comprueba en D.
- C · [Run -Menu](../../builds/mvp/qa/runs/20261229-093515-588-Run/summary.json) y [Run -Pause](../../builds/mvp/qa/runs/20261229-093525-135-Run/summary.json) PASS a 1280 × 720. Revisados [inicio](../../builds/mvp/qa/menu-new.png) y [pausa](../../builds/mvp/qa/pause-studio.png) con el volumen junto a los controles.
- D · Casos superados entre las dos ejecuciones de [Playwright](../../tests/mvp/audio.cjs) sobre el mismo SHA-256. El [recorrido general](../../builds/mvp/qa/d6-t03/all-093721.log) cubrió hasta los jardines y el aviso bancario. El último tramo se interrumpió al quedar fuera del radio de interacción del repartidor. Se redujo solo la tolerancia de llegada del ensayo de 0,65 a 0,30 m y se aisló ese caso con `node tests/mvp/games.cjs --audio --case=expiry --port=8079`. Ver [registro de la recogida](../../builds/mvp/qa/d6-t03/expiry-094320.log).
- Cada ejecución de D abrió un perfil limpio. El contexto figuraba activo al arrancar. Se comprobó señal después del primer clic sin forzar la reanudación. Se midió y escuchó la salida de la página en [fragmentos del recorrido](../../builds/mvp/qa/audio-M9f5ZZ/) y [de la recogida](../../builds/mvp/qa/audio-Kex5lX/) en PCM estéreo de 16 bits a 48 kHz. Sin interacción E ni grabación del micrófono o del sistema.
- [Inicio](../../builds/mvp/qa/web-games-audio-menu.png), navegación, confirmación y retroceso, estudio, calle, música ocasional, mercado y los tres tipos de encargo. Cuatro pisadas andando y siete corriendo en tramos de 1,8 s, sin otras al frenar. Junto a la fuente con el jugador quieto y sin música, el canal derecho superó al izquierdo en 2,19 dB RMS. Tras girar la cámara, el izquierdo superó al derecho en 2,70 dB. Al acercarse de unos 16,5 m a 6 m en planta, la diferencia estéreo RMS pasó de 0,00284 a 0,01127. Al rodearla hacia los jardines se apagó el agua. Aves de día y grillos al cruzar las 18:00.
- Una recogida de paquete y un éxito tras el diálogo de MIS-001. En MIS-003 se usó una partida QA con pan y leche para aislar la música de compra y el cierre. Una señal especial y una crítica al interrumpir la escritura, sin señal de recompensa ordinaria ni repetición tras G. Pico cero en menú, [pausa](../../builds/mvp/qa/web-games-audio-pause.png), teléfono y recorrido silenciado hasta la entrega con [ambos mensajes legibles](../../builds/mvp/qa/web-games-audio-readable.png). En la recogida urgente se comprobó un recordatorio de deuda y un solo efecto de fallo al caducar MIS-005 tras esperar los 365 s restantes, con la tarjeta de plazo agotado y sin música de encargo. El SHA-256 volvió a coincidir al terminar.

### Incidencias y reutilización

El primer Export encontró recursos Ogg pendientes al cerrar la ruta física acelerada. Se aislaron las comprobaciones del mezclador al inicio de Route y se evitó encolar pisadas durante los recorridos acelerados. La siguiente exportación detectó la ausencia de los Ogg en el paquete. Se añadieron explícitamente el controlador y los 24 archivos al preset Web MVP y se verifican durante Export. Las flechas de volumen aparecieron como glifos ausentes en Chrome. Se repitieron C y la exportación con «Izq. / Der.». En la plaza, el primer contraste entre canales de 1,24 hacia la derecha no alcanzó el umbral de 1,30 del ensayo. Se reforzaron el panorama y el nivel de la fuente y se volvió a exportar para medir la mezcla en la plaza, también durante los resultados y en silencio.

El primer medidor web escuchaba solo la conexión de muestras de Godot. Se corrigió para capturar también la salida de reproducción por flujo. La primera comparación de pasos incluía la salida del estudio. Se pasó a contar los incrementos de cada tramo exterior. Se reutilizan las evidencias funcionales de [D6-T01](#pruebas-de-d6-t01) para población, gráficos del barrio, persistencia, concurrencia, foco y puntero y la [referencia de D6-T02](#resultados-web), incluidas las tres pausas de la primera noche con 15. No se repite el rendimiento ni se atribuyen FPS al paquete nuevo.

**Pendientes.** Sin cambios en dependencias de la PoC. Se comprobó que su preset sigue idéntico. Quedan la validación obligatoria de la PoC en la candidata final de D6, QA independiente y aceptación del MVP integrado. Siguiente tarea solo con autorización del propietario.

## D6-T04 · Sensibilidad de cámara y pantalla completa

Candidata con los cambios locales sobre `f6eb488` en `codex/d6-acabado-prueba-integral`, 29/12/2026. La misma [vista de Configuración](../../scripts/mvp/settings.gd) se abre desde inicio y pausa. Arriba y Abajo seleccionan, Izq. y Der. ajustan, Intro alterna pantalla completa en su fila y Esc devuelve el foco a Configuración en el menú de origen. Cuando Chrome consume Esc para salir de pantalla completa, la vista sigue abierta y muestra el estado efectivo.

El volumen arranca al 80 % y mantiene los pasos de 10 y el silencio a 0 %. La sensibilidad de Nico y Diego aplica el mismo factor al giro horizontal y vertical. Va del 50 al 150 % en pasos de 25 y arranca al 100 % (`0,0025`). Ambos valores se comparten entre partidas durante la sesión de la aplicación. La pausa conserva el reloj y el control suspendidos durante los cambios de pantalla.

### Reproducción y evidencias

Windows 10.0.26300, Windows PowerShell 5.1.26100.10248, Godot 4.8 estable `6b1d9928d`, Compatibility, GTX 1650. Godot nativo en ventana de 1280 × 720 y monitor de 1920 × 1080. Node 22.15.0, Playwright 1.62.1, Chrome 159.0.8154.113 visible con perfil aislado y Web MVP sin hilos. Configurar `GODOT_PATH` y `PLAYWRIGHT_MODULE` como en D6-T03. Ejecutar en serie las suites de Chrome con el navegador en primer plano.

~~~powershell
.\tools\Mvp.ps1 Export
.\tools\Mvp.ps1 Run -Menu
.\tools\Mvp.ps1 Run -Pause
.\tools\Mvp.ps1 Web -Suite Menu -Captures
.\tools\Mvp.ps1 Web -Suite Pause -Captures
node tests/mvp/games.cjs --audio --case=mute --port=8079
~~~

- B · [Export](../../builds/mvp/qa/runs/20261229-101830-887-Export/summary.json) PASS. Importación, Rules, Storage, Route, paquete y avisos. PCK de 11.415.664 bytes, SHA-256 `015A629FC9802EC5E326E3D35F414235DB2EFA2DDB2A1FDA2E810C8F1B0B666E`.
- C · [Run -Menu](../../builds/mvp/qa/runs/20261229-101609-918-Run/summary.json) y [Run -Pause](../../builds/mvp/qa/runs/20261229-101915-172-Run/summary.json) PASS. Se comprobó el tamaño real de la ventana en ambos modos, el retorno a la opción original y la captura nativa al continuar tras haber suspendido el movimiento. Las [vistas de inicio](../../builds/mvp/qa/menu-settings-fullscreen.png) y [pausa](../../builds/mvp/qa/pause-settings.png) muestran las indicaciones y los valores.
- D · [Menu](../../builds/mvp/qa/runs/20261229-102037-960-Web/summary.json) PASS. Pantalla completa del lienzo con Intro, salida con Intro y con Esc enviado a la ventana de Chrome, etiqueta efectiva, foco restaurado, volumen compartido al entrar al estudio y reapertura real. Revisada la [vista en Chrome](../../builds/mvp/qa/web-games-menu-settings-fullscreen.png).
- D · [Pause](../../builds/mvp/qa/runs/20261229-102114-036-Web/summary.json) PASS. Pantalla completa con el puntero liberado, reloj y jugador detenidos, retorno del foco y captura al continuar sin movimiento involuntario. Con 48 × 24 px, Nico y Diego giraron 0,06 / 0,03 rad al 50 % y 0,18 / 0,09 rad al 150 % en horizontal / vertical. Comprobados límites de inclinación, zoom, recentrado y conservación al cambiar de partida durante la sesión. El recorrido de MIS-001 cubrió guardado manual y automático tras cerrar y reabrir Chrome, error de escritura y conflicto de renombrado entre pestañas. Revisada la [vista desde pausa](../../builds/mvp/qa/web-games-pause-settings.png).
- D · [Mute](../../builds/mvp/qa/d6-t04/mute-click.log) PASS con el mismo PCK. Pico cero a 0 % en inicio, pausa, teléfono y durante el recorrido hasta la entrega de MIS-003, incluida la señal de error de guardado y su reintento. Grabaciones de [Web Audio](../../builds/mvp/qa/audio-e5HAgS/) en PCM estéreo a 48 kHz.
- PoC · `tools/Export-Web.ps1` en [copia aislada](../../builds/mvp/poc-d6-t04-b8e55fb4-81b7-43d9-843b-e18123975b1d/poc-d6-t04-retry.log) por el cambio del script de cámara compartido. 41 comprobaciones de integración, ensayo de movimiento y paquete web superados. Salidas históricas conservadas. El preset de la PoC queda intacto.

La importación restringida falló al guardar la caché. Se ejecutó Godot con acceso al perfil y la caché. El primer Export completo detectó que el preset Web MVP omitía el script de Configuración. Se añadió a la selección explícita y se repitió Export. La comprobación de captura nativa se repitió con el foco solicitado antes del clic. En el [primer ensayo de silencio](../../builds/mvp/qa/d6-t04/mute.log), Chrome rechazó la captura por teclado tras la recarga de la partida de prueba. Se aisló la repetición al caso de silencio con foco explícito del lienzo y el clic habitual para continuar.

Se reutilizan la [mezcla de D6-T03](#pruebas-de-d6-t03), la [referencia de rendimiento de D6-T02](#resultados-web) y las comprobaciones de guardado de [D6-T01](#pruebas-de-d6-t01) fuera del recorrido de Pause. Se repite únicamente el caso de silencio de D6-T03 porque cambió el acceso al volumen. Las pruebas de A van incluidas en Export y Playwright cubre D sin interacción E.

**Pendientes.** QA independiente, validación de la PoC sobre la candidata final de D6 y aceptación del propietario sobre el MVP integrado.

## D6-T05 · Ayuda, controles y créditos

Candidata con los cambios locales de D6-T05 sobre `bf00070` en `codex/d6-acabado-prueba-integral`, 29/12/2026. El menú principal incluye «Ayuda y controles» y «Créditos». «Controles» abre la misma ayuda desde pausa. Las flechas verticales seleccionan, Intro abre y Esc devuelve el foco a la opción de origen. El contenido se desplaza con Arriba, Abajo, Re Pág y Av Pág. La ayuda se cotejó con las entradas del jugador, la cámara, la interacción y cada interfaz del MVP. Los créditos siguen [el inventario de licencias](../ASSET_LICENSES.md).

### Reproducción y evidencias

Windows 10.0.26300, Windows PowerShell 5.1.26100.10248, Godot 4.8 estable `6b1d9928d`, Compatibility y GTX 1650. Godot nativo y Google Chrome 159.0.8154.113 visible a 1280 × 720, con Node 22.15.0 y Playwright 1.62.1 en perfil aislado. Configurar `GODOT_PATH` y `PLAYWRIGHT_MODULE` según D6-T03. Ejecutar en serie con el puerto 8070 libre y Chrome en primer plano.

~~~powershell
.\tools\Mvp.ps1 Export
.\tools\Mvp.ps1 Run -Menu
.\tools\Mvp.ps1 Run -Pause
.\tools\Mvp.ps1 Web -Suite Menu -Captures
.\tools\Mvp.ps1 Web -Suite Pause -Captures
~~~

- B · [Export](../../builds/mvp/qa/runs/20261229-104600-245-Export/summary.json) PASS. Importación, Rules, Storage, Route, paquete sin hilos y avisos. `reference_view.gdc` figura en el PCK SHA-256 `3709CFAE1D246B383EE211F2D80DCCC437DD43C03160AF4CD204CE7B0052BDEA`. Los 11 archivos de avisos y licencias coinciden byte a byte con la exportación de D6-T04, incluidos los históricos de MakeHuman.
- C · [Run -Menu](../../builds/mvp/qa/runs/20261229-104551-049-Run/summary.json) PASS. Revisados el [inicio con siete opciones y aviso de tres líneas](../../builds/mvp/qa/menu-recovery-error-warning.png), el [aviso de recuperación pendiente](../../builds/mvp/qa/menu-pending-warning.png) y el [final de la ayuda](../../builds/mvp/qa/menu-help-end.png). Avisos y guía de teclado separados. Cámara fija, foco inicial, retorno desde las dos vistas y gestión de ranuras vacías verificados.
- C · [Run -Pause](../../builds/mvp/qa/runs/20261229-104001-791-Run/summary.json) PASS. La [ayuda en pausa](../../builds/mvp/qa/pause-controls.png) conserva el reloj, la posición y el puntero libre. Esc devuelve el foco a Controles. Continuar captura el puntero sin arrastrar la entrada de movimiento.
- D · [Menu](../../builds/mvp/qa/runs/20261229-104755-814-Web/summary.json) PASS con el PCK definitivo. Textos, desplazamiento hasta el final, cámara fija y foco de vuelta en ambos accesos, con y sin partida. Revisados [ayuda](../../builds/mvp/qa/web-games-menu-help-end.png), [créditos](../../builds/mvp/qa/web-games-menu-new-credits.png), [fallo con copia recuperable](../../builds/mvp/qa/web-games-menu-recovery-error-warning.png), [recuperación pendiente](../../builds/mvp/qa/web-games-menu-pending-warning.png) y [aviso de sesión sin almacenamiento](../../builds/mvp/qa/web-games-menu-session-only-warning.png). El texto normal de la vista alcanza 15,6:1 sobre el fondo y las indicaciones 9,9:1. Verificados gestión de ranuras vacías, Configuración, captura del puntero, foco y continuación tras reabrir Chrome.
- D · [Pause](../../builds/mvp/qa/runs/20261229-104056-884-Web/summary.json) PASS con el PCK de [la primera exportación](../../builds/mvp/qa/runs/20261229-103747-334-Export/summary.json). [Controles en Chrome](../../builds/mvp/qa/web-games-pause-controls.png), desplazamiento, foco del lienzo, pausa congelada y reanudación por clic con la tecla de avance todavía pulsada. MIS-001 completada con guardados manual y automático tras cerrar y reabrir Chrome, fallo de escritura y rechazo de guardado obsoleto tras renombrar en otra pestaña. Estas pruebas de pausa se reutilizan tras el ajuste de posición del aviso y del pie del menú principal.

La importación restringida falló al guardar la caché. Se ejecutó Godot con acceso al perfil y la caché. La [primera suite Menu en Chrome](../../builds/mvp/qa/runs/20261229-104009-811-Web/summary.json) pasó las comprobaciones funcionales, pero su captura mostró un solapamiento entre el aviso de recuperación interrumpida y la guía de teclado. El aviso pasó a situarse debajo de la última opción visible. La [comprobación nativa intermedia](../../builds/mvp/qa/runs/20261229-104452-759-Run/summary.json) detectó que faltaba separación con siete opciones y el aviso de error junto al de la copia de seguridad. Se amplió el espacio y se repitieron Menu y Export para verificar el diseño y el paquete corregidos.

Se reutilizan la [mezcla y el silencio de D6-T03 y D6-T04](#d6-t04--sensibilidad-de-cámara-y-pantalla-completa), la [referencia de rendimiento de D6-T02](#resultados-web) y las pruebas web de [D6-T01](#pruebas-de-d6-t01) fuera del recorrido de Pause. Export cubre A y la automatización cubre D sin intervención E. El diff se limita al MVP y el preset histórico de la PoC coincide con el de la base.

**Pendientes.** QA independiente, validación obligatoria de la PoC sobre la candidata final de D6 y aceptación del propietario sobre el MVP integrado.

## D6-T06 · Pantalla de carga e indicador de salud

Candidata con los cambios locales de D6-T06 sobre `9255b4e` en `codex/d6-acabado-prueba-integral`, 29/12/2026. La exportación web muestra la plaza de Barrio Brisa durante el arranque. La barra usa el progreso comunicado por Godot y la pantalla se retira al completar el arranque del motor. El HUD sitúa «Salud 100 %» junto a «T · Teléfono» y comparte su visibilidad.

La [imagen de carga](../../tools/mvp-web/barrio-brisa.png) procede de la plaza renderizada en Godot durante `Run -Hud`. Se aplican las atribuciones del [inventario de recursos del barrio](../ASSET_LICENSES.md). La exportación sirve la imagen junto al HTML para que esté disponible antes de cargar el paquete del juego.

### Reproducción y evidencias

Windows 10.0.26300, Windows PowerShell 5.1.26100.10248, Godot 4.8 estable `6b1d9928d`, Compatibility y GTX 1650. Godot nativo y Google Chrome 159.0.8154.113 visible a 1280 × 720 con Node 22.15.0 y Playwright 1.62.1. Configurar `GODOT_PATH` y `PLAYWRIGHT_MODULE` según D6-T03. Usar el puerto 8070 libre.

~~~powershell
.\tools\Mvp.ps1 Export
.\tools\Mvp.ps1 Run -Hud
.\tools\Mvp.ps1 Web -Suite Startup -Captures
~~~

- B · [Export](../../builds/mvp/qa/runs/20261229-145900-496-Export/summary.json) PASS. Importación, Rules, Storage, Route y exportación web sin hilos. PCK SHA-256 `BC7D99D7767A0490396AFB21D233975A5F20ECB107ADFB0E7FB099084D1479AD`. Los 11 archivos de avisos y licencias coinciden byte a byte con D6-T05, incluidos los históricos de MakeHuman.
- C · [Run -Hud](../../builds/mvp/qa/runs/20261229-145446-420-Run/summary.json) PASS. Revisadas [la plaza de día](../../builds/mvp/qa/hud-dia.png) y [de noche](../../builds/mvp/qa/hud-noche.png) con el objetivo de cuatro destinos y el aviso de mochila llena. La prueba comprueba el 100 % en el perfil y la ocultación en menú, fundido de puerta, pausa, teléfono, mapa e inventario. Se repitió para corregir la preparación y el cierre del ensayo, y para retirar una farola que tapaba el primer plano de la imagen de carga.
- D · [Startup](../../builds/mvp/qa/runs/20261229-150103-417-Web/summary.json) PASS con el PCK definitivo. En Chrome visible y con caché fría, revisadas [la imagen y la barra durante la descarga](../../builds/mvp/qa/web-startup-loading.png) y [la transición al menú 3D de cámara fija](../../builds/mvp/qa/web-startup-menu.png). Intro abre Nueva partida desde el foco inicial del lienzo. El ensayo limita el caudal de Chrome para capturar el avance y comprueba el aviso en español al simular un 503 en el WASM.

La [primera ejecución en Chrome](../../builds/mvp/qa/runs/20261229-145722-699-Web/summary.json) confirmó el arranque y el foco. La descarga de WASM interrumpida mostró que la promesa de arranque de Godot no propaga ese fallo. El HTML pasó a observar la descarga del motor para cerrar el indicador y mostrar el aviso en español. Se repitieron Export y Startup por este cambio.

Se reutilizan las evidencias de [D6-T05](#d6-t05--ayuda-controles-y-créditos) para ayuda, créditos, retorno de foco, captura del puntero, persistencia real y concurrencia. Export cubre A y el preset histórico de la PoC coincide con el de la base.

**Pendientes.** QA independiente, validación obligatoria de la PoC sobre la candidata final de D6 y aceptación del propietario sobre el MVP integrado.

## D6-T07 · Verificación técnica de la candidata final

Rama `codex/d6-acabado-prueba-integral`, commit `ab07e716b270feef644a7c17c0b627a7d623852c`. Árbol de trabajo limpio al comenzar. Se extrajo `git archive --format=tar ab07e71` por separado en `builds/d6-t07-ab07e71/mvp` y `builds/d6-t07-ab07e71/poc`. El resumen del MVP indica `unversioned`. El [archivo de entrada](../../builds/d6-t07-ab07e71/candidate.tar) lleva el commit en su cabecera PAX y tiene SHA-256 `E0397A3DEB0CB437B39AA7F3F02E19C819687705A99CF53C71F722BF9359577D`.

Windows 10.0.26300, Windows PowerShell 5.1.26100.10248, Intel Core i5-13600K, 31,75 GiB de RAM y NVIDIA GeForce GTX 1650 mediante ANGLE D3D11 y WebGL 2. Godot 4.8 estable `6b1d9928d`, Compatibility, exportación sin hilos. Google Chrome 159.0.8154.113 visible, área y búfer de 1280 × 720, escala de píxel 1, Node 22.15.0 y Playwright 1.62.1. `GODOT_PATH` y `PLAYWRIGHT_MODULE` según D6-T03.

### Integración y exportaciones

- **B · MVP.** En la copia `mvp`, `powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\tools\Mvp.ps1 Export` completó importación, Rules, Storage, Route y exportación con avisos. El [PCK histórico](../../builds/mvp/web/index.pck) coincide con D6-T06 (`BC7D99D7767A0490396AFB21D233975A5F20ECB107ADFB0E7FB099084D1479AD`). Su resumen indica `9255b4e + local changes` y carece de inventario de las entradas. El [nuevo Export](../../builds/d6-t07-ab07e71/mvp/builds/mvp/qa/runs/20261229-150723-188-Export/summary.json) identifica la exportación de D6-T07 con PCK SHA-256 `51CA41099438DFCA9361CCF7656ECE9631724D9E0A967A5514FF3E5846888360`. Ambos contienen el mismo listado de recursos y coinciden byte a byte en el HTML, imagen de carga, JS y WASM. Los avisos y licencias coinciden salvo los finales de línea de `makehuman/procedencia.json`.
- **PoC.** En la copia `poc`, `powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\tools\Export-Web.ps1` completó Validate y exportación. [Integración](../../builds/d6-t07-ab07e71/poc/builds/qa/integration.log) con 41 comprobaciones y cero fallos, [movimiento](../../builds/d6-t07-ab07e71/poc/builds/qa/motion.log) con cero fallos y [exportación](../../builds/d6-t07-ab07e71/poc-export-retry.log) con avisos. PCK PoC SHA-256 `D349781991F223FEC6077BC9CD9613844613584D946E6E1A32B8D73A977B3740`. Se verificó que los PCK históricos del MVP y la PoC conservaron sus huellas. Los primeros intentos restringidos de importación registraron `Safe save failed`. Las exportaciones válidas se ejecutaron con acceso al perfil y la caché de Godot. Validación de la PoC en headless y exportación, según el alcance de D6-T07.
- **C · Evidencia reutilizada.** [Run -Hud de D6-T06](#reproducción-y-evidencias) para presentación y ocultación del HUD, con las vistas [diurna](../../builds/mvp/qa/hud-dia.png) y [nocturna](../../builds/mvp/qa/hud-noche.png). El cambio final de D6-T06 entre esa prueba y Export se limitó al manejo de fallo de descarga en el HTML. La legibilidad en la exportación se revisa en Chrome.

### Chrome visible y cotejo con 07I

Desde `builds/d6-t07-ab07e71`, ejecutar en serie. Cada prueba de recorrido crea un perfil persistente aislado. `web.ps1` levanta `Mvp.ps1 Serve` sobre el nuevo PCK y mantiene el mismo origen entre pestañas y reaperturas.

~~~powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\web.ps1 Startup
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\web.ps1 Journey nico
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\web.ps1 Journey diego
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\web.ps1 Signs
~~~

- **D · Arranque.** [Startup](../../builds/d6-t07-ab07e71/startup.log) PASS. Caché fría, imagen y avance de barra, menú 3D de cámara fija, primer foco del lienzo e Intro para abrir el selector. Ante un 503 simulado del WASM, aviso legible en español. Se repitió porque cambió la procedencia del PCK y es la primera transición del recorrido.
- **D · Nico.** [Recorrido](../../builds/d6-t07-ab07e71/nico.log) desde partida nueva hasta MIS-003, con automático a las 10:00, 68 urbanitos, 45 XP y mochila vacía. En la misma partida se ofrecieron MIS-004, MIS-005 y MIS-006. Se completó el correo a la vecina y, tras la espera, al buzón del estanque. Se conservó el manual anterior a la segunda entrega. Tras volver al menú y reabrir Chrome, Continuar recuperó a Nico en el estudio a las 11:10 con 92 urbanitos, 55 XP y dos entregas. La carga manual recuperó las 10:13, 76 urbanitos, 50 XP y una entrega. Identidad, huecos, fecha, espera y avisos comprobados. Se rechazó el intento de guardar desde la pestaña con el estado del fin del tutorial. Se verificaron captura, liberación del puntero, foco y vuelta al juego con teclado y ratón.
- **Incidencia del ensayo de Nico.** Tras pasar la recuperación de ambos puntos, una comprobación heredada comparó el guardado final con la copia del final del tutorial. Se movió esa comprobación al final del tutorial en el [adaptador de Playwright](../../builds/d6-t07-ab07e71/integrated.cjs). La traza conserva las comprobaciones válidas del recorrido y la aserción posterior. [Signs](../../builds/d6-t07-ab07e71/signs.log) volvió a cargar ambos puntos reales de Nico con el mismo perfil y confirmó sus valores y su identidad, sin repetir el tutorial ni los repartos.
- **D · Diego.** [Recorrido](../../builds/d6-t07-ab07e71/diego.log) PASS. Partida independiente con MIS-001–003 y el mismo resultado del tutorial. Confirmadas las tres ofertas, primer correo a la ventanilla y segundo al buzón de Los Olmos, con los cobros previstos y un punto automático por entrega. El manual preservó la primera. Tras volver al menú y reabrir Chrome, Continuar recuperó a Diego en el estudio a las 11:08 con 88 urbanitos y 55 XP. El manual recuperó las 10:15, 76 urbanitos y 50 XP. Comprobados conflicto entre pestañas, foco, captura y liberación del puntero. Los dos recorridos cubrieron los cuatro destinos de MIS-004.
- **07I · Lectura.** Se distinguen Urban Life, Rivermont y Barrio Brisa en el [menú](../../builds/d6-t07-ab07e71/mvp/builds/mvp/qa/web-startup-menu.png) y la [carga](../../builds/d6-t07-ab07e71/mvp/builds/mvp/qa/web-startup-loading.png), con fondos y composición diferentes. A 1280 × 720 se leen «Nº 12», Mercado Brisa, Café Rivermont, Floristería, el HUD y las indicaciones del [mapa](../../builds/d6-t07-ab07e71/mvp/builds/mvp/qa/d6-t07-nico-mapa.png) y las ofertas. El marcador del comerciante deja libre el rótulo interior en el [mostrador](../../builds/d6-t07-ab07e71/mvp/builds/mvp/qa/d6-t07-nico-merchant.png). La evidencia de contraste de [D6-T05](#d6-t05--ayuda-controles-y-créditos) sigue aplicando a la ayuda y los créditos.
- **07I · Señales.** Se añadió una inspección dirigida porque [la vista nocturna de D6-T01](../../builds/mvp/qa/web-games-district-br-e-noche.png) tenía parte de la señal tapada por el personaje. En la candidata se leen el aviso [Puente en obras](../../builds/d6-t07-ab07e71/mvp/builds/mvp/qa/d6-t07-07i-puente.png) en BR-E desde un lateral, la marca [Correo](../../builds/d6-t07-ab07e71/mvp/builds/mvp/qa/d6-t07-07i-buzon.png) y el nombre y horario de la [ventanilla](../../builds/d6-t07-ab07e71/mvp/builds/mvp/qa/d6-t07-07i-banco.png).
- **07I · Cobertura pendiente.** Las calles del plano carecen de etiquetas. En el recorrido revisado no se acreditan placas con sus nombres ni un sistema de señales direccionales. El menú acredita el nombre tipográfico y existe [un icono urbano](../../assets/ui/icon.svg). Falta evidencia del logotipo que los compone juntos, de una revisión exhaustiva de logotipos comerciales y señales y del cotejo directo de todas las maquetas UX-01 a UX-11. La imagen de carga se acredita al arrancar el motor. La preparación de una partida desde el menú carece de evidencia de esa imagen.

Playwright cubrió la interacción de D sin intervención E.

Se reutilizan [D2-T02/T03](#d2-t02--guardado-y-recuperación-v2--24-de-diciembre-de-2026) y [D2-T07](#d2-t07--gestión-de-las-tres-ranuras--26-de-diciembre-de-2026) para recuperación, migración y aislamiento de ranuras. [D3-T02 y D3-T03](#d3-t02--inventario-y-mostrador) cubren fondos y huecos insuficientes, protección y devolución exterior de la caja. [D4-T01 a D4-T04](#d4-t01--ventanilla-crédito-y-guardado) cubren crédito, calendario, caducidad de MIS-003 y horario. [D5-T02 a D5-T04](#d5-t02--correo-del-barrio) cubren variantes de correo nocturno, flujo completo de MIS-005, caducidad, pedido parcial de MIS-006 y umbrales de XP. Las reglas específicas de los trabajos repetibles y sus ensayos no cambiaron desde D5. En la candidata se comprueban las transiciones nuevas desde la partida creada, el desbloqueo efectivo de las tres ofertas y la repetición sin modificar datos de partida. [D5-T05/T06](#d5-t05--mapa-y-minimapa), [D6-T01](#pruebas-de-d6-t01) y [D6-T03 a D6-T05](#d6-t03--audio-del-mvp-de-barrio-brisa) aportan cobertura del teléfono y el mapa, población, audio, controles y configuración.

### Rendimiento en Chrome

[D6-T02](#resultados-web) es la referencia comparativa. Se repiten sus seis casos porque D6-T03 añadió audio en ejecución durante el circuito y D6-T06 modificó el HUD visible. El comando de D6-T07 conserva `node tests/mvp/games.cjs --population-performance --port=8078` en la copia del MVP.

~~~powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\web.ps1 Performance
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\web.ps1 Performance -Sample 15-night
~~~

Mismo circuito exterior de la plaza a las terrazas y vuelta, con calentamiento separado, 120 s de `frame_post_draw` y mínimo de 375 m. Nico, población de 10, 15 o 20 decorativos, comienzo a las 10:00 o 22:00 según la fase y HUD de FPS oculto. Teclado automatizado y giros relativos de prueba bajo captura real de Chrome. Sin grabación ni capturas durante las muestras.

La [tanda principal](../../builds/d6-t07-ab07e71/performance.log) completó los seis casos sin invalidaciones por foco, visibilidad, puntero, contexto gráfico o cambio de fase. Las [series de fotogramas](../../builds/d6-t07-ab07e71/mvp/builds/mvp/qa/performance-population-Go97Lp/) conservan los intervalos y la distancia recorrida.

| Decorativos | Fase | Duración (s) | Distancia (m) | FPS medios | P95 (ms) | P99 (ms) | Máximo (ms) | Intervalos > 33,33 ms | Pausas > 100 ms |
|---:|:---|---:|---:|---:|---:|---:|---:|---:|---:|
| 10 | Día | 120,00 | 414,57 | 60,00 | 17,4 | 18,2 | 26,9 | 0 | 0 |
| 10 | Noche | 120,00 | 413,67 | 60,00 | 17,5 | 18,4 | 31,4 | 0 | 0 |
| 15 | Día | 120,00 | 414,20 | 60,00 | 17,5 | 18,3 | 27,1 | 0 | 0 |
| 15 | Noche | 120,00 | 414,57 | 56,93 | 18,7 | 19,6 | 28,5 | 0 | 0 |
| 20 | Día | 120,01 | 412,62 | 56,94 | 18,7 | 19,8 | 27,7 | 0 | 0 |
| 20 | Noche | 120,01 | 412,92 | 56,89 | 18,7 | 20,0 | 31,8 | 0 | 0 |
| 15 | Noche, repetición | 120,00 | 413,97 | 58,74 | 18,3 | 19,2 | 474,0 | 6 | 1 |

Las tres últimas muestras de la tanda principal quedaron por debajo del objetivo de 60 FPS. Los seis casos de esa tanda mantuvieron los intervalos por debajo del umbral de 33,33 ms. La cadencia de 15 de noche fue de 56,85 a 57,00 FPS en segmentos de 20 s. Se repitió ese caso con un perfil nuevo porque corresponde a la densidad habitual y la repetición previa de D6-T02 rondó los 60 FPS. El alcance cuantitativo de este ensayo es exterior. Las puertas y transiciones interiores se observaron durante el recorrido funcional.

**Incidencia de rendimiento.** La [repetición nocturna con 15](../../builds/d6-t07-ab07e71/performance-15-night-repeat.log) registró 474 ms entre dos fotogramas de Godot a los 35,19 s y 153,31 m acumulados, en exterior y con captura, foco y contexto gráfico conservados. El intervalo supone un corte de casi medio segundo en la cadencia del juego. En ambas tandas se completó el circuito. La pausa es del mismo orden que las de la primera pasada nocturna de D6-T02. Su causa y frecuencia quedan abiertas. [Serie de la repetición](../../builds/d6-t07-ab07e71/mvp/builds/mvp/qa/performance-population-0Gv9XM/15-night.json).

### Entrega a QA independiente

Candidata `ab07e71` en `codex/d6-acabado-prueba-integral`. Usar el [paquete local](../../builds/d6-t07-ab07e71/mvp/builds/mvp/web/index.html) con el SHA-256 indicado en Export. Desde la copia `mvp`, `powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\tools\Mvp.ps1 Serve -Port 8070` sirve el paquete existente. QA puede reutilizar la exportación, la validación aislada de la PoC, las capturas nativas y las series web de la candidata, y comprobar en su conversación el arranque y recorrido crítico con automatización independiente.

**Pendientes.** Criterios de 07I detallados arriba, pausa intermitente con 15 de noche, revisión independiente y prueba integrada del propietario. La facilidad de orientarse sin instrucciones externas, la calibración de plazos y recompensas y las preferencias de control quedan para esa prueba de juego. La aceptación funcional corresponde al propietario tras la revisión integrada. El único cambio local rastreado de esta tarea es este seguimiento. Al cierre se volvieron a comprobar los SHA-256 de los dos paquetes probados y de los dos PCK históricos.

## D6-T08 · Presentación de 07I

Cambios locales sobre la base autorizada `ab07e71` en `codex/d6-acabado-prueba-integral`. Copia aislada sin metadatos Git, extraída del [archivo de entrada de D6-T07](../../builds/d6-t07-ab07e71/candidate.tar) y actualizada con los archivos de T08.

- **Marca y preparación.** El [menú](../../scripts/mvp/selector.gd) compone el símbolo urbano con «Urban Life» y mantiene «Rivermont / Barrio Brisa» sobre la cámara fija. Tras confirmar una partida nueva, la [entrada al estudio](../../scripts/mvp/main.gd) presenta la imagen de Barrio Brisa y el indicador indeterminado durante la preparación. El dibujo precede al trabajo y la vista se retira al entrar al estudio o al devolver el control a las ranuras si la elegida entra en conflicto. Arranque web y fundidos de puertas conservan sus recorridos.
- **Orientación física.** Seis paneles en farolas existentes, con letras claras sobre esmalte oscuro y gálibo peatonal superior a 2,4 m. Se cotejaron [trazado y destinos](../../scripts/mvp/brisa_navigation.gd), [anclajes](../../scripts/mvp/brisa_routes.gd), textos de MIS-004 y MIS-005 y las zonas de 07B. Las flechas señalan mercado, ventanilla, plaza, carga, buzones, soportales, terrazas, bulevar y muelles. [Fuente Blender y procedencia](../ASSET_LICENSES.md#d6-t08--identidad-y-orientación-de-barrio-brisa).
- **Nomenclatura.** El propietario aprobó «Paseo de Brisa» para el tramo comercial, «Calle de los Olmos» para el eje residencial al sur del cruce de Los Olmos, «Avenida de las Terrazas» para el eje oeste y «Bulevar de los Muelles» para el eje sureste. Las cuatro placas se modelaron en Blender y se integraron mediante el GLB de orientación. Cada una se monta sobre el panel direccional de la farola elegida, con el mismo esmalte, rotulación y sistema de colisión.
- **Fachadas.** Mercado Brisa, Café Rivermont y Floristería tienen rótulos tipográficos propios, con colores y toldos que los distinguen. Cotejados con [Street Showcase](../../art_lab/street_showcase/blender/build.py), el [paseo de D1](../../tools/build_brisa_d1.py) y las capturas de D6-T07. Se conserva el arte. Queda por contrastar si el propietario prevé variantes gráficas adicionales para las marcas comerciales.

### Cotejo de UX con las revisiones vigentes

Se usaron las descripciones del [GDD](Urban_Life_Game_GDD_MVP.md#ux-01--hud-de-exploración-validado-para-el-diseño-del-mvp) y las capturas reproducibles de la implementación. Las maquetas originales y las imágenes de referencia privadas no están en la copia disponible. Queda pendiente su cotejo visual directo.

| Referencia | Criterios observados y decisiones |
|---|---|
| UX-01 | Tarjetas de exploración en las esquinas, centro libre y minimapa circular. Objetivo largo y contraste nocturno en [D6-T06](#d6-t06--pantalla-de-carga-e-indicador-de-salud). |
| UX-02 | Oferta sobre la escena, encuadre conservado, reloj y saldo a la derecha, datos del encargo y acción de teclado abajo. [Oferta de D6-T07](../../builds/d6-t07-ab07e71/mvp/builds/mvp/qa/d6-t07-nico-pedido-oferta.png). |
| UX-03 | Teléfono a la derecha con cuatro aplicaciones y escena visible. [Portada](../../builds/mvp/qa/web-games-phone-inicio.png) y [recorrido de D5-T06](#d5-t06--teléfono). |
| UX-04 | Mapa con lugares a la izquierda, norte fijo, ruta y destino del encargo. [Mapa de D6-T07](../../builds/d6-t07-ab07e71/mvp/builds/mvp/qa/d6-t07-nico-mapa.png) y [D5-T05](#d5-t05--mapa-y-minimapa). |
| UX-05C | Huecos individuales, candado y acciones contextuales. Se sustituyó «CR», unidad histórica descartada por GDD-046, por «urbanito» o «urbanitos» en la [mochila](../../builds/d6-t08/mvp/builds/qa/stock-protected.png). |
| UX-06 | Catálogo y detalle de compra separados, horario, cantidades y confirmación. Se corrigió la misma unidad histórica en [precios y saldo](../../builds/d6-t08/mvp/builds/qa/stock-review.png) y en el [recibo](../../builds/d6-t08/mvp/builds/qa/stock-receipt.png). |
| UX-07 | Menú 3D de cámara fija, marca compuesta, foco por teclado y carga diferenciada. La entrada conjunta «Cargar y gestionar partidas» también da acceso a las ranuras vacías. La regla textual de ocultar la carga cuando no hay partidas se deja para una decisión de navegación. |
| UX-08B | Selector y miniaturas de los modelos jugables, edición de nombre y confirmación previa a la entrada. [D2-T06](#d2-t06--selector-3d-y-miniaturas--26-de-diciembre-de-2026). |
| UX-09 | Tres ranuras, ficha y distinción del punto manual y automático. Evidencia de reapertura y concurrencia reutilizada de [D6-T07](#d6-t07--verificación-técnica-de-la-candidata-final). |
| UX-10 | Pausa sobre la cámara de juego, estado actual y guardado, configuración y vuelta por teclado. [D6-T04](#d6-t04--sensibilidad-de-cámara-y-pantalla-completa) y [D6-T05](#d6-t05--ayuda-controles-y-créditos). La incidencia de pausa nocturna queda fuera de T08. |
| UX-11 | Tarjeta de resultado con icono y texto, aviso especial del tutorial y aviso crítico persistente. [Recompensa](../../builds/mvp/qa/reward.png) y [evidencias de D6-T07](#d6-t07--verificación-técnica-de-la-candidata-final). |

### Pruebas de D6-T08

Windows 10.0.26300, Windows PowerShell 5.1, Godot 4.8 estable `6b1d9928d`, Compatibility, NVIDIA GeForce GTX 1650 y Blender 4.5.9 LTS. Para Chrome, usar `PLAYWRIGHT_MODULE` y `GODOT_PATH` de D6-T03. Las capturas son de 1280 × 720.

- **A y B · MVP.** `powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/Mvp.ps1 Export` desde la copia de T08. [Resumen PASS](../../builds/d6-t08/mvp/builds/mvp/qa/runs/20261229-163154-565-Export/summary.json) con importación, Rules, Storage, Route, paquete sin hilos y avisos. Route verifica los pasos y fundidos de puertas y los itinerarios con las nuevas colisiones aéreas. Rules y Storage forman parte de Export. Se reutiliza [D6-T07](#d6-t07--verificación-técnica-de-la-candidata-final) para el resto de lógica, persistencia real, conflictos y reanudación. Los primeros intentos restringidos fallaron por `Safe save failed`. El primer ensayo con acceso a caché superó Route y detectó recursos ausentes del paquete. Se repitió Export después de declarar los recursos en el preset MVP y reubicar dos señales. PCK SHA-256 `C6EC221C2AB686E193018E42FC99B3F3C466D97E0A9502DDA876AAA8ED3EF6F2`.
- **C · Godot nativo.** [Ensayos](../../builds/d6-t08/native.ps1) con importación, [contraste y preparación](../../builds/d6-t08/presentation-native.log), [inventario y mostrador](../../builds/d6-t08/stock-native.log) y [selector](../../builds/d6-t08/selector-native.log). Se corrigieron dos montajes ocultos por árboles. El [paseo](../../builds/d6-t08/mvp/builds/qa/t08-mercado-dia.png), el [cruce central](../../builds/d6-t08/mvp/builds/qa/t08-cruce-central-noche.png), [Los Olmos](../../builds/d6-t08/mvp/builds/qa/t08-olmos-noche.png), el [cruce sur](../../builds/d6-t08/mvp/builds/qa/t08-cruce-sur-noche.png), [las Terrazas](../../builds/d6-t08/mvp/builds/qa/t08-terrazas-dia.png) y [los muelles](../../builds/d6-t08/mvp/builds/qa/t08-muelles-noche.png) se inspeccionaron a las 10:00 y 22:00. El ensayo local de comercio necesitó el tercer parámetro vigente de `update_route` para llegar al catálogo.
- **D · Chrome visible.** `powershell.exe -NoProfile -ExecutionPolicy Bypass -File builds/d6-t08/web.ps1` desde la raíz. Node 22.15.0, Playwright 1.62.1 y Chrome 159.0.8154.113 a 1280 × 720, puerto 8078, PCK de Export. [Arranque PASS](../../builds/d6-t08/startup-web.log) con caché fría, [carga inicial](../../builds/d6-t08/mvp/builds/mvp/qa/web-startup-loading.png), progreso y aviso de fallo en español. [Presentación PASS](../../builds/d6-t08/presentation-web.log) con [menú y logotipo](../../builds/d6-t08/mvp/builds/mvp/qa/t08-web-menu.png), [preparación animada](../../builds/d6-t08/mvp/builds/mvp/qa/t08-web-preparacion.png), selección por teclado, entrada con [Nico](../../builds/d6-t08/mvp/builds/mvp/qa/t08-web-nico-estudio.png) y [Diego](../../builds/d6-t08/mvp/builds/mvp/qa/t08-web-diego-estudio.png), persistencia del primer punto, captura y recuperación del puntero tras cambiar de pestaña. Con Nico se comprobó también el fundido al salir y la lectura del primer panel en el [paseo](../../builds/d6-t08/mvp/builds/mvp/qa/t08-web-paseo.png). El ensayo retuvo la devolución de Web Locks para capturar el indicador mientras el guardado seguía pendiente. Diego completó la transición ordinaria. Prueba E omitida por cobertura de Playwright.
- **PoC.** `powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/Export-Web.ps1` en la copia `builds/d6-t08/poc` de la candidata, por el preset compartido y el escaneo de recursos del editor. [Integración](../../builds/d6-t08/poc/builds/qa/integration.log) con 41 comprobaciones, [movimiento](../../builds/d6-t08/poc/builds/qa/motion.log) con cero fallos y [exportación](../../builds/d6-t08/poc-export.log) superada. El inventario de recursos que lista el exportador coincide con el de la PoC de D6-T07. PCK PoC SHA-256 `DE5CE131C169DE48562A8BDC749FBB29AE56E0B665DDAE4496BA3273FED8DF40`. Los PCK históricos del MVP y la PoC conservan sus huellas de D6-T07.

### Lectura de las cuatro placas aprobadas

Cambios locales de D6-T08 con el [GLB de orientación](../../assets/environment/brisa_signs.glb) regenerado mediante Blender 4.5.9 LTS e importado en Godot 4.8 estable, Compatibility y GTX 1650. La [prueba nativa](../../builds/d6-t08-placas/tests/mvp/placas.gd) usa el ciclo de iluminación del juego y una cámara a 1,65 m de altura, con capturas a 1280 × 720. La inspección confirma que se lee cada nombre completo a las 10:00 y a las 22:00. En el Paseo se repitieron únicamente sus dos tomas desde una posición de paso con visibilidad tras detectar que un árbol ocultaba la placa desde el primer punto.

| Placa | 10:00 | 22:00 |
|---|---|---|
| Paseo de Brisa | [Día](../../builds/d6-t08-placas/builds/qa/placas-paseo-dia.png) | [Noche](../../builds/d6-t08-placas/builds/qa/placas-paseo-noche.png) |
| Calle de los Olmos | [Día](../../builds/d6-t08-placas/builds/qa/placas-olmos-dia.png) | [Noche](../../builds/d6-t08-placas/builds/qa/placas-olmos-noche.png) |
| Avenida de las Terrazas | [Día](../../builds/d6-t08-placas/builds/qa/placas-terrazas-dia.png) | [Noche](../../builds/d6-t08-placas/builds/qa/placas-terrazas-noche.png) |
| Bulevar de los Muelles | [Día](../../builds/d6-t08-placas/builds/qa/placas-muelles-dia.png) | [Noche](../../builds/d6-t08-placas/builds/qa/placas-muelles-noche.png) |

Para reproducir, importar la copia aislada `builds/d6-t08-placas` y ejecutar Godot con `--path builds/d6-t08-placas --fixed-fps 60 --quit-after 900 --script res://tests/mvp/placas.gd`. [Comparativa de lectura](../../builds/d6-t08-placas/builds/qa/lectura.png), [registro nativo](../../builds/d6-t08-placas/native.log) y [repetición del Paseo](../../builds/d6-t08-placas/paseo-native.log).

- **A y B · MVP.** `powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/Mvp.ps1 Export` desde la copia aislada. Importación, Rules, Storage, Route, paquete web y avisos superados. Se repitió la exportación tras incorporar a la copia aislada los avisos de licencia de `art/licenses`. [Resumen PASS](../../builds/d6-t08-placas/builds/mvp/qa/runs/20261229-165057-519-Export/summary.json).
- **D · Chrome.** En Chrome 159.0.8154.113 a 1280 × 720, con la exportación validada, se lee «Paseo de Brisa» completo a las 10:00 y a las 22:04. El primer encuadre tenía parte del nombre detrás del árbol. Para las nuevas capturas, Nico se acercó por el paseo hasta aproximadamente `x=18,8`, `z=9,4` y orientó la cámara de juego hacia la farola. La primera recarga nocturna agotó la espera porque el tutorial todavía fijaba la hora en las 10:00. Se repitió solo la toma nocturna con una partida de prueba que tenía el tutorial completado y arrancaba a las 22:00. [Día, 10:00](../../builds/d6-t08-placas/builds/mvp/qa/placas-web-paseo-dia.png), [noche, 22:04](../../builds/d6-t08-placas/builds/mvp/qa/placas-web-paseo-noche.png), [ensayo](../../builds/d6-t08-placas/placas-web.cjs) y [registro nocturno PASS](../../builds/d6-t08-placas/placas-web-noche.log).
- **PoC.** Para la adición de placas se reutiliza la evidencia anterior de T08. El GLB y su montaje son exclusivos del MVP. La validación de la candidata final de la PoC corresponde al cierre de D6.

### Lectura en Chrome de Los Olmos, las Terrazas y los Muelles

Se reutilizó el paquete web validado de D6-T08. Con Nico se recorrió el distrito desde el estudio en Chrome 159.0.8154.113 a 1280 × 720, con partidas aisladas iniciadas a las 10:00 y a las 22:00. Se revisaron las seis capturas y se leen completos los tres nombres desde la cámara de juego. El ensayo terminó sin errores de consola. [Ensayo](../../builds/d6-t08-placas/placas-distrito-web.cjs) y [registro PASS](../../builds/d6-t08-placas/placas-distrito-web.log).

| Placa | Día | Noche |
|---|---|---|
| Calle de los Olmos | [10:23](../../builds/d6-t08-placas/builds/mvp/qa/placas-web-olmos-dia.png) | [22:23](../../builds/d6-t08-placas/builds/mvp/qa/placas-web-olmos-noche.png) |
| Avenida de las Terrazas | [10:57](../../builds/d6-t08-placas/builds/mvp/qa/placas-web-terrazas-dia.png) | [22:56](../../builds/d6-t08-placas/builds/mvp/qa/placas-web-terrazas-noche.png) |
| Bulevar de los Muelles | [10:36](../../builds/d6-t08-placas/builds/mvp/qa/placas-web-muelles-dia.png) | [22:35](../../builds/d6-t08-placas/builds/mvp/qa/placas-web-muelles-noche.png) |

### Cierre de D6-T08 y traspaso a QA

**D6-T08 cerrada por DEV.** La candidata incorpora la presentación de 07I y las cuatro placas aprobadas. La exportación del MVP superó importación, Rules, Storage, Route y comprobación del paquete y sus avisos. Se comprobó la lectura completa de las cuatro placas de día y de noche en Godot nativo y en Chrome. Los cambios siguen locales sobre la base documentada `ab07e71` en `codex/d6-acabado-prueba-integral`. Cierre registrado sin operaciones Git.

Para la revisión integrada, usar el [paquete MVP de D6-T08 con las placas](../../builds/d6-t08-placas/builds/mvp/web/index.html), PCK SHA-256 `2629AF83DFEEAC8B7C723E9ECDEBEB49D525362E811DD00A7BC28F3A33FBB054`, y sus [pruebas de exportación](../../builds/d6-t08-placas/builds/mvp/qa/runs/20261229-165057-519-Export/summary.json). Las ocho capturas nativas y las ocho capturas de Chrome están en los apartados de lectura anteriores. Conservar las evidencias de D6-T07 y de la primera pasada de T08 con la identificación de sus respectivos paquetes.

**Pendientes de D6.**

- QA independiente del arranque y recorrido crítico del MVP integrado con ambos protagonistas, guardado y reapertura real, concurrencia, foco y captura del ratón. Comprobar la cobertura obligatoria de la PoC sobre la candidata final en copia aislada. Reutilizar la [validación de T08](#pruebas-de-d6-t08) si sigue cubriendo la candidata.
- Evaluar la pausa intermitente con 15 decorativos de noche. D6-T07 registró un intervalo de 474 ms en una repetición. Su causa y frecuencia siguen abiertas. [Mediciones y entorno de D6-T07](#d6-t07--verificación-técnica-de-la-candidata-final).
- Cotejar directamente las maquetas UX y las referencias privadas cuando el propietario las facilite. Quedan por decidir la navegación de carga y gestión de ranuras vacías en UX-07 y si se requieren variantes gráficas adicionales para las marcas comerciales.
- Prueba y aceptación del MVP integrado por el propietario tras la revisión técnica. Incluye orientación sin instrucciones externas, controles y calibración de plazos y recompensas.

## D6-T09 · Incidencias de QA

Cambios locales sobre `ab07e71` y la presentación de D6-T08, en `codex/d6-acabado-prueba-integral`. Se conservan el [paquete de partida de D6-QA](../../builds/d6-qa/identidad-y-poc.txt) y sus evidencias.

### Cierre de Chrome durante MIS-003

[D6-QA](../../builds/d6-qa/Resume-nico.log) recuperó MIS-002 tras cerrar Chrome. El [ensayo dirigido antes del cambio](../../builds/d6-t09/baseline-list-close.log) retrasa la toma del bloqueo de la ranura durante MIS-003. El juego anterior muestra el aviso de cierre del tutorial con la escritura pendiente y, al cerrar y reabrir Chrome, el perfil recupera MIS-002.

En la [entrega de MIS-003](../../scripts/mvp/main.gd), el aviso del tutorial espera el resultado del autoguardado. Mientras la escritura está pendiente, Chrome pide confirmar el cierre y el juego evita iniciar otro diálogo. El aviso crítico y el reintento conservan su comportamiento cuando falla la escritura. La confirmación del navegador protege el cierre normal si se elige permanecer en la página.

### Interrupciones nocturnas con 15 decorativos

[D6-QA](../../builds/d6-qa/Performance--Sample-15-night.log) midió 50 intervalos superiores a 100 ms en 120 s, con máximo de 155,5 ms y una separación habitual de 2,13 s entre pausas. El circuito mantenía foco, captura del ratón, visibilidad y contexto gráfico. La [primera repetición con el mismo PCK](../../builds/d6-t09/baseline-performance-trace.log) completó 413,90 m a 59,98 FPS, sin intervalos superiores a 100 ms. El único intervalo superior a 33,33 ms fue de 84 ms y coincidió con el arranque del perfilador. El caso intermitente anterior de D6-T07 se conserva como evidencia aparte.

La [repetición sin perfilador sobre el mismo PCK](../../builds/d6-t09/baseline-performance-plain.log) cubrió 414,50 m a 60,00 FPS en 120 s, con máximo de 26,6 ms y cero invalidaciones. Se ejecutó para descartar que el propio perfilador alterase el patrón. Las dos pasadas de DEV mantuvieron los 15 decorativos, las 22:00 de inicio, resolución de 1280 × 720, captura, foco y contexto WebGL 2. La causa de la serie periódica queda abierta y no se aplicó un cambio de rendimiento sin una reproducción que permitiera comprobarlo.

La [candidata D6-T09](../../builds/d6-t09/candidate-performance-plain.log) completó el mismo caso sin perfilador, con 414,12 m, 60,00 FPS de media y máximo de 30,6 ms en 120 s. No hubo intervalos superiores a 33,33 ms ni invalidaciones. El motor web JS y WASM es idéntico al de D6-QA. Si QA vuelve a observar las pausas, la [variante de diagnóstico](../../builds/d6-t09/performance-with-trace.cjs) captura tareas largas y traza de Chromium al usarse en lugar de `tests/mvp/performance.cjs` dentro de una copia aislada. El arranque del perfilador puede introducir un intervalo aislado al principio de la muestra.

### Exportación de la candidata

[MVP Export](../../builds/d6-t09/candidate/builds/mvp/qa/runs/20261229-212531-483-Export/summary.json) PASS en copia aislada `builds/d6-t09/candidate`, con Windows 10.0.26300, PowerShell 5.1 y Godot 4.8 estable `6b1d9928d`, Compatibility. Incluye Rules, Storage, Route, paquete sin hilos y avisos. El [runtime](../../builds/d6-t09/candidate/builds/mvp/qa/runs/20261229-212531-483-Export/runtime.log) cubre el resultado de MIS-003, el fallo de escritura, el reintento y el aviso especial sin duplicados. [Paquete candidato](../../builds/d6-t09/candidate/builds/mvp/web/index.html), PCK SHA-256 `C3AA7A7B983CC5B45AB312D5BBE353A53D3CBE86F1137A163BF19FB21D761DAE`. El primer intento restringido falló al importar con `Safe save failed`. La exportación válida tuvo acceso a la caché y las plantillas locales de Godot.

En Chrome 159.0.8154.113 visible, con GTX 1650, ANGLE D3D11, Node 22.15.0 y Playwright 1.62.1, los comandos dirigidos son estos. Se ejecutan desde la copia de la candidata, con `PLAYWRIGHT_MODULE` como en D6-T03, perfiles aislados y las suites en serie.

~~~powershell
# Para MIS-003, Serve debe estar activo en otra consola.
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/Mvp.ps1 Serve -Port 8070
node tests/mvp/chrome.cjs --list-close-during-save --compact

# El ensayo de población levanta su propio servidor en el puerto indicado.
node tests/mvp/games.cjs --population-performance --port=8078 --case=15-night
~~~

El [primer recorrido de la candidata](../../builds/d6-t09/candidate-list-close.log) verificó el aviso de cierre mientras el punto anterior seguía intacto. Tras cancelar el cierre, el punto de MIS-003 ya estaba escrito al aparecer el aviso del tutorial. Se rechazó el guardado de la pestaña desactualizada y, tras reabrir Chrome, Continuar recuperó el automático a las 10:00 con 68 urbanitos, 45 XP y 10 huecos libres. El ensayo terminó con código 1 por un error aislado de triangulación registrado antes de la entrega. El cambio de guardado todavía no se había ejecutado cuando apareció ese mensaje.

La [repetición del recorrido con un perfil limpio](../../builds/d6-t09/candidate-list-close-repeat.log) terminó con código 0 y sin errores de consola. Volvió a comprobar el cierre cancelado durante la espera, la retirada de la confirmación al terminar, el rechazo a la pestaña desactualizada, el foco, la captura y la reapertura real con MIS-003 guardada.

**Traspaso a QA independiente.** Verificar el cierre de MIS-003 en este PCK y repetir el circuito nocturno de 15 con la traza si reaparece la incidencia. Se reutilizan el [recorrido integrado de D6-QA](../../builds/d6-qa/Journey-diego.log), la [continuación con Nico](../../builds/d6-qa/Retry-nico.log) y la evidencia gráfica de [D6-T08](#pruebas-de-d6-t08) para los escenarios ajenos al cambio. No se repiten C ni E porque el cambio afecta al guardado y las comprobaciones web se automatizaron. Se conserva la validación aislada previa de la PoC, que se comprobará sobre la candidata final al cierre de D6. El trabajo queda local, con MIS-003 corregida y el origen de las pausas nocturnas pendiente.

## Cierre técnico de D6

**Candidata.** Rama `codex/d6-acabado-prueba-integral`, base `ab07e71` y cambios locales de D6-T08 y D6-T09. [Exportación revisada del MVP](../../builds/d6-t09/candidate/builds/mvp/web/index.html), PCK SHA-256 `C3AA7A7B983CC5B45AB312D5BBE353A53D3CBE86F1137A163BF19FB21D761DAE`. Para servirla en escritorio, ejecutar `powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/Mvp.ps1 Serve -Port 8070` desde `builds/d6-t09/candidate` y abrir [el MVP en Chrome](http://127.0.0.1:8070/).

**QA independiente de D6-T09.** Veredicto original **PENDIENTE** por la incidencia nocturna abierta. En Chrome 159.0.8154.113 pasaron los dos ensayos dirigidos. [MIS-003](../../builds/d6-t09-qa/list-close.log) activó la confirmación de cierre durante la escritura, guardó al cancelar el cierre y, tras reabrir Chrome, recuperó el punto de las 10:00 con 68 urbanitos, 45 XP y 10 huecos libres. Se rechazó el guardado de la pestaña desactualizada y se verificaron foco y captura del ratón. El [circuito nocturno](../../builds/d6-t09-qa/performance.log) con 15 decorativos duró 120 s y recorrió 414,35 m a 59,99 FPS de media, con P99 de 18,1 ms, máximo de 30,9 ms y cero pausas superiores a 100 ms.

**Decisión del propietario.** Las pausas nocturnas quedan en observación sin bloquear D6. La causa histórica sigue abierta. Si reaparecen, conservar la serie de fotogramas y capturar la traza de Chromium con el procedimiento de D6-T09. Esta decisión permite avanzar a la aceptación funcional y conserva el veredicto original de QA como evidencia.

**Evidencias reutilizadas.** [Exportación y pruebas de DEV de la candidata](../../builds/d6-t09/candidate/builds/mvp/qa/runs/20261229-212531-483-Export/summary.json), [arranque integrado de D6-QA](../../builds/d6-qa/Startup.log), [recorrido de Diego](../../builds/d6-qa/Journey-diego.log), [continuación de Nico](../../builds/d6-qa/Retry-nico.log) y [revisión gráfica de D6-T08](#pruebas-de-d6-t08). La corrección de MIS-003 se cubrió de nuevo sobre el PCK final.

**PoC.** Validación de cierre cubierta por la exportación aislada de D6-T08 con PCK SHA-256 `DE5CE131C169DE48562A8BDC749FBB29AE56E0B665DDAE4496BA3273FED8DF40`, [41 comprobaciones de integración](../../builds/d6-t08/poc/builds/qa/integration.log) y [cero fallos de movimiento](../../builds/d6-t08/poc/builds/qa/motion.log). Se cotejaron las entradas de la candidata final con esa copia, incluido el proyecto, los presets y las herramientas. Salvo finales de línea en dos JSON, las únicas diferencias son el GLB de placas, `brisa.gd`, `main.gd` y `chrome.cjs`, todos exclusivos del MVP y ausentes del paquete PoC. Se reutiliza esa validación.

**Aceptación definitiva del propietario.** El propietario acepta funcionalmente el MVP completo y da por cerrada D6. Se mantiene la navegación actual de UX-07, incluida la entrada «Cargar y gestionar partidas» con acceso a las ranuras vacías. Se aceptan los rótulos actuales de Mercado Brisa, Café Rivermont y Floristería. Se aplaza el cotejo directo de las maquetas UX y las referencias privadas. Las pausas nocturnas quedan en observación sin bloquear el cierre. La candidata queda local y el cierre se documenta sin commit, push, PR ni fusión.
