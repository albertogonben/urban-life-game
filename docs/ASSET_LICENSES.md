# Recursos, procedencia y licencias

## Distribución activa 0.0.3

Revisión de cierre del 18/12/2026. Coinciden los SHA-256 de Lu, Street y los cuatro originales de Street con sus registros. Se incluyen fuentes editables de Street, avisos MakeHuman históricos y evidencias propias. El permiso CC0 afecta únicamente a los activos identificados. El material propio se incorpora por autorización del propietario. Las referencias y miniaturas de investigación externas sin permiso confirmado quedan fuera de las nuevas incorporaciones.

- assets/characters/radio_host_lu.glb procede de [Kayque Rotondo](art/research/character-casting/licencias.md). La sección Lu al final identifica la copia intacta. Ajustes de orientación, apoyo y cadencia en ejecución.
- assets/environment/street.glb conserva arquitectura y mobiliario local Rivermont y los cuatro recursos externos de [Street](../art/licenses/Street.md). Quaternius vía Poly Pizza y Dimitrios Savva vía Poly Haven. Las fichas enlazadas especifican archivos, permisos y adaptaciones. [CC0](../art/licenses/CC0.txt) permite uso comercial, modificación y redistribución sin atribución obligatoria. Se conservan créditos voluntarios.
- Icono local y avisos de motor y componentes en THIRD_PARTY_NOTICES.txt. El ZIP incluye licenses/Street.md, CC0.txt y copias históricas en licenses/makehuman. Ni el mensajero ni Brisa forman parte del PCK. No extender permisos de modelos a páginas o miniaturas de investigación.

## Historial de PoC y laboratorios

Revisión: 18 de diciembre de 2026. Presupuesto consumido: 0 €. Estado en 0.0.2: mensajero Rivermont v5 integrado, con cabeza/manos derivadas de MakeHuman CC0. No se descargan recursos adicionales durante esta integración. Las secciones v2–v4 inferiores conservan el historial de autoría.

| Recurso incorporado | Origen / archivos | Derechos y atribución |
|---|---|---|
| Entorno urbano y mobiliario | Kit original Blender Rivermont; tools/build_rivermont.py; assets/environment/rivermont; art/rivermont/Rivermont_biblioteca.blend | Modelado original para el proyecto, materiales del kit Rivermont; sin paquetes externos |
| Personaje y NPC Rivermont v5 | assets/characters/rivermont/mensajero_v5.glb; copia exacta de entrega_personaje_v5 | Cabeza/manos derivadas de MakeHuman CC0; ropa y clips de autoría local; ver procedencia y licencias incluidas |
| Icono de ciudad | SVG original assets/ui/icon.svg | Sin recursos gráficos externos ni atribución externa |
| Cielo, materiales y UI | Parámetros y código originales; primitivas y fuente de interfaz integrada de Godot | Motor Godot bajo MIT; fuente integrada del motor bajo sus licencias incluidas por Godot |

No se declara CC0 el código original ni se inventa una licencia general del repositorio. El propietario decide su licencia de distribución. Los recursos originales están incluidos para reproducir y modificar esta PoC.

## Fuentes gratuitas investigadas, no incorporadas

- Kenney City Kit (Commercial): https://kenney.nl/assets/city-kit-commercial — página oficial indica CC0. El paquete ofrece edificios, pero esta PoC usa arquitectura original para mantener una escala peatonal y una paleta únicas.
- Quaternius Ultimate Animated Character Pack: https://quaternius.com/packs/ultimatedanimatedcharacter.html — página oficial indica CC0, uso personal y comercial, FBX/OBJ/Blend. Se opta por personaje articulado original coherente con la geometría del barrio, sin conversión/importación.
- CC0: https://creativecommons.org/publicdomain/zero/1.0/ — permite copiar, modificar y distribuir sin obligación de atribución, sujeto a derechos ajenos a copyright. No hay contenido de esos paquetes en la entrega; no se transfiere su licencia a los recursos originales.

## Motor y tipografía

