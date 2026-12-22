# Urban Life · Documento de diseño del juego

**Rivermont · Barrio Brisa · MVP local para navegador de escritorio**  
22 de diciembre de 2026 · Revisión 1.45 del documento · Base técnica aprobada por el propietario en la PoC v0.0.3

## 1. Experiencia que queremos probar

El jugador acaba de llegar a Barrio Brisa. Elige un personaje, le da nombre y aparece en su apartamento sin dinero. Su primera actividad es el reparto obligatorio de Mercado Brisa. Tras el reparto se puede explorar y comprar. El tutorial continúa con una recogida y una compra guiada, ofrecidas una a una. Al terminar las tres misiones se desbloquean las repetibles en bloque. Al entregar el paquete recibe dinero y experiencia. Con el saldo puede comprar productos o adelantar el coste de otro trabajo. El jugador decide qué encargo le compensa y cuándo regresar al mercado.

**Pregunta de la prueba de juego**. Después de cobrar por el primer reparto, ¿entiende el jugador qué puede hacer con el dinero y quiere aceptar un segundo encargo sin que nadie le explique cómo hacerlo?

El MVP abarca una experiencia completa en un solo barrio. El proyecto es para todos los públicos, individual, en tercera persona y sin final obligatorio. El ritmo es casual y las misiones pueden fallar. La referencia visual es el entorno de Street Showcase y la línea artística de Lu Arantes, en 3D Low Poly estilizado y texturizado. Lu conserva su papel de referencia técnica y artística de la PoC; los dos protagonistas del MVP serán nuevos diseños propios.

**Identidad a explorar · sin ampliar el MVP.** Que conocer Brisa dé ventaja. En el primer reparto el jugador sigue indicaciones. Más adelante, al reconocer un cruce desde el otro lado de la plaza, puede elegir su propio camino. En la prueba del segundo reparto, observar si recuerda un lugar o un atajo y si lo usa sin consultar el mapa. Conservar las ayudas de orientación. El diseño del recorrido y los diálogos pueden dar personalidad al barrio antes de añadir más sistemas.

### Cómo leer este documento

- El apartado 2 recoge las 18 decisiones de la sesión 10. Prevalecen para el MVP sobre las previsiones anteriores.
- El apartado 3 recoge las 128 decisiones de las sesiones 01–09. Las funciones a futuro describen la evolución prevista y quedan fuera de la entrega local salvo inclusión expresa.
- La revisión 1.1 incorpora las tres precisiones del propietario recogidas en GDD-147 a GDD-149.
- La revisión 1.2 registra el diseño de exploración validado en UX-01 y la primera propuesta de UX-02. El código de la PoC permanece intacto.
- La revisión 1.3 retira la propuesta de reencuadre automático de UX-02. En esa revisión se propuso un diálogo inferior sobre la vista de juego.
- La revisión 1.4 recoge la aprobación de UX-02 con información ampliable a la derecha y la propuesta inicial del teléfono UX-03.
- La revisión 1.5 recoge la aprobación del teléfono y la propuesta de mapa de UX-04.
- La revisión 1.6 introdujo el control completo con teclado, sustituido en la revisión 1.17 por teclado y ratón para la cámara. Sigue prevista la preparación para Windows y móvil. UX-04 mantiene su diseño visual. Se revisan sus controles.
- La revisión 1.7 registra la aprobación de UX-04 e incorpora la propuesta de inventario UX-05.
- La revisión 1.9 sustituye UX-05B por UX-05C. La mochila empieza con diez huecos individuales y puede ampliarse con XP y dinero.
- La revisión 1.10 registra el inventario de UX-05C como base de diseño del MVP e incorpora el comercio UX-06 para su evaluación.
- La revisión 1.11 registra UX-06 como propuesta aceptada para probar, inicia UX-07 y reserva la validación definitiva de todas las interfaces para el MVP integrado. En todo el documento, «aprobado» aplicado al diseño significa aceptación provisional para avanzar.
- La revisión 1.12 registra la aprobación provisional del menú principal e incorpora UX-08 para revisar el proceso de creación de partida. Los retratos y nombres de prueba no definen los dos modelos definitivos.
- La revisión 1.13 recoge la corrección del propietario para UX-08. El selector usa el modelo jugable de cada protagonista. UX-08B permite revisar el giro y comparar el modelo de referencia con la PoC.
- La revisión 1.14 registra la aceptación provisional de UX-08B y UX-09. Incorpora la propuesta UX-10 de pausa y configuración conectada con la gestión de partidas.
- La revisión 1.15 registra la aceptación provisional de UX-10 e incluye la propuesta UX-11 de avisos y recompensas. La validación definitiva de las interfaces sigue pendiente de la prueba del MVP completo.
- La revisión 1.16 recoge la aceptación provisional de UX-11. El MVP muestra avisos temporales y mantiene visibles los problemas críticos de guardado. La V1 incorpora un historial de mensajes importantes en el teléfono.
- La revisión 1.17 incorpora la revisión de alcance INC-01 a INC-10 y DIS-01 a DIS-14. Las reglas actualizadas prevalecen sobre los ejemplos de las maquetas. Las decisiones delegadas y las propuestas pendientes se distinguen en los apartados 4 y 6. Los HTML anteriores se conservan como prototipos históricos.
- La revisión 1.18 cierra la revisión 01. El propietario elige la opción D y la amplía a todas las misiones. El guardado queda bloqueado mientras haya una misión activa, tenga o no límite de tiempo.
- La revisión 1.19 confirma el autoguardado al finalizar cualquier intento por éxito, fallo o caducidad. Cierra la revisión 02 con la conservación permanente de los huecos desbloqueados por experiencia.
- La revisión 1.20 cierra la revisión 03. El primer reparto guía al jugador desde el apartamento y el reloj permanece detenido hasta la entrega. El apartado 4 propone cómo limitar los desvíos durante ese recorrido.
- La revisión 1.21 cierra la revisión 04. Cada comercio ofrece todo su catálogo durante su horario de apertura. Quien ya esté dentro al cierre puede seguir comprando hasta salir. Los plazos de los encargos se mantienen.
- La revisión 1.22 cierra la revisión 05. Se aprovechan los productos que ya lleva el jugador y se protegen solo las unidades necesarias. Al fallar o caducar el encargo se conservan las unidades propias. El catálogo se concretará al diseñar las seis misiones.
- La revisión 1.23 aprueba MIS-001 «Bienvenida a Brisa» y la moneda Urbanitos. Se probará la recompensa de 20 urbanitos y 10 XP junto con los precios del mercado. La secuencia de desbloqueos se sustituye en la revisión 1.24.
- La revisión 1.24 aprueba MIS-002 «Cajas de vuelta» con una caja, recepción exterior al cierre y recompensa de 25 urbanitos y 15 XP. El tutorial se compone de MIS-001, MIS-002 y MIS-003 en ese orden. Las tres repetibles se desbloquean juntas tras MIS-003.
- La revisión 1.25 incorpora a MIS-003 una vía de ayuda si falta dinero al aceptar o durante el encargo. Tras unos segundos, un aviso orienta al jugador hacia otro NPC que ofrece un préstamo con intereses. Las condiciones se concretan en la revisión 1.26.
- La revisión 1.26 incorpora el banco con ventanilla exterior y cuarto NPC. En las misiones que requieren dinero se admiten varios préstamos de libre disposición hasta un límite conjunto. El importe es fijo en MIS-003 y elegible después. Cada préstamo lleva un 10 % de interés redondeado al alza y se devuelve manualmente en el banco. Se recuerda la deuda pendiente.
- La revisión 1.27 fija el préstamo de MIS-003 en 10 urbanitos e incorpora el límite según experiencia, la devolución íntegra de cada préstamo, los avisos crecientes y el cobro automático tras una demora prolongada. La falta de saldo en ese momento implica pérdida de XP. La vecina ayuda si se agota el crédito durante el tutorial.
- La revisión 1.28 adopta provisionalmente la opción A para el impago. Si el cobro automático no puede cubrir íntegramente un préstamo, la penalización de XP cancela ese préstamo. Se evaluará durante la prueba de jugabilidad, especialmente con 0 XP.
- La revisión 1.29 aprueba MIS-003 «La primera lista» y completa el diseño de las tres misiones del tutorial. Una única notificación especial anuncia el final sobre la partida. Se abren las tres misiones repetibles sin mostrar un resumen.
- La revisión 1.30 aprueba MIS-004 «Correo del barrio». Cada reparto lleva un sobre a un NPC o buzón elegido al azar. Cada entrega sigue siendo fácil y concede 5 XP más un pago por distancia con plus nocturno. La espera entre repartos es de uno o dos minutos reales.
- La revisión 1.31 aprueba MIS-005 «Recogida urgente». Se recogen de dos a cuatro bolsas en puntos aleatorios predefinidos. El plazo y la recompensa dependen del recorrido y de la cantidad. Admite la mochila llena al aceptar. Hay plus nocturno, pérdida de 2 XP al caducar y 2 minutos reales de espera entre intentos.
- La revisión 1.32 aprueba MIS-006 «Pedido de la semana». Las seis fichas tienen sus reglas de juego definidas. El apartado 4 distingue los valores de prueba y revisa la relación entre capacidad, crédito, pagos y dificultad.
- La revisión 1.33 cierra la revisión 06. Se aprueban para las pruebas del MVP los seis productos y sus precios, los cuatro objetos de encargo, los tramos de MIS-006, el precio progresivo de los huecos y el límite de deuda por XP. Las cifras económicas quedan sujetas a las pruebas de jugabilidad. Se inicia la revisión 07A con tres alternativas de tamaño para el barrio.
- La revisión 1.34 fija Barrio Brisa en 150 × 150 m con una escala física constante. La revisión 07B propone la distribución de los nuevos espacios y actualiza los ejemplos de recorrido.
- La revisión 1.35 sustituye las dimensiones anteriores por 300 × 300 m desde el MVP y aprueba el trazado híbrido. Se conserva el núcleo anterior y se proponen tres sectores adicionales para facilitar la evolución a la versión 0.1.
- La revisión 1.36 aprueba los límites mixtos y la expansión desde el perímetro. Se proponen cuatro pasos cerrados. Los siguientes mapas se diseñarán en sus respectivas versiones.
- La revisión 1.37 cierra el diseño funcional de la vivienda del MVP. Se aprueba el estudio de una estancia, la cámara interior adaptada y el fundido al pulsar la tecla indicada en la puerta en ambos sentidos. La conexión entre futuros distritos podrá incluir un mapa intermedio.
- La revisión 1.38 aprueba el diseño de Mercado Brisa y del banco. Se accede a las compras y encargos desde un único menú del comerciante. La ventanilla exterior del banco combina un diálogo breve con un panel de operaciones. Ver 07D.
- La revisión 1.39 aprueba 07E.1. Los dos protagonistas son hombres de edades aparentes distintas y complexión estándar. Se diferencian por su imagen, su breve biografía y pequeños gestos en reposo. La mejora visual hacia un 7/10 puede aplazarse a la versión 0.1. Las fichas de 07E.2 son propuestas.
- La revisión 1.40 aprueba la opción A completa para los dos protagonistas de 07E.2. Se aplaza el trabajo visual de 07E.3.
- La revisión 1.41 aprueba 07F. Se añaden entre 10 y 20 NPC decorativos con animaciones de reposo a los cuatro NPC interactivos del MVP.
- La revisión 1.42 aprueba 07G. El ciclo diario incorpora amanecer y atardecer progresivos, iluminación nocturna equilibrada, sombras solares dinámicas, tiempo despejado y vehículos aparcados. La población se mantiene al anochecer.
- La revisión 1.43 aprueba las doce decisiones de 07H sobre música, ambiente, efectos y volumen. La selección de melodías y las pruebas de sonido se realizarán durante la implementación.
- La revisión 1.44 aprueba 07I y completa la revisión 07 del diseño. Se actualiza el menú principal y se distingue de la pantalla de carga. La revisión de coherencia corrige un plazo de ejemplo y tres pruebas de MIS-006, sin cambiar las reglas de juego.
- La revisión 1.45 cierra las tres decisiones operativas de 07I. Las 10:00 se mantienen durante todo el tutorial. Se concretan las pausas, la atención bancaria, los avisos y el cobro. Se separa el plazo de compra de MIS-003 del calendario y se anota una línea de identidad para las pruebas.
- Los apartados 4–6 contienen propuestas de aplicación, casos de prueba y cuestiones pendientes. El alcance acordado puede mantenerse aunque cambien los ejemplos.
- Las sesiones definen el producto. Las funciones del MVP siguen pendientes de implementación y validación.

## 2. Alcance acordado del MVP · Sesión 10

| ID | Área | Alcance de la prueba local |
|---|---|---|
| GDD-129 | Escenario | Barrio Brisa de 300 × 300 m con trazado híbrido. Conservar las medidas de los elementos comunes y ampliar el barrio con nuevos espacios y destinos. Ver 07A y 07B del apartado 4. |
| GDD-130 | Personajes | Nico (21 años) y Diego (30 años), dos hombres de complexión estándar, con edades aparentes y vestimenta distintas. Crear ambos modelos desde cero con las proporciones de Lu Arantes. Ver GDD-149 y 07E.2. |
| GDD-131 | Interiores | Dos interiores accesibles. Apartamento inicial y Mercado Brisa. |
| GDD-132 | Habitantes | Cuatro NPC interactivos fijos (comerciante, vecina, repartidor y empleado del banco) más 10–20 NPC decorativos. En total, 14–24 NPC en Barrio Brisa, sin contar al protagonista. Ver 07F. |
| GDD-133 | Contenido | Seis misiones en total. Tres únicas de aprendizaje en orden (MIS-001, MIS-002 y MIS-003). Al completarlas se desbloquean juntas MIS-004, MIS-005 y MIS-006, repetibles. Se mantiene una sola misión activa. |
| GDD-134 | Tipos | Reparto, recogida y compra. La estructura debe permitir añadir tipos después. |
| GDD-135 | Primer encargo | Al empezar cada partida se guía al jugador desde su apartamento hasta Mercado Brisa y después hasta la vecina de la plaza. El primer reparto es obligatorio y no se puede cancelar. La exploración se limita al recorrido inicial hasta entregar el paquete. |
| GDD-136 | Dificultad | Inicio sencillo, algún encargo con tiempo limitado y dificultad creciente con la experiencia y las misiones completadas. MIS-004 conserva siempre la dificultad fácil. MIS-005 varía por distancia y cantidad de bolsas. En MIS-006 la experiencia determina la variedad de la lista. Los cambios de tramo se probarán a los 100 y 200 XP. |
| GDD-137 | Comercio y banco | Mercado Brisa es la única tienda del MVP. El banco tiene un edificio propio con un empleado en la ventanilla exterior las 24 horas. Su interior queda para una versión posterior. Ver 07D. |
| GDD-138 | Objetos | Seis productos con precio fijo y cuatro objetos exclusivos de misión. Cada unidad ocupa un hueco. Ver el catálogo aprobado del apartado 4. |
| GDD-139 | Ventas | El jugador puede comprar. La venta de objetos queda fuera del MVP. |
| GDD-140 | Día y noche | Ciclo progresivo con amanecer y atardecer diferenciados. Iluminación nocturna que permite orientarse, farolas automáticas, ventanas variables y escaparates atenuados al cierre. Misma cantidad de NPC de día y de noche. Ver 07G. |
| GDD-141 | Vivienda | Estudio gratuito de una sola estancia, humilde y con mobiliario antiguo. Ambos protagonistas utilizan el mismo diseño en partidas independientes. Sirve de inicio y de punto de aparición al cargar. La puerta es el único elemento interactivo. Ver 07C. |
| GDD-142 | Objetivos | Estadísticas personales. Sin sistema de objetivos opcionales ni logros en esta entrega. |
| GDD-143 | Sonido | Tema propio de menú, música ocasional en exploración y por tipo de misión, ambiente por zona y hora, interiores diferenciados y fuentes direccionales con atenuación por distancia. Sin voces de NPC. Ver 07H. |
| GDD-144 | Expansión | Un único distrito. Tras la guía inicial se puede recorrer libremente todo el barrio del MVP, sin desbloqueos adicionales de zonas. Los límites combinan elementos naturales y urbanos. Los pasos hacia mapas futuros permanecen cerrados. |
| GDD-145 | Ajustes | Volumen general, sensibilidad de cámara con ratón y pantalla completa. Un perfil gráfico común sin selector. |
| GDD-146 | Distribución | Validación exclusivamente local en navegador de escritorio. Sin publicación ni distribución en plataformas, tampoco en modo restringido. |

### Precisiones posteriores del propietario

| ID | Área | Decisión |
|---|---|---|
| GDD-147 | Dinero necesario | No reservar dinero. MIS-003 admite la ayuda del banco o, si no cabe otro préstamo, de la vecina. En MIS-006 sumar saldo y capital que realmente puede prestar el banco. Si la suma no cubre lo que falta, bloquear la aceptación sin penalizar. Durante la misión, si deja de cubrirlo, perder el encargo una sola vez. No incluir intereses en el dinero disponible. |
| GDD-148 | Viabilidad de la compra | Las misiones de compra tienen plazo. Si ya hay suficientes unidades propias, el paso de compra se cumple al aceptar, incluso con el mercado cerrado. Siguen vigentes los requisitos de la oferta y la entrega. Si faltan unidades, comprobar antes de aceptar si es razonable entrar en el comercio durante su horario y comprar a tiempo, teniendo en cuenta trayecto, espera e interacción. Si el jugador ya está dentro, considerar la visita en curso. Cuando haga falta ayuda, contar el aviso y el recorrido hasta la ventanilla o la vecina, según proceda, y la vuelta al mercado. Comprobar si se podrá volver a entrar al salir. Bloquear ofertas inviables o de dificultad extrema y explicar el motivo. Si vence el plazo de compra y faltan unidades, se pierde el encargo. |
| GDD-149 | Modelos protagonistas | El propietario ha elegido las dos fichas de 07E.2. En el juego se escoge uno de los dos personajes predefinidos y se puede editar su nombre. Lu Arantes sigue como referencia artística. Ver 07E.1 y 07E.2. |

## 3. Reglas de diseño y evolución

### 01 · Motivación y progresión

| ID | Área | Decisión |
|---|---|---|
| GDD-001 | Historia | El protagonista llega a la ciudad para empezar una nueva vida. |
| GDD-002 | Vivienda | Dispone de una vivienda pequeña y gratuita. |
| GDD-003 | Inicio | La partida comienza dentro de la vivienda. |
| GDD-004 | Carga | Al recuperar una partida, el personaje reaparece en una vivienda propia. |
| GDD-005 | Dinero | Paga compras y costes de misiones. En versiones posteriores podrá financiar actividades, herramientas, colecciones, ropa, vehículos, vivienda y negocios. |
| GDD-006 | Progresión | Combina dinero, XP, trabajos completados y, a futuro, nuevas oportunidades. |
| GDD-007 | Dificultad | Casual, con retos puntuales y posibilidad de fallo. |
| GDD-008 | Sesiones | Duración libre y actividades de distinta duración. |
| GDD-009 | Objetivos | A futuro, metas opcionales que el juego propone al jugador. |
| GDD-010 | Final | El mundo sigue disponible después de completar las misiones únicas. |

### 02 · Mundo, distritos y exploración

| ID | Área | Decisión |
|---|---|---|
| GDD-011 | Organización | Las conexiones podrán ser continuas, incluir una transición directa o utilizar un mapa intermedio si la geografía y el ambiente lo aconsejan. |
| GDD-012 | Identidad | Cada distrito tiene un paisaje y actividades predominantes. Se contemplan costa, terrenos áridos, centro urbano o centro comercial. |
| GDD-013 | Acceso | Algunas zonas futuras serán accesibles caminando y otras exigirán una combinación de requisitos. |
| GDD-014 | Interiores | Habrá espacios funcionales y otros visitables por exploración. |
| GDD-015 | Orientación | Minimapa, mapa completo, marcadores de destino y señalización física. Identificar los establecimientos mediante rótulos, iconos en el mapa e indicaciones contextuales al acercarse. |
| GDD-016 | Descubrimiento | Los puntos principales son conocidos. Otros lugares se descubren al explorar. |
| GDD-017 | Desplazamiento | En el MVP se camina y se corre. Los medios de transporte llegarán posteriormente. |
| GDD-018 | Horarios | Cada establecimiento tiene un horario propio para todo su catálogo. Al cierre se impiden nuevas entradas. Quien ya esté dentro puede seguir comprando hasta salir. Para volver a entrar, se aplica el horario vigente. |
| GDD-019 | Ambiente | La evolución del mundo contempla actividad por hora, peatones, tráfico, ocupación de espacios, comercios, sonido y música. |
| GDD-020 | Crecimiento | El mundo crece desde los límites de los mapas existentes. Cada nuevo mapa se diseña en la versión que lo incorpore. |

### 03 · Personajes y NPC

