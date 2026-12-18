# ART LAB 01 · Una calle a escala peatonal

**Urban Life Game · PoC 0.0.2 · Investigación del 18 de diciembre de 2026 · Coste adicional 0 €**

[Abrir catálogo visual](ASSET_CATALOG.html) · [28 fichas y permisos](ASSET_CANDIDATES.md) · [Auditoría Rivermont](RIVERMONT_ASSET_AUDIT.md) · [Proceso de producción](ART_PRODUCTION_PIPELINE.md)

**Recomendación.** Empezar por recuperar un escaparate de Rivermont y probar un árbol con ramas visibles. Son los dos cambios que mejor permitirían juzgar profundidad y escala humana desde la cámara actual. Conservar al mensajero v5, la paleta y las cuatro tipologías del barrio. Evaluar después un turismo, una jardinera y la variación de los pavimentos. La decisión de incorporación queda en manos del propietario.

![Objetivo visual aprobado por el propietario](../references/poc-v0.0.2-target.png)

*Concepto aprobado. Se usa para leer formas, profundidad y composición. El contador de la ilustración carece de valor como medición.*

## Lectura comparada

| Evidencia local | Qué se ve | Criterio de selección derivado |
|---|---|---|
| [0.0.1 · calle](../references/poc-v0.0.1-current-01.webp) y [fachada](../references/poc-v0.0.1-current-02.webp) | Rótulos repetidos, escaparates sólidos, acera lisa y árboles redondeados. El banco ya separa madera de metal. | Conservar esa relación de materiales. Exigir variación de silueta y uso reconocible a cada planta baja. |
| [0.0.2 · inicio](../validation/poc-v0.0.2/01-initial.png) | La sudadera roja domina el centro, se leen farmacia, mercado y un nuevo fondo. Una conífera escalonada ocupa el primer plano derecho. | Mantener presencia del jugador. Dejar libre la vista bajo una copa extendida. |
| [Calle principal](../validation/poc-v0.0.2/02-main-street.png) | Farola alineada con la cabeza, laterales lisos, arbolado repetido y edificios lejanos muy nítidos. | Mover el acento lateral, evitar coincidencias con la cabeza y bajar contraste en el fondo antes de añadir más edificios. |
| [Comercio](../validation/poc-v0.0.2/03-shop.png) | Tres formas pequeñas sobre madera delante de un plano azul. Un árbol intercepta el nombre y la medianera expone el vacío lateral. | Comprobar el hueco de canto y la lectura del cartel. Resolver el lateral con retorno de cornisa, zócalo o vegetación. |
| [Elevada](../validation/poc-v0.0.2/04-elevated.png) | La junta recta atraviesa la acera, la sombra del árbol se lee como bloque macizo y se aprecia el hueco entre edificios. | Probar juntas alternas y una sombra con huecos amplios. Comprobar continuidad entre módulos. |
| [Zoom mínimo](../validation/poc-v0.0.2/05-zoom-min.png) y [máximo](../validation/poc-v0.0.2/06-zoom-max.png) | De cerca se distinguen los planos del coche y los conos. Al alejarse entran banco y jardinera, mientras los productos casi desaparecen. | Premiar inclinación del parabrisas, ramas y grupos de color que sobrevivan a las dos distancias. |
| [Mercado de Blender](../../../Rivermont/entrega/mercado.png) | Vidrios, montantes, precios, productos y sombras a distinta profundidad. La entrada queda despejada. | Recuperar el orden de planos en un vano cerrado. La iluminación de estudio y los precios genéricos necesitan reinterpretación. |
| [Objetivo principal](../references/poc-v0.0.2-target.png) | La copa derecha enmarca el cielo, el café y el supermercado se distinguen por toldos y fondos cálidos. Flores, bici y mobiliario forman grupos desiguales. La calzada es más fría y oscura que la acera. | Componer en tres distancias. Primer plano con tronco y banco, plano medio con comercio y turismo, fondo más suave. Mantener el eje de paso sin obstáculos nuevos. |

La oportunidad más clara está en el contorno, el solape y la relación de tamaños. Una textura detallada sobre el panel azul no generaría desplazamiento relativo de los estantes al caminar. La calle puede ganar variedad por distribución de grupos sin añadir actividad, interiores ni tráfico.

## Selección para comparar