Godot: https://godotengine.org/license/ y https://github.com/godotengine/godot/blob/master/COPYRIGHT.txt. La herramienta tools/Write-Notices.gd genera THIRD_PARTY_NOTICES.txt a partir de Engine.get_license_text(), get_copyright_info() y get_license_info() del Godot instalado. Incluye texto MIT del motor, avisos de componentes y sus licencias (incluidas fuentes integradas). Se conserva en el ZIP. Los avisos del editor pueden incluir componentes no usados por la plantilla web; se mantiene este conjunto conservador completo. No se presupone que el exportador cree automáticamente un archivo de licencias.

Toda futura incorporación debe conservar autor, enlace directo, versión/fecha, licencia verificada, permisos de modificación y redistribución y obligaciones de atribución. No usar marcas o diseños de otros videojuegos.

## Autoría Blender · mensajero v2 · 18/12/2026

Se añade una entrega de autoría independiente en Rivermont/entrega_personaje_v2/, con mallas, esqueleto y ciclos de reposo, caminar y correr originales creados para el proyecto. Fuentes reproducibles: Rivermont/crear_personaje_v2.py y exportar_personaje_v2.py. La imagen facilitada por el propietario se usa como referencia de dirección visual; no se incorporan modelos, texturas o animaciones de paquetes externos.

La entrega no asigna una licencia general ni CC0 a los recursos originales. Se mantiene la decisión de licencia del propietario. Herramienta de creación: Blender 4.5.9 LTS, distribución portátil oficial con SHA-256 verificado. La herramienta portátil no se incluye en el ZIP de recursos. No hay costes ni nuevos recursos gráficos de terceros.

El GLB animado es una entrega para revisión y posterior integración; todavía no sustituye al humanoide de la PoC. Rivermont/.gdignore separa los archivos de autoría y las herramientas del contenido que importa y exporta el juego.

## Primera pasada anatómica v3 · 18/12/2026

La v3 incorpora por primera vez geometría de terceros: cabeza y manos derivadas de la base oficial MakeHuman Community (`base.obj`) y del ajuste `caucasian-male-young.target`, fijados al commit a8bc2d54ff0ac92e78ff71431b1023eda42bf482. Ambos archivos declaran explícitamente CC0 en su cabecera. Licencia verificada antes de utilizarlos: https://github.com/makehumancommunity/makehuman/blob/a8bc2d54ff0ac92e78ff71431b1023eda42bf482/LICENSE.ASSETS.md ; permite uso, modificación y redistribución sin atribución obligatoria. Se conservan voluntariamente procedencia y avisos de autores.

Fuentes, URLs y SHA-256: Rivermont/fuentes/makehuman/procedencia.json. Evidencia y texto legal: LICENSE.md, LICENSE.ASSETS.md y cabeceras de los archivos fuente. El ajuste anatómico incluye el aviso original de Manuel Bastioni y la transferencia documentada a Data Collection AB, Joel Palmius y Jonas Hauquier. Los archivos de ojos descargados en la carpeta de fuentes no se han usado: los ojos de la entrega son geometría propia. Ropa y locomoción proceden de v2. No se asigna CC0 a todo el proyecto.

Salida derivada: Rivermont/entrega_personaje_v3/; copias de licencia y procedencia en LICENCIAS/. Coste cero. No se modifica la PoC para utilizar este modelo: continúa como recurso de autoría para revisión incremental.

### Derivación v4: pelo corto y corrección de manos

Rivermont/ajustar_personaje_v4.py parte del archivo nativo v3 y de sus mismos landmarks anatómicos CC0. El peinado se construye sobre una copia de la superficie de la cabeza de v3, con mechones modelados para esta revisión. No se descargan ni incorporan nuevos recursos. Se conserva la licencia y procedencia de MakeHuman en entrega_personaje_v4/LICENCIAS/. Se mantiene la cara aprobada por el propietario y no se cambia la licencia general del proyecto.

## Integración histórica Rivermont v5

Se utiliza assets/characters/rivermont/mensajero_v5.glb, SHA-256 99c78061ea1bdf8695ce5f8f74da0f18a214cf723588a6fa357ce4c496f796e1, idéntico a la entrega v5 del propietario. El NPC comparte el recurso y cambia sólo materiales en memoria. Se conservan las licencias y procedencia de la entrega en assets/characters/rivermont/licenses, y la exportación las copia a builds/web/licenses/makehuman. El ZIP también las contiene.