| ID | Área | Decisión |
|---|---|---|
| GDD-021 | Personajes | Ambos comparten la historia inicial y tienen las mismas capacidades. Se diferencian por el nombre, la edad, la apariencia, la biografía y el reposo. Sin personalización de ropa o anatomía por el jugador en el MVP ni la V1. |
| GDD-022 | Nombre | Nombre predefinido editable al iniciar la partida. |
| GDD-023 | Funciones | NPC ambientales, comerciantes, proveedores de trabajos y servicios, participantes en misiones y posibles relaciones personales futuras. |
| GDD-024 | Rutinas | En el MVP, los cuatro NPC interactivos mantienen su función y ubicación. Generar sus rasgos al iniciar cada partida y conservarlos al cargar. Los 10–20 NPC decorativos permanecen en ubicaciones fijas con pequeñas animaciones de reposo. Sin desplazamientos autónomos. |
| GDD-025 | Identidad | Solo los NPC relevantes necesitan nombre e identidad persistente. |
| GDD-026 | Interacción | Al aproximarse, resaltar el NPC interactivo, objeto o acceso seleccionado y mostrar la tecla y la acción. Retirar la indicación al alejarse. |
| GDD-027 | Diálogos | Textos, opciones de respuesta y, a futuro, decisiones con consecuencias. |
| GDD-028 | Relaciones | Reputación de distrito, reputación individual y relaciones personales previstas para etapas posteriores. Fuera del MVP. |
| GDD-029 | Oportunidades | Iconos, mapa, conversaciones y futuros tablones y avisos en el teléfono. |
| GDD-030 | Teléfono | Interfaz ampliable mediante aplicaciones. |
| GDD-031 | Población | En el MVP, repartir los NPC decorativos entre los cuatro sectores exteriores de Barrio Brisa y mantener la misma cantidad durante todo el ciclo diario. En futuras versiones, su densidad variará según el distrito y la hora. |

### 04 · Trabajos y misiones

| ID | Área | Decisión |
|---|---|---|
| GDD-032 | Tipologías | Reparto, recogida y compra en el MVP. Más adelante, mantenimiento, búsqueda, atención al público, logística, exploración, minijuegos, gestiones y nuevos tipos. |
| GDD-033 | Clases | Únicas y repetibles. Se contemplan cadenas y encargos especiales posteriores. |
| GDD-034 | Origen | Prioridad a los NPC en el MVP. Se podrán ofrecer misiones mediante el teléfono, tablones, establecimientos y eventos. |
| GDD-035 | Simultaneidad | Una sola misión activa por partida. |
| GDD-036 | Plazos | Compras y encargos urgentes con plazo. Distinguir la fecha límite de compra de un posible límite de entrega. MIS-001 y MIS-002 no tienen plazo. En MIS-003 hay 10 minutos de juego activo para reunir los productos que falten y la entrega no tiene límite. MIS-004 no tiene plazo. En MIS-005 el plazo variable incluye la recogida y el regreso al repartidor. En MIS-006 el plazo de compra varía con la dificultad. Tras completar la lista, la entrega no tiene límite. |
| GDD-037 | Dificultad | Categoría visible y condiciones concretas en la ficha. |
| GDD-038 | Requisitos | Según el encargo, saldo, objetos, trabajos previos, horario, XP, acceso a zonas o, en el futuro, reputación. |
| GDD-039 | Recompensas | Dinero, XP y objetos, con posibilidad futura de desbloqueos, reputación y logros. |
| GDD-040 | Fallo | Cada ficha incluye un apartado de penalizaciones, incluso si indica «ninguna». Definir por causa las pérdidas de XP, dinero u otras consecuencias, el tratamiento de objetos según GDD-064 y la posibilidad de reintento. Aplicarlas una sola vez por intento fallido. Las penalizaciones nunca generan deuda. |
| GDD-041 | Abandono | MIS-001 es obligatoria desde el inicio. MIS-002 y MIS-003 son necesarias para acceder al bloque de repetibles, pero se pueden posponer antes de aceptarlas. Las ofertas posteriores también se pueden rechazar. Una misión activa solo termina por éxito, fallo o caducidad. |
| GDD-042 | Repetición | Diseño manual con posibilidad de variar destinos, productos, condiciones y recompensas. En MIS-004 se repite siempre el mismo tipo de reparto con un destino aleatorio y una espera de 1 a 2 minutos reales tras cada entrega. MIS-005 requiere 2 minutos reales entre el final de un intento y la siguiente aceptación. En MIS-006 la espera es de 3 minutos reales. |
| GDD-043 | Ejecución | Interacciones sencillas, acciones físicas y futuros minijuegos. |
| GDD-044 | Oferta | Mostrar descripción, objetivos, coste, remuneración, plazo, dificultad, requisitos y penalizaciones. Si falla un requisito de aceptación, explicar cuál e impedir confirmar. |
| GDD-045 | Disponibilidad | Hay encargos permanentes, temporales o condicionados. La ventana para aceptar puede ser distinta del plazo para completar. |

### 05 · Economía y recompensas

| ID | Área | Decisión |
|---|---|---|
| GDD-046 | Moneda | Urbanitos es el nombre aprobado para el MVP. El saldo inicial es de 0 urbanitos. El símbolo queda pendiente. «CR» pertenece a las maquetas históricas. |
| GDD-047 | Saldo | Un solo saldo disponible. Al confirmar un préstamo, el jugador recibe el importe íntegro y puede gastarlo libremente. La deuda se muestra por separado. |
| GDD-048 | Ingresos | Principalmente misiones en el MVP. Más adelante, ventas, premios, actividades, trabajos, negocios e ingresos pasivos. |
| GDD-049 | Recurrencia | Sin gastos periódicos obligatorios al inicio. |
| GDD-050 | Deuda | Préstamos de 10 urbanitos en MIS-003 y de importe elegido en las misiones posteriores que requieren dinero. Límite conjunto de 33 urbanitos más 11 por cada 100 XP actuales, incluidos intereses. Interés del 10 % por préstamo, redondeado al entero superior. Cada préstamo se devuelve íntegro en ventanilla. Tras avisos cada vez más frecuentes, el banco intenta cobrar de oficio. Si falta saldo al intentar el cobro automático, aplicar una sola penalización de XP y cancelar la deuda de ese préstamo sin cobrar dinero. Regla provisional del MVP. Ver apartado 4. |
| GDD-051 | Precios | Precio fijo por producto en el MVP. Aplicar los precios aprobados en el apartado 4 y comprobar su equilibrio con las recompensas. Ver la evolución prevista para ventas en GDD-074. |
| GDD-052 | Remuneración | Cada misión fija sus reglas de pago. MIS-001 otorga 20 urbanitos y 10 XP al entregar el paquete. MIS-002 otorga 25 urbanitos y 15 XP por la caja, tanto en el interior como en el exterior. MIS-003 otorga 30 urbanitos y 20 XP, con el descuento del posible adelanto de la vecina. MIS-004 concede siempre 5 XP más un pago por distancia con plus nocturno. En MIS-005 la recompensa depende de la cantidad de bolsas y de la distancia, con plus de nocturnidad y sin premio por rapidez. MIS-006 paga el valor de los artículos entregados más una remuneración según variedad y unidades. La XP depende de la dificultad. Revisar el equilibrio junto con los precios en la prueba de juego. |
| GDD-053 | Gastos | Por cada producto, descontar de la cantidad solicitada las unidades propias aprovechables, hasta llegar a cero. Multiplicar solo las que faltan por su precio y sumar los importes pendientes. Verificarlo antes de aceptar y después de cada gasto. La compra válida actualiza conjuntamente el saldo, las unidades asignadas y el coste pendiente. No reservar saldo. Ver GDD-147. |
| GDD-054 | XP | Se empieza con cero XP. Se obtiene XP al completar trabajos. Puede perderse XP por una misión fallida o por impago bancario. Perder XP conserva todos los huecos y nunca obliga a descartar objetos. Sin niveles ni habilidades. |
| GDD-055 | Consulta | Consultar saldo disponible, préstamos activos y total pendiente, límite según experiencia y crédito disponible. Sin historial completo de operaciones bancarias en el MVP. |
| GDD-056 | Bonificaciones | Cada actividad puede prever premios adicionales por objetivos, cadenas o hitos, según la versión. |
| GDD-057 | Reventa | En versiones posteriores se podrán vender determinados objetos en comercios. |
| GDD-058 | Ritmo | Progresión moderada que permite ahorrar para compras importantes. |
| GDD-059 | Precios y salarios | Economía ficticia equilibrada por jugabilidad. |
| GDD-060 | Recuperación | MIS-001 y MIS-002 son gratuitas. En MIS-003, si falta dinero, orientar al banco. Si tampoco cabe otro préstamo de 10 más 1 de interés, la vecina adelanta al mercado los productos pendientes y su coste se descuenta de la recompensa. Los préstamos bancarios permanecen intactos. MIS-004 permite obtener ingresos de día y de noche sin coste inicial, con una espera de 1 a 2 minutos reales entre entregas y nuevas aceptaciones. |

### 06 · Inventario y comercios

| ID | Área | Decisión |
|---|---|---|
| GDD-061 | Capacidad | 10 huecos al empezar. Se desbloquea un hueco permanente la primera vez que se alcanza cada múltiplo de 100 XP. Cada umbral se premia una sola vez. Las ampliaciones compradas se suman aparte. Sin límite fijo. El primer hueco comprado cuesta 30 urbanitos. Cada compra posterior cuesta 15 más que la anterior. Guardar por separado las compras y los hitos de XP alcanzados. Ver UX-05C. |
| GDD-062 | Categorías | Alimentación, herramientas, materiales, encargos, documentos, coleccionables, objetos personales y futuras categorías. |
| GDD-063 | Unidades | Cada unidad ocupa una fila y un hueco, aunque haya varios objetos idénticos. |
| GDD-064 | Encargos | Al aceptar, proteger automáticamente solo las unidades necesarias de cada producto que el jugador ya lleva. Al adquirir más, proteger solo las que falten. El resto sigue libre. Las unidades protegidas no se pueden consumir ni descartar. La entrega retira las unidades asignadas. Si se falla o caduca el encargo, desbloquear y conservar las unidades propias, incluidas las compradas durante el intento. Retirar solo los objetos prestados por el encargo. |
| GDD-065 | Acciones | Cada objeto determina qué acciones admite. |
| GDD-066 | Alimentación | Se puede comprar, consumir y usar en encargos. Inicialmente no produce efectos sobre la salud ni otras estadísticas. |
| GDD-067 | Eliminación | Solo se pueden eliminar objetos que lo permitan y que estén libres de protección. |
| GDD-068 | Deterioro | Sin durabilidad ni caducidad iniciales. |
| GDD-069 | Acceso | Varias vías de acceso al mismo inventario. |
| GDD-070 | Establecimientos | Supermercados, cafeterías, restaurantes, ferreterías, farmacias y otros comercios especializados según la versión. |
| GDD-071 | Compra | El proceso depende del establecimiento. En Mercado Brisa, pulsar E junto al comerciante y elegir «Comprar» en su menú para abrir la lista de productos. |
| GDD-072 | Existencias | En el MVP, todos los productos del catálogo tienen existencias ilimitadas. No hay horarios por producto. La ficha de misión muestra el horario del comercio y, por separado, el plazo del encargo. Ver GDD-018 y GDD-148. |
| GDD-073 | Catálogo | Cada establecimiento mantiene el suyo. |
| GDD-074 | Precio de venta | Compra y venta tendrán precios independientes, con posible variación según comercio o interlocutor. La reventa queda fuera del MVP. |
| GDD-075 | Almacenamiento | Sin almacén adicional en la vivienda. |
| GDD-076 | Equipamiento | Uso directo de objetos y herramientas. Sin sistema de equipamiento. |
| GDD-077 | Representación | Iconos cuando proceda y modelos 3D únicamente si aportan valor jugable. En el MVP basta el listado. |

### 07 · Tiempo, salud y vivienda

| ID | Área | Decisión |
|---|---|---|
| GDD-078 | Reloj | Desde la creación de la partida hasta entregar con éxito MIS-003, el reloj del barrio marca las 10:00. Esto incluye los intervalos entre encargos, las cargas y los reintentos. El mercado permanece abierto, la luz es de mañana y las deudas no envejecen. Tras la entrega, el reloj parte de las 10:00 sin recuperar el tiempo previo. Cada 60 minutos de juego activo equivalen a 24 horas del barrio. |
| GDD-079 | Inicio | 1 de enero de 2027 a las 10:00 como referencia de partida, ajustable si se define otra fecha en la historia. Mercado Brisa está abierto y el comerciante disponible durante toda la introducción. |
| GDD-080 | Calendario | Calendario completo con posibilidad de incorporar estaciones y eventos especiales. El detalle visible del MVP queda por concretar. |
| GDD-081 | Control y pausas | La exploración con control del personaje, incluso dentro de un comercio, cuenta como juego activo. Pausa, diálogo, inventario por cualquier vía, catálogo, panel bancario, teléfono, mapa, transiciones, pestaña oculta o pérdida de foco suspenden el movimiento, el reloj y los plazos. Reanudar solo al recuperar el control, sin sumar el intervalo interrumpido. Un aviso que deja el control libre no pausa. Aplicar siempre GDD-078. |
| GDD-082 | Fuera de partida | El tiempo de juego no avanza mientras la partida está cerrada. Se restaura el instante guardado según GDD-102. |
| GDD-083 | Ciclo diario | Cambios de luz, farolas, escaparates, horarios, misiones, ambiente y actividad. Las sombras siguen la posición del sol. La actividad comercial varía con la hora y el número de NPC permanece constante. |
| GDD-084 | Clima | Tiempo despejado durante todo el MVP. El cielo incluye nubes decorativas, sol, luna y estrellas. Los cambios meteorológicos quedan para versiones posteriores. |
| GDD-085 | Salud | Indicador al 100 % sin causas de pérdida en la V1. La recuperación se definirá al ampliar el sistema. |
| GDD-086 | Necesidades | Hambre, sed y cansancio quedan pendientes de valoración futura. |
| GDD-087 | Salud agotada | Consecuencias aplazadas hasta diseñar las causas de pérdida. |
| GDD-088 | Apartamento | El personaje recibe un estudio pequeño y gratuito de una sola estancia. |
| GDD-089 | Utilidad | En el MVP y la V1 se utiliza como punto de inicio y carga. |
| GDD-090 | Guardar | Se puede guardar desde cualquier lugar únicamente cuando no hay una misión activa. Ver GDD-101. |
| GDD-091 | Descanso | Acción futura opcional para adelantar el reloj. Se revisará junto con el sistema de salud. |
| GDD-092 | Propiedades | Posibilidad futura de comprar mejores viviendas. |
| GDD-093 | Reaparición | La carga utiliza la vivienda propia más cercana a la última ubicación guardada. En el MVP siempre será el apartamento inicial. |
| GDD-094 | Interiores | En la vivienda y en Mercado Brisa, acercarse a la puerta muestra la acción disponible. Pulsar E inicia un fundido breve a negro y el paso directo entre el interior y la calle, en ambos sentidos. Aparecer en un punto libre al otro lado. El establecimiento cerrado impide entrar. Quien ya esté dentro puede terminar su visita y salir. Ver apartado 4. |
| GDD-095 | Sueño y encargos | Cuando se implemente el descanso, cada misión determinará su compatibilidad. |

### 08 · Guardado y persistencia

| ID | Área | Decisión |
|---|---|---|
| GDD-096 | Capacidad | Tres ranuras de partida. |
| GDD-097 | Independencia | Se admite repetir un personaje en partidas independientes. |
| GDD-098 | Guardado | Manual y automático. |
| GDD-099 | Frecuencia | Autoguardar el resultado de cada intento al finalizar por éxito, fallo o caducidad, incluso si la penalización es nula. Aplicar primero la recompensa o penalización, actualizar el inventario y cerrar el encargo. Resolver después los cobros aplazados y guardar una sola vez el estado resultante. Nunca autoguardar una misión en curso. |
| GDD-100 | Puntos de guardado | Cada ranura dispone de un guardado manual y otro automático independientes. |
| GDD-101 | Misión activa | Desde la activación del encargo hasta que se resuelvan por completo su éxito, fallo o caducidad, bloquear el guardado manual, el automático y «Guardar y salir». Rige también para misiones sin plazo, repetibles y el tutorial. La pausa y la reanudación siguen disponibles. |
| GDD-102 | Recuperación temporal | Cargar en la vivienda correspondiente a la fecha y hora exactas del punto guardado, sin adelantar el día y sin misión en curso. Cada punto conserva juntos el saldo, la XP, el importe y la antigüedad de cada préstamo, los avisos y las penalizaciones ya aplicadas y el progreso de esa partida. Al cargar un punto posterior al impago, el préstamo cancelado sigue cerrado. No repetir el desembolso, el interés ni la penalización. |
| GDD-103 | Ficha | Nombre, miniatura generada a partir del modelo jugable, fecha del guardado, tiempo jugado, saldo, XP, día y hora del juego y distrito. |
| GDD-104 | Gestión | Crear, cargar, eliminar y renombrar partidas. |
| GDD-105 | Persistencia | Solo navegador en MVP y V1. Sin importación, exportación de partidas ni sincronización en esta fase. |
| GDD-106 | Compatibilidad | Conservar partidas entre versiones siempre que sea técnicamente asumible. |
| GDD-107 | Recuperación | Conservar una copia del último guardado válido. |
| GDD-108 | Confirmaciones | Pedir confirmación al eliminar una partida o sobrescribir un guardado manual. |
| GDD-109 | Salida | Con misión activa, ofrecer «Cancelar» y «Salir sin guardar». Advertir de la pérdida de todo el progreso desde el último guardado. Fuera de misión, ofrecer también «Guardar y salir». |

### 09 · Interfaces y experiencia de usuario

| ID | Área | Decisión |
|---|---|---|
| GDD-110 | Estilo | Mantener el diseño de las interfaces UX-01 a UX-11, con los ajustes funcionales aprobados. Ver la identidad visual de Urban Life en 07I. |
| GDD-111 | Menú principal | Escena 3D de Barrio Brisa con cámara fija. Nueva partida, continuar, cargar, configuración, ayuda y controles, créditos. |
| GDD-112 | Creación | Elegir el personaje viendo su modelo 3D jugable en reposo, su nombre editable, edad y descripción breve. Ver UX-08B y 07E.1. |
| GDD-113 | HUD | Salud, saldo, día y hora, minimapa, misión activa e interacción. La XP se consulta en el perfil. |
| GDD-114 | Distribución | Distribución de exploración validada en UX-01. Objetivo arriba a la izquierda, reloj y saldo arriba a la derecha, salud y teléfono abajo a la izquierda y minimapa abajo a la derecha. Posible configuración futura. |
| GDD-115 | Visibilidad | Indicadores permanentes y otros que aparecen según el contexto. |
| GDD-116 | Teléfono | Básico y ampliable por aplicaciones. |
| GDD-117 | Aplicaciones | El MVP incluye perfil y estadísticas, misión activa, mapa completo e inventario. En la V1 se añade Notificaciones según UX-11. |
| GDD-118 | Accesos | Teclado para desplazamiento, interfaces y acciones. Ratón para orientar la cámara y rueda para el zoom. R recentra. Todos los menús siguen siendo navegables con teclado. Las ayudas reflejan el dispositivo en uso. |
| GDD-119 | Encargos | Conversación con NPC y ficha detallada de oferta. |
| GDD-120 | Seguimiento | Objetivo actual en el HUD y detalle accesible desde la ficha. |
| GDD-121 | Inventario | En el MVP se muestra una fila por unidad con nombre y posición. Posteriormente, cuadrícula con categorías y detalle. |
| GDD-122 | Comercio | Lista de productos y precios en el MVP. |
| GDD-123 | Minimapa | Norte fijo. |
| GDD-124 | Avisos | El MVP muestra tarjetas temporales y avisos críticos persistentes mientras dure la incidencia. Al terminar el tutorial, una sola notificación especial sustituye al aviso ordinario de entrega. Sin pantalla de resumen. En la V1, el teléfono conserva hasta 20 mensajes importantes por partida. Ver UX-11. |
| GDD-125 | Pausa | Continuar, guardar, configuración, controles y volver al menú principal. |
| GDD-126 | Opciones | Sonido, controles, gráficos, pantalla, idioma y accesibilidad evolucionarán por fases. Para el MVP rige GDD-145. |
| GDD-127 | Aprendizaje | Un objetivo visible por paso. El jugador controla sus movimientos y la cámara dentro del recorrido guiado. En el mundo, mapa, diálogos y teléfono, mostrar solo la misión tutorial que corresponda. Al completar MIS-003, habilitar el bloque de repetibles. Cada oferta conserva sus requisitos. |
| GDD-128 | Idioma | El MVP se presenta en español. Preparar los textos para traducciones futuras. |

#### UX-01 · HUD de exploración validado para el diseño del MVP