| Familia | Primera prueba | Alternativas y motivo de reserva |
|---|---|---|
| Árboles | **T1** [Textured LowPoly Trees](https://quaternius.itch.io/textured-lowpoly-trees), una frondosa con tronco bifurcado | T2 para una copa facetada más económica de adaptar a color plano. T3 si se necesita más variedad y se confirma qué incluye Standard. Evitar conos y esferas dominantes. |
| Vehículos estáticos | **V1** [Cars Pack](https://quaternius.com/packs/cars.html), un turismo civil | V2 para furgoneta de reparto, con proporciones más compactas. V3 como bicicleta fija de primer plano si se asume atribución. |
| Mobiliario | **M1** banco, farola, papelera, pizarra, mesa y sillas propias | M2 solo para aparcabicis y señal tras cotejo. M3 para explorar perfiles de silla. Preferir un arco propio si adaptar el externo exige más trabajo. |
| Arquitectura | **A1** [kit de mercado](../../../Rivermont/entrega/LEEME.md) sobre la fachada activa | A2 para estudiar toldos y piezas sueltas. A3 aporta referencias de alturas y agrupación. Ambos requieren revisar escala a pie de calle. |
| Pavimento | **P1** conservar losas y variar aparejo | P2 como muestra de hormigón cálido, evitando duplicar sus juntas sobre P1. |
| Asfalto | **S1** [Clean Asphalt](https://polyhaven.com/a/clean_asphalt) filtrado y teñido | S2 [Asphalt 001](https://ambientcg.com/view?id=Asphalt001) ofrece una base clara para comparar. Rechazar ambas si añaden ruido sin mejorar lectura. |
| Vegetación baja | **D1** [Flower Group](https://poly.pizza/m/LqTljN6Wg2) sobre maceta propia | D2 para una planta de hoja baja. T2 y T3 también permiten investigar arbustos. Alternar jardineras densas con macetas sin flor. |

Las siete primeras pruebas se distribuyen en fases. Para la **primera comparación basta A1 con M1 como referencia**, seguida por T1. Si se autoriza el resto, limitar inicialmente la búsqueda externa a Quaternius para árbol, coche y flores, y Poly Haven para asfalto. El esfuerzo principal será modelar el hueco, adaptar siluetas y escala, revisar UV y probar materiales con luz de juego. El coste en horas sigue sin estimar.

## Bibliotecas y evidencia

| Fuente | Aportación y límites |
|---|---|
| [Quaternius](https://quaternius.com/faq.html) | Mejor ajuste inicial para copa y perfil del turismo. Verificar por kit, puesto que existen CC0 y QAL. Se han escogido fichas CC0. La [edición gratuita del MegaKit](https://quaternius.itch.io/stylized-nature-megakit) no presupone disponer de proyectos Source. |
| [Kenney](https://kenney.nl/assets/car-kit) y [OpenGameArt](https://opengameart.org/content/car-kit) | Contraste de versiones, formatos y tamaños de los mismos recursos. Útiles para furgonetas, toldos, mesas y sillas. No duplicar el inventario contando dos portales. |
| [Poly Pizza](https://poly.pizza/m/5pBoRkAPQk6) | Permite evaluar piezas individuales. La bicicleta requiere crédito y el grupo floral es CC0. Los campos públicos de los modelos permiten distinguir licencias y triángulos. |
| [Poly Haven](https://polyhaven.com/license) y [ambientCG](https://docs.ambientcg.com/license/) | Materiales CC0. Comparar color simplificado y escala antes de añadir normales. X6 y X8 quedan fuera por ladrillo demasiado deteriorado y metal demasiado brillante. X7 y X9 permiten estudiar veta y estuco. Para cristal, priorizar el material propio X10. |
| [itch.io](https://agentonair.itch.io/50-low-poly-street-props-free-3d-pack) | Plataforma de autores con precios y ediciones variables. El conjunto urbano M2 cubre piezas auxiliares, con asistencia de IA declarada y texto de licencia por cotejar con el ZIP. No usar recursos de pago ni presuponer permisos por el precio. |
| [Sketchfab](https://sketchfab.com/3d-models/low-poly-tree-game-ready-free-download-430f1d7b0d2748888a67539c18626eb9) | X1 queda excluido. El texto ofrece CC0 y la licencia enlaza CC BY 4.0. La copa tampoco responde al objetivo. |
| [KayKit](https://kaylousberg.itch.io/city-builder-bits) | La edición Free aporta una referencia de atlas de gradientes y composición de manzanas. Su punto de vista elevado limita la reutilización peatonal. |

**Licencias y costes.** [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/) permite modificación y distribución comercial sin crédito obligatorio. [CC BY 3.0](https://creativecommons.org/licenses/by/3.0/) exige crédito y condiciones adicionales, reflejadas en V3. Ninguna de ellas cubre automáticamente marcas o material ajeno. Rivermont conserva su titularidad y los avisos independientes de MakeHuman. No se ha comprado, descargado ni integrado ningún paquete. Solo se consultaron páginas, metadatos y vistas previas. Antes de incorporar material, cotejar cada archivo, sus texturas y licencia con el registro del autor y actualizar el [registro del proyecto](../../ASSET_LICENSES.md).

## Primera escena experimental propuesta

**Un frente de Mercado Brisa, 11 m de fachada y la acera existente.** Usar la cámara actual y el mensajero aprobado. Situar el banco como referencia de escala lateral. Trabajar en una copia aislada cuando el propietario lo autorice. Las siguientes comparaciones evitan atribuir a los modelos diferencias de exposición o encuadre.

1. **Control.** Registrar frente, vista a 45° y desplazamiento paralelo a la fachada. Fijar iluminación y distancias. Guardar una toma limpia y otra con los elementos vecinos.
2. **Escaparate.** Cambiar solo un vano lateral. Dos baldas, envases delanteros, cartel pequeño y fondo cálido a 30–45 cm. Aceptar si se distinguen tres profundidades de frente y los elementos se desplazan entre sí al caminar. Comparar cara transparente y solución sin lámina. El acceso sigue cerrado.
3. **Arbolado.** Con el mejor vano, ensayar una copa con claros y ramas. Comparar su sombra y la legibilidad del rótulo desde ambos sentidos. Si tapa la tienda, revisar altura y emplazamiento antes de añadir hojas.
4. **Composición y suelo.** Incorporar por separado una jardinera, un turismo estacionado, las losas alternas y el grano de calzada. Parar cuando se pierda claridad del recorrido o los cambios solo se distingan al ampliar una captura. Bicicleta y furgoneta quedan en reserva.
5. **Decisión.** Presentar pares de imágenes al propietario, junto con permisos, incremento de geometría, materiales y tamaño web y resultados de física y Chrome por separado. Sin extender la intervención al resto del barrio.

## Grado de certeza y riesgos

- **Verificado en local.** La biblioteca nativa ya omite el vidrio original. El GLB de entrega sí conserva las piezas de exposición. Los 19 modelos de entorno coinciden con el manifiesto y carecen de imágenes. La [auditoría](RIVERMONT_ASSET_AUDIT.md) incluye recuentos, hash y método.
- **Pruebas anteriores, sin repetir.** El [registro headless](../validation/poc-v0.0.2/integration.txt) recoge 36 comprobaciones sin fallos. El [registro gráfico](../validation/poc-v0.0.2/chrome-browser.json) recoge 16 comprobaciones superadas en Google Chrome 159, WebGL 2, GTX 1650 a 1280 × 720 y una muestra breve de 30 lecturas a 60 FPS. Es evidencia de la PoC existente en ese equipo. No predice el rendimiento de los candidatos.
- **Hipótesis.** Ganar profundidad con un hueco real y un fondo simplificado, mejorar sombra con una copa abierta y dar escala con un turismo de perfil más natural. Los principales riesgos son transparencia, pérdida de contraste, repetición de texturas, exceso de superficies y desajustes de colisión.
- **Pendiente.** Abrir modelos seleccionados, revisar procedencia de componentes, materiales y UV, confirmar cifras NV, medir coste de GPU y descarga real, validar colisiones y cámara, y decidir con imágenes en Chrome. Sin datos nuevos de rendimiento del juego.
- **Control documental.** Catálogo probado en Google Chrome 159 a 1366 y 390 px de ancho, con navegación de referencias, filtros, búsqueda y fallo de vista remota simulado. Las vistas externas son opcionales y dependen de la disponibilidad de sus servidores. Los archivos originales de Rivermont requieren la copia local. No se han ejecutado Validate ni Export-Web en esta investigación documental porque generarían salidas de juego fuera del alcance.