La biblioteca de objetos y edificios procede de Rivermont/entrega/Rivermont_inicio.blend; se reutilizan arquitectura modular, banco y materiales del kit original y se modelan el resto de accesorios en el mismo generador Blender. No se usa MakeHuman para objetos urbanos. Los GLB generados son recursos de autoría local; no se les atribuye automáticamente CC0 ni la licencia del software Blender. La herramienta existente es Blender 4.5.9 LTS; el juego no depende de ella en ejecución.

## Revisión V0.0.2 · 18/12/2026

No se incorpora ningún paquete externo ni se realiza compra. Se revisó la documentación oficial de Quaternius: https://quaternius.com/faq.html indica que cada kit puede usar CC0 o QAL; no se presupone que todo su catálogo sea CC0. Simple Nature (https://quaternius.com/packs/simplenature.html) declara CC0. Se descarta incorporarlo para conservar la fuente activa Rivermont y su coherencia. Esta investigación no concede licencias a material ajeno al paquete concreto.

Recursos nuevos de autoría local: paving.glb, tree_1.glb, tree_2.glb, terrace.glb, shop_board.glb, drain.glb, skyline.glb; se sustituyen las cuatro building_*.glb con tipologías propias utilizando los materiales del kit original. Fuente reproducible tools/build_rivermont.py; catálogo art/rivermont/Rivermont_biblioteca.blend; salida assets/environment/rivermont/. No se alteran entregas originales. Origen, autoría y permisos siguen los del kit local del propietario, sin atribución externa nueva. Personaje y NPC conservan v5 y los avisos MakeHuman.

Referencias de documentación suministradas por el propietario: docs/art/references/poc-v0.0.1-current-01.webp y current-02.webp, capturas anteriores; poc-v0.0.2-target.png, concepto IA aprobado. Sólo referencia documental, excluida del exportado; no se declara licencia adicional ni autoría de terceros no verificada.

## ART LAB 02 · Street Showcase (aislado)

