# Rivermont · Qué recuperar del mercado

[ART LAB 01](ASSET_RESEARCH.md) · [Catálogo](ASSET_CATALOG.html) · PoC 0.0.2 · Base Git `9007a69` y entregas locales presentes el 18/12/2026

**El detalle del comercio desaparece al construir la biblioteca activa.** La entrega original ya contiene geometría de exposición y vidrio con alfa en su GLB. Volver a exportar el edificio activo sin modificar la fuente conservaría su panel opaco.

| [Mercado original](../../../Rivermont/entrega/mercado.png) | [Comercio actual · farmacia](../validation/poc-v0.0.2/03-shop.png) |
|---|---|
| ![Estantes visibles tras los montantes](../../../Rivermont/entrega/mercado.png) | ![Objetos delante del azul plano](../validation/poc-v0.0.2/03-shop.png) |

Son comercios y cámaras diferentes. El diagnóstico se contrasta abajo con los datos del propio Mercado Brisa, `building_2`.

## Dónde cambia la imagen

1. **Maqueta.** El [LEEME](../../../Rivermont/entrega/LEEME.md) documenta 9 × 6 m, entrada entre dos escaparates, crujías de 3 m, planta baja de 3,4 m y dos plantas de 2,8 m. En la imagen destacan el canto de las jambas, la sombra bajo el rótulo, los precios adheridos, las baldas laterales y el vacío central. Las cajas y el banco localizan el plano de calle. Las plantas altas todavía son repetitivas. El render muestra un personaje anterior que debe quedar fuera.
2. **Fuente Blender.** Lectura del índice de bloques de datos con Blender 4.5.9 LTS en segundo plano, sin ejecutar scripts del archivo ni guardarlo. [Rivermont_inicio.blend](../../../Rivermont/entrega/Rivermont_inicio.blend) contiene las tres escenas de mercado, personaje y módulos, 714 objetos, 339 mallas, 35 materiales y cero imágenes. Incluye `Vidrio_escaparate` y `Cristal_azul`. Los números abarcan todas las escenas. [Rivermont_biblioteca.blend](../../../art/rivermont/Rivermont_biblioteca.blend) contiene solo Catalogo_editable, 19 objetos, 19 mallas, 29 materiales, cero imágenes y únicamente el segundo de esos dos cristales.
3. **Entrega original.** [crear_rivermont.py](../../../Rivermont/crear_rivermont.py) exporta edificio y atrezo, excluye cámaras y luces de estudio. En [mercado_ensamblado.glb](../../../Rivermont/entrega/mercado_ensamblado.glb) se cuentan 4 nodos Vidrio y 2 Puerta_vidrio, 8 soportes, 144 productos y 3 tubos. El material del vidrio conserva BLEND, doble cara, alfa 0,19 y rugosidad 0,15. Luz_calida conserva emisión y KHR_materials_emissive_strength. La apariencia de los tubos no garantiza iluminación indirecta sobre las baldas. La composición del render, luces de presentación, sombras y gestión de color deben evaluarse de nuevo.
4. **Biblioteca activa.** [build_rivermont.py](../../../tools/build_rivermont.py) abre la maqueta, recupera paleta y piezas del banco y construye fachadas nuevas en una escena separada. Volumen_estuco es un sólido de 10 m de fondo. En coordenadas Blender su frente está en Y = −5. Escaparate_rehundido es una caja centrada en −5,07 con grosor 0,08. Queda por delante del muro. Panel_escaparate y Exposicion están en −5,14 y −5,18. Cambiar solo el alfa dejaría el estuco detrás. En el mercado activo, con cuatro vanos, hay tres grupos de tres cajas y un acceso simulado. Cristal_azul tiene alfa 1, rugosidad 0,65 y ningún modo de mezcla declarado.
5. **Exportación y montaje.** El generador aplica modificadores, une objetos y agrupa materiales. Se pierde la edición independiente de estantes, toldos y marcos en la malla unida, aunque sus formas seleccionadas permanezcan. La copia del catálogo ya está unida. Para recuperar piezas editables conviene volver a la fuente inicial. [neighborhood.gd](../../../scripts/neighborhood.gd) añade rótulos Label3D, colisiones y luz solar de escena. [rivermont_assets.gd](../../../scripts/rivermont_assets.gd) aplica material de color a unit_block. Un mapa de carretera asignado solo en Blender podría quedar oculto por ese reemplazo. No se ha medido pérdida adicional en la importación de Godot.