Se conserva el tamaño relativo de los indicadores, el estilo de las tarjetas oscuras translúcidas, los colores y la distribución de la referencia [HUD urbano en Mercado Brisa](https://chatgpt.com/library?file_id=libfile_a9a7d85272cc8191833e304b44c19869&account_id=personal). El centro queda libre para ver al personaje y el camino. El minimapa circular mantiene el norte arriba y muestra la orientación del jugador. La XP se consulta en el perfil y puede aparecer en las recompensas.

En la primera partida de cada ranura, el objetivo inicial es «Sal del apartamento». Cada indicación sustituye a la anterior al cumplir el paso. Después de MIS-001, ocultar la tarjeta cuando no haya misión activa. Solo mostrar la tecla de interacción dentro del alcance del objetivo resaltado.

Verificar en Godot a 1280 × 720 con luz diurna y nocturna, con y sin misión y con el objetivo más largo. Comprobar que se distinguen los textos sobre escaparates iluminados, que el marcador señala el mismo destino en el mundo y el minimapa y que los indicadores no ocultan la interacción. El trazado del minimapa, la hora, las teclas y la moneda de la imagen son ilustrativos.

#### UX-02 · Diálogo sobre la escena de juego (funcionamiento aprobado)

El propietario ha confirmado la aproximación al comerciante y la indicación «[E] Hablar». Se descarta el reencuadre automático de los personajes. La anterior imagen del mostrador queda como referencia de una posible viñeta ilustrada, sin comprometer el aspecto de los modelos 3D del juego.

**Flujo aprobado para el MVP**

1. El jugador se acerca al NPC y pulsa E. En el caso del comerciante, elige la acción correspondiente en el menú de 07D. Se conserva la posición del personaje y la cámara, incluidos giro y zoom. El comerciante permanece en su lugar. El prototipo utiliza una captura de la calle a modo de fondo de prueba. En el MVP, el comerciante atiende en el mostrador dentro de la tienda.
2. Aparece una franja inferior con el interlocutor, una frase corta y las condiciones relevantes. Se mantienen reloj y saldo en su sitio. Se ocultan temporalmente los indicadores que compiten con el texto. Se pausan el movimiento y el reloj mientras se lee.
3. En el primer reparto, el comerciante presenta el encargo de MIS-001. Mostrar la dificultad, el coste cero, la ausencia de plazo, la recompensa de 20 urbanitos y 10 XP y el aviso de que la misión es obligatoria. Ver el diálogo en el apartado 4.
4. Durante MIS-001, Intro recibe el paquete una sola vez y marca el destino. Esc permite cerrar el diálogo y retomar la conversación. La guía y el reloj detenido se mantienen. El objetivo sigue pendiente y no se ofrece «Ahora no» como rechazo. En las demás ofertas, «Ahora no» o Esc cierran sin aceptar. La recompensa solo se abona al completar la entrega. E no confirma una oferta.
5. Se recupera el HUD y se reanuda el control con la misma cámara. Si hace falta más información, se puede abrir un panel a la derecha mediante «Ver detalles». También puede alojar un diálogo largo. Mantener una sola zona de decisión y evitar repetir el texto. En la prueba, Esc cierra primero los detalles y luego permite salir de la conversación. En los encargos de compra, mostrar por producto cuántas unidades se piden, cuántas se pueden usar y cuántas faltan. Indicar saldo, coste pendiente, horario si hace falta ir al comercio y penalizaciones. Consultar o rechazar la oferta deja los objetos libres. Al confirmar, volver a validar cantidades, saldo y viabilidad temporal antes de proteger las unidades. Nunca reservar dinero. En MIS-003 se permite confirmar con saldo insuficiente, sujeto a los demás requisitos. En las misiones con gastos indicar que existe financiación en el banco.

**Prueba de diseño**. El HTML adjunto simula la conversación sobre la captura original de la PoC. No contiene un NPC nuevo ni lógica de inventario o de juego. «Repetir prueba» solo sirve para comparar las opciones. Validar en Godot la legibilidad a 1280 × 720, la interacción a distintas distancias de cámara, la recuperación del foco de teclado y la ausencia de cambios de encuadre. Las viñetas quedan fuera del flujo habitual del MVP.

#### UX-03 · Teléfono de Barrio Brisa (diseño aprobado)

El teléfono se abre a la derecha sobre la misma escena de exploración. El personaje permanece visible y la cámara conserva su posición. El reloj y el movimiento se pausan mientras se consulta. En la pantalla inicial se ven el día, la hora, el saldo, el barrio y las cuatro aplicaciones de GDD-117.

| Aplicación | Sin encargo | Tras aceptar el primer reparto |
|---|---|---|
| Perfil | Nombre, barrio, XP, trabajos completados, saldo y salud. | No se suma experiencia ni dinero hasta la entrega. |
| Misión | Desde el apartamento, muestra el paso actual de la guía. Tras MIS-001, informa cuando no hay encargo activo. | Resume el objetivo, el plazo y la recompensa. Permite consultar el destino en el mapa. |
| Mapa | Muestra la posición, el mercado, la vivienda y la plaza con el norte arriba. | Destaca la plaza como destino de la entrega. |
| Inventario | Muestra el estado vacío. | Incluye una unidad protegida del paquete con acceso al encargo. |

**Controles de la maqueta aprobada**. T abre o cierra el teléfono. M abre el mapa directamente durante la exploración. Esc vuelve a la pantalla anterior o cierra el teléfono desde el inicio. La conversación tiene prioridad sobre los atajos del teléfono. Al cerrar cualquier vista se conservan los cambios de misión e inventario.

**Validación**. La maqueta de UX-03 arranca con el teléfono abierto para revisarlo. En el juego se abrirá a petición del jugador. Para comprobar los dos estados de las aplicaciones, cerrar el teléfono, hablar con E, consultar los detalles, aceptar y volver a abrir con T. En el MVP, verificar que cerrar el diálogo de MIS-001 conserva el objetivo y no da el paquete. Comprobar el rechazo con otra oferta. El nombre Álex, los valores económicos, la hora y el trazado del mapa son ejemplos. El mapa y el inventario se revisarán en UX-04 y UX-05. Se han aprobado el tamaño, la ubicación, la estética y la navegación del teléfono. La integración en Godot y las pruebas sobre la versión jugable quedan pendientes.

#### UX-04 · Mapa completo (diseño y navegación aprobados)

El mapa muestra una vista ampliada de Barrio Brisa con norte fijo y un panel de lugares a la izquierda. Se accede desde la aplicación Mapa, desde la ficha de misión o pulsando M durante la exploración. Esc vuelve a la vista de origen. Mientras está abierto se mantiene pausado el juego, igual que durante la consulta del teléfono.

- **Orientación.** El mapa y el minimapa comparten el mismo trazado y los marcadores. La flecha turquesa señala la posición del jugador. Al abrir se enfoca el destino actual o el primer lugar de la lista. ↑ y ↓ cambian la selección sin Tab previo. Intro marca o quita un destino libre. Esc regresa a la pantalla de origen. + y − ajustan el zoom. Solo al ampliar se muestran WASD para desplazar y 0 para ver todo el barrio. Se conservan el clic, la rueda y el arrastre como opciones.
- **Lugares.** Se puede consultar la ficha de Mercado Brisa, la plaza, la vivienda, la ventanilla bancaria y la zona de carga recorriendo la lista con flechas o tocando un icono. La ficha del mercado muestra un único horario para todo el catálogo y, si está cerrado, la próxima apertura.
- **Exploración libre.** Tras MIS-001, seleccionar un lugar muestra su ficha. «Marcar destino» dibuja la ruta turquesa, que puede quitarse o reemplazarse.
- **Encargo activo.** Al aceptar el reparto, la ruta dorada a la plaza sustituye a la marca manual. Se pueden consultar otras fichas sin perder el objetivo. La ruta del encargo tiene prioridad en el MVP.
- **Alcance de la maqueta.** Se abre directamente en el mapa para facilitar la revisión. El trazado, los horarios y las rutas son ilustrativos. No hay desplazamiento real ni cálculo dinámico de rutas. La escena de exploración sigue utilizando la captura de la PoC. En el MVP, la ruta guiada permanece fijada desde el apartamento hasta la entrega. Se puede consultar el mapa sin cambiar el destino de la guía. En la implementación, la cartografía deberá ajustarse a las calles y los accesos definitivos.
- **Prueba.** Marcar la vivienda y salir al HUD. Hablar con E, aceptar el reparto con Intro y abrir el mapa con M. Comprobar que la ruta de entrega se mantiene al consultar el horario de Mercado Brisa. Probar también el acceso mediante T y la aplicación Mapa.

#### UX-05 · Inventario (diseño aprobado en su variante UX-05C)

El inventario se consulta en el teléfono o con I durante la exploración. Se conserva el encuadre del juego. En la lista desplazable se muestran icono, nombre y posición de cada objeto. La selección se mantiene al consultar una misión y regresar. Al cambiar de objeto solo se presentan las acciones disponibles para ese objeto.

| Selección | Intro | Supr | Resultado |
|---|---|---|---|
| Unidad con candado | Consultar misión | Sin efecto | Identificar el encargo y ver el destino. Un producto propio y un objeto prestado se distinguen en el detalle. |
| Comida libre | Comer | Solicitar descarte | Se descuenta una unidad al consumir o confirmar el descarte. |
| Bebida libre | Beber | Solicitar descarte | Se descuenta una unidad al consumir o confirmar el descarte. |
| Lista vacía | Navegación de regreso | Sin efecto | Se indica que todavía no hay objetos. |

**Teclado y acciones.** ↑ y ↓ recorren la lista. Supr abre una confirmación con «Cancelar» seleccionado. ← y → permiten cambiar de opción e Intro confirma. Esc cancela el descarte o vuelve a la pantalla de origen. T cierra el teléfono fuera de la confirmación. Mantener pulsada una tecla de acción no consume ni descarta varias unidades. En entrada táctil se propone tocar filas y acciones o deslizar la lista.

**Reglas.** Cada unidad consumida, entregada o descartada libera un hueco. Comer y beber no alteran la salud en esta versión. Los artículos de misión quedan protegidos también en la lógica de inventario. Mostrar un candado en cada unidad asignada, incluso cuando haya otras iguales disponibles. La protección se aplica en el hueco que ya ocupa cada unidad. El excedente conserva sus acciones normales. No hay equipamiento, venta ni almacén doméstico en esta vista.

#### UX-05C · Huecos individuales y progresión

| Concepto | Regla de la maqueta |
|---|---|
| Inicio de partida | 10 huecos, saldo y XP a cero. |
| Unidad | Tres manzanas ocupan tres huecos y se pueden seleccionar individualmente. |
| Experiencia | Un hueco permanente por cada umbral nuevo de 100 XP. Volver a alcanzar un umbral ya premiado no genera otro hueco. |
| Compra | Un hueco por compra confirmada. La maqueta previa usa 20 CR por hueco. En el MVP, cobrar 30, 45, 60 urbanitos y así sucesivamente. Los huecos por XP no afectan al precio. |
| Capacidad | 10 + huecos desbloqueados por experiencia + huecos comprados. Sin tope fijo. |
| Misiones | Cada paquete y cada producto de entrega ocupa un hueco. Solo se protegen las unidades de misión. |

La capacidad se conserva por partida. Al ganar XP, se comprueba cuántos umbrales de 100 XP ha alcanzado el jugador. Si supera el número de huecos ya concedidos por experiencia, se añade solo la diferencia, incluso si una recompensa cruza varios umbrales. Una penalización reduce la XP actual sin modificar los contadores de huecos. La retirada de un objeto prestado al fallar una misión se rige por GDD-064 y solo afecta a la ocupación.

Guardar y restaurar por separado la XP actual, los huecos ya obtenidos por experiencia y los comprados. Al cargar, sumar ambos contadores a los diez iniciales. Con 205 XP y dos huecos ganados, una penalización de 15 XP deja 190 XP y los mismos 12 huecos. Al recuperar los 200 XP se mantienen los 12. Al alcanzar 300 XP por primera vez se obtiene el decimotercero. En este ejemplo no se han comprado ampliaciones.

**Inventario lleno.** Asignar productos que ya están en la mochila no requiere huecos adicionales. Comprobar el espacio antes del cobro o de la recepción de objetos nuevos. Si falta espacio, conservar el saldo. Bloquear la aceptación por falta de espacio solo cuando haya que recibir un objeto en ese momento. MIS-005 se puede aceptar con la mochila llena porque las bolsas se recogen después. Si el encargo ya está activo y no cabe una recogida, el jugador decide cómo liberar espacio y vuelve a intentarlo. Puede consumir, descartar un objeto libre o ampliar la capacidad. No se retira ningún objeto automáticamente ni se da por hecha la recogida. Los huecos se compran incluso con la mochila llena. Comprobar el espacio en cada recogida y evitar encargos que exijan simultáneamente más objetos de los que sea posible llevar.

**Simulación.** UX-05C se abre con 10 huecos ocupados, 90 XP y 60 CR ficticios. F simula terminar un trabajo repetible y ganar 10 XP y 20 CR. A abre la compra de un hueco. B intenta comprar una manzana. P intenta recibir un paquete. R desde el inventario restablece la prueba. El panel de simulación, sus atajos y los datos de ejemplo pertenecen solo a la maqueta. No hay persistencia en este HTML.

**Pruebas.** Comprobar que la primera pulsación de F eleva la capacidad a 11 y que al llegar a 200 XP se consigue otro hueco. Comprar dos huecos, verificar el cobro de ambos y su acumulación con la experiencia. Probar sin espacio la compra y el reparto. Consumir una manzana y recibir el paquete. Comprobar que las otras dos manzanas siguen disponibles y que el paquete no se puede descartar.

#### UX-06 · Mercado Brisa (aceptación provisional)

Se propone una compra por producto, con varias unidades si se desea. La maqueta utiliza la calle como fondo. En el MVP, la compra se abre dentro del mercado sobre la vista de juego. El catálogo ocupa la izquierda y el detalle de compra la derecha. La cabecera muestra la hora actual, el horario del comercio, el saldo y la capacidad libre. Para las pruebas se propone abrir de 08:00 a 20:00. El horario es orientativo. Los precios del apartado 4 se han aprobado para probar el MVP.

| Producto | Precio de prueba por unidad |
|---|---:|
| Pan | 3 CR |
| Agua | 1 CR |
| Manzana | 2 CR |
| Leche | 4 CR |
| Arroz | 5 CR |
| Zumo | 3 CR |

**Flujo de compra**

1. El mercado cerrado impide entrar. Desde la calle se informa del horario y la próxima apertura. Dentro, acercarse al comerciante, pulsar E y seleccionar «Comprar» cuando las compras estén disponibles. Ver 07D. El catálogo pausa el reloj y los plazos según GDD-081. Cerrar el catálogo devuelve el control en el interior. Salir por la puerta finaliza la visita.
2. ↑ y ↓ recorren el catálogo. ← y → ajustan las unidades. Mostrar el horario una sola vez en la cabecera. Al llegar la hora de cierre durante la visita, mantener todos los productos disponibles y avisar «Puedes seguir comprando hasta salir».
3. Antes de confirmar se muestran el importe total, las unidades que ya lleva el personaje, el saldo previsto y los huecos que quedarían. Si falta espacio o queda una cantidad sin cubrir, se explica la causa y se bloquea el pago. La compra usa el saldo disponible, incluido cualquier préstamo ya ingresado. En MIS-003, si interviene la vecina, identificar las unidades cubiertas por ella y mostrar el descuento que se aplicará a la recompensa. El mercado no cancela ni modifica la deuda.
4. Intro abre la revisión con «Cancelar» seleccionado. → elige «Confirmar» e Intro ejecuta el pago. Esc vuelve sin comprar. Revalidar condiciones al confirmar. Cada transacción se completa íntegramente o se rechaza sin cobros ni entregas parciales. No se reserva saldo.
5. Tras el pago se muestra un recibo con las unidades, el total pagado, el saldo y el espacio reales. Cada unidad aparece por separado en el inventario. Con un encargo activo, mostrar cuántas unidades compradas quedan protegidas, cuántas quedan libres y qué falta por conseguir. Cuando la lista esté completa, señalar la entrega. I abre el inventario y Esc devuelve al catálogo. Esc desde el catálogo devuelve el control en el mercado.

**Validación de la maqueta.** La simulación arranca a las 10:00 con 20 CR, 10 XP, una manzana y una botella de agua. Una compra de dos panes cuesta 6 CR, deja 14 CR y 6 huecos libres. H alterna entre las 10:00, las 16:00 y las 21:00. La maqueta original es una referencia visual anterior a la revisión 1.21. En el MVP se debe poder comprar tanto pan como zumo a las 10:00 y a las 16:00, y también a las 21:00 si se permanece dentro desde antes del cierre. R en la tienda restaura los datos de prueba. Estas teclas de simulación quedan fuera del juego. Comprobar cancelación, saldo insuficiente, inventario lleno, mantenimiento del paquete protegido y ausencia de cobros duplicados. Siguen fuera de la maqueta el interior jugable, el ciclo de luz real, las ventas, el guardado y la asignación automática de artículos a una misión de compra.

#### UX-07 · Menú principal (aprobación provisional)

El menú de Urban Life se presenta sobre una escena 3D de Barrio Brisa con cámara fija. La captura de la maqueta UX-07 queda como referencia de composición. Se mantienen la distribución y la navegación aprobadas. El foco inicial depende de si existe alguna partida recuperable.

| Situación | Primera opción | Comportamiento propuesto |
|---|---|---|
| Primer acceso o sin partidas recuperables | Nueva partida | Mostrar también Configuración, Ayuda y controles y Créditos. Ocultar las acciones de carga hasta que haya una partida disponible. |
| Con partida recuperable | Continuar | Identificar al personaje y resumir el distrito, día, dinero y XP. Mantener Nueva partida y Cargar partida disponibles. |
| Regreso desde una opción | Opción utilizada | Recuperar el foco al pulsar Esc sin obligar a recorrer la lista de nuevo. |

↑ y ↓ seleccionan, Intro abre y Esc vuelve al nivel anterior. La maqueta original UX-07 alternaba dos escenarios con S. En UX-10 se retira esa tecla y se consulta el estado de las tres ranuras de UX-09.

En la maqueta original UX-07, la prueba conecta con las interfaces anteriores sobre una imagen estática del mercado. «Nueva partida» entra con el inventario vacío y sin saldo. La elección de protagonista, la aparición en casa, el guardado local, la pausa y la configuración completa se validarán en sus fases correspondientes. El control de volumen es ilustrativo y los créditos son provisionales. Volver al menú desde la calle con Esc en esta maqueta descarta los cambios de la sesión simulada.

#### UX-08B · Selección de personaje y nombre (aprobación provisional)

El jugador elige entre los dos protagonistas de GDD-149. Los ve de cuerpo entero, con la misma malla, proporciones, ropa, pelo, materiales y texturas que en la partida. Cada modelo reproduce su variante de reposo. Al cambiar de personaje se actualizan juntos el nombre propuesto, la edad y la breve descripción. Solo se puede editar el nombre. El jugador puede girarlo para comprobar cómo lo verá de espaldas durante la exploración. Ambos protagonistas tienen las mismas capacidades y condiciones iniciales.

**Un único modelo por personaje.** En Godot, el selector y el controlador del jugador instanciarán la misma escena visual a partir de un identificador estable del catálogo. La vista previa tendrá cámara propia y luz comparable a la del barrio de día. Usará un SubViewport para el personaje visible, sin activar desplazamientos ni colisiones del mundo. Cuando se requiera una miniatura para el teléfono o una ranura, se generará a partir del mismo recurso y se podrá reutilizar mientras la apariencia siga vigente. Se descartan los retratos dibujados a mano y la tarjeta adicional del HUD de la maqueta anterior.

1. Se propone ↑ y ↓ para alternar protagonistas al disponer de ambos. ← y → giran el modelo seleccionado. Se ocultarán las acciones que no estén disponibles.
2. Intro activa el campo de nombre y selecciona su contenido. Se permite mantener el nombre sugerido o cambiarlo. Se propone un máximo de 18 caracteres. Se rechazan los nombres vacíos o formados solo por espacios.
3. Intro confirma el nombre. Una nueva pulsación inicia la partida. Esc permite retroceder o cancelar la edición. Al escribir, las flechas mueven el cursor.
4. La partida empieza en la vivienda, con salud completa, diez huecos libres, 0 urbanitos y 0 XP. El nombre es independiente del identificador del modelo. El teléfono y los guardados conservan la identidad elegida incluso si se cambia el nombre de la partida.

**Alcance de UX-08B.** El HTML incluye el GLB original de Lu Arantes, de Kayque Rotondo, CC0 1.0, usado en la PoC v0.0.3. Muestra una pose del clip de reposo «parado» con iluminación aproximada. V abre una captura real de la calle para comparar y Esc regresa a la vista 3D. V es una ayuda de evaluación de la maqueta. Lu es la única referencia de esta prueba. Las fichas de Nico y Diego están aprobadas. Sus modelos 3D siguen pendientes. La calle es estática y no hay vivienda jugable ni guardado persistente en esta maqueta.

**Prueba de aceptación en Godot.** Revisar ambos modelos de frente, perfil y espaldas. Comprobar el cambio de edad, descripción y reposo al alternarlos. Iniciar una partida con cada uno, consultar el perfil, guardar y volver a cargar. Comprobar que se conserva el identificador de modelo aunque dos protagonistas tengan el mismo nombre. Verificar que cambiar la ropa de un modelo durante la producción actualiza el selector, la partida y las miniaturas sin redibujar recursos. Repetir las pruebas de nombre con tilde, nombre vacío y navegación sin ratón. La elección de ranura y el caso de tres ranuras ocupadas se describen en UX-09.

#### UX-09 · Gestión de partidas (aprobación provisional)

Cada ranura corresponde a una partida independiente. La columna izquierda muestra las tres ranuras, con nombre de partida, miniatura del modelo, nombre del personaje, día y tiempo jugado. A la derecha se distingue el punto manual del automático. Antes de cargar se indican la fecha, la hora, el saldo, la experiencia, el progreso de los encargos resueltos y el momento exacto en que se reanudará en el apartamento.

| Acción | Teclado | Resultado |
|---|---|---|
| Elegir partida | ↑ y ↓ | Mostrar su punto válido más reciente. |
| Comparar guardados | ← y → | Alternar entre los puntos disponibles de la misma ranura. |
| Abrir | Intro | Cargar el punto elegido o abrir el selector de personaje si la ranura está libre. |
| Renombrar | R | Cambiar solo el título de la partida. El nombre del personaje se conserva. |
| Eliminar | Supr | Advertir que se eliminarán ambos puntos y sus copias. Seleccionar «Cancelar» por defecto. |
| Volver | Esc | Regresar al menú principal o cerrar la confirmación. |

«Continuar» carga el punto válido más reciente de las tres ranuras. Renombrar una partida no modifica la fecha del guardado. «Nueva partida» propone la primera ranura libre. Si están ocupadas las tres, se abre la gestión de partidas y se explica cómo liberar una. Ninguna partida existente se sobrescribe al crear otra.

La pausa conserva el lugar, la hora y el tiempo restante del encargo. Cargar recupera en la vivienda el último estado elegido, con su fecha, hora, personaje, estadísticas, huecos adquiridos, objetos y misiones resueltas. Ningún punto nuevo contiene un encargo activo. Tras resolver un encargo se guarda automáticamente su resultado final, tanto si se ha cobrado como si ha fallado o caducado. Se actualiza el punto automático de esa ranura y se respeta el punto manual independiente. Salir sin guardar durante un encargo activo descarta el progreso desde el último punto y no equivale por sí mismo a resolver el encargo.

**Inicio de MIS-001.** Crear el punto inicial antes de activar la guía. Al entrar en el apartamento, mostrar el primer objetivo sin ofrecer otras actividades. Se mantiene la regla de guardado de la revisión 01. El encargo se activa al recibir el paquete y desde entonces no se guarda hasta resolver la entrega. Al recuperar cualquier punto previo a la recogida se vuelve al apartamento con la guía y el reloj detenido. Salir sin guardar no completa el reparto. Si no existe un punto válido, avisar de que se perderá toda la sesión.

Cada autoguardado registra qué misiones se han completado en esa partida. Tras MIS-001, cargar devuelve al jugador a casa con exploración libre, el reloj detenido a las 10:00, el paquete retirado y MIS-002 desbloqueada. Tras MIS-002, se recupera la partida a las 10:00, sin la caja y con MIS-003 disponible para aceptar. Solo tras MIS-003 se habilitan las tres repetibles. Cargar no vuelve a pagar recompensas, repetir el aviso de fin del tutorial ni activar automáticamente otro encargo.

Si un punto está dañado se intenta recuperar su copia válida anterior y se informa al jugador. La maqueta valida por separado los puntos de cada tipo. Un fallo de lectura del conjunto de datos o de escritura local activa el modo «Solo esta sesión» y evita sobrescribir datos desconocidos. La recuperación de un archivo completo dañado y la compatibilidad entre versiones deberán validarse en Godot.

#### UX-10 · Pausa y configuración (aprobación provisional)

Esc desde la calle abre la pausa y detiene el reloj y el movimiento del mundo. En otra interfaz, Esc cierra primero la capa activa. Se conserva la cámara. «Continuar» recibe el foco inicial. Las flechas verticales recorren el menú, Intro abre la opción y Esc vuelve al nivel anterior. El personaje queda visible entre las opciones de la izquierda y el resumen de la derecha. Se diferencia el estado actual del último guardado.

| Opción | Comportamiento |
|---|---|
| Continuar | Reanudar en el lugar y la hora actuales. |
| Guardar partida | Con una misión activa, deshabilitar la opción y mostrar «No puedes guardar mientras haya una misión activa». Sin misión, confirmar cualquier sobrescritura manual y conservar el punto automático. |
| Configuración | Ajustar el volumen general y la sensibilidad del ratón con ← y →. Alternar pantalla completa con Intro. Se mantiene una única calidad gráfica. En la maqueta de UX-10 el volumen se conserva sin audio y falta el ajuste de sensibilidad. |
| Controles | Mostrar las acciones disponibles y permitir volver con Esc. Las teclas para simular situaciones de prueba se retirarán en producción. |
| Volver al menú principal | Mostrar el último punto disponible y seleccionar «Cancelar» inicialmente. Durante una misión, deshabilitar «Guardar y salir». Si el jugador confirma «Salir sin guardar», descartar los cambios posteriores al último punto. Sin misión, permitir «Guardar y salir» y confirmar cualquier sobrescritura. Si falla la escritura, mantener la pausa e indicar la incidencia. |

**Recorrido propuesto para la maqueta.** En el primer inicio se abre la pausa de una sesión ficticia con dos ranuras ocupadas y una libre. En las siguientes aperturas, si se conserva el almacenamiento, se abre el menú principal. La tecla Esc permite reanudar, E e Intro aceptan el reparto, y F simula la entrega. En esta maqueta antigua, C simula una compra tras cobrar. Ese atajo pertenece solo a la maqueta. Para el MVP se aplica el menú único de 07D. Al volver al menú y comparar el guardado manual y el automático, se debe distinguir el estado anterior y posterior a la entrega. Probar también el borrado cancelado, el cambio de nombre y el intento de crear una cuarta partida.

**Límites de la prueba.** El HTML usa almacenamiento local propio de la maqueta. No toca partidas del juego ni importa datos de otros prototipos. La maqueta crea un primer punto manual al iniciar una partida y utiliza las 10:00. Su salto de día al cargar queda descartado para el MVP. La calle es una captura estática de la PoC, con Lu Arantes como única referencia para las miniaturas. La vivienda, los desplazamientos, el reloj dinámico, las misiones que bloquean el guardado, el audio y el comportamiento real en pantalla completa quedan pendientes de validación en el MVP. El encargo de la maqueta histórica permitía guardar. GDD-101 sustituye ese comportamiento en el MVP. Los datos y recompensas son ilustrativos.

#### UX-11 · Avisos, recompensas y mensajes del sistema (aprobación provisional)

El jugador debe reconocer qué ha sucedido, qué ha ganado o perdido y si necesita hacer algo. Durante la exploración se propone una tarjeta temporal en la esquina superior izquierda, bajo el objetivo cuando lo haya. Se mantiene la cámara y se deja libre el centro. La tarjeta conserva el control del personaje en manos del jugador y desaparece sin pedir confirmación.

| Situación | Respuesta de la interfaz |
|---|---|
| Aceptar el reparto | Actualizar el objetivo y el destino. Mostrar el paquete y la ocupación real de la mochila. No abonar la recompensa todavía. |
| Completar una entrega ordinaria | Retirar el paquete, abonar los urbanitos y la XP una sola vez, recalcular la capacidad y efectuar el autoguardado. Reunir pago, XP, posible hueco adicional y resultado del guardado en un solo aviso. |
| Completar MIS-003 | Mostrar solo la notificación especial del apartado 4 sobre la partida. Sin pantalla de resumen, estadísticas acumuladas, botones, confirmación ni tarjetas adicionales de recompensa, guardado correcto o desbloqueos. Mantener el aviso crítico si falla el guardado. |
| Ganar capacidad | Indicar cuántos huecos nuevos se han ganado y el total con los comprados. Al recuperar XP hasta un umbral ya premiado no se muestra ningún aviso de ampliación. |
| Comprar, descartar o ampliar | Mantener el recibo o la explicación en la pantalla donde se realizó la acción. Evitar una segunda confirmación al salir a la calle. |
| Falta de espacio, saldo u horario | Explicar qué impide la acción e indicar cómo resolverlo en el lugar donde se intenta. Al intentar aceptar un encargo inviable, explicar si falta dinero o si el horario del comercio y el trayecto impiden comprar a tiempo. |
| Fallo o caducidad | Avisar del plazo próximo cuando proceda. Una vez resuelto el intento, indicar el motivo, la penalización aplicada, los objetos prestados retirados, los productos propios desbloqueados y el resultado del autoguardado. El reparto tutorial sigue sin plazo. |
| Guardado fallido | Informar del fallo sin anunciar éxito. Mantener visible «Solo esta sesión» si no se puede persistir el progreso. Aplicar las reglas de salida de UX-10. |
| Recuperación | Avisar de que se ha usado una copia anterior y pedir que se revise el progreso antes de guardar. |
| Ayuda económica en MIS-003 | Si falta dinero, esperar unos segundos y orientar al jugador a la ventanilla si cabe otro préstamo de 10 urbanitos más su interés. En caso contrario, indicar que hable con la vecina. Mantener el destino en la ficha de misión mientras haga falta. Ver apartado 4. |
| Deuda pendiente | Combinar recordatorios periódicos y avisos al producirse acontecimientos relevantes. Aumentar la frecuencia con la antigüedad. Agrupar los préstamos y distinguir el importe que se cobrará primero. Antes del cobro, advertir de la posible pérdida de XP. Al pagar o cancelar un préstamo, retirar sus recordatorios y actualizar el total de los demás. |

Distinguir los mensajes con icono y texto además del color. Las acciones destructivas permanecen en sus diálogos de confirmación. Se propone que el tiempo de lectura se detenga al pausar, consultar el teléfono o mapa, entrar en un diálogo o comercio y ocultar la pestaña. Al volver, mostrar solo el tiempo pendiente. Un resultado más reciente del mismo encargo sustituye al anterior. Los tiempos de la maqueta son provisionales, de 3,6 segundos para una recogida a 6,5 para un cobro y hasta 10 ante un fallo de guardado.

**MVP.** Cuando no hay novedades ni incidencias activas, la zona de avisos queda libre. Las tarjetas desaparecen al terminar su tiempo de lectura. El jugador no tiene que abrirlas ni marcarlas como leídas. No se guarda un historial ni aparece un contador. El saldo, los objetos y la experiencia siguen disponibles en sus pantallas aunque desaparezca la tarjeta. Si falla la escritura, el indicador «Solo esta sesión» permanece mientras persista el problema. No se comunica que el progreso está a salvo hasta verificar la escritura.

**V1 · Notificaciones en el teléfono.** La tarjeta temporal y el mensaje almacenado tienen ciclos independientes. Cada partida mantiene sus propios mensajes y estados de lectura entre sesiones.

| Evento | Comportamiento previsto en la V1 |
|---|---|
| Misión completada o fallida, o recompensa especial | Añadir un mensaje importante. Agrupar el resultado y sus recompensas si proceden de la misma entrega. |
| Recogida ordinaria, falta de espacio, comercio cerrado o autoguardado | Mostrar el aviso contextual sin añadirlo al historial. Los errores de guardado mantienen su indicador mientras sigan activos. |
| Hay mensajes sin leer | Mostrar su número junto al teléfono. Abrir el detalle de un mensaje lo marca como leído y lo conserva. Al llegar a cero, ocultar el indicador. |
| El jugador elimina un mensaje | Retirarlo de esa partida y actualizar el contador si estaba sin leer. |
| Se recibe el mensaje número 21 | Eliminar el más antiguo, incluso si sigue sin leer, y recalcular el contador. No hay caducidad por días de juego ni por tiempo real. |

**Tiempos de partida para la prueba integrada.** Probar 4 segundos para avisos ordinarios, 3 para un autoguardado aislado y 7 para el resultado de una misión o una recompensa especial. Cuando el guardado se incluye en el resumen de una entrega, se usa una sola tarjeta de 7 segundos. Probar también 7 segundos para la notificación especial de MIS-003, sin interrumpir el juego. Ajustar los tiempos al probar el MVP. El HTML conserva los tiempos experimentales indicados arriba.

**Prueba de UX-11.** El HTML usa datos de ejemplo independientes de UX-10. En la primera apertura se ve la calle. Pulsar E e Intro para aceptar el paquete y F para simular su entrega. La partida de prueba empieza con 145 CR y 90 XP. Debe quedar en 165 CR, 100 XP y 11 huecos de capacidad. Pulsar F otra vez no modifica el resultado. Revisar I y el perfil del teléfono. En un reparto sin cambio de capacidad, omitir la línea de ampliación.

N abre una galería de ocho avisos de prueba. Las flechas permiten compararlos y Esc vuelve a la partida. La galería no modifica la misión, el saldo, la experiencia ni los guardados. La recogida urgente, la caducidad y sus valores son ejemplos visuales. N y F son ayudas exclusivas de la maqueta. Los productos, pagos y términos horarios siguen sujetos a las decisiones de diseño.

**Validación pendiente en el MVP.** Observar si se identifica el cobro, la capacidad nueva y el estado del guardado sin una explicación previa. Probar lectura a 1280 × 720 con movimiento, luz diurna y nocturna, navegación con teclado, superposición con el HUD, contraste y duración. Verificar el funcionamiento del navegador y del almacenamiento real, incluidos el retorno a una pestaña oculta y los fallos de escritura.

#### Controles de todas las interfaces y plataformas

**Criterio de aceptación del MVP.** Probar WASD para caminar, Mayús para correr, ratón para orientar la cámara, rueda para acercar o alejar y R para recentrar. Todos los menús y acciones deben ser accesibles mediante teclado. Al abrir una interfaz se libera el ratón del control de cámara y al volver se conserva la orientación. Verificar que R no recentra mientras se renombra una partida.

**Diseño de interacción.** Al entrar en un menú, enfocar una opción útil y hacerla visible mediante un contorno. Cada pantalla consume sus propias acciones para impedir que el personaje se desplace mientras se consulta el mapa. Mostrar junto al control solo las teclas disponibles en ese estado. Si una misión fija el destino, retirar la acción para cambiarlo. Al volver, recuperar el foco de origen y evitar la activación doble por mantener pulsada una tecla.

**Propuesta de implementación en Godot.** Configurar las acciones de teclado en InputMap y los recorridos de foco de los controles. Un único manejador por acción actualiza el estado compartido por el mapa, el minimapa y el teléfono. Resolver las etiquetas de ayuda a partir de las asignaciones activas. Separar el dispositivo de entrada del sistema operativo. Una pantalla táctil puede estar conectada también a un equipo Windows.

| Acción | Navegador de escritorio y futuro Windows | Futura interfaz táctil |
|---|---|---|
| Seleccionar lugar | ↑ y ↓ | Tocar fila o punto del mapa |
| Marcar o quitar destino | Intro | Botón del lugar seleccionado |
| Ajustar zoom | + y − | Botones de zoom |
| Desplazar vista ampliada | WASD | Arrastrar |
| Restablecer vista | 0 | Ver todo |
| Retroceder | Esc | Volver o cerrar |

**Límite de alcance.** El MVP continúa en navegador local de escritorio. La maqueta de UX-04 comparte acciones y cambia las pistas del mapa al detectar toque o teclado. Para Windows queda pendiente exportar y probar el ejecutable. Para móvil quedan pendientes la adaptación de tamaños y zonas seguras, controles de movimiento y cámara, navegación táctil del resto de pantallas y pruebas en dispositivos. La orientación y las plataformas móviles concretas siguen abiertas.

Referencias de implementación para Godot: [InputMap](https://docs.godotengine.org/en/stable/classes/class_inputmap.html), [foco y navegación](https://docs.godotengine.org/en/stable/tutorials/ui/gui_navigation.html) y [eventos táctiles](https://docs.godotengine.org/en/stable/tutorials/inputs/input_examples.html#touch-events).

## 4. Propuesta jugable para validar el alcance

Las seis misiones tienen reglas aprobadas. Los precios, los tramos de dificultad de MIS-006 y los límites económicos sirven de base para las primeras pruebas. Los recorridos son propuestas de diseño. Se comprobarán en el escenario jugable.

### Escala de Barrio Brisa

Las velocidades comunicadas para Lu son 1,6 m/s al caminar y 4,5 m/s al correr. Con velocidad constante, sin aceleración, giros ni obstáculos, los tiempos serían los siguientes.

| Longitud real del trayecto | A pie | Corriendo | Reloj del juego a pie |
|---|---|---|---|
| 30 m | 18,8 s | 6,7 s | 7 min 30 s |
| 50 m | 31,3 s | 11,1 s | 12 min 30 s |
| 75 m | 46,9 s | 16,7 s | 18 min 45 s |
| 150 m | 1 min 34 s | 33,3 s | 37 min 30 s |

Un perímetro teórico de 1.200 m alrededor del cuadrado de 300 × 300 m llevaría 12 min 30 s caminando o 4 min 27 s corriendo. El tiempo real depende del trazado y de los accesos. La distancia acumulada en los recorridos de QA de la PoC no mide el ancho del barrio.

**Primera prueba de escala**. Conservar la calle comercial. Situar la salida del apartamento a unos 30–50 m andando de la entrada de Mercado Brisa y al primer destinatario a unos 40–70 m del comercio. Medir ambas rutas a pie desde las puertas, con sus cruces y obstáculos. Ampliar el barrio si los seis encargos acaban utilizando exactamente el mismo trayecto. Evitar construir suelo adicional para cumplir una superficie arbitraria.

#### Revisión 07A · Dimensiones aprobadas

**Barrio Brisa medirá 300 × 300 m desde el MVP.** Los 90.000 m² incluyen calles, edificios, jardines y espacios de ambientación. El núcleo de 150 × 150 m ocupa el cuadrante noroeste. La ampliación aporta 67.500 m² al este y al sur. El objetivo es que la versión 0.1 pueda reutilizar la distribución del MVP. Los recorridos parten de distancias peatonales y mantienen la escala de los elementos comunes. No aplicar un factor global a la escena ni a las distancias de misión.

#### Revisión 07B · Morfología híbrida aprobada

Combinar manzanas residenciales regulares, zonas comerciales abiertas y recorridos peatonales irregulares. El [plano de 300 m](https://chatgpt.com/library?file_id=libfile_8efbc8f0019881918c88dc8676cd8de7&account_id=personal) muestra una propuesta concreta. El [simulador de recorridos](https://chatgpt.com/library?file_id=libfile_9d3bb698c1f48191922fb248d589579f&account_id=personal) abre el MVP de 300 m y conserva las variantes de 100, 120 y 150 m para comparar. El encuadre se adapta a la superficie. Usar «Marcar núcleo de 150 m» para ver el límite anterior a la misma escala. Las teclas 1 a 6 seleccionan rutas y «Ver ruta de cerca» amplía el recorrido. La reproducción va a velocidad cuádruple. El indicador de tiempo usa la velocidad normal.

| Zona propuesta | Trazado y referencias | Uso en el MVP |
|---|---|---|
| Noroeste | Calle comercial, plaza, pista, paseo y talleres del núcleo anterior | Vivienda, mercado, ventanilla del banco, carga y tutorial |
| Noreste | Viviendas de Los Olmos, Jardines del Este y estanque con pasarela | Paseos, cruces peatonales y entregas de correo |
| Suroeste | Plaza de las Terrazas, soportales, diagonales y manzanas residenciales al sur | Varias opciones de recorrido y recogida de bolsas |
| Sureste | Almacenes, muelles de carga, aparcamiento y bulevar | Destinos exteriores para encargos repetibles y referencias para orientarse |

| Lado | Superficie total | Edificios | Buzones | Puntos de recogida |
|---|---:|---:|---:|---:|
| 100 m | 10.000 m² | 16 | 4 | 5 |
| 120 m | 14.400 m² | 23 | 5 | 7 |
| 150 m | 22.500 m² | 32 | 7 | 9 |
| 300 m · MVP | 90.000 m² | 98 | 14 | 19 |

**Alcance.** El tamaño y la morfología están aprobados. Nombres de zonas, ubicaciones y cantidades son propuestas. La huella de 18 × 12 m del mercado en el plano representa el edificio completo. Dentro se prepara una pequeña tienda de barrio según 07D. La calzada de referencia mide 6 m. Contrastar las medidas de puertas, aceras, fachadas, vehículos y mobiliario con la PoC. Solo el apartamento y el mercado tendrán interior jugable. La ventanilla del banco está en el exterior. Los iconos del plano representan destinos posibles de diseño. En el HUD se aplican las reglas de seguimiento de una sola misión.

| Misión | Itinerario de ejemplo en el barrio de 300 m | Metros | A pie | Corriendo |
|---|---|---:|---:|---:|
| MIS-001 | Casa → mercado → plaza, desde el inicio de la partida | 96 | 1 min | 21 s |
| MIS-002 | Mercado → carga → mercado | 192 | 2 min | 43 s |
| MIS-003 | Plaza → banco → mercado → plaza, con préstamo | 176 | 1 min 50 s | 39 s |
| MIS-004 | Carga → talleres → buzón del mirador del estanque | 234,7 | 2 min 27 s | 52 s |
| MIS-005 | Carga → soportales → terrazas → tiendas → carga | 227,5 | 2 min 22 s | 51 s |
| MIS-006 | Plaza → mercado → plaza, con saldo suficiente | 104 | 1 min 5 s | 23 s |

El tutorial permanece en el núcleo inicial. Para MIS-001 se proponen 44 m desde casa al mercado y 52 m de allí a la plaza. En MIS-003, acudir al banco añade 72 m al recorrido de ida y vuelta al mercado. En MIS-006, la cuenta atrás de compra se detiene al reunir la última unidad. El tiempo de la tabla incluye también el regreso al punto de entrega. Las cifras estiman exclusivamente desplazamiento exterior a velocidad constante.

**Prueba de MIS-005.** Los tramos del ejemplo suman unos 227,519 m. Aplicando la fórmula antes de redondear la distancia se obtienen 146 s. Caminar consume unos 142,2 s y deja 3,8 s para las tres recogidas y la entrega. Comprobar el itinerario practicable más corto, los tiempos de interacción y la necesidad de correr en Godot antes de fijar el plazo. Combinar rutas locales con otras que salgan del núcleo.

**Continuidad con la versión 0.1.** Se propone organizar los cuatro sectores en escenas independientes con coordenadas comunes, reutilizar modelos de edificios y mobiliario, y asignar identificadores estables a destinos y accesos. Probar primero el recorrido completo en geometría sencilla. Revisar la continuidad de las aceras, los límites físicos, las colisiones y el rendimiento en navegador, especialmente en las vistas largas y los cruces de sectores. El rendimiento de la PoC no garantiza el del nuevo escenario.

#### Límites de Barrio Brisa y ampliaciones futuras

**Decisión aprobada en 07B.** Combinar elementos naturales y urbanos para delimitar los 300 × 300 m. Los mapas futuros se diseñarán en versiones sucesivas y se conectarán al perímetro de Barrio Brisa o al de las zonas ya incorporadas. En el MVP solo es jugable Barrio Brisa. El paisaje exterior sirve de fondo y queda fuera de la superficie jugable.

**Propuesta de conexiones.** El [plano de límites](https://chatgpt.com/library?file_id=libfile_e55de7c2fcd48191a5d2c5beaecd39c8&account_id=personal) y la capa «Límites» del simulador muestran cuatro posibilidades. Las ubicaciones son orientativas. Cada una coincide con una calle y queda cerrada en el MVP. El origen de las coordenadas es la esquina noroeste del barrio. La primera coordenada crece hacia el este y la segunda hacia el sur, en metros.

| Referencia | Posición | Límite visible | Posible paso futuro |
|---|---|---|---|
| BR-N | (173, 0) | Talud arbolado | Túnel cerrado |
| BR-E | (300, 156) | Río y barandilla | Puente en obras |
| BR-S | (164, 300) | Vía ferroviaria con vallado | Paso ferroviario cerrado |
| BR-O | (0, 99) | Fachadas y patios entre edificios | Avenida en obras |

**Experiencia del jugador.** Hacer visible el cierre desde la aproximación. Ajustar la colisión al obstáculo y mantener la posibilidad de dar la vuelta. Los símbolos del plano son anotaciones de diseño. Evitar marcadores de destino y avisos de desbloqueo en los pasos cerrados. No generar rutas, puntos de aparición ni objetos de misión fuera del perímetro accesible.

**Al incorporar otro mapa.** Diseñar en esa versión el destino, su identidad, las condiciones de apertura y la transición según GDD-011 y GDD-013. Conservar la referencia del paso y emparejarlo con una llegada y un camino de regreso. Alinear anchura, orientación y altura de la calle y las aceras. Abrir únicamente el tramo correspondiente y comprobar el recorrido en ambos sentidos, el mapa, el guardado y la carga. Los cuatro pasos propuestos no fijan cuántos mapas habrá, su tamaño, su orden ni su fecha de apertura.

**Coherencia entre distritos.** El propietario tiene previstas posibles conexiones y temáticas. Revisarlas con él cuando se aborde cada ampliación, antes de asignar un destino al túnel, el puente, el paso ferroviario o la avenida. Comprobar si el relieve, el paisaje y la continuidad de las calles permiten enlazar ambos mapas directamente. Si el cambio resulta poco verosímil, valorar un mapa intermedio que haga gradual la transición. Definir su extensión y contenido en esa versión. El MVP conserva los pasos cerrados.

**Pruebas del MVP en Godot.** Recorrer los cuatro bordes y las esquinas andando y corriendo. Comprobar el contacto con barandillas, vallas, fachadas y cierres, la cámara al girar y el retorno sin atascos. Verificar que todas las ubicaciones de las seis misiones siguen siendo alcanzables.

#### Revisión 07C · Vivienda inicial del MVP

**Diseño aprobado.** El estudio es pequeño, gratuito y humilde. La cama, la mesa y los demás muebles antiguos comparten una única estancia. Ambos protagonistas utilizan el mismo interior y la misma decoración en sus respectivas partidas. Cada ranura conserva sus propios datos. El personaje se mueve libremente con una cámara adaptada al espacio interior. La puerta es la única interacción con el escenario. No hay portal comunitario, escaleras, descanso ni almacenamiento adicional.

**Entrada y salida.** Al acercarse, la puerta se resalta y la indicación aparece sobre ella. Alejarse oculta la indicación. Se utiliza la acción de interacción del juego, asignada a E en teclado.

| Lado de la puerta | Indicación en la puerta | Resultado al pulsar E |
|---|---|---|
| Interior | [E] Salir | Fundido breve a negro y aparición en la acera, mirando hacia la calle. |
| Exterior | [E] Entrar | Fundido breve a negro y aparición dentro del estudio, mirando hacia un espacio libre. |

El fundido comienza únicamente con una pulsación nueva mientras la puerta está al alcance. Durante el cambio, consumir esa pulsación e impedir acciones repetidas. Con la pantalla en negro, colocar al personaje en un punto despejado y adaptar la cámara al destino. Recuperar la imagen y el control. Para volver a cruzar hace falta soltar la tecla y pulsarla de nuevo. Acercarse, tocar la puerta o mantener pulsada la tecla de avance no cambia la escena.

**Inicio, carga y regreso a pie.** Al empezar o cargar, aparecer dentro del estudio según GDD-102. En la primera salida, orientar la cámara hacia la puerta y mantener «Sal del apartamento» hasta que el personaje llegue a la calle. Volver a entrar a pie conserva la sesión, la misión y su progreso. La puerta no carga una partida ni fuerza un guardado. Si la guía de MIS-001 sigue en curso, mantener el objetivo pendiente y señalar la salida desde dentro sin reiniciar el reparto.

**Criterios de cámara para probar en Godot.** Acercar la cámara cuando una pared o un mueble obstruya la vista. Mantener visibles al personaje y la indicación de la puerta. Al salir, recuperar el zoom exterior cuando el espacio lo permita.

#### Revisión 07D · Mercado Brisa y banco

**Diseño aprobado para el MVP.** Ambos establecimientos tienen un rótulo físico legible, un icono propio en el mapa y una indicación al aproximarse. Resaltar solo el objetivo de interacción actual y retirar la indicación al alejarse. Mantener la cámara de juego al hablar.

**Mercado Brisa.** Tienda pequeña de barrio con un mostrador y estanterías alrededor de las paredes. Dejar libre el recorrido entre la entrada y el comerciante, único NPC del interior. Las estanterías contienen productos decorativos variados. Solo el catálogo de UX-06 determina los artículos a la venta y sus precios. Los objetos expuestos carecen de interacción individual.

| Situación | Indicación y comportamiento |
|---|---|
| Puerta exterior abierta | Mostrar «[E] Entrar» sobre la puerta. Al pulsar E, aplicar el mismo fundido breve y la misma protección frente a la doble pulsación que en la vivienda. |
| Puerta exterior cerrada | Mostrar el horario y la próxima apertura. Impedir la entrada. La recepción exterior de MIS-002 solo se prueba si se fuerza el cierre en QA. |
| Junto al comerciante | Mostrar «[E] Hablar». E abre un único menú contextual con las acciones disponibles. Comprar y consultar encargos parten del mismo menú. |
| Salida desde el interior | Mostrar «[E] Salir». Pulsar E inicia el fundido de salida. Si ha pasado la hora de cierre, se puede seguir comprando hasta salir. Revalidar el horario al intentar entrar de nuevo. |

**Menú del comerciante.** Se propone navegar con ↑ y ↓, elegir con Intro y cerrar con Esc. Una pulsación de E solo abre el menú. No acepta una misión, entrega un objeto ni autoriza un pago. Aplicar los siguientes ejemplos a las opciones visibles.

- Durante MIS-001, ofrecer «Primer reparto» para acceder al diálogo obligatorio. Cerrar el menú mantiene la guía y el encargo pendiente. Las compras se habilitan tras entregar el paquete a la vecina.
- Tras MIS-001, mostrar «Comprar» y, si corresponde, «Cajas de vuelta» para consultar la oferta de MIS-002. Durante la recogida, adaptar la opción al paso actual. Mostrar «Entregar caja» cuando se pueda devolver en el mostrador.
- «Comprar» abre el catálogo de UX-06. Las compras siguen disponibles durante otros encargos compatibles. Los artículos del catálogo mantienen las reglas de cantidad, precio, capacidad y confirmación vigentes.
- No ofrecer «Vender» en el MVP. La tecla C para comprar queda limitada a las maquetas anteriores.

**Banco.** Edificio bancario con un único empleado fijo en la ventanilla de la fachada. Atiende las 24 horas. Desde la calle, «[E] Hablar» inicia un diálogo breve. Al continuar se abre la interfaz bancaria sobre la escena de juego. El personaje permanece en la calle. Consultar el panel o salir de él no modifica el saldo ni la deuda.

| Sección | Información y acciones |
|---|---|
| Consulta | Saldo, deuda total con intereses, límite de deuda y capital que se puede solicitar. Distinguir el margen de deuda del importe prestable tras calcular el interés. |
| Solicitud | Habilitada durante misiones que requieran dinero y con crédito suficiente. En MIS-003 se solicitan 10 urbanitos y se devuelven 11. En misiones posteriores, elegir el importe dentro del límite. Mostrar principal, interés y total antes de confirmar. |
| Devolución | Mostrar los préstamos activos por separado. Elegir uno y confirmar su devolución íntegra si hay saldo suficiente. Se puede devolver después de la misión. |

Se mantienen las reglas de avisos, impago y guardado de la sección bancaria. No se añade un interior al banco.

#### Revisión 07E.1 · Identidad de los protagonistas

**Decisiones aprobadas para el MVP.** Los dos protagonistas son hombres de complexión estándar. Tienen edades aparentes distintas. Ambos acaban de llegar a Barrio Brisa para empezar una nueva vida. Cada uno tiene una biografía breve que explica su motivación. Comparten el estudio inicial, el tutorial, las habilidades y las reglas de progresión. Las partidas son independientes.

| Aspecto | Criterio de diseño |
|---|---|
| Proporciones y acabado | Mantener las proporciones de Lu Arantes y el estilo 3D low poly texturizado. Intentar pequeñas mejoras en rostro, cabello, ropa y texturas. |
| Vestimenta | Dar a cada uno un estilo distinto. Evitar accesorios. La ropa y el peinado deben permitir distinguirlos también de espaldas. |
| Movimiento | Compartir animaciones principales de marcha, carrera y giros. Introducir pequeñas variaciones corporales en reposo, sin alterar los controles ni las velocidades. |
| Expresión | Rostro estático en ambos personajes, sin parpadeos ni animación facial. |
| Selector | Mostrar el modelo real de juego en reposo, nombre, edad y descripción breve. Permitir girarlo y editar el nombre según UX-08B. Mantener la descripción válida si se cambia el nombre. |

**Objetivo visual flexible.** El 6/10 corresponde a la valoración del personaje de la PoC. Intentar alcanzar un 7/10 con ajustes sencillos en los nuevos modelos. Evaluar las siluetas y la ropa en la cámara habitual de juego y el acabado de rostro y pelo en el selector. Si el pulido adicional retrasa el MVP, perjudica la fluidez o afecta al movimiento, dejarlo para la versión 0.1. El 7/10 es una aspiración del propietario y no condiciona la entrega del MVP. Se mantienen los dos modelos originales previstos.

#### Revisión 07E.2 · Fichas individuales aprobadas

Se aprueba la opción A de las nueve filas para ambos personajes. El jugador puede cambiar el nombre al iniciar la partida.

| Rasgo | Nico | Diego |
|---|---|---|
| Nombre sugerido | Nico | Diego |
| Edad | 21 años | 30 años |
| Piel | Morena media | Clara cálida |
| Pelo | Negro, corto y rizado | Castaño oscuro, corto con raya lateral |
| Rostro | Ovalado, afeitado | Angular con barba corta |
| Prenda superior | Sudadera verde azulado con capucha bajada | Sobrecamisa terracota y camiseta cruda |
| Pantalón | Vaquero negro | Chino beige |
| Calzado | Zapatillas blancas | Zapatillas marrones |
| Reposo | Cambia el peso de una pierna a otra | Relaja los hombros y gira un poco la cabeza |

**Textos propuestos para el selector**

- Nico. «Es la primera vez que vive por su cuenta. Quiere ganarse sus primeros urbanitos y conocer el barrio calle a calle».
- Diego. «Ha dejado atrás un trabajo que ya no le gustaba. Llega a Brisa con ganas de probar distintos oficios antes de decidir a qué dedicarse».

**07E.3 aplazada.** Retomar el detalle visual y las referencias cuando se trabaje en los modelos. Comprobarlos entonces en Godot. El pulido opcional puede pasar a la versión 0.1.

#### Revisión 07F · Población de Barrio Brisa

**Aprobado para el MVP.** Añadir entre 10 y 20 habitantes decorativos a los cuatro NPC interactivos. Ambos grupos se contabilizan por separado. Los personajes decorativos permanecen en puntos fijos del exterior con animaciones de reposo. El comerciante sigue siendo el único NPC dentro del mercado. La vivienda permanece libre de NPC.

**Propuesta inicial de prueba.** Empezar con 15 decorativos, para un total de 19 NPC. Ajustar la cantidad dentro del intervalo aprobado tras probar el barrio en el navegador.

| Sector | Lugares sugeridos | Decorativos |
|---|---|---:|
| Noroeste | Plaza y paseo comercial, dejando libres los accesos al mercado y al banco | 4 |
| Noreste | Jardines y mirador del estanque | 4 |
| Suroeste | Terrazas y calles peatonales | 5 |
| Sureste | Bulevar y exterior de los almacenes | 2 |

**Comportamiento.** Reutilizar modelos compatibles con la línea visual aprobada. Variar colores de ropa, orientación y momento de inicio de las animaciones para evitar grupos idénticos o sincronizados. Mantener despejados los cruces, las puertas, los buzones y los puntos de recogida y entrega.

**Interacción.** Excluir a los decorativos de la selección de objetivos, los diálogos y las misiones. No muestran resaltado, indicación de tecla ni marcador de misión. Si están junto a un NPC interactivo, la acción disponible sigue correspondiendo al personaje que presta el servicio o participa en el encargo.

#### Revisión 07G · Iluminación y ambientación del MVP

**Decisiones aprobadas.** La ambientación sigue el reloj de GDD-078. Durante las tres misiones del tutorial y sus intervalos se conserva la luz de la hora de inicio. Al recuperar una partida se aplica la iluminación correspondiente al instante guardado.

| Aspecto | Comportamiento |
|---|---|
| Transición diaria | El color del cielo y la luz cambian de manera progresiva. Amanecer y atardecer tienen una apariencia diferenciada. |
| Noche | Mantener una iluminación equilibrada que permita distinguir al protagonista, aceras, bordillos, pasos de peatones y destinos desde la cámara habitual. |
| Farolas | Encender automáticamente al anochecer y apagar al amanecer. |
| Ventanas | Variar aleatoriamente las ventanas encendidas según la franja horaria. Evitar parpadeos y cambios continuos en una misma ventana. |
| Escaparates | Reducir la iluminación al cerrar cada comercio. El rótulo y el horario deben poder leerse desde la calle. El jugador que sigue dentro conserva la visita según 07D. |
| Cielo | Representar sol y nubes durante el día, luna y estrellas de noche. |
| Sombras | Actualizar la dirección de las sombras según la posición solar. El MVP no requiere sombras dinámicas de cada farola. |
| Meteorología | Mantener tiempo despejado. Las nubes son un elemento visual y no provocan cambios de tiempo. |
| Población | La misma cantidad de día y de noche. Con la propuesta de 07F se mantienen los 15 decorativos y los 4 interactivos. Los horarios de acceso a los establecimientos siguen vigentes. |
| Vehículos | Coches aparcados como parte del entorno. Mantener libres las rutas peatonales, puertas y puntos de interacción. Sin tráfico ni conducción en el MVP. |

**Criterios de prueba.** Para la iluminación de viviendas se propone mantener el mismo patrón por edificio, fecha y franja al recargar la partida. Los cambios de luz no alteran las horas de apertura ni el cálculo del plus nocturno de las misiones. Probar la legibilidad del recorrido a pie tanto en la plaza como en los jardines. Ajustar la iluminación con el perfil gráfico único del MVP.

#### Revisión 07H · Sonido y música del MVP

**Decisiones aprobadas.** La tabla recoge el comportamiento que se probará en el navegador. Quedan pendientes la selección de los archivos y el ajuste de los niveles de sonido.

| Elemento | Comportamiento |
|---|---|
| 1. Menú principal | Utilizar una melodía propia del menú. |
| 2. Exploración | Reproducir música ocasionalmente y dejar intervalos en los que se escuche el ambiente del barrio. |
| 3. Misiones | Elegir la música según el tipo de encargo, como reparto, recogida o compra. Se pueden reutilizar temas entre misiones del mismo tipo. |
| 4. Ambiente exterior | Diferenciar el paisaje sonoro según la zona y la hora del juego. |
| 5. Pasos | Distinguir caminar y correr. Ajustar la cadencia al movimiento y detener los pasos al parar. |
| 6. NPC | Mantener los diálogos en texto, sin voces ni vocalizaciones de los personajes. |
| 7. Interfaz | Usar efectos básicos para navegar, confirmar y retroceder. |
| 8. Notificaciones | Diferenciar los sonidos por importancia del aviso, de acuerdo con UX-11. |
| 9. Resultado de misión | Usar efectos breves distintos para éxito y fracaso. La caducidad que resuelve un encargo como fallido utiliza el efecto de fracaso. |
| 10. Interiores | Dar una ambientación propia al estudio y otra a Mercado Brisa. |
| 11. Sonido espacial | Las fuentes localizadas del mundo se perciben en la dirección correspondiente y pierden intensidad con la distancia. |
| 12. Configuración | Un único control de volumen general para música, ambiente, interacción y avisos, según GDD-145. |

**Propuesta para la primera prueba.** Usar la fuente de la plaza para comprobar la dirección y la distancia, aves diurnas y grillos nocturnos en los jardines, un frigorífico en la tienda y un ambiente doméstico tenue en el estudio. Hacer una transición suave entre ambientes al cruzar una puerta. Evitar que suenen a la vez dos temas de música. Mantener los sonidos de la interfaz y los avisos independientes de la posición del personaje.

**Coherencia con UX-11.** Toda la información necesaria para jugar debe seguir disponible con el volumen a cero. Se propone que el efecto de resultado acompañe al aviso correspondiente una sola vez. Al completar MIS-003, conservar la única notificación especial y evitar encadenar efectos de recompensa, guardado y desbloqueo. Un fallo de guardado se comunica por separado mediante el aviso crítico previsto.

**Recursos pendientes.** Probar las melodías que aporte el propietario y registrar su procedencia y condiciones de uso antes de incorporarlas. No se asigna todavía una pista concreta a ninguna escena.

#### Revisión 07I · Identidad visual aprobada

| Elemento | Decisión para el MVP |
|---|---|
| 1. Videojuego | Urban Life. Se conserva el identificador técnico del repositorio urban-life-game. |
| 2. Ciudad | Rivermont. |
| 3. Primer distrito | Barrio Brisa. |
| 4. Logotipo del juego | Componer el nombre con tipografía y un símbolo urbano propio. |
| 5. Interfaces | Mantener las maquetas aprobadas, incluidas las revisiones posteriores de interacción y contenido. |
| 6. Establecimientos | Usar logotipos ficticios propios, reconocibles en las fachadas. |
| 7. Señalización | Identificar las calles por su nombre y colocar señales de orientación en el barrio. |
| 8. Carga | Presentar una imagen de Barrio Brisa con un indicador de carga. |
| 9. Menú principal | Mostrar el menú sobre una escena 3D del barrio con cámara fija. |
| 10. Idioma | Español. |

**Aplicación.** La imagen de carga se utiliza durante la preparación de la partida. Las puertas del estudio y del mercado mantienen el fundido breve de 07C y 07D. La cámara fija se limita al menú principal. En la exploración se conserva el control de la cámara del jugador. Los archivos históricos mantienen sus nombres.

**Producción posterior.** Preparar la marca, los rótulos, los nombres de las calles, la imagen de carga y el encuadre del menú. Comprobar la legibilidad con el diseño de UX-07 y la navegación con teclado. Como propuesta para la primera prueba, emplear una captura del barrio jugable y mostrar un indicador animado si no se puede medir el progreso de carga.

### MIS-001 · Bienvenida a Brisa

**Diseño aprobado para el MVP.** El protagonista acaba de instalarse en Barrio Brisa. Sin dinero y en busca de su primer trabajo, se acerca a Mercado Brisa. El comerciante le ofrece un reparto para una vecina de la plaza.

| Aspecto | Decisión |
|---|---|
| Activación | Primera actividad de cada partida. Guía desde el apartamento y encargo activo al recibir el paquete. |
| Tipo y dificultad | Reparto único, obligatorio y muy fácil. Sin repetición ni abandono. |
| Objeto | Un paquete del comerciante. Ocupa un hueco protegido hasta la entrega. |
| Coste y plazo | 0 urbanitos. Sin límite de tiempo. Duración orientativa de 2 a 4 minutos reales, pendiente de medir. |
| Penalizaciones | Ninguna. El reparto no puede fallar ni caducar. |
| Recompensa | 20 urbanitos y 10 XP al entregar. Valores aprobados para las primeras pruebas de equilibrio. |
| Desbloqueos | Exploración libre, compras y oferta de MIS-002 «Cajas de vuelta». |

**Comerciante de Mercado Brisa**

> ¡Hola! No te había visto antes por el barrio. ¿Acabas de llegar?
>
> Me vendría bien que alguien llevara este paquete a una vecina que está en la plaza. Te pagaré 20 urbanitos por el recado.

**Vecina de la plaza al recibir el paquete**

> ¡Muchas gracias! Estaba esperando este paquete.
>
> Si estás buscando trabajo, seguro que encuentras a alguien por el barrio que necesite una mano.

**Decisión del propietario.** El reparto inicial es obligatorio y sin plazo. Al entregarlo termina la guía que limita la exploración. El reloj sigue detenido a las 10:00 hasta entregar MIS-003. El jugador puede explorar, comprar y aceptar por separado los dos encargos siguientes sin que cierre Mercado Brisa.

**Propuesta de recorrido para probar en el MVP**

| Paso | Único objetivo visible | Ayuda contextual |
|---|---|---|
| 1. Apartamento | Sal del apartamento | Orientar la cámara hacia la puerta. Mostrar WASD al empezar y mostrar «[E] Salir» sobre la puerta resaltada al acercarse. Esperar la pulsación antes de iniciar el fundido. |
| 2. Calle | Ve a Mercado Brisa | Marcar la entrada en el mundo y trazar la ruta en el minimapa. Permitir consultar el mapa sin exigir que se abra. |
| 3. Mercado | Habla con el comerciante | Resaltar al comerciante y mostrar «E · Hablar». Elegir «Primer reparto». Solo al confirmar la aceptación en el diálogo se recibe el paquete protegido y se actualiza el destino. |
| 4. Plaza | Entrega el paquete a la vecina | Marcar primero la salida del mercado y después la vecina. Al acercarse, mostrar «E · Entregar». |

**Límite propuesto.** Permitir pequeños desvíos, cruzar de acera, girar la cámara y rodear obstáculos. En los cruces que alejan del recorrido, reforzar el marcador hacia el objetivo. Si el jugador insiste, impedir el paso hacia las calles laterales y mostrar una indicación acorde al paso actual, como «Primero, ve a Mercado Brisa» o «Entrega el paquete en la plaza». Conservar siempre una salida hacia el destino. Evitar teletransportes, reinicios, penalizaciones y giros forzados. Posponer las compras y las interacciones ajenas al reparto hasta la entrega. Mantener disponibles pausa, controles y consultas útiles.

**Final del primer reparto.** Retirar el paquete, abonar una sola vez 20 urbanitos y 10 XP, cerrar MIS-001 y registrar su finalización. Abrir la exploración y las compras, mantener las 10:00 y habilitar únicamente la oferta de MIS-002. Autoguardar el resultado conforme a GDD-099. Incluir «Ya puedes explorar Barrio Brisa» en el aviso de recompensa.

### MIS-002 · Cajas de vuelta

**Diseño aprobado para el MVP.** El comerciante necesita recuperar una caja vacía que el transportista ha dejado en la zona de carga. El jugador aprende a localizar y recoger un objeto del escenario. Las recogidas de varias cajas se reservan para encargos de mayor dificultad.

| Aspecto | Decisión |
|---|---|
| Acceso | Tras completar MIS-001, hablar con el comerciante en Mercado Brisa durante su horario de apertura y aceptar el encargo. |
| Tipo y dificultad | Recogida única, fácil. Duración orientativa de 2 a 4 minutos reales, pendiente de medir. |
| Objeto | Una sola caja vacía. Ocupa un hueco protegido hasta la entrega. |
| Coste y plazo | 0 urbanitos, sin límite de tiempo. Se mantienen las 10:00. |
| Penalizaciones | Ninguna. Ni el cierre del comercio ni la falta de espacio hacen fallar el encargo. No se puede abandonar una vez aceptado. |
| Recompensa | 25 urbanitos y 15 XP. Revisar las cifras en las pruebas de equilibrio. |
| Desbloqueo | Presentar MIS-003 «La primera lista» como una oferta independiente. El jugador debe aceptarla expresamente. |

**Comerciante de Mercado Brisa**

> ¡Hola de nuevo! Me vendrías muy bien para otro recado.
>
> El transportista se ha dejado una caja en la zona de carga. ¿Podrías recogerla y traerla al mercado? Te pagaré 25 urbanitos.

**Recogida y devolución**

1. Al aceptar, marcar la zona de carga. Al acercarse, resaltar una sola caja y mostrar «E · Recoger».
2. Si la mochila está llena, mantener la caja en su sitio y pedir que se libere un hueco. Al recogerla, retirar la caja del escenario y proteger su unidad en el inventario. Repetir la interacción no añade otra.
3. Señalar al comerciante y entregar la caja dentro del mercado. A las 10:00 siempre está abierto.
4. Contingencia de QA si se fuerza el cierre desde fuera. Conservar el punto exterior de depósito de la caja. Si se fuerza la reapertura, volver a señalar al comerciante. Si el personaje ya estaba dentro, puede terminar la visita. Mantener una única entrega válida. Esta contingencia no se produce en el tutorial normal.
5. Al entregar, retirar la caja, liberar el hueco, abonar la recompensa una sola vez y cerrar MIS-002. Habilitar la oferta de MIS-003 y autoguardar sin activarla.

### Progresión del tutorial

| Al completar | Siguiente oferta | Estado de la partida |
|---|---|---|
| MIS-001 · Bienvenida a Brisa | Solo MIS-002 | Exploración y compras libres. Reloj detenido a las 10:00. |
| MIS-002 · Cajas de vuelta | Solo MIS-003 | A las 10:00 se puede seguir explorando y decidir cuándo aceptar la compra guiada. |
| MIS-003 · La primera lista | MIS-004, MIS-005 y MIS-006 a la vez | Tutorial completo. Arranca el reloj del barrio a las 10:00. Se puede elegir entre las ofertas que cumplan sus requisitos, siempre con una sola misión activa. |

### MIS-003 · La primera lista

**Decisión de diseño.** La vecina encarga la compra. Si el jugador tiene saldo suficiente, puede pagar normalmente. Si falta dinero al aceptar o se gasta durante el recorrido, la misión sigue activa. Pasados unos segundos, un aviso le indica que puede solicitar 10 urbanitos en el banco y que devolverá 11. Si el crédito disponible no permite este préstamo, el aviso lo dirige a la vecina. La ayuda forma parte de MIS-003 y no ocupa otra misión. El préstamo requiere aceptación expresa. Las condiciones aprobadas y las propuestas pendientes se distinguen a continuación.

**Cuándo ofrecer ayuda.** Al aceptar y después de cada gasto, actualizar primero el inventario y los importes según GDD-053. Comparar el saldo con el precio de los productos que todavía faltan. Si ya hay suficientes unidades, señalar la entrega aunque el saldo sea cero. La ayuda económica no cambia la protección de los objetos, el horario comercial ni los plazos del encargo.

**Ficha aprobada para el MVP**

| Campo | Decisión |
|---|---|
| Oferta | La vecina de la plaza ofrece un encargo único y fácil tras MIS-002. Se acepta expresamente. |
| Lista | Una barra de pan y una botella de leche. Precios de prueba de 3 y 4 urbanitos. Coste adicional de 0 a 7 según el inventario. |
| Compra | Si falta algún producto al aceptar, hay 10 minutos de juego activo para completar la lista. Comprobar antes la viabilidad de la compra y del recorrido de ayuda si procede. Mostrar el tiempo restante junto al objetivo. Al completar la lista, retirar la cuenta atrás. |
| Entrega | Al reunir ambas unidades, marcar a la vecina. Sin límite de entrega. Si ya se llevan ambas al aceptar, pasar directamente a la entrega. |
| Recompensa | 30 urbanitos y 20 XP, sujetos al equilibrado posterior. Descontar únicamente el adelanto que haya pagado la vecina al mercado. |
| Penalizaciones y reintento | Al caducar la compra se pierde el intento sin recompensa ni penalización adicional de dinero o XP. Liberar los productos propios, retirar solo los prestados, conservar las deudas bancarias, cerrar el intento y autoguardar. Las misiones repetibles siguen bloqueadas. Ofrecer un nuevo intento cuando sea viable, con el plazo completo si falta algún producto. El barrio sigue a las 10:00. |
| Progreso | La primera entrega correcta desbloquea juntas MIS-004, MIS-005 y MIS-006. Se mantiene una sola misión activa. |

**Criterio de implementación para probar.** Conservar los 600 segundos de compra ya previstos mediante un contador independiente del reloj del barrio. El HUD distingue «Barrio · 10:00» de «Compra · 09:59» tras un segundo activo. El aviso de falta de dinero a los cinco segundos usa también tiempo de control efectivo. Ambos respetan GDD-081. Con la lista cubierta desde el inicio se omite el contador. El plazo no afecta al regreso a la plaza.

**Diálogo propuesto para la vecina**

> ¿Me podrías traer una barra de pan y una botella de leche? Si llevas algo de la lista en la mochila, también me sirve. Te daré 30 urbanitos por el recado.

**Final del tutorial.** Al entregar por primera vez la barra de pan y la botella de leche, retirar las dos unidades asignadas, aplicar la recompensa una sola vez, cerrar MIS-003 y habilitar MIS-004, MIS-005 y MIS-006. Marcar el tutorial como superado, iniciar el reloj desde las 10:00 y autoguardar el resultado completo antes del siguiente avance de tiempo. El jugador conserva el control y puede seguir explorando. No se inicia otro encargo.

**Única notificación especial · Texto propuesto**

> **¡Ya formas parte de Barrio Brisa!**  
> Has completado tus primeros trabajos. Ya hay nuevos encargos disponibles en el barrio.

La tarjeta desaparece sola. No se abre un resumen del tutorial ni se superponen otras tarjetas de celebración. El saldo y la XP se actualizan en sus vistas habituales. Si el intento caduca, corresponde el aviso de fallo y se mantiene disponible el reintento.

**Propuesta de aviso inicial para la primera prueba**

1. Esperar 5 segundos reales de juego con control del personaje. No contar pausas, diálogos, menús ni tiempo con la pestaña oculta. Recalcular la cantidad que falta antes de avisar. Cancelar el aviso si ya no hace falta o si terminó la misión. Evitar repeticiones mientras persista la misma necesidad.
2. Mostrar una nota en la lista de compra. Para un pedido de 7 urbanitos y un saldo de 2, mostrar «Te faltan 5 urbanitos. Puedes pedir un préstamo en la ventanilla del banco». Mantener el destino consultable en el mapa y en la ficha si se pierde el aviso. Si no cabe el préstamo, sustituir el aviso por «Habla con la vecina. Puede dejar pagado lo que falta en el mercado».

### Banco de Barrio Brisa · Reglas aprobadas para el MVP

| Decisión | Regla |
|---|---|
| Atención | Un cuarto NPC fijo en la ventanilla exterior abierta las 24 horas del edificio bancario. El diálogo breve da paso al panel de operaciones de 07D. El MVP conserva dos interiores. |
| Acceso al crédito | Durante cualquier misión que requiera dinero. El jugador puede volver al banco para pagar aunque el encargo haya terminado. |
| Importe | En MIS-003 cada préstamo es de 10 urbanitos y se devuelven 11. Después, el jugador elige cuánto pedir dentro del margen disponible. |
| Desembolso | Al confirmar, el principal se suma al saldo y puede gastarse en cualquier cosa. El préstamo no se vincula a una compra ni se reserva para el encargo. |
| Interés | Por cada préstamo se calcula el 10 % del importe y se redondea el interés hacia arriba a urbanitos enteros. El total que se debe es el principal más ese interés. |
| Devolución | El jugador elige un préstamo y lo liquida entero en la ventanilla. Puede dejar otros abiertos. No se admiten abonos parciales. La entrega del pedido por sí sola no activa el cobro bancario. |
| Simultaneidad | Varios préstamos activos hasta un límite conjunto que aumenta con la experiencia. |
| Recordatorios | Combinar avisos periódicos y avisos por acontecimientos. Aumentar la frecuencia si la deuda persiste y anunciar el cobro automático con antelación. |
| Demora prolongada | Tras los avisos, intentar el cobro íntegro de cada préstamo. Si alcanza el saldo, cobrar el total sin perder XP. Si no alcanza, aplicar la opción A provisional que se describe a continuación. |

**Operación y guardado.** Antes de aceptar, mostrar cuánto se recibirá, el interés, el importe a devolver y la deuda total resultante y las consecuencias de retrasar el pago. Cancelar no cambia el saldo. Registrar cada préstamo por separado. Una compra cancelada, un fallo, una caducidad o el cobro de la recompensa no anulan el préstamo. El jugador puede saldar la deuda manualmente aunque ya no haya una misión activa. Solo se puede pagar con saldo suficiente para el importe confirmado.

**Impago · Opción A para el MVP, sujeta a la prueba de jugabilidad.** Solo al intentar el cobro automático, si falta saldo para cubrir el préstamo completo, mantener el dinero disponible, aplicar una vez la pérdida de XP y cancelar el principal y los intereses de ese préstamo. Retirarlo de la deuda activa, actualizar el límite según la XP resultante y dejar de emitir avisos por él. No volver a cobrarlo cuando el jugador reciba dinero. Los demás préstamos conservan sus propios importes y fechas. Un intento manual sin saldo únicamente muestra un aviso y deja la deuda intacta.

Durante un encargo se mantiene el bloqueo de guardado de GDD-101. El autoguardado del resultado incluye el saldo, la XP, las deudas y los avisos tal como quedan al resolverlo. Salir sin guardar recupera el estado completo del punto anterior. Fuera de una misión se propone autoguardar tras cada devolución manual, cobro automático o penalización bancaria. No mezclar operaciones entre ranuras. La deuda envejece con el reloj de la partida. El tiempo con el juego cerrado no cuenta. Los préstamos del tutorial empiezan a acumular antigüedad al entregar MIS-003, incluidos los que se conservan tras un intento fallido.

#### Ajustes bancarios para la primera prueba

El calendario de avisos, el cobro, la penalización y el aplazamiento quedan aprobados para el MVP. Se revisarán tras las pruebas de jugabilidad.

- **Límite aprobado para las pruebas.** Empezar con 33 urbanitos de deuda total, incluidos intereses. Sumar 11 por cada tramo completo de 100 XP actuales. Así caben tres préstamos del tutorial con 25 XP. Con 100 XP el límite pasa a 44. Al perder XP, respetar las deudas existentes. El margen para nuevos préstamos es como mínimo cero. Los huecos del inventario ya adquiridos son permanentes.
- **Interés.** Calcularlo una sola vez al conceder cada préstamo, sin recargos por cada aviso. En las misiones siguientes se puede pedir cualquier importe entero positivo cuyo total a devolver quepa en el margen disponible.
- **Avisos.** El primer recordatorio de deuda llega a las 24 horas del préstamo. El recibo inmediato de la operación es informativo. Agrupar avisos coincidentes y destacar el más antiguo. Integrar un recordatorio ya vencido en el aviso de una misión ordinaria si coinciden. Evitar duplicados al cargar. Cada préstamo conserva su antigüedad.

| Antigüedad del préstamo en tiempo de juego | Aviso o acción |
|---|---|
| 24 y 48 horas | Un recordatorio en cada hito. |
| 72, 84, 96, 108, 120 y 132 horas | Un aviso cada 12 horas. |
| 144, 150, 156 y 162 horas | Un aviso cada 6 horas. Indicar importe pendiente, tiempo restante y riesgo de perder XP. |
| 168 horas · 7 días | Intentar el cobro íntegro o aplazarlo si hay misión activa. Evitar un recordatorio adicional en ese instante. Equivale a 7 horas reales de reloj en marcha, aunque se repartan entre sesiones. |

**Penalización aprobada para el MVP.** Restar 5 XP por préstamo impagado, con un mínimo de 0 XP. Con esta regla, si quedan 3 XP, se pierden 3. Con 0 XP el préstamo también se cancela. Comprobar si en esas condiciones compensa endeudarse y dejar de pagar repetidamente. Si varios préstamos llegan a cobro a la vez, se propone resolverlos por orden de concesión, evaluar el saldo restante en cada operación y mostrar un único resumen con los importes cobrados, los cancelados y la XP realmente perdida.

**Si coincide con una misión activa.** Aplazar el cobro y la evaluación del saldo hasta resolver el encargo para evitar que un cargo automático provoque un fallo de misión. Avisar del aplazamiento. Aplicar primero el resultado del encargo, después los cobros pendientes y finalmente un único autoguardado. La devolución voluntaria sigue disponible.

**Financiación de MIS-006 aprobada.** Si el saldo no cubre los productos que faltan, se puede aceptar o continuar con crédito suficiente. Antes de aceptar, comprobar también la viabilidad del recorrido según GDD-148. Ningún préstamo se concede automáticamente. Si queda margen de deuda para 10 urbanitos, solo pueden recibirse 9 porque el interés también ocupa margen. No contar dos veces el capital que ya ha ingresado en el saldo. La ayuda de la vecina solo existe en MIS-003.

#### MIS-003 · Ayuda de la vecina aprobada

Si faltan fondos y el margen disponible no cubre otro préstamo de 10 urbanitos más 1 de interés, la vecina adelanta directamente al mercado el coste de los productos que todavía se necesitan. Se aplica también al reintentar con deudas anteriores. Antes de confirmar, mostrar qué productos cubre, cuánto costarán y la recompensa neta prevista. El jugador selecciona los artículos, confirma la compra y completa la entrega. No recibe efectivo ni se abre otro préstamo.

Descontar de la recompensa solo el coste que haya adelantado la vecina y hacerlo una única vez. Los productos de la mochila que ya sirven para el pedido cuentan como propios. No descontar por ellos. La ayuda no modifica el saldo adeudado al banco ni adelanta el desbloqueo de las repetibles. La recompensa bruta debe cubrir el coste máximo de la lista. Si el intento falla, se retiran los artículos aportados por la vecina que sigan pendientes de entrega y se conservan los del jugador conforme a GDD-064.

**Ejemplos con precios de prueba.** Con 2 urbanitos y una lista de 7, pedir 10 deja 12 disponibles y 11 de deuda. Tras comprar quedan 5 disponibles. La entrega abona los 30 urbanitos y la deuda sigue su curso. En otro intento, si el jugador tiene saldo cero, no puede pedir otro préstamo y la vecina cubre 7, el cobro neto es de 23 urbanitos. Ambos recorridos conceden 20 XP.

### Seis encargos del MVP

Las seis misiones tienen sus reglas aprobadas para el MVP. MIS-004, MIS-005 y MIS-006 se desbloquean juntas tras MIS-003 y se aceptan de una en una. Las cifras de calibración se distinguen de las decisiones del propietario.

El comerciante se sitúa en Mercado Brisa, la vecina junto a la plaza, el repartidor en la zona de carga y el empleado del banco en la ventanilla exterior. Se propone ubicar la ventanilla en la plaza. La plaza y la zona de carga se pueden resolver con puntos existentes. Los cuatro ocupan posiciones fijas. Como criterio delegado, generar una vez por partida su aspecto y nombre a partir de opciones compatibles con Lu. Conservar su identidad al cargar. La generación no cambia sus roles, los destinos ni los requisitos de misión. Los dos nuevos personajes seleccionables quedan fuera del recuento de NPC.

| Encargo | Clase | Tipo | Objetivo | Qué comprueba |
|---|---|---|---|---|
| MIS-001 · Bienvenida a Brisa | Única | Reparto | Hablar con el comerciante, aceptar el paquete y entregárselo a la vecina. | Aprender interacción, marcador, entrega y cobro. Sin gasto ni plazo. |
| MIS-002 · Cajas de vuelta | Única | Recogida | Recoger una caja vacía en la zona de carga y devolverla al comerciante o al punto exterior si el mercado está cerrado. | Recogida protegida y devolución sin esperas al cierre. |
| MIS-003 · La primera lista | Única | Compra | Conseguir una barra de pan y una botella de leche para la vecina. Comprar solo lo que falte. | Plazo de compra, ayuda económica, entrega sin límite y notificación especial. |
| MIS-004 · Correo del barrio | Repetible | Reparto | Llevar un sobre al NPC o buzón asignado al azar. | Trabajo sencillo las 24 horas, espera real entre intentos, pago según distancia y plus nocturno. |
| MIS-005 · Recogida urgente | Repetible | Recogida | Recoger de 2 a 4 bolsas en puntos predefinidos elegidos al azar y volver al repartidor. | Plazo y recompensa variables, gestión de espacio, plus nocturno y caducidad. |
| MIS-006 · Pedido de la semana | Repetible | Compra | Reunir la lista de la vecina. La variedad depende de la XP y se solicitan de 1 a 3 unidades por producto. | Crédito y saldo, plazo de compra variable, entrega sin límite y remuneración por cantidad y variedad. |

#### MIS-004 · Correo del barrio

**Diseño aprobado.** El repartidor de la zona de carga ofrece un sobre para un único destinatario. El trabajo sigue siendo fácil con independencia de la experiencia y del número de entregas. Siempre hay rutas exteriores que permiten ganar dinero de noche sin depender de la apertura del mercado.

| Campo | Decisión |
|---|---|
| Disponibilidad | Las 24 horas tras MIS-003, sin coste ni saldo mínimo, con una sola misión activa y respetando la espera entre repartos. |
| Recogida | Al confirmar la oferta, recibir un sobre protegido que ocupa un hueco. Si no cabe, mantener la oferta disponible hasta que el jugador libere espacio. |
| Destino y entrega | Elegir al azar entre NPC interactivos y buzones accesibles. Señalar solo el destino asignado. Mostrar «E · Entregar» ante el NPC o «E · Depositar» ante el buzón. Sin plazo ni penalización. Retirar el sobre, liberar el hueco, pagar y autoguardar una sola vez. |
| Recompensa | Pago en urbanitos según la distancia al destino, con un suplemento por nocturnidad. Siempre 5 XP por completar el reparto. |
| Repetición | Sin límite diario. Esperar entre 1 y 2 minutos reales desde la entrega antes de volver a aceptar MIS-004. Volver a hablar con el repartidor. Cada aceptación crea un intento distinto. |

**Criterios propuestos para la primera prueba**

- **Destinos.** Reutilizar un modelo de buzón en varios puntos del barrio. Incluir a la vecina y a otros NPC interactivos que sigan accesibles durante todo el encargo. Excluir al emisor y a todos los decorativos. Si existen alternativas, evitar repetir el último destino. Mantener el destino ofrecido al cerrar el diálogo y al volver a abrirlo. Garantizar al menos un buzón exterior accesible incluso de noche.
- **Distancia.** Medir el trayecto peatonal practicable desde la zona de carga hasta el destino. Clasificar las rutas en cortas, medias y largas tras medir el mapa. Los rodeos y el regreso al repartidor no aumentan el pago.
- **Nocturnidad.** Probar un 25 % adicional desde las 22:00 inclusive hasta antes de las 06:00, según el reloj del juego. Mostrar el importe total y el plus antes de aceptar. Fijarlos al aceptar para conservar el precio ofrecido aunque amanezca o anochezca por el camino.
- **Espera.** Empezar con 90 segundos reales de juego activo desde la entrega. El regreso al repartidor cuenta. Detener la cuenta al pausar o cerrar la partida y conservar el tiempo restante en el guardado. Mostrar «Próximo reparto en 0:42» al consultar la oferta. La espera solo afecta a MIS-004. Se puede explorar, comprar o aceptar otro encargo disponible.

| Trayecto de prueba | Día | Noche | XP |
|---|---:|---:|---:|
| Corto | 8 | 10 | 5 |
| Medio | 12 | 15 | 5 |
| Largo | 16 | 20 | 5 |

Los importes son urbanitos por entrega. Las tarifas, el horario del plus, la espera exacta y los puntos de destino se ajustarán con las pruebas.

#### MIS-005 · Recogida urgente

**Diseño aprobado.** El repartidor de la zona de carga necesita recuperar varias bolsas antes de que salga el siguiente envío. El jugador puede decidir en qué orden visitará los puntos de recogida. Debe regresar al repartidor con todas las bolsas antes de que se agote el tiempo.

| Campo | Decisión |
|---|---|
| Acceso | Tras MIS-003, repetible las 24 horas, sin coste inicial. La recogida nocturna lleva suplemento económico. |
| Oferta | Dificultad media. Elegir al azar entre 2 y 4 bolsas y asignar a cada una un punto distinto de una lista de ubicaciones predefinidas y accesibles. Mostrar los puntos, el tiempo, los huecos libres, la recompensa y la penalización antes de aceptar. |
| Inventario | Permitir aceptar incluso con la mochila llena. Cada bolsa ocupa un hueco protegido. Si falta espacio al recoger, mantener la bolsa en el escenario y permitir al jugador liberar un hueco y volver a intentarlo. No descartar objetos automáticamente. |
| Plazo | Desde la aceptación hasta la entrega de todas las bolsas. Depende de la cantidad y de la distancia del recorrido. Mostrar en el HUD el tiempo restante y el avance, por ejemplo «Bolsas 2/3». Retirar del mapa cada punto ya visitado con éxito y marcar al repartidor cuando estén todas. |
| Éxito | Retirar las bolsas y conceder una sola recompensa variable según cantidad y distancia, con plus nocturno. Acabar antes no aumenta el premio. |
| Caducidad | Si se agota el tiempo antes de la entrega, retirar las bolsas del intento del inventario y del escenario. Liberar sus huecos y restar 2 XP una sola vez, con mínimo de 0 XP. Sin recompensa ni multa económica. |
| Repetición | Tras el éxito o la caducidad, cerrar el intento, iniciar la espera de 2 minutos reales y autoguardar. La espera afecta solo a MIS-005. El jugador puede elegir otro encargo disponible, incluido MIS-004 del mismo repartidor. |

**Propuesta de calibración para el MVP**

- Medir las distancias a pie entre los puntos predefinidos. Calcular el recorrido practicable más corto que sale del repartidor, visita todos los puntos y regresa al origen. Con cuatro bolsas hay como máximo 24 órdenes de visita. Excluir combinaciones inaccesibles y comprobar que hay al menos cuatro ubicaciones válidas también por la noche.
- Calcular el tiempo en segundos reales de juego activo a partir de una velocidad de referencia de 2,5 m/s, más 8 segundos por bolsa y 30 segundos de margen. Redondear el resultado hacia arriba al segundo entero. Probarlo caminando y corriendo, con y sin espacio libre al inicio. Mostrar un aviso de espacio insuficiente sin bloquear la aceptación.
- Probar una tarifa de 8 urbanitos de base, más 4 por bolsa y 4 por cada 100 metros completos del recorrido de referencia. Para la XP, probar 4 puntos de base, más 2 por bolsa y 1 por cada 100 metros completos. Usar el mismo plus de prueba de MIS-004, un 25 % sobre los urbanitos entre las 22:00 y las 06:00. Fijar destino, plazo y premio al aceptar. No recalcular por desvíos, velocidad o cambios de hora.
- Para 3 bolsas y una ruta de referencia de 240 metros, la propuesta da 150 segundos, 28 urbanitos de día o 35 de noche y 12 XP en ambos casos. Es un ejemplo de equilibrio, pendiente de medir sobre el barrio.
- Aplicar el mismo criterio de pausa y guardado de la espera de MIS-004. Los 120 segundos corresponden al tiempo real de juego activo y son independientes de la velocidad del reloj urbano.

#### MIS-006 · Pedido de la semana

**Diseño aprobado.** La vecina de la plaza solicita una lista de productos. La ficha muestra las unidades que ya sirven, las que faltan, el importe pendiente, el plazo de compra, la remuneración y el riesgo de perder XP. El jugador puede aceptar o rechazar el encargo.

| Campo | Decisión |
|---|---|
| Pedido | El número de productos distintos depende de la experiencia. Pedir al azar entre 1 y 3 unidades de cada tipo. Se admiten productos propios anteriores. Cada unidad necesaria queda protegida al asignarla. |
| Tiempo | Plazo de compra variable según dificultad. Al reunir la última unidad pendiente, detener la cuenta atrás. Sin límite de entrega. Con la lista ya cubierta al aceptar, señalar a la vecina directamente. |
| Viabilidad | Aceptar si el saldo más el préstamo posible cubren las compras pendientes y el recorrido es viable. Mientras queden productos por adquirir, continuar aunque falte efectivo si aún cabe financiar la diferencia. No reservar dinero ni conceder préstamos de oficio. |
| Pago | Abonar el precio de catálogo de todas las unidades entregadas, incluidas las propias, más un importe según el número de productos distintos y la cantidad total. La XP cambia según la dificultad. El jugador asume el interés del banco. |
| Fallo | Si caduca la compra incompleta o el saldo y el crédito juntos dejan de cubrir lo pendiente, cerrar el intento sin recompensa. Descontar 2 XP una sola vez, con mínimo de cero. Conservar los productos propios, liberar su protección y mantener los préstamos. |
| Repetición | Tras éxito o fallo, iniciar una espera de 3 minutos reales para MIS-006 y autoguardar. La espera no bloquea otras ofertas. «Pedido de la semana» es el título del encargo. |

**Comprobación de fondos.** Primero actualizar el saldo y las unidades del pedido en una misma operación. Calcular cuánto falta por comprar y comparar ese coste con el saldo más el capital prestable. Si ya no falta nada, el jugador puede entregar con saldo cero. No hay fallo si la nueva compra consume el saldo pero también satisface el pedido. Si coinciden caducidad y falta de fondos, resolver una sola vez.

Para un margen de deuda que incluye intereses, restar la deuda existente al límite, con mínimo de cero. El máximo principal entero es la parte entera de multiplicar el margen por 10 y dividirlo entre 11. Esto respeta el redondeo del interés al alza. Al formalizar un préstamo, recalcular saldo y margen conjuntamente.

**Tramos aprobados para MIS-006.** Definir el pedido al presentar la oferta y conservar sus condiciones al aceptar. Medir la dificultad por tipos distintos y unidades totales. No aumentar las exigencias a mitad de un intento. Usar estos tramos en el MVP y contrastar los plazos durante las pruebas.

| XP al generar la lista | Tipos | Unidades totales | Huecos mínimos del personaje | Plazo de compra en minutos reales de juego activo |
|---|---:|---:|---:|---:|
| 0–99 | 2 | 2–6 | 10 | 6–8 |
| 100–199 | 3 | 3–9 | 11 | 7–10 |
| 200 o más | 4 | 4–12 | 12 | 8–12 |

- Probar una remuneración de 2 urbanitos de base, más 2 por tipo distinto y 2 por unidad, además del valor del pedido. Dar 3 XP de base, más 1 por tipo y 1 por unidad.
- Probar un plazo de 4 minutos reales de juego activo más 30 segundos por tipo y 30 segundos por unidad. Si la mochila está ocupada, el jugador decide cómo liberar espacio. Nunca generar un pedido que supere la capacidad total.
- Ejemplo con dos botellas de leche y un arroz. El pedido vale 13 urbanitos y el trabajo se paga a 12. Se reciben 25 urbanitos y 8 XP. Si ya se lleva una leche, solo hay que gastar 9. El plazo de compra propuesto es de 6 minutos y 30 segundos (4 minutos de base, 1 minuto por los dos tipos y 1 minuto y 30 segundos por las tres unidades).

#### Catálogo y equilibrio del conjunto

**Catálogo aprobado para el MVP.** Cada unidad ocupa un hueco. El mercado vende todo el catálogo durante su horario de apertura.

| Producto | Precio en urbanitos |
|---|---:|
| Agua | 1 |
| Manzana | 2 |
| Pan | 3 |
| Zumo | 3 |
| Leche | 4 |
| Arroz | 5 |

**Objetos exclusivos de misión.** Paquete, caja vacía, sobre y bolsa. No se venden en el mercado. Se aplica la protección de los objetos de encargo hasta que se resuelve la misión.

**Equilibrio económico aprobado para las pruebas de jugabilidad**

Al completar el tutorial sin gastos opcionales, deudas ni fallos, el jugador recibe 75 urbanitos brutos y 45 XP. La leche y el pan cuestan 7. El saldo resultante es 68 urbanitos. Comprar una unidad de cada producto del catálogo cuesta 18.

**Ampliaciones de inventario.** El siguiente hueco cuesta 30 urbanitos más 15 por cada hueco comprado anteriormente en esa partida. Los huecos obtenidos por XP son permanentes y no encarecen las compras. Con 68 urbanitos, comprar el primer hueco deja 38. Para comprar el segundo por 45 faltan 7 urbanitos.

Se enumeraron todas las combinaciones de la lista aprobada para MIS-006 con seis productos y de una a tres unidades de cada uno. Se supone mochila vacía, saldo cero, sin deuda anterior y un solo préstamo por el coste exacto, con interés del 10 % redondeado al alza. La comprobación de crédito usa el límite de prueba aprobado de 33 más 11 por cada 100 XP. Es un cálculo de diseño, pendiente de validación jugable.

| XP | Listas | Coste de compra | Deuda máxima con interés | Límite al entrar al tramo | Ganancia tras devolver el préstamo | XP por pedido |
|---|---:|---:|---:|---:|---:|---:|
| 0–99 | 135 | 3–27 | 30 | 33 | 9–17 | 7–11 |
| 100–199 | 540 | 6–36 | 40 | 44 | 12–24 | 9–15 |
| 200 o más | 1.215 | 9–45 | 50 | 55 | 16–31 | 11–19 |

Las 1.890 listas caben y se pueden financiar en esas condiciones. Con deudas previas, el banco puede denegar una parte del importe. El reparto gratuito de MIS-004 permite recuperar saldo. Si al aceptar ya hay productos, valorar solo una vez su coste al calcular el beneficio, aunque se hayan comprado en otro momento.

**Ritmo hasta el primer hueco por XP.** Desde los 45 XP del tutorial faltan 55. Sin penalizaciones se necesitan 11 entregas de MIS-004, 5 recogidas de MIS-005 iguales al ejemplo de 12 XP o entre 5 y 8 pedidos de MIS-006 según las cantidades. Comparar en el MVP el tiempo real por trabajo, incluidos recorridos y esperas, antes de fijar la rentabilidad por minuto.

**Dificultad progresiva**. Enseñar sucesivamente reparto, recogida y compra. Las tres repetibles se desbloquean juntas. Mantener MIS-004 sencilla en todas las repeticiones. Reservar cualquier aumento de dificultad para otros encargos. Identificar con claridad las ofertas urgentes. Tras el tutorial, conservar un trabajo básico accesible con saldo cero. No hay bonificación de velocidad, nivel ni habilidad por acumular XP. Para decidir el ritmo conviene observar cuándo domina el jugador el primer encargo.

### Reglas transversales de las misiones

**Ficha de misión.** Cada encargo debe indicar quién lo ofrece, dónde, cuándo se desbloquea, cuántas veces se puede repetir, la dificultad, los pasos, el coste inicial y pendiente, el horario del comercio cuando corresponda, las condiciones de entrega, los límites de tiempo y la recompensa. Incluir siempre un apartado «Penalizaciones» con una entrada por causa de fallo, el efecto exacto, el destino de cada objeto según su procedencia (GDD-064) y las condiciones para reintentarlo. Antes de aceptar, avisar de que el guardado quedará bloqueado hasta la resolución del encargo. Se aplica la regla común de GDD-101 sin excepciones por ficha. El jugador debe conocer estas condiciones antes de aceptar.

**Productos que ya lleva el jugador.** La ficha del encargo indica qué se debe entregar. La compra es un paso que se realiza solo si faltan unidades. La asignación de productos personales no sustituye la recogida de un objeto concreto que presta un NPC.

| Momento | Comportamiento esperado |
|---|---|
| Consultar la oferta | Calcular el coste de lo que falta. Si se cancela el diálogo, no cambia el inventario. |
| Aceptar | Marcar con candado las unidades necesarias que ya están en la mochila. Si la lista está completa, indicar «Entrega el pedido». El jugador sigue teniendo que entregarlo para cobrar. |
| Completar la lista | Al pagar, asignar solo las unidades que falten. Actualizar saldo y coste pendiente antes de comprobar si el encargo sigue siendo viable. El plazo de compra deja de aplicarse al completar la lista. El plazo de entrega, si existe, sigue vigente. |
| Entregar | Retirar una sola vez las unidades asignadas, liberar sus huecos y resolver el encargo. Las unidades sobrantes siguen en la mochila. |
| Fallar o agotar el plazo | Quitar el candado de las unidades propias sin alterar su ocupación. Retirar los objetos prestados por esa misión y liberar solo sus huecos. Resolver la penalización y autoguardar el estado final. |

**Dinero y tiempo.** Se proponen estos casos de prueba para corregir INC-01 e INC-02. Las cantidades son ilustrativas.

- En MIS-006, si faltan compras por 4 urbanitos y quedan 3 de saldo, el banco debe poder prestar al menos 1. Se requiere margen de deuda de 2 contando el interés. Si solo queda margen de 1, la oferta no se puede aceptar o, si el déficit aparece durante el intento, se pierde el encargo. Si se compra la última unidad por 4 con 4 de saldo, se puede entregar sin recurrir al banco.
- Si faltan varios productos del mismo comercio, basta una visita. Comprobar si se puede entrar durante la apertura y pagar antes de que venza el plazo de compra. Contar trayecto, posibles esperas, interacciones y margen de dificultad. Si el jugador sigue dentro al cierre, mantiene el acceso al catálogo. El margen mínimo se decidirá midiendo el recorrido de cada misión.
- Ante un fallo, resolver el intento una vez, desbloquear las unidades propias, retirar sus objetos prestados, aplicar la penalización, liberar la misión, autoguardar e informar de la consecuencia. Una segunda comprobación, incluida la carga del mismo estado ya resuelto, no vuelve a descontar dinero ni XP. La penalización económica nunca puede dejar saldo negativo.

**Cierre y transiciones.** Un establecimiento cerrado bloquea la entrada desde fuera. Si llega la hora de cierre con el jugador dentro, puede seguir comprando cualquier artículo hasta salir. Cerrar y volver a abrir el catálogo mantiene la visita. Al cruzar la puerta, aplicar el horario vigente a cualquier reentrada. El cierre comercial no detiene el reloj ni modifica los plazos de misión. Se mantienen las pausas de GDD-081.

Aplicar en la vivienda y en el mercado la interacción de puerta aprobada en 07C y 07D. Mostrar la acción en la puerta y esperar una pulsación de E antes del fundido breve a negro. Bloquear la entrada repetida mientras se cambia de escena y situar al personaje mirando hacia un espacio libre, fuera del punto que vuelve a activar la puerta. Si hay varios objetivos al alcance, se propone destacar solo uno, dando prioridad al que está delante y, en caso de empate, al más cercano. Mostrar la acción y su tecla. En una puerta cerrada, mostrar el horario.

### Evitar bloqueos

| Caso | Regla propuesta para validar |
|---|---|
| El mercado cierra y el jugador tiene saldo cero | Tras completar MIS-003, mantener un reparto exterior gratuito de noche. Si MIS-004 está en espera, indicar el tiempo restante. Anunciar la hora de reapertura. Doce horas de cierre equivalen a 30 minutos reales. |
| Tutorial en curso | Guiar hasta entregar el paquete. Después permitir explorar libremente y mantener las 10:00 hasta entregar MIS-003. Comprobar el acceso al mercado y que la espera entre encargos no desbloquea ofertas. |
| El jugador gasta el dinero de la compra | En MIS-003, avisar de la ayuda tras unos segundos y comprobar si cabe otro préstamo fijo. Si no cabe otro préstamo y falta dinero, indicar la ayuda de la vecina. En MIS-006 aplicar GDD-147 y perder el encargo solo si saldo y crédito no cubren la compra pendiente. No reservar dinero ni cobrar de nuevo unidades ya adquiridas. |
| El mercado cierra antes de que el jugador llegue | Mostrar la próxima apertura. Si aún queda tiempo, se puede esperar. El cierre por sí solo no hace fallar la misión. Si vence el plazo de compra y faltan unidades, se pierde el encargo. |
| Se intenta guardar durante un encargo con o sin plazo | Bloquear todas las vías de guardado y conservar intactos ambos puntos de la ranura. Permitir pausar. Al resolver el encargo, completar el cobro o la penalización y liberar la misión antes de permitir guardar. |
| El encargo se resuelve por éxito, fallo o caducidad | Aplicar el resultado y cerrar el encargo antes del autoguardado. Si la escritura falla, avisar y reintentar solo la escritura del estado final. Repetir la carga o el intento de escritura nunca duplica pagos, penalizaciones, objetos ni huecos. |
| Se pulsa «Salir sin guardar» | Volver al menú sin generar un guardado adicional. Mostrar qué punto de recuperación sigue disponible. |

## 5. Validación integral del MVP

**Decisión del propietario.** Todas las interfaces se volverán a evaluar dentro del MVP completo. Las pruebas aisladas permiten avanzar en diseño. La aceptación definitiva requiere probar la navegación, los tiempos, la legibilidad y el comportamiento conjunto en el juego real.

**Recorrido principal con teclado y ratón.** Desde un navegador sin guardados, crear una partida, elegir personaje, salir de la vivienda, orientarse con el mapa, hablar con el comerciante, completar el primer reparto, comprobar el cobro y el autoguardado, comprar, consultar el inventario, guardar, volver al menú, cerrar el navegador y recuperar la partida. Verificar la aparición en casa a la fecha y hora guardadas, la ausencia de encargos activos, el foco de teclado, el saldo, los huecos ocupados y la ausencia de premios o penalizaciones duplicados.

**Segunda pasada.** Probar la entrada al mercado cerrado de noche. Durante una visita, probar por separado una compra con fondos insuficientes y otra con la mochila llena. Comprobar que se entiende cada aviso y se puede volver al juego sin quedarse bloqueado. Revisar la lectura sobre fondos claros y oscuros y el manejo de cámara después de cerrar menús. Registrar las dudas del jugador antes de cambiar los diseños.

### Criterios por área

| Prueba | Resultado esperado |
|---|---|
| Nueva partida | Cualquiera de los dos nuevos modelos predefinidos puede comenzar en casa con nombre editable, saldo y XP a cero y salud al 100 %. Sin editor libre de apariencia. |
| Primer recorrido | Sin instrucciones externas, el jugador sale de casa, localiza el mercado, recoge el paquete y lo entrega. Probar un desvío en ambos trayectos y comprobar que la ayuda le permite volver al recorrido sin perder el progreso. |
| Fin del primer reparto | Esperar antes y después de recibir el paquete. El reloj sigue a las 10:00 y el mercado permanece abierto. Al entregar, comprobar 20 urbanitos, 10 XP, 10 huecos libres, acceso a las compras, reloj detenido a las 10:00 y exploración libre. Solo se ofrece MIS-002. Cargar el autoguardado no repite el pago. |
| Recogida de la caja | Probar con mochila llena, liberar un hueco y recoger. Pulsar dos veces y verificar una única caja protegida. Intentar descartarla. Comprobar que se bloquea el guardado hasta la entrega. |
| Continuidad durante MIS-002 | Al volver tras MIS-001 y MIS-002, comprobar las 10:00 y la única oferta siguiente. Esperar, entrar y entregar sin cierre. Probar por separado el depósito exterior solo con un cierre forzado en QA. |
| Fin de MIS-002 | Sin gastos previos, obtener 45 urbanitos, 25 XP y 10 huecos libres en total. Verificar el autoguardado. Tras cargar no se recupera la caja, no se duplica el pago y MIS-003 se puede posponer y aceptar después. Las repetibles siguen ocultas. |
| Fin del tutorial | Al entregar MIS-003 comprobar que se muestra una sola notificación especial y que el jugador sigue controlando el personaje. No aparece resumen ni se pide confirmación. Las tres repetibles se desbloquean juntas, sin activar ninguna. Cargar el autoguardado conserva los desbloqueos sin repetir el aviso ni el pago. |
| Arranque del reloj | Tras entregar MIS-003, cargar el punto automático a las 10:00. Tras 150 segundos activos deben ser las 11:00. Tras 3.600 segundos activos acumulados debe ser el 2 de enero a las 10:00. Repetir con pausas y pérdida de foco. |
| Plazo de MIS-003 | Sin productos previos, dejar caducar la compra. Verificar que no se pierde dinero ni XP por la caducidad, que los objetos propios quedan libres y que se puede reintentar sin desbloquear las repetibles. Completar la lista antes del límite y esperar más de 10 minutos activos antes de entregarla sin fallo. Comprobar las 10:00 durante los reintentos. Con ambas unidades al aceptar, omitir el paso de compra. |
| Pausas independientes | Con la compra incompleta, consumir 300 segundos activos, abrir el inventario 90 segundos y comprobar que restan 300. Repetir con las otras pausas de GDD-081 y dos causas superpuestas. Al consumir los 300 segundos restantes, caduca una sola vez. |
| Recompensa de MIS-003 | Confirmar 30 urbanitos y 20 XP cuando no hay adelanto y 23 urbanitos y 20 XP si la vecina cubre 7. Con pan propio y leche adelantada por valor de 4, verificar 26 urbanitos y 20 XP. |
| Aviso de MIS-003 | Probar saldo cero, déficit parcial y gasto imprevisto tras aceptar. Verificar que se puede seguir jugando y localizar al NPC sin activar otra misión. Con saldo exacto o productos suficientes no debe aparecer el aviso. Comprar una unidad necesaria actualiza su coste antes de comprobar el saldo. |
| Banco y saldo | Comprobar que rechazar no cambia nada y confirmar ingresa el principal una vez. Gastarlo en algo ajeno a la misión. Verificar que resolver la misión por sí solo no cancela la deuda. |
| Intereses y límite | Probar importes de 1, 10 y 11 urbanitos en misiones posteriores. Los intereses deben ser 1, 1 y 2 respectivamente. Probar subidas y bajadas de XP con préstamos en curso. Verificar varios préstamos, el límite exacto y el rechazo de una operación que lo exceda sin alterar saldo ni deuda. |
| Devolución y avisos | Verificar el pago manual sin misión activa, el rechazo por saldo insuficiente, el cese de avisos al saldar la deuda y la persistencia tras guardar y cargar. No duplicar desembolsos, intereses, devoluciones ni avisos. Probar en dos ranuras independientes. |
| Calendario de crédito | Simular los 12 avisos por préstamo desde la hora 24 hasta la 162, con guardado y recarga entre hitos. A las 168 horas, comprobar un único cobro o aplazamiento. Si coinciden varios avisos, agruparlos. Durante el tutorial comprobar antigüedad cero. |
| Cobro automático | Probar saldo exacto, superior e insuficiente, varios préstamos de distinta antigüedad y pérdida de XP próxima a cero. Si hay saldo suficiente, verificar que se cobra una vez sin penalización. Comprobar un cobro pendiente al pausar, cerrar, recargar y terminar una misión. |
| Impago con saldo insuficiente | Con una deuda de 11, saldo de 6 y 25 XP, usando la penalización de 5 XP, esperar saldo de 6, 20 XP y préstamo cerrado. Comprobar que al cobrar un nuevo encargo y recargar no reaparece el préstamo, no hay nuevos descuentos y cesan sus avisos. |
| Prueba de jugabilidad del impago | Repetir con 3 XP y 0 XP, varios préstamos y un descenso de tramo de crédito. Comprobar que se mantienen los huecos de inventario. Comparar pagar frente a dejar vencer la deuda con poca XP y registrar si la segunda opción se convierte en una fuente de dinero repetible sin coste apreciable. |
| Continuidad del tutorial | Agotar el margen y el saldo durante MIS-003. Comprobar que la vecina cubre solo lo que falta, no ingresa efectivo, no se duplica el descuento y no se cancela la deuda bancaria. Repetir con artículos propios y al reintentar con deuda previa. |
| Libertad y compromiso | El primer reparto sigue pendiente tras cerrar el diálogo. Hasta completarlo, las demás ofertas permanecen ocultas. Después es posible explorar y rechazar un encargo antes de aceptarlo. No se puede abandonar el aceptado ni activar otro mientras siga en curso. |
| Progresión | Las tres misiones únicas se completan una sola vez por partida. Se pueden repetir las otras tres, incluida una opción sin coste. Se aprecia el aumento de dificultad. |
| Economía | La compra actualiza saldo e inventario una vez. No hay saldo negativo, reserva automática de dinero, venta, equipamiento ni consumo accidental de mercancía protegida. Se comprueba que los trabajos repetibles sin coste permiten ahorrar para las misiones de compra. |
| Correo del barrio | Probar una entrega a un NPC y otra a un buzón. Impedir la entrega en otro destino y el cobro duplicado. Con las tarifas de prueba, una ruta media aceptada a las 05:59 paga 15 aunque se entregue a las 06:01. Otra a las 06:00 paga 12. Ambas conceden 5 XP cada una. |
| Población · 07F | Probar el barrio con 10, 15 y 20 NPC decorativos, manteniendo los cuatro interactivos. Comprobar la prioridad de interacción cerca de los grupos, la exclusión de decorativos en MIS-004, las seis rutas y la visibilidad de los accesos. Medir la fluidez en navegador desde la plaza y las terrazas. |
| Espera de MIS-004 | Con la propuesta de 90 segundos, regresar pasados 40 y comprobar que quedan 50 segundos reales. Guardar y cargar conserva lo que falta. Verificar que se puede consultar MIS-005 durante la espera y que la nueva entrega de correo solo se acepta al terminar la espera y sin otro encargo activo. |
| Recogida urgente | Probar 2, 3 y 4 bolsas en puntos distintos y recorrerlos en otro orden. Aceptar con la mochila llena, liberar huecos, recoger y volver al repartidor. Verificar que repetir una interacción no duplica bolsas ni pagos. Comparar la recompensa mostrada antes de aceptar con el pago real al cruzar el amanecer. |
| Caducidad y repetición de MIS-005 | Dejar caducar con parte de las bolsas y con todas antes de entregar. Verificar que desaparecen, que los objetos personales permanecen y que se descuentan solo 2 XP. Probar también con 1 XP. Comprobar la espera de 120 segundos tras éxito y caducidad, incluida la recarga de la partida. |
| Pedido cubierto | En MIS-006 con 0–99 XP, mochila llena, cinco manzanas y una botella de agua propias, saldo cero y mercado cerrado, consultar un pedido de dos manzanas y una botella de agua. Rechazarlo deja las seis unidades libres. Aceptarlo protege tres y deja tres manzanas libres. Entregar retira tres unidades, libera tres huecos y paga una sola vez. |
| Pedido parcial | En MIS-006 con 0–99 XP, pedir tres manzanas y un pan cuando el jugador ya lleva una manzana y un pan. Faltan dos manzanas de 2 urbanitos. Verificar que se puede aceptar con 4 de saldo o con saldo más capital prestable de al menos 4. Con espacio y fondos, comprar dos completa la lista. En otra prueba, comprar cuatro y comprobar que las dos sobrantes siguen libres. |
| MIS-006 · Límites | Probar los cambios de 99 a 100 y de 199 a 200 XP. Comprobar el pedido máximo con 12 unidades, una mochila parcialmente ocupada y productos previos. Confirmar que no se requiere comprar ampliaciones. |
| MIS-006 · Crédito y plazo | Comparar saldo más préstamo exactamente suficiente y un urbanito menos. Comprobar que un rechazo previo no resta XP. Durante el intento, si coinciden falta de fondos y caducidad, descontar solo 2 XP y autoguardar una vez. Reunir el último artículo a tiempo y entregar después del plazo de compra. Tras cada resultado verificar los 180 segundos de espera. |
| Productos al fallar | En MIS-006 con 0–99 XP, pedir tres manzanas y un pan. Llevar ya una manzana y comprar dos más. Dejar caducar el plazo de compra sin adquirir el pan. Al cargar el autoguardado deben quedar las tres manzanas libres. Una vez conseguida toda la lista, comprobar por separado que la entrega no caduca. En MIS-005 comprobar que una bolsa prestada desaparece al caducar y libera su hueco. |
| Cambio de hora | Al anochecer cambian el cielo, la iluminación de la calle, el sonido y la actividad disponible. La luz de los escaparates baja al cierre comercial. La hora se refleja en las ofertas y en el comercio. El jugador puede consultar el horario del comercio y esperar a que vuelva a abrir. Tras MIS-003 se mantiene una actividad viable durante la noche. Antes de completarlo se valida por separado el acceso al primer encargo. |
| Sonido · 07H | Probar el menú, el paso a exploración y los tres tipos de misión. Caminar, correr y parar. Acercarse a la fuente, rodearla y alejarse. Comparar jardines de día y de noche, entrar y salir de ambos interiores y comprobar los avisos de éxito, fallo y cierre del tutorial. Repetir con el volumen general a cero y verificar que se puede jugar mediante las indicaciones visuales. |
| Identidad · 07I | Verificar Urban Life, Rivermont y Barrio Brisa en las pantallas correspondientes. Comprobar que la imagen de carga y su indicador se distinguen del menú 3D de cámara fija. Revisar logotipos, nombres de calles, señales y textos en español. Probar teclado y contraste a 1280 × 720. |
| Iluminación · 07G | Comparar el mismo recorrido al amanecer, a mediodía, al atardecer y de noche. Comprobar sombras solares, farolas, ventanas, cierre del mercado y carga nocturna. Verificar que se conserva el número de NPC y que los vehículos aparcados no impiden ninguna de las seis misiones. |
| Vivienda · 07C | Con ambos personajes en ranuras distintas, probar la primera salida, el regreso y la carga. Acercarse y alejarse sin pulsar E. Mantener E pulsada al cruzar para comprobar que solo se produce un cambio. Verificar el indicador sobre la puerta, el fundido en ambos sentidos, la cámara junto a las paredes y la recuperación del control. Comprobar que volver a casa a pie conserva el progreso sin crear un guardado. |
| Mercado · 07D | Comprobar que solo hay un comerciante, que las estanterías son decorativas y que el acceso al catálogo se hace desde su menú. Probar E antes y después de MIS-001, la apertura sin compra accidental, la entrega de la caja y los dos sentidos del fundido. Verificar los rótulos, los iconos y las indicaciones al acercarse. |
| Banco · 07D | Probar el diálogo en la calle, el panel, la cancelación sin cambios, la solicitud fija de MIS-003 y una devolución posterior. Verificar que la pulsación inicial no confirma operaciones y que se mantiene la cámara exterior. |
| Horario comercial | Con saldo y huecos suficientes, comprobar que el catálogo es idéntico por la mañana y por la tarde. Entrar justo antes del cierre, esperar dentro, abrir y cerrar el catálogo y comprar después del cierre. Verificar que la misión puede caducar durante la visita. Salir y comprobar que la puerta impide volver a entrar hasta la apertura. |
| Navegación | El minimapa conserva el norte, el mapa sitúa al jugador y los marcadores se actualizan con el objetivo. Las cuatro aplicaciones del teléfono son accesibles. |
| Avisos | Comprobar que la zona de avisos queda libre en reposo, que el cobro se entiende con una sola tarjeta y que el fallo de guardado sigue visible aunque desaparezca la tarjeta. |
| Huecos permanentes | Con 12 objetos propios en 12 huecos, bajar de 205 a 190 XP. Autoguardar tras el fallo, recargar y verificar los 12 objetos y los 12 huecos. Volver a 200 XP sin premio duplicado. A 300 XP alcanzar 13 huecos. Repetir con ampliaciones compradas para verificar que se suman aparte. |
| Persistencia | Probar las tres ranuras, los dos tipos de guardado y la recuperación ante un punto dañado. Verificar que la carga conserva la fecha y hora y que no se mezclan las partidas. |
| Bloqueo de guardado | Probar el tutorial, una misión urgente y otra sin plazo. Comprobar que pausar y comprar no generan puntos. Salir sin guardar y cargar el punto anterior. Verificar tras éxito, fallo y caducidad que se actualiza el punto automático una vez por intento, se conserva el manual y se rehabilita el guardado. Cargar el automático y comprobar el resultado sin volver a aplicarlo. |
| Presentación | El HUD y las listas son legibles de día y de noche. La configuración ofrece volumen, sensibilidad y pantalla completa. El perfil gráfico es único. |
| Prueba local | Validar la exportación en navegador desde un servidor local con el mismo origen entre sesiones. Comprobar la carga tras cerrar y volver a abrir. Sin subida ni distribución. |

Para comparar el rendimiento con la PoC se propone repetir en Chrome visible a 1280 × 720 un recorrido de 120 segundos de día y otro de noche. Revisar la fluidez al encender farolas, cambiar de interior y pasar junto a los escaparates. Registrar FPS medios, P99 de tiempo entre fotogramas y pausas superiores a 100 ms. Los 60 FPS medios comunicados en la PoC corresponden a su escena y equipo de prueba. El rendimiento del MVP está pendiente de medir.

## 6. Decisiones de detalle pendientes

| Área | Propuesta de partida para revisión |
|---|---|
| Personaje seleccionable | 07E.1 y 07E.2 aprobadas. Detalle visual de 07E.3 aplazado. Verificar los modelos de Nico y Diego con el controlador validado cuando se produzcan. |
| Hora y calendario | DIS-01. Inicio el 1 de enero de 2027 a las 10:00. Probar GDD-078 y GDD-081 y decidir el detalle de calendario visible. |
| Actividad ambiental | Validar 07G en el navegador. Comparar visibilidad y fluidez de día y de noche con la misma población y coches aparcados. |
| Progresión y moneda | DIS-02 a DIS-06. Probar ritmo de avisos, antigüedad del cobro, cuantía de la pérdida de XP y gestión durante una misión. Evaluar la cancelación por impago en las pruebas del MVP. Calibrar las tarifas, rutas y plazos de MIS-004 y MIS-005. Medir el efecto de los tramos de MIS-006, los precios, el límite de crédito y las ampliaciones de inventario en el ritmo de progreso. |
| Audio | 07H aprobada. Seleccionar las melodías y efectos, comprobar su procedencia y permisos y probar la mezcla en navegador. |
| Partidas | DIS-10. Revisar archivos dañados, versiones, cierre accidental y conflictos entre pestañas. El punto manual anterior sigue accesible. Recuperarlo restaura su estado anterior, con independencia del resultado registrado en el punto automático. |
| Interfaces | UX-01 a UX-11 aceptadas provisionalmente, incluido el selector 3D de UX-08B. Validar todas juntas durante una partida completa del MVP. |

### Revisión integral posterior a 07I

**Correcciones realizadas.** El ejemplo de MIS-006 dura 390 segundos según la fórmula del apartado 4. Se han contrastado los intervalos de las 1.890 listas posibles, con 135, 540 y 1.215 combinaciones por tramo. Los casos de prueba de pedido cubierto y parcial ahora incluyen al menos dos productos distintos. La prueba de caducidad deja una unidad pendiente de compra. El menú principal sustituye el fondo estático de la maqueta por la escena 3D acordada. Estas comprobaciones son documentales y aritméticas.

**Decisiones operativas cerradas · revisión 1.45.** La validación en juego podrá motivar ajustes.

| Orden | Cuestión | Regla del MVP |
|---|---|---|
| 1 | Cierres en el tutorial | Mantener las 10:00 hasta el éxito de MIS-003. La exploración se libera tras MIS-001. No hace falta adelantar la hora ni esperar a la apertura. El plazo de compra se mide por separado. |
| 2 | Tiempo con interfaces y pérdida de foco | Aplicar GDD-081 al reloj y a los plazos, también dentro de los establecimientos. |
| 3 | Banco y cobros | Ventanilla exterior 24 horas. Aplicar el calendario y la penalización del apartado 4. Si vence durante un encargo, resolver primero el encargo y después el cobro, con un único autoguardado. |
| 4 | El plazo de MIS-005 deja poco margen al caminar y faltan los umbrales de distancia de MIS-004 y el margen de viabilidad de las compras. | Medir las rutas reales en Godot antes de cerrar las cifras. En MIS-005 comparar el tiempo de interacción con los 3,8 segundos que sobran a pie en la ruta de ejemplo. |
| 5 | Hay detalles de presentación y persistencia por concretar. | Usar «urbanitos» mientras falte símbolo. Tomar UX-03 como referencia para las estadísticas. Probar escritura fallida, recuperación, sesiones simultáneas y compatibilidad entre versiones. |

### Estado de las revisiones por pasos

Este registro recoge las revisiones anteriores. Para las decisiones operativas vigentes se aplica la revisión 1.45.

| Orden | Cuestión pendiente | Propuesta que se debe contrastar |
|---|---|---|
| 1 · Resuelta | INC-03 y DIS-10. Guardado durante una misión. | Opción D ampliada a todas las misiones. Ver GDD-099 a GDD-102 y GDD-109. |
| 2 · Resuelta | INC-01 y DIS-07. Penalización de XP con la mochila llena. | Conservar todos los huecos ya desbloqueados y premiar solo umbrales nuevos. Ver GDD-054, GDD-061 y UX-05C. |
| 3 · Resuelta | INC-08 e INC-09. Tutorial obligatorio y acceso inicial al mercado. | Opción B. Recorrido guiado hasta entregar el paquete. Reloj detenido hasta superar MIS-003. Ver GDD-078, GDD-079, GDD-127 y GDD-135. |
| 4 · Resuelta | INC-06. Horario comercial y disponibilidad del catálogo. | Horario único por establecimiento. Todo el catálogo sigue disponible hasta salir si el cierre ocurre durante la visita. Los plazos de misión son independientes. Ver GDD-018, GDD-072, GDD-148 y UX-06. |
| 5 · Resuelta | DIS-08 y DIS-09. Catálogo y productos pagados. | Se admiten productos anteriores y se protege solo la cantidad pedida. Al fallar se conservan las unidades propias y se retiran los objetos prestados por el NPC. El catálogo se aprobó en la revisión 06. Ver GDD-064, GDD-138, GDD-147 y GDD-148. |
| 6 · Resuelta | DIS-02 a DIS-06. Fichas y economía. | Se aprueban las seis fichas, el catálogo y sus precios, los objetos de misión, los tramos de MIS-006, los precios de ampliación y la escala de crédito. Revisar el equilibrio económico y la penalización por impago al probar el MVP. |
| 7 · Diseño revisado | DIS-11 a DIS-14. Mundo y presentación. | 07A y 07B. Aprobados los 300 × 300 m, el trazado híbrido y los límites mixtos con posibles conexiones futuras. Validar la distribución sobre el terreno. 07C y 07D aprobadas. Probar la cámara y las puertas, el menú del comerciante y la atención bancaria exterior. 07E.1 y 07E.2 aprobadas. 07E.3 aplazada. 07F y 07G aprobadas. Validar la distribución de los NPC y el rendimiento del ciclo de iluminación. 07H aprobada. Seleccionar y probar los recursos de audio. 07I aprobada. Producir los recursos visuales y contrastar rutas y estadísticas. Probar el resaltado cuando varios objetivos compiten, las transiciones y la actividad y el sonido nocturnos. |

Durante las pruebas de integración quedan por comprobar los límites y atascos del escenario, la pérdida de foco, la carga de un punto previo a una misión única, la prevención de cobros duplicados y la forma de comunicar las ofertas disponibles después del tutorial y de la última misión única.

### Límites de esta entrega

Quedan para etapas posteriores la conducción, las profesiones, la personalización del personaje, los NPC móviles, el tráfico, las relaciones y reputación, nuevos distritos, el mercado inmobiliario, el descanso, la meteorología dinámica, las pérdidas de salud y las necesidades básicas. No se contempla infraestructura en la nube, multijugador ni una publicación del MVP.

El presupuesto adicional objetivo en herramientas y recursos sigue siendo de 0 €. La distribución de una versión posterior tendrá su propia decisión de publicación.
