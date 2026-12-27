# Urban Life · Plan técnico del MVP

**Propuesta de ejecución 01 · 22 de diciembre de 2026**  
Base de diseño · Urban_Life_Game_GDD_MVP.md, revisión 1.45  
Base de código · [albertogonben/urban-life-game](https://github.com/albertogonben/urban-life-game), PoC 0.0.3 integrada

## 1. Qué probar primero

El primer resultado jugable debe permitir salir del estudio, encontrar el mercado, hablar con el comerciante, llevar el paquete a la vecina y recuperar en casa una partida con 20 urbanitos y 10 XP. Con esa ruta se prueban juntos escala, orientación, control, interiores, interacción y persistencia. El perímetro será de 300 × 300 m desde el principio. Detallar primero el recorrido y medirlo antes de llenar el resto del barrio.

**Una prueba de identidad.** En la primera visita, orientar la salida del mercado hacia una referencia reconocible de la plaza, por ejemplo, su fuente. Una frase que se podría probar con el comerciante es «Cuando salgas, sigue el ruido de la fuente. La vecina te espera en la plaza». Usarla solo si se oye el agua al salir y la fuente se ve desde el recorrido. Mantener una alternativa visual para jugar sin sonido. Al volver desde la zona de carga, comprobar si el jugador usa esa referencia aun con el marcador disponible. Anotar qué lugar recuerda y qué camino elige. El valor está en que aprenda a moverse por Brisa. La frase, el encuadre y la prueba son propuestas sin nuevas mecánicas ni recompensas.

## 2. Punto de partida y protección de la PoC

Revisión de los archivos del repositorio. Falta contrastar el estado de la copia local de Windows. Los resultados históricos de QA de la PoC sirven para comparar. Esta planificación no incluye ejecuciones nuevas.

| Archivo existente | Qué se conserva | Decisión técnica propuesta |
|---|---|---|
| AGENTS.md y README.md | Alcance histórico de la PoC, licencias y reglas de trabajo | Aclarar por etapas qué permite el MVP. Mantener el cierre de la PoC y las protecciones del repositorio. |
| project.godot y scenes/main/main.tscn | Arranque de la PoC, 1280 × 720, Compatibility | Crear scenes/mvp/main.tscn y un arranque explícito para el MVP. Evitar dos partidas activas. |
| scripts/main.gd y scripts/hud.gd | Entrada, instrumentación y modo de validación | Separar interfaz jugable y métricas. Revisar la captura del ratón, Esc y el modo de QA. |
| scenes/player/player.tscn, player.gd, orbit_camera.gd, humanoid.gd | Cápsula, movimiento, cámara y animación | Usar la misma escena visual en selector y juego. Mantener el GLB de Lu para regresiones. |
| neighborhood.gd y rivermont_assets.gd | Calle, escala y colisiones validadas | Instanciar módulos con anclajes medidos, sin estirar la calle completa ni duplicar obstáculos. |
| export_presets.cfg | Perfil Web y salida builds/poc-v0.0.3/web/index.html | El perfil selecciona main.tscn y rivermont_assets.gd de forma explícita. Crear Web MVP con los recursos necesarios y salida builds/mvp/web/index.html. |

**Arranque web.** El perfil de exportación por sí solo no cambia la escena de inicio. Preparar una copia temporal limpia fuera del árbol importado, con la escena inicial del MVP configurada solo allí. Comprobar la ruta de arranque y el contenido exportado. En nativo ejecutar la escena del MVP de forma explícita. Conservar una orden independiente para repetir las pruebas de la PoC.

**Herramientas.** Godot 4.8, GDScript, Compatibility, Web sin hilos, Google Chrome de escritorio y Windows PowerShell 5.1. Blender → GLB → Godot. Presupuesto adicional de 0 €. Mantener los originales y registrar procedencia, licencia y atribución de cada recurso. El MVP se prueba en local.

## 3. Entregas y condiciones para avanzar

Cada entrega termina con una demostración reproducible, pruebas, incidencias abiertas y diferencias respecto al GDD. Si cambia un dato del diseño, registrar el cambio antes de aplicarlo a otras entregas. Las entregas parciales se pueden probar con recursos provisionales identificados.

| Entrega | Alcance | Evidencia para cerrarla |
|---|---|---|
| D0 · Preparar el trabajo | Contrastar copia local, permisos, instrucciones y GDD. Documentar la separación entre PoC y MVP. | Matriz de archivos reutilizables, pruebas disponibles y riesgos. Sin cambios de juego. |
| D1 · Primer reparto | Recorrido a escala real, estudio, mercado, plaza, diálogo, HUD mínimo, MIS-001 y un punto automático de prueba. Usar Lu temporalmente. | Desde la vivienda hasta la entrega en Chrome y recarga desde casa. Tiempo objetivo orientativo de 2–4 minutos. Reloj fijo. |
| D2 · Partidas y protagonistas | Tres ranuras, manual y automático, recuperación, menú 3D y selector con Nico y Diego. Ampliar el guardado de D1. | Dos partidas del mismo modelo no comparten datos. Miniatura, selector y juego coinciden. Ensayar un punto dañado. |
| D3 · Compras y caja | Seis productos, inventario por unidad, ampliaciones, mostrador y MIS-002. | Con mochila llena se puede recuperar espacio y recoger una sola caja. Al entregarla quedan disponibles 45 urbanitos y 25 XP si no se ha gastado nada. |
| D4 · Compra guiada y banco | MIS-003, ayuda, crédito, reintento, reloj, comercio y día/noche. | Probar con pan y leche, sin ellos, con deuda máxima y con caducidad. Un aviso final, reloj en marcha y tres ofertas desbloqueadas. |
| D5 · Barrio y trabajos | Completar trazado y límites, medir rutas, integrar MIS-004, MIS-005 y MIS-006, mapa, minimapa y teléfono. | Todos los destinos se alcanzan a pie. Contrastar las rutas de día y noche, los plazos, los precios y las esperas por separado. |
| D6 · Acabado y prueba integral | Cuatro NPC funcionales y 10–20 decorativos, iluminación, sonidos autorizados, ajustes, accesibilidad y rendimiento. | Recorrido completo con ambos protagonistas, desde el menú hasta repetir trabajos, guardar, recargar y continuar. Informe de fallos y decisión del propietario. |

**Riesgo artístico temprano.** Antes de producir los dos modelos completos, comprobar en D1 que el adaptador visual admite otro esqueleto y que el encuadre sirve en interiores. Empezar por un modelo de prueba en Blender siguiendo 07E. Reservar la valoración artística de ambos para D2. Los elementos provisionales no se consideran arte de entrega.

## 4. Arquitectura mínima

Una escena principal mantiene la sesión mientras cambia el escenario. Separar las reglas de las vistas para poder probar resultados sin cámara y sin esperar siete horas reales.

| Ubicación propuesta | Responsabilidad |
|---|---|
| scenes/mvp/main.tscn | Coordinar sesión, escenario activo, jugador, interfaces y transiciones. |
| scenes/mvp/world/ | Exterior modular, estudio y mercado. Anclajes estables de puerta, aparición, NPC, buzón y recogida. |
| scenes/mvp/ui/ | HUD, diálogos, pausa, teléfono, selector, tienda y banco. Una pila de ventanas conserva el foco de teclado. |
| scripts/mvp/session/ | Estado de partida, reloj, bloqueos de control y cambios de escenario. |
| scripts/mvp/rules/ | Funciones de misión, inventario y banco sin dependencia de nodos visuales. Separarlas cuando aparezcan en cada entrega. |
| data/mvp/ | Recursos de Godot con ID estable para personajes, productos, ubicaciones, encargos y parámetros de equilibrio. |
| scripts/mvp/storage/ | Lectura, validación, migración y escritura de puntos de partida. |
| tests/mvp/ y tools/ | Casos reproducibles, tiempo simulado, arranque nativo y exportación web independiente. |

**Interacción.** Mantener metros, +Y arriba, frente −Z, mundo en capa 1 y jugador en capa 2. Priorizar un único objetivo visible y alcanzable. Resaltarlo y mostrar la acción con E. Los decorativos nunca son destinos. Al cruzar una puerta, bloquear entradas repetidas, fundir a negro, cargar, situar al personaje fuera del disparador, ajustar la cámara y recuperar el control. Si falla la carga, conservar el escenario anterior y mostrar un aviso.

**Entrada.** Nombrar acciones en InputMap y distinguir exploración, interfaz y transición. Esc cierra primero la capa activa. Desde exploración abre la pausa. Probar también el caso en que Chrome libera el puntero. Evitar que una pulsación abra y cierre la misma ventana. WASD, Mayús, ratón, rueda y R conservan el manejo de la PoC. Probar todas las interfaces con teclado. Mantener el HUD de rendimiento fuera de la navegación. No desarrollar controles móviles ahora.

## 5. Estado, tiempo y efectos

**Estado de sesión.** Separar los datos persistentes de la oferta visible, la misión en curso y la cámara. Al aceptar, fijar los datos del intento para impedir que el destino, el pago o la dificultad cambien al volver a abrir el panel. Solo puede haber un intento activo. Las vistas solicitan acciones y leen el estado resultante.

| Medida | Cuándo avanza | Uso |
|---|---|---|
| Segundos activos | Mientras hay control, incluso en interiores. Descontar todas las causas de pausa de GDD-081. | Plazos, ayuda a los cinco segundos y esperas entre trabajos. |
| Instante del barrio | Desde la entrega correcta de MIS-003. Sumar 24 segundos del mundo por segundo activo. | Luz, horarios, nocturnidad y antigüedad de cada préstamo. |
| Fecha real | Al registrar un punto de guardado. | Orden y presentación de los puntos. Nunca adelanta la simulación. |

Registrar las causas de pausa como conjunto. Si se recupera el foco con el inventario abierto, seguirá pendiente el cierre del inventario. Descartar el tiempo transcurrido en segundo plano. Usar un reloj inyectable en QA y guardar la fracción de tiempo necesaria para que no se acumulen redondeos.

**Secuencia del tutorial.** Crear el punto inicial antes de la guía. MIS-001 se activa al recibir el paquete. El éxito libera la exploración y las compras. MIS-002 y MIS-003 requieren aceptación independiente. Mantener las 10:00 hasta entregar MIS-003, incluidos los intervalos y reintentos. Probar un contador separado de 600 segundos activos solo si faltan productos. Al completar la lista, eliminarlo. La entrega a la vecina inicia el reloj y desbloquea las tres repetibles a la vez.

**Resolución única.** Validar el identificador de intento y marcar que se está resolviendo. Liquidar objetos, recompensa o penalización. Cerrar el intento, aplicar desbloqueos y esperas, procesar los préstamos vencidos pendientes y generar un solo punto automático. Si falla la escritura, reintentar el mismo estado sin repetir efectos. Emitir el aviso de resultado una sola vez. Evitar que un doble Intro o un segundo disparador vuelva a pagar.

**Crédito.** Usar urbanitos enteros. Cada préstamo conserva principal, interés redondeado hacia arriba, instante de alta, siguiente aviso y estado de cobro. Comprobar el total con interés antes de concederlo. Empezar con 33 de límite y sumar 11 por cada 100 XP actuales. En MIS-003 se reciben 10 y se devuelven 11. Si no queda crédito, aplicar la ayuda de la vecina según el GDD. No reservar saldo. Resolver cobros simultáneos por orden de concesión como criterio de prueba.

**Inventario.** Identificar cada unidad y su procedencia. Asignar solo las unidades necesarias a un pedido. Al fallar, liberar las propias y retirar los objetos prestados del intento. Capacidad = 10 + hitos de XP distintos ya premiados + ampliaciones compradas. Guardar los hitos alcanzados. El límite de crédito sí depende de la XP actual.

## 6. Guardado en el navegador

Proponer una carpeta de usuario por ranura con dos puntos independientes, manual y automático. Mantener una copia válida anterior por punto y un identificador de versión de datos independiente de la versión del juego. En la web comprobar persistencia real tras cerrar y volver a abrir Chrome en el mismo origen. Usar una URL local estable para todas las entregas. Separar datos de pruebas y partidas personales.

| Grupo | Datos mínimos |
|---|---|
| Cabecera | Versión del formato, ID de partida y punto, nombre, tipo, fecha de escritura, personaje y miniatura. |
| Barrio | Instante, tiempo jugado, distrito, vivienda, apariencia de NPC generada por partida y destinos que deban mantenerse. |
| Progreso | Misiones superadas, contadores, esperas pendientes en segundos activos, último destino y avisos que ya se emitieron. |
| Economía | Saldo, XP, unidades, compras de huecos, hitos concedidos y préstamos individuales. |

Escribir un candidato, releerlo, validar tipos, referencias y límites, conservar el último punto válido y promover el candidato. Comprobar la persistencia antes de confirmar el guardado al jugador. Si el almacenamiento no está disponible, avisar y conservar la sesión en memoria. Si el formato es posterior al soportado, evitar sobrescribirlo. Cargar siempre en la vivienda y sin encargo activo. Al salir durante una misión solo caben cancelar la salida o salir sin guardar. No serializar la misión en curso ni reconciliarla con el reloj del ordenador.

## 7. Pruebas que detectan errores de diseño

| Prueba | Resultado esperado |
|---|---|
| Terminar las tres primeras sin otros gastos, préstamos ni compras previas | 20 + 25 − 3 − 4 + 30 = 68 urbanitos, 45 XP y 10 huecos libres. Los productos entregados desaparecen. |
| Hacer la misma compra con la lista ya cubierta | Se omite el plazo y se entregan las unidades propias. No se cobra otra compra. |
| Dejar pasar 300 segundos de compra, 90 de inventario y 300 activos sin completar la lista | Un solo fallo, sin pérdida adicional de XP o saldo. Siguen siendo las 10:00 y no se abre el resto de misiones. |
| Entregar MIS-003 y avanzar 150 segundos activos | 11:00. El tiempo anterior no se recupera. Al reabrir el punto de entrega vuelve a las 10:00 con el reloj habilitado. |
| Alcanzar 100 XP, bajar a 95 y volver a 100 | Se conserva el undécimo hueco y no se premia dos veces. El crédito pasa de 44 a 33 y vuelve a 44. |
| Simular deuda de 11 con 6 de saldo y 25 XP | Avisos a las horas 24, 48, 72, 84, 96, 108, 120, 132, 144, 150, 156 y 162. En la hora 168 quedan 6 de saldo, 20 XP y deuda cero. |
| Mismo caso con encargo activo al vencer y pago posterior de 8 | Aplazar. Tras el pago hay 14, se cobran 11 y quedan 3. No se aplica penalización bancaria. Guardar una vez. |
| Cruzar el cierre dentro del mercado después del tutorial | El catálogo sigue disponible hasta salir. Al salir se impide volver a entrar. Comprobar el plazo de compra de manera independiente. |
| MIS-004, MIS-005 y MIS-006 | Ensayar espera de 90 y 120 segundos en las dos primeras, bolsas con mochila llena, compra parcial y tramos de XP a 99/100 y 199/200. |
| Salida, daño y recuperación | Probar dos ranuras, manual anterior al automático, punto corrupto, falta de almacenamiento, carga repetida y foco perdido en un diálogo. Ningún efecto económico se duplica. |

**Windows como posible plataforma principal (pendiente de decisión).** La prioridad sigue siendo web de escritorio. Run permite comprobar renderizado Compatibility, controles y escenas en Windows. Las pruebas en memoria cubren reglas y recuperación. El adaptador de navegador usa JavaScriptBridge, localStorage por origen y Web Locks. Fuera de web no ofrece esa persistencia. La ejecución nativa tampoco prueba permisos de puntero, foco entre pestañas ni el paquete web.

Antes de cambiar de plataforma, implementar y probar un adaptador en `user://` con perfiles de prueba separados, formato versionado, tres ranuras, puntos manual y automático, escritura temporal verificada, sustitución recuperable con copia anterior y exclusión entre procesos. Probar cierres abruptos, doble instancia, datos dañados o futuros, permisos, disco lleno, reinicio y actualización. Definir transferencia explícita desde navegador sin sobrescrituras. Preparar preset y distribución Windows, avisos y prueba en instalación limpia, ventanas, escalado, foco, ratón, rendimiento y recorrido crítico. Mantener la matriz web mientras se soporte. OPT-01 no implementa esta transición.

**Evidencias por entrega.** Separar pruebas de lógica y física sin interfaz, revisión nativa y Google Chrome visible. Conservar comandos, versión, hardware, resolución, incidencias y pasos exactos. Confirmar que arranca el MVP con caché limpia y que las dependencias cargadas por código se exportan. Aplicar los niveles de [CODEX](../CODEX.md) y reutilizar evidencias. Validar la PoC en copia aislada ante riesgo concreto y siempre al cierre de D6.

En D1 y D6 recorrer durante 120 segundos un trayecto con desplazamiento comprobado. Registrar distancia, FPS medios, P95 y P99 de tiempos de fotograma, máximos y pausas superiores a 100 ms. Medir a 1280 × 720, sin grabar en esa ejecución. Objetivo de 60 FPS y referencia mínima de 30 estables. Una media alta por sí sola no acredita estabilidad. En D6 repetir de día y noche con 10, 15 y 20 decorativos. Documentar la valoración humana del control y la orientación aparte.

## 8. Encargos para Codex local

Adjuntar el GDD 1.45 y este plan. Los siguientes bloques se ejecutan por separado. D0 prepara la transición. D1 incluye la autorización de desarrollo de la primera entrega jugable únicamente cuando el propietario envíe ese bloque.

### D0 · Texto listo para copiar

~~~text
Urban Life · D0 · Preparación del MVP

Trabaja en D:\Desarrollo\urban-life-game con el GDD 1.45 y el plan técnico adjuntos.
Autorizo únicamente la preparación documental del MVP. Conserva la PoC 0.0.3 integrada y todos sus originales. No programes el juego en esta entrega.

1. Lee AGENTS.md, README.md, docs/CIERRE_003.md, la documentación técnica y las instrucciones locales aplicables. Comprueba git status, la rama y el último commit. Conserva los cambios ajenos. Trabaja en una rama local específica sin pisar una rama existente.
2. Comprueba el ejecutable de Godot 4.8 y las plantillas web. Inspecciona la escena inicial, la exportación, los scripts de PowerShell y las pruebas. Comprueba las diferencias entre la copia local y el plan. No regeneres activos ni sobrescribas builds.
3. Incorpora las dos referencias en docs/mvp/ si están disponibles y no existe una versión posterior. Distingue decisiones del GDD, propuestas técnicas y material histórico. Si falta un adjunto, indica cuál y continúa la inspección independiente.
4. Actualiza solo la documentación necesaria para distinguir las reglas históricas de la PoC y las entregas del MVP que el propietario autorice expresamente. Conserva las restricciones de coste, licencias, arte, pruebas y Git. No concedas autorización general a tareas posteriores.
5. Prepara docs/mvp/D0_PREPARACION.md con archivos reutilizables, dependencias, riesgos, cambios concretos necesarios en D1 y comandos de validación. Comprueba enlaces y git diff --check. Indica qué has verificado y qué falta probar.

Termina con la relación de archivos y bloqueos reales. No inicies D1. Sin commits, pushes, fusiones, descargas de pago ni publicaciones. No toques test-godot.
~~~

### D1 · Texto para usar tras revisar D0

~~~text
Urban Life · D1 · El primer reparto

Autorizo desarrollar solo D1 del plan técnico en D:\Desarrollo\urban-life-game. Lee la preparación D0, AGENTS.md y el GDD 1.45, en especial GDD-078, 081, 099–102 y 135, 07A–07D y MIS-001. Respeta las protecciones locales y la rama específica. Preserva los cambios ajenos y la PoC.

Implementa la ruta jugable en Godot 4.8, GDScript y Compatibility. Mantén escala real y el perímetro previsto. Trabaja el estudio, la salida, el tramo comercial, Mercado Brisa y la plaza. Usa los recursos aprobados y a Lu de forma temporal. Conserva las colisiones, cámara, zoom, movimiento y métricas. Identifica el arte provisional. No produzcas aún los dos protagonistas ni llenes el barrio de edificios repetidos.

Crea arranque, validación y exportación web independientes del MVP. Evita modificar la salida de la PoC. Comprueba la escena inicial efectiva en Chrome. Usa un origen de pruebas estable e indica su URL. No dependas de laboratorios ni de cachés previas.

Crea un punto automático inicial aislado antes de la guía. Prueba E en puertas, fundidos, diálogo sobre el juego, entrega única del paquete, bloqueo de guardado y salida sin guardar. El reloj se queda a las 10:00 incluso al terminar. Comprueba 20 urbanitos, 10 XP, 10 huecos libres, exploración habilitada y progreso preparado para MIS-002. Deja registrados los desbloqueos pendientes de D3. No presentes botones que simulen funciones ausentes. Recarga en casa sin pagar otra vez.

Valida lógica y física, Godot nativo y Chrome visible. Aplica la regla de la PoC de AGENTS.md. Entrega comandos reproducibles, capturas reales, métricas y limitaciones. Separa el recorrido guiado de la prueba de orientación sin asistencia verbal del desarrollador. Mantén el marcador del juego. No inventes valoraciones humanas. Presupuesto 0 €. No avances a D2 ni hagas commits, pushes, fusiones o publicaciones.
~~~

### Plantilla para D2–D6

~~~text
Autorizo únicamente [entrega] de Urban Life. Lee el GDD vigente, el plan, AGENTS.md y el informe anterior. Revisa rama y estado local. Convierte la fila de la entrega en casos de aceptación trazables a los apartados del GDD. Conserva el trabajo anterior. Ejecuta el alcance completo autorizado, incluidas las pruebas aplicables de la sección 7. Entrega una versión local reproducible, pruebas, diferencias y riesgos que afecten a la siguiente entrega. Detente al acabar esta entrega. Sin ampliaciones de alcance, gastos, commits, pushes, fusiones ni publicaciones.
~~~

