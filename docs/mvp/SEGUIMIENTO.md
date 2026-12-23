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

**D1.** T01 base ejecutable, T02 estudio y exterior, T03 mercado y NPC, T04 MIS-001 y T05 persistencia completadas por DEV. Pendiente T06 integración.

**Decisiones.** El [GDD 1.45](Urban_Life_Game_GDD_MVP.md) fija el diseño y el [plan 01](Urban_Life_Plan_Tecnico_MVP.md) propone la secuencia. Preservar la PoC por separado. Solo el propietario fusiona PR desde GitHub. Prueba de juego y aceptación del propietario en D6.

**Próximo paso.** Esperar autorización de T06 en esta rama. QA independiente al integrar D1.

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

**Pendiente.** T06 debe comprobar la integración del recorrido y medir el rendimiento de D1 antes de la revisión independiente. D2 deberá ampliar el formato para ranuras y puntos manuales, decidir la migración del punto provisional de Lu y ofrecer gestión y recuperación explícitas. D1 presupone una sola pestaña de juego por partida. No hay sincronización entre sesiones simultáneas.