## Qué hacer con cada familia

| Familia | Decisión propuesta | Motivo y operación |
|---|---|---|
| Mensajero v5 y residente | Conservar intactos | El SHA-256 activo coincide con mensajero_v5_animado.glb de la entrega. Conservar cara, clips y avisos MakeHuman. No exportar el personaje inicial del mercado. |
| Café 0 y librería 3 | Conservar la envolvente | Balcones, cubierta y ático ya separan siluetas. Alternar contraluces de ventanas, añadir matas puntuales y variar profundidad de jambas laterales. |
| Farmacia 1 y mercado 2 | Modificar planta baja | Preservar contraventanas, linterna y toldo. Dar a la farmacia cajas claras espaciadas y al mercado bandas de color. Reaprovechar jambas, cornisa y tiradores del kit. |
| Tres árboles y jardinera | Sustituir follaje cercano | tree usa tres esferas, tree_1 tres conos y tree_2 cuatro esferas. Mantener alcorque y tierra. Ramificar el tronco, conservar huecos entre masas y sustituir el arbusto esférico por hojas y flor. Reservar siluetas simples para lejos si pasan revisión. |
| Coches ocre y salvia | Sustituir la forma próxima | Comparten construcción de cuerpo, cabina y techo horizontales. Mantener colores y carácter estático. Comparar un turismo con capó inclinado y portón legible. |
| Banco, terraza y pizarra | Conservar y enriquecer | Banco derivado de tablones originales. Variar veta por listón, girar una silla dentro de su huella y dar a la pizarra un pictograma propio. |
| Farola, papelera y registro | Retocar selectivamente | Afinar el perfil del farol y una boca oscura en la papelera. Revisar biseles de sus doce listones. El registro es suficiente a distancia. |
| Losas, bloque y horizonte | Conservar la base | Romper continuidad de juntas, separar caliza y asfalto por valor. Escalonar siluetas del fondo y cerrar visualmente las medianeras sin abrir calles. |

**Huella urbana medida en el código.** En cada lado se repiten centros Z = 24, 9, −6 y −21 m con los mismos cuatro índices, anchos reales 11, 9, 11 y 10 m y fondo 10 m. Quedan huecos nominales de 5, 5 y 4,5 m. La acera mide 5 m de ancho, con 19 instancias de losas por lado. Las posiciones de árboles, bancos y farolas se reflejan. Antes de producir más modelos, estudiar el desplazamiento de un grupo de atrezo respecto al opuesto y resolver los laterales visibles. El bloque de 9 × 6 m original no encaja directamente en la huella de 11 × 10 m del mercado.

## Prototipo de escaparate cerrado

**Hipótesis para una fase autorizada.** Ensayar un vano lateral, ancho útil de 2,33 m en building_2 según (11 − 0,8) / 4 − 0,22. Redistribuir los montantes del módulo original de 3 m conservando su grosor. Recortar localmente el sólido en la copia de trabajo y cerrar suelo, techo, fondo y retornos. Mantener el plano de colisión frontal continuo.

| Profundidad propuesta hacia dentro | Función |
|---|---|
| 0–5 cm | Marco oscuro, tirador y pequeño adhesivo propio descentrado. Guardar separación contra parpadeos. |
| 12–20 cm | Dos baldas con cantos visibles y pocos envases de silueta clara. Dejar un lado libre para ver el fondo al girar. |
| 30–45 cm | Fondo opaco con productos agrupados en un atlas, sombra de contacto pintada y banda cálida bajo el dintel. Retornos laterales para que la cámara oblicua no vea el vacío. |

Comparar primero el hueco sin lámina transparente, con reflejos estrechos opacos. Después añadir una sola cara de vidrio por vano. Rechazar si desaparecen los artículos al girar, se ordenan mal los planos, se percibe una habitación accesible o la cámara cruza la fachada. Sin puertas funcionales, luces por producto ni interiores jugables.

**Ahorro potencial.** Los 144 nodos Producto suman 15 552 triángulos, el 37,6 % de los 41 356 del ensamblaje contando instancias. Como referencia de cálculo, doce cajas sin bisel serían 144 triángulos antes de añadir estantes y marco. Priorizar el contorno, no replicar cada envase. El ensamblaje incluye muchos otros elementos, de modo que no equivale a una comparación directa de rendimiento con building_2.

## Inventario binario reproducible