El laboratorio incorpora tres GLB CC0 1.0 de Quaternius, [Tree](https://poly.pizza/m/aVOxaHRPWe), [Car](https://poly.pizza/m/Cz6yDaUcM9) y [Flower Group](https://poly.pizza/m/LqTljN6Wg2), y el difuso [Clean Asphalt](https://polyhaven.com/a/clean_asphalt) de Dimitrios Savva bajo [CC0](https://polyhaven.com/license). Uso comercial, modificación y redistribución permitidos sin atribución obligatoria. [Fichas, identificadores y cambios](../art_lab/street_showcase/licenses/CC0.md) y [huellas originales](../art_lab/street_showcase/licenses/SHA256.txt). Las adaptaciones se incluyen exclusivamente en street.glb y el editable Brisa.blend. Las texturas de losas, madera y estuco son locales. Se conserva la procedencia Rivermont y MakeHuman indicada arriba.

## D1-T02 · Estudio y paseo de Brisa

`assets/environment/brisa_d1.glb` (SHA-256 `e9d64dac1852a5a2eab34e39afd5ad448eac3513c0535776f2c7be0f08b8e8e6`) contiene modelado local de vivienda, muebles, puertas, rótulos, losas, jardineras y fuente. Fuente [build_brisa_d1.py](../tools/build_brisa_d1.py), Blender 4.5.9 en segundo plano con `-b --python-exit-code 1 -P tools/build_brisa_d1.py`. Ejecutar solo en una copia de trabajo para reproducir el GLB. Reutiliza las funciones de materiales y geometría del laboratorio y sus texturas locales de estuco, losa y madera, extraídas por Godot como `brisa_d1_*.jpg`. Mismos permisos del proyecto para uso, modificación y redistribución, sin atribución externa nueva.

La escena instancia directamente de `street.glb` Mercado Brisa, café, floristería, árboles, flores, bancos y farolas. Se mantienen los permisos y créditos Rivermont y CC0 anteriores, [avisos de Street](../art/licenses/Street.md) y licencias web de T01. Sin cambios en los originales.

## Character Casting · investigación aislada

Modelos de Kayque Rotondo ([colección y licencia](https://github.com/kayquer/low-poly-characters-rigged-animated/tree/06fb177e7936275010dcd2523a1db0b0ff236b26)) y Quaternius ([Woman Casual](https://poly.pizza/m/jpKRgGDxhk), [Man](https://poly.pizza/m/HMnuH5geEG)). CC0 1.0, uso comercial, modificación y redistribución sin atribución obligatoria. [Evidencia, autores y alcance](art/research/character-casting/licencias.md). Originales en builds/character-casting/models, fuera del juego.
Miniatura sin editar de [Stylized low poly woman wearing a hoodie](https://sketchfab.com/3d-models/stylized-low-poly-woman-wearing-a-hoodie-cd1b96207b40465b9c460b5c480afedb), Oscar Goldsworthy, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Solo documentación.

## Character Showcase · Lu Arantes
Kayque Rotondo, radio_host_lu.glb, CC0 1.0, coste 0 €. [Procedencia, revisión y permisos de uso, modificación y redistribución](art/research/character-casting/licencias.md) y [texto](art/research/character-casting/CC0.txt). Copia íntegra del casting, SHA-256 98bacd3987f6e506035f288b6252e3374430b6c02f22cc6cccb6db92a9b01a9b. Orientación, filtrado y adaptación de clips en Godot.

## D1-T03 · Mercado e interlocutores provisionales · 22/12/2026

Verificados antes de integrar los originales de `builds/character-casting/models` por SHA-256 contra [las fichas del casting, enlaces directos y licencias](art/research/character-casting/licencias.md). Los tres permiten uso comercial, modificación y redistribución sin atribución obligatoria bajo [CC0 1.0](art/research/character-casting/CC0.txt). Coste 0 €. [Preparación en Blender](../tools/prepare_cast_d1.py) conserva mallas, materiales y esqueletos, retira auxiliares y selecciona y renombra clips. En Woman Casual se completa la rotación ausente de UpperArm.R en Female_Idle con la pose final de Female_Standing del mismo original. Escala en Godot. Los originales permanecen fuera del juego.

| Destino | Fuente | SHA-256 del GLB derivado |
|---|---|---|
| `assets/characters/d1/merchant.glb` · reposo | Rafa Okumura, Kayque Rotondo, revisión 06fb177e | `055d9d9e1849339419596ed63e923d845d4d9ba5599d70d43a66dfc8fca293d7` |
| `assets/characters/d1/neighbor.glb` · reposo | Woman Casual, Quaternius vía Poly Pizza | `769d555230d3fc5038b7d818a773bfe7bb88f746c7d06f18ab5526d6f14686ee` |
| `tests/mvp/rig_trial.glb` · reposo, marcha y carrera, solo prueba nativa | Man, Quaternius vía Poly Pizza | `78a5c550b32d44bef54205ab0258b2705d3f7ddd139665de74cd282a366b8ff2` |

`assets/environment/market_d1.glb` (SHA-256 `bdc4c7e0621ad06aedb17a88d70bc7bcb6455fbc745e9374342cd8844ceca129`) es modelado local de tienda, mostrador, estantes, envases, rótulos y puertas. [Fuente Blender](../tools/build_market_d1.py) con funciones del laboratorio y madera local de Street bajo los permisos de T02. Godot extrae la madera JPG y la textura PNG de Rafa. Web MVP añade `licenses/NPC.txt` y conserva CC0, Lu, Street y MakeHuman.

Para reproducir, ejecutar Blender 4.5.9 con `-b --python-exit-code 1 -P` y cada script desde la raíz. Escriben en `builds/mvp/blender`. Importar una copia en Godot 4.8 sin sobrescribir los originales.

## D2-T04 · Nico · 24/12/2026

[Fuente editable](../art/nico/Nico.blend) de Urban Life Game. Malla, UV, pesos, atlas de 256 × 512 y reposo `shift` de creación local. Modelado por secciones y vértices propios mediante la API de Blender, con textura empaquetada. No contiene geometría, imágenes ni materiales de Lu. Coste adicional 0 €.

El esqueleto y las pistas de tren superior de `andar` y `correr` proceden de Lu Arantes, Kayque Rotondo, revisión `06fb177e`. Se cotejó el SHA-256 del [GLB original](../assets/characters/radio_host_lu.glb) con la [ficha y licencia](art/research/character-casting/licencias.md#lu-arantes--kayque-rotondo) antes de integrarlo. [CC0 1.0](art/research/character-casting/CC0.txt) permite uso comercial, adaptación y redistribución sin atribución obligatoria. Se conservan el original, los créditos y el texto de licencia. Web MVP añade `licenses/Nico.txt`. La pelvis, piernas y pies se animaron de nuevo para las zancadas y suelas de Nico.

| Recurso | SHA-256 |
|---|---|
| `art/nico/Nico.blend` | `17f2b66515ee7e15a823b962286eed7a5aa5360feb065c037071cb2e9e6c6340` |
| `assets/characters/d2/nico.glb` | `145b209dc77754d1844d22031dc15b04f8d56104aa16993ea70c0a806efb9417` |
| `assets/characters/d2/nico_Nico.png` extraído por Godot | `395a682f75d855d8b2f8cd639dcee0e6327ae98b7ea4697e1f01da4089cdd813` |

Para reexportar desde la raíz con Blender 4.5.9 LTS, usar una ruta de salida nueva. La prueba de reexportación desde el editable dio el mismo SHA-256 del GLB.

```powershell
& .\Rivermont\.tools\blender-4.5.9-windows-x64\blender.exe -b art/nico/Nico.blend --python-exit-code 1 --python-expr "import bpy,os; bpy.ops.export_scene.gltf(filepath=os.path.abspath('builds/mvp/nico-check.glb'),export_format='GLB',export_animation_mode='NLA_TRACKS',export_frame_range=False)"
```

## D2-T05 · Diego · 24/12/2026

[Fuente editable](../art/diego/Diego.blend) de Urban Life Game con atlas propio de 256 × 512 empaquetado. Malla construida en Blender desde secciones y vértices, con rostro, pelo, ropa y reposo `relax` propios. Se reutilizaron de T04 las rutinas de modelado de manos, piernas y calzado, pesos, esqueleto y locomoción. No se importó la malla de Nico ni se incorporaron mallas o texturas de Lu. Coste adicional 0 €.

Origen del esqueleto y pistas superiores de marcha y carrera según [T04](#d2-t04--nico--24122026). Se verificó el SHA-256 de Lu Arantes de Kayque Rotondo, revisión `06fb177e`, contra la [ficha](art/research/character-casting/licencias.md#lu-arantes--kayque-rotondo) antes de modelar. [CC0 1.0](art/research/character-casting/CC0.txt) permite uso comercial, modificación y redistribución sin atribución obligatoria. Original y avisos conservados. La exportación MVP incluye `licenses/Diego.txt` y `licenses/CC0.txt`.

| Recurso | SHA-256 |
|---|---|
| `art/diego/Diego.blend` | `b968b6fd2e44dcd6760db4def1bd6fd2a5fb641040d27f41b0325f9b83f90add` |
| `assets/characters/d2/diego.glb` | `a49ec0c47175ab199b14adf6243697cd9cb01702c8d84c61e4f90742462e83eb` |
| `assets/characters/d2/diego_Diego.png` | `8ece3622c1ee9b1767640afe06cd70af9dc131228d0c78a7162faa36019d93f3` |

Para reexportar con Blender 4.5.9, usar el comando de T04 con el editable de Diego y una salida separada `builds/mvp/diego-check.glb`.

## D3-T03 · Zona de carga y recepción exterior

La caja abierta, el rótulo de la zona de carga y el depósito exterior son modelado original de Urban Life Game en Blender 4.5.9. La [fuente](../tools/build_loading_d3.py) reutiliza las funciones de modelado de Street y emplea materiales de color sin texturas externas. El recurso es editable y redistribuible con el proyecto según sus términos. Coste adicional 0 €.

[loading_d3.glb](../assets/environment/loading_d3.glb) · SHA-256 `1d717cd70eb62a4517e4a9b0166947a6b2e8e6df96089d07e510ae0e06fe92f1`. El script genera la copia en `builds/mvp/blender`.

## D4-T01 · Ventanilla y empleado del banco

Fachada, rótulos y mostrador de autoría local, editables en [la fuente Blender](../tools/build_bank_d4.py). Reutilizan las funciones de modelado de Street y se distribuyen según los términos del proyecto. El empleado adapta el espectador con chaqueta verde de Kayque Rotondo, revisión `06fb177e`. Se cotejó el SHA-256 original `8ed4bf49fd90b177bc637bfcc193d3af6ac863633979811bc1b65c3df4d5336f` contra [la ficha de casting](art/research/character-casting/licencias.md#spectator-man-in-a-green-jacket-and-jeans--kayque-rotondo). Se conservan malla, material, esqueleto y animación de pie. [CC0 1.0](art/research/character-casting/CC0.txt) permite usar, modificar y redistribuir el modelo. El crédito se incluye en `licenses/NPC.txt` de Web MVP. Coste adicional 0 €.

| Recurso | SHA-256 |
|---|---|
| [bank_d4.glb](../assets/environment/bank_d4.glb) | `82498bb6b152a5ac50366bcfe05e4afac16512f4d98538e5eb29c082349c93a6` |
| [bank_clerk.glb](../assets/characters/d4/bank_clerk.glb) | `846b9dcd29861c8677f7aa83dc74d0f923f5ff7f5ab4ecfa0ac64051306a2202` |
| Textura del empleado extraída por Godot | `d0971676531100887ec08b75c4ead09fa7a9800a128c45551dcd49d061f1e474` |

Con Blender 4.5.9 LTS, ejecutar `-b --factory-startup --python-exit-code 1 -P tools/build_bank_d4.py`. El script escribe las copias en `builds/mvp/blender`.

## D5-T01 · Trazado y límites de Barrio Brisa

[brisa_d5.glb](../assets/environment/brisa_d5.glb) contiene el trazado, las barandillas, los cierres, los soportales, los muelles y los nuevos puntos de referencia. El modelado es local y se distribuye con el proyecto. Utiliza las texturas de piedra y madera del proyecto y la adaptación de Clean Asphalt de Dimitrios Savva bajo CC0 1.0. El asfalto extraído tiene el mismo SHA-256 que `street_road.jpg`. En el barrio se reutilizan las fachadas y jardineras de D1 y los bancos, las farolas y el árbol de Street. Los avisos web conservan autoría y permisos de uso, modificación y redistribución. Coste adicional 0 €. [Procedencia de Street Showcase](../art/licenses/Street.md).

SHA-256 del GLB integrado `eb96261b5e9c909e164a96b02bc0f0bf5ea9bec7b76515f021453f5509226ae7`. La [fuente](../tools/build_district_d5.py) genera una copia separada en `builds/mvp/blender` al ejecutar Blender 4.5.9 LTS con `-b --python-exit-code 1 -P tools/build_district_d5.py`. Godot extrae las tres texturas del GLB al importar.

## D5-T02 · Repartidor de Barrio Brisa

[courier.glb](../assets/characters/d5/courier.glb) adapta el modelo Man de Quaternius. El original local se verificó por SHA-256 `dad8fa3ca2bc7760892f9ff47f544941179e50acb2aa772cf9f035154a37fc58` contra la [ficha de casting](art/research/character-casting/licencias.md#man--quaternius). [CC0 1.0](art/research/character-casting/CC0.txt) permite usar, modificar y redistribuir el modelo. Se conservan malla, materiales, esqueleto y el clip de reposo. Web MVP incluye el crédito en `licenses/NPC.txt`. Coste adicional 0 €.

SHA-256 del GLB integrado `7a2cf313f2296d770985cb065ffa21680e97b602f91079f745930df56d09cb79`. La [fuente](../tools/prepare_cast_d1.py) genera la copia en `builds/mvp/blender` con Blender 4.5.9 LTS y `-b --factory-startup --python-exit-code 1 -P tools/prepare_cast_d1.py -- --courier`.

## D5-T03 · Bolsa del repartidor

[urgent_bag_d5.glb](../assets/environment/urgent_bag_d5.glb) es modelado original de Urban Life Game en Blender 4.5.9 LTS. Usa geometría y materiales de color propios, editables y redistribuibles según los términos del proyecto. Coste adicional 0 €. La [fuente](../tools/build_urgent_bag_d5.py) genera la copia en `builds/mvp/blender` con `-b --python-exit-code 1 -P tools/build_urgent_bag_d5.py`. SHA-256 `f92ab0cc7d70a1935cc4afa165e429697a72135b8b16b07eb953ca4ae7a1533b`.

## D6-T03 · Audio exclusivo del MVP

Selección previa a la integración, 28/12/2026. Generado con Sound de OpenAI a partir de descripciones originales para Barrio Brisa, sin referencias musicales, muestras externas, conversaciones de voz ni intérpretes solicitados. Coste adicional 0 €. La cláusula de [titularidad del contenido](https://openai.com/en-GB/policies/eu-terms-of-use/) asigna al usuario los derechos de OpenAI sobre el resultado en la medida permitida por ley. Sobre esa base el proyecto puede usarlo, editarlo y redistribuirlo con el juego. No se presupone exclusividad ni se concede una licencia independiente a terceros. No se usa ChatGPT Voice Output, sujeto a [condiciones específicas](https://openai.com/policies/service-terms/). Sin crédito de terceros exigido para estos recursos. Web MVP identifica el origen generado en `licenses/Audio.txt`.

Originales WAV estéreo a 48 kHz conservados localmente en `builds/mvp/qa/d6-t03`. Selección por escucha, recorte, filtrado, ajuste de nivel, fundidos y codificación Ogg Vorbis para [el MVP](../assets/audio/mvp/).

| Duración y contenido de origen | SHA-256 del WAV | Uso |
|---|---|---|
| 125 s, cinco piezas instrumentales | `DF3B2F3CF7615CE6E93C7335A44AEE25526B9FDC98D328759298EC9111761702` | Menú, paseo, reparto, recogida y compra en ese orden |
| 81 s, exteriores, interiores y pisadas | `4B345E1C996F8060BB69299BAD9B0B036694EC98328E54A5FDB804FC0A5E4992` | Agua, grillos, calles, muelles, estudio, mercado y dos pisadas. Se descarta el segmento con voces de fondo |
| 13 s, pájaros | `0A75AE2625DA2AA6C448347806621C05E83F598224DE90CA1CC7E98F06ECFA92` | Jardines de día |
| 18 s, efectos de interfaz | `1484A9D68555195BFA41FB20547E59CF0352CB4C7E61DBA30DC29E29960B07E4` | Navegación, avisos y resultados. Variaciones de tono, ritmo y sentido de reproducción |

## D6-T08 · Identidad y orientación de Barrio Brisa

El [símbolo urbano](../assets/ui/icon.svg) y la [captura de Barrio Brisa](../assets/ui/barrio-brisa.png) son recursos propios reutilizados. La captura se comparte entre el arranque web y la preparación de una partida nueva. Los [paneles físicos](../assets/environment/brisa_signs.glb) son geometría y materiales originales del proyecto, con la tipografía Bfont incluida en Blender convertida a malla. Los paneles se apoyan en las farolas existentes de Street Showcase. Uso, modificación y redistribución conforme a los términos del proyecto y a la [procedencia de Street](../art/licenses/Street.md). Coste adicional 0 €.

La [fuente](../art/rivermont/brisa_signs.py) se ejecuta con Blender 4.5.9 LTS mediante `-b --python-exit-code 1 -P art/rivermont/brisa_signs.py`. Deposita el GLB en `builds/mvp/blender` para revisión e integración. Las cuatro placas con nombres de vía aprobados comparten la geometría, los materiales y la tipografía de los paneles direccionales.