Se leyó la cabecera GLB y el bloque JSON de los archivos locales. Para cada primitiva triangular se dividió por tres el recuento del accesor de índices o, sin índices, POSITION. **Únicos** suma una vez cada malla del archivo. **Con nodos** la cuenta por nodo con malla, antes de instanciar el barrio. Se cuentan materiales declarados, no llamadas de dibujo. En los 19 archivos de entorno cada malla tiene tantas primitivas como materiales. Coinciden triángulos y materiales con el [manifiesto](../../../assets/environment/rivermont/manifest.json).

| Grupo | GLB | Bytes | Nodos con malla | Mallas | Mat. | Únicos | Con nodos |
|---|---|---:|---:|---:|---:|---:|---:|
| Entorno | bench.glb | 59.032 | 1 | 1 | 2 | 828 | 828 |
| Entorno | bin.glb | 55.436 | 1 | 1 | 3 | 1416 | 1416 |
| Entorno | building_0.glb | 704.956 | 1 | 1 | 12 | 13.212 | 13.212 |
| Entorno | building_1.glb | 444.196 | 1 | 1 | 11 | 8988 | 8988 |
| Entorno | building_2.glb | 280.140 | 1 | 1 | 11 | 5592 | 5592 |
| Entorno | building_3.glb | 375.188 | 1 | 1 | 12 | 7368 | 7368 |
| Entorno | car_ochre.glb | 85.356 | 1 | 1 | 7 | 1604 | 1604 |
| Entorno | car_teal.glb | 85.356 | 1 | 1 | 7 | 1604 | 1604 |
| Entorno | drain.glb | 9824 | 1 | 1 | 2 | 120 | 120 |
| Entorno | lamp.glb | 37.888 | 1 | 1 | 2 | 736 | 736 |
| Entorno | paving.glb | 35.812 | 1 | 1 | 2 | 480 | 480 |
| Entorno | planter.glb | 23.996 | 1 | 1 | 3 | 360 | 360 |
| Entorno | shop_board.glb | 14.868 | 1 | 1 | 3 | 252 | 252 |
| Entorno | skyline.glb | 97.952 | 1 | 1 | 4 | 1344 | 1344 |
| Entorno | terrace.glb | 31.968 | 1 | 1 | 2 | 616 | 616 |
| Entorno | tree.glb | 48.556 | 1 | 1 | 5 | 692 | 692 |
| Entorno | tree_1.glb | 17.632 | 1 | 1 | 4 | 260 | 260 |
| Entorno | tree_2.glb | 56.212 | 1 | 1 | 5 | 740 | 740 |
| Entorno | unit_block.glb | 2012 | 1 | 1 | 1 | 12 | 12 |
| Activo | mensajero_v5.glb | 2.808.452 | 1 | 1 | 19 | 65.010 | 65.010 |
| Entrega | mensajero.glb | 477.192 | 66 | 66 | 13 | 4420 | 4420 |
| Entrega | mercado_ensamblado.glb | 1.970.876 | 423 | 372 | 21 | 40.744 | 41.356 |
| Módulo | Acera_3x2m.glb | 11.924 | 5 | 5 | 2 | 156 | 156 |
| Módulo | Cornisa_3m.glb | 12.432 | 2 | 2 | 2 | 216 | 216 |
| Módulo | Entrada_3m.glb | 129.500 | 18 | 18 | 5 | 2748 | 2748 |
| Módulo | Escaparate_3m.glb | 44.096 | 13 | 13 | 4 | 732 | 732 |
| Módulo | Planta_ventana_3x2_8m.glb | 53.228 | 13 | 13 | 6 | 1020 | 1020 |

Los 19 GLB de entorno suman **2 466 380 bytes y 46 224 triángulos** con una copia de cada modelo. Los 20 GLB activos, incluido el personaje, carecen de imágenes y todas sus primitivas declaran TEXCOORD_0. Esto permite investigar UV existentes, pero no demuestra densidad adecuada ni ausencia de solapes. Hash SHA-256 del personaje y su original verificados en disco — `99c78061ea1bdf8695ce5f8f74da0f18a214cf723588a6fa357ce4c496f796e1`.

Fuentes locales adicionales — [módulos](../../../Rivermont/entrega/modulos.png), [licencias](../../ASSET_LICENSES.md), [dirección artística](../../ART_DIRECTION.md). Parte de Rivermont estaba sin seguimiento y los BLEND son locales. Los enlaces a esos originales dependen de conservar la entrega junto al repositorio.
