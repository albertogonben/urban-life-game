# Producción híbrida · Guía para una prueba futura

[Informe](ASSET_RESEARCH.md) · [Candidatos](ASSET_CANDIDATES.md) · [Auditoría de Rivermont](RIVERMONT_ASSET_AUDIT.md)

**Estado — propuesta pendiente de selección del propietario.** Coste de licencias previsto de 0 €. La secuencia siguiente describe trabajo futuro. Ninguna de sus operaciones de integración se ha ejecutado en ART LAB 01.

## 1 · Seleccionar una pieza

Elegir un vano lateral de Mercado Brisa, un árbol de copa ancha y el banco M1 como patrón de escala. Establecer primero una captura de control. Para comparar alternativas, sustituir un único elemento cada vez. Probar T1 antes de recurrir al lote T3. Cerrar la selección si se distingue la horquilla, hay cielo entre masas y el cartel sigue legible desde ambos sentidos.

Antes de editar, revisar estado Git, aislar en rama específica y trabajar sobre copias autorizadas. Mantener intactas las entregas originales, sus .gdignore y el mensajero v5. El generador actual escribe en rutas activas. No usarlo para experimentos sin aislar las salidas.

## 2 · Comprobar procedencia

Registrar ID, nombre exacto de la variante gratuita, autor, URL del autor, fecha, copia de la evidencia, licencia y versión, permisos comerciales, adaptación, redistribución, avisos, marcas y dependencias. Descargar únicamente la pieza seleccionada o el menor paquete que la contiene. Comparar licencia del archivo, página y texturas incluidas. Ante discordancia, mantener fuera del juego. No cargar scripts ni extensiones de terceros para inspeccionar una malla.

Antes de incorporar, anotar en [ASSET_LICENSES.md](../../ASSET_LICENSES.md) la evidencia, SHA-256, rutas de origen y derivado, transformaciones, crédito y responsable de revisión. Para V3 incluir crédito en la distribución y revisar que se conserve en web. Mantener siempre las copias legales de MakeHuman. Separar capturas promocionales de las texturas utilizables. Las fichas de este informe no sustituyen esa comprobación.

## 3 · Abrir en Blender

Usar Blender 4.5.9 LTS portátil del proyecto. Abrir una copia sin ejecución automática. Para BLEND, anexar solo la colección necesaria. Para glTF o GLB, inspeccionar rutas relativas y mapas tras importar. Con FBX revisar unidades y normales. Con OBJ cotejar MTL y reconstruir materiales faltantes. Anotar dimensiones y triángulos antes de tocar la malla. Guardar una fuente de trabajo editable separada de la malla unida del catálogo.

Un metro por unidad, Z vertical en Blender. Tras la conversión glTF comprobar +Y vertical en Godot, orientación y pivote a suelo. El humanoide mira a −Z en juego y queda intacto. Usar su altura documentada de 1,83 m como regla. Para la fachada, conservar el origen de parcela y los ejes locales de building_2. No rotar dos veces al convertir.

## 4 · Adaptar la forma y el color

| Pieza | Operación reproducible | Comprobación antes de seguir |
|---|---|---|
| Árbol | Elegir tronco bifurcado, copa descentrada y dos tonos de hoja. Conservar alcorque de 1,5 m. Preparar variante más baja cambiando ramas, sin aplastarlo todo. | En silueta se distinguen ramas y huecos. La masa no invade el recorrido de cámara ni cubre el rótulo completo. |
| Escaparate | Adaptar el kit de 3 m a un vano útil de 2,33 m, cerrar el fondo a 30–45 cm y disponer cartelería y estantes a distancias distintas. | Se aprecia desplazamiento relativo desde una vista lateral. No hay rendijas ni acceso. |
| Turismo | Igualar postura de ruedas, marcar pilares, separar capó y lunas. Crear colores ocre y salvia a partir de una malla. | Se reconoce a tres cuartos. Comprobar dimensiones reales contra las dos cajas de colisión, sin forzar la carrocería a encajar. |
| Acera y plantas | Escalonar juntas dentro del módulo de 5 × 4 m. Mantener la jardinera de 0,68 m y variar masas, altura y floración. | Dos módulos contiguos no abren huecos. Un grupo de flores destaca frente a verde y piedra sin repetirse en cada balcón. |

La dirección común combina estuco cálido, hierro antracita, madera mate y cristal frío en pisos superiores. Mantener la saturación más alta en rótulos, detalles puntuales y sudadera. Conservar el contraste de sol y sombra durante la primera prueba para poder atribuir el cambio a las piezas.

## 5 · Optimizar sin borrar el perfil

Eliminar caras siempre ocultas tras revisar el recorrido orbital, soldar coincidencias intencionadas y corregir normales. Limitar biseles a bordes que cambien una silueta o capturen luz. Reutilizar mallas y paleta por variante. Unir por objeto estático y material cuando no se pierda capacidad de reutilización. No unir toda la calle. Inspeccionar material por superficie, geometría visible y coste de sombra por separado.

**Presupuestos iniciales de trabajo, revisables tras medir.** Árbol próximo hasta 2 000 triángulos y cuatro superficies nuevas además del alcorque. Vano piloto hasta 1 000 triángulos adicionales y dos superficies adicionales sobre el edificio actual. Coche hasta 3 000 triángulos y siete superficies. Mantener como referencia local tree_2 con 740 triángulos, building_2 con 5 592 y cada coche con 1 604. Un exceso obliga a comparar la ganancia en imagen antes de multiplicar instancias. Estos valores no certifican rendimiento.

## 6 · Materiales y texturas

- **Biblioteca común.** Partir de los materiales del kit. Revisar islas UV, escala de veta, márgenes y solapes sobre damero. Sustituir nodos procedurales complejos por valores o mapas horneados compatibles con Principled BSDF. Usar color en sRGB y datos de rugosidad y normales como datos lineales. Si se usa normal, elegir orientación OpenGL. Validar visualmente al reimportar.
- **Prueba mínima.** Un atlas de exposición de 512² con márgenes y colores agrupados. Un mapa repetible de asfalto de 512², hasta 1024² solo si mejora el plano cercano. Recortar y suavizar la variación de S1, eliminar costuras y reflejos fotográficos. Verificar continuidad en mosaico 3 × 3. Conservar las juntas de P1 en geometría. No sumar grietas ni juntas de P2. Sin desplazamiento y sin normal inicialmente.
- **Memoria.** A modo de cálculo, un RGBA8 sin compresión de 512² ocupa 1 MiB a nivel base, 1024² ocupa 4 MiB. Una cadena completa de mipmaps añade aproximadamente un tercio. El tamaño del ZIP no predice la memoria del navegador. Medir después de importar.
- **Alfa.** Empezar con follaje opaco. Solo si la silueta lo requiere comparar recorte de alfa con geometría sólida. En vidrio ensayar primero el fondo cerrado con reflejo modelado. Si la cara transparente aporta lectura, comprobar ordenación desde ambos lados del escaparate y con vegetación superpuesta. [Modos de transparencia y límites de StandardMaterial3D](https://docs.godotengine.org/en/stable/tutorials/3d/standard_material_3d.html).
- **Material de calzada.** El bloque actual recibe material_override. En una prueba autorizada aislar la calzada con material propio y UV métricas en Blender, conservando el resto de usos del bloque. No cambiar el material de todos los bordillos, muros y marcas para ensayar S1.

## 7 · Renderizar para revisión

Tomar frontal, tres cuartos y rasante desde la acera, con idéntica apertura, exposición y orientación solar entre variantes. Añadir una vista de silueta sobre gris. En Godot, repetir a 1280 × 720 con objetivo de cámara a 1,30 m, FOV 70°, pitch inicial −0,10 rad y distancias solicitadas de 1,8, 3,2 y 6 m. Usar como guía las [seis vistas existentes](../validation/poc-v0.0.2/). Registrar posición y orientación reales, incluido el acortamiento del brazo ante obstáculos. El render de Blender sirve para elegir forma y materiales. La revisión de aceptación se hace en juego.

## 8 · Exportar GLB

Aplicar escala, transformaciones y modificadores en copia de exportación. Revisar eje local, origen y dimensiones otra vez. Exportar selección estática en GLB 2.0 con mallas, normales, UV y materiales y, si hacen falta, tangentes e imágenes. Excluir cámaras, luces de estudio, rigs, animaciones y elementos ocultos. Conservar el editable, no sobrescribir la entrega de origen. Reabrir el GLB en escena vacía, verificar texturas sin rutas externas, modos de alfa y caras invertidas. Comparar bytes, triángulos por malla y por instancia, materiales, imágenes y pivote con el original. [Formatos y exportación recomendados por Godot](https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_3d_scenes/available_formats.html).

## 9 · Validar en Godot

En una futura rama autorizada, conservar escenas y UID. Mantener colocación en neighborhood.gd, instancias y colisiones en rivermont_assets.gd y materiales compartidos en geometry.gd. Revisar que el ensamblaje use GLB también en suelo y objetos pequeños. Sólidos del mundo en capa 1 y jugador en 2. Mantener un volumen continuo en el escaparate, colisiones ajustadas para obstáculos, toldos y salientes, y el barrido esférico de radio 0,22 m sobre capa 1. Comprobar contactos y recuperación de cámara en aproximación frontal y lateral.

Desde la raíz, en Windows PowerShell 5.1, **solo tras autorizar cambios de juego**. Los scripts escriben en builds y regeneran importaciones.

```powershell
$godot = 'D:\Desarrollo\Godot\4.8\Godot_v4.8-stable_win64_console.exe'
& .\tools\Validate.ps1 -Godot $godot
& .\tools\Export-Web.ps1 -Godot $godot
& .\tools\Serve-Web.ps1 -Port 8060
```

Guardar evidencias de importación y física headless por separado. Export-Web vuelve a invocar Validate. No contar esa repetición como prueba gráfica.

## 10 · Validar la web

Usar únicamente **Google Chrome**, exportación sin hilos, Compatibility y WebGL 2. [Requisitos de exportación web](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_web.html). Abrir [servidor local](http://127.0.0.1:8060/) y registrar equipo, GPU, versión, resolución, parámetros y revisión. Comprobar avisos de licencia en la exportación, errores de consola, carga, recorrido junto a la fachada, zoom, oclusión, giro completo, lectura de carteles, estabilidad de sombras y juntas.

Comparar control y candidato en la misma máquina. Propuesta de ensayo — tres recorridos iguales por variante tras calentamiento, registrando tiempos de fotograma mediano y p95 si se dispone de instrumentación, muestras del HUD, tamaño del PCK y capturas emparejadas. Si una métrica no está disponible, marcar NV. No inferir el p95 de fotogramas a partir de muestras del HUD. Repetir si la carga varía. Investigar un empeoramiento repetido superior al 10 % en p95 antes de extender el lote. Es un umbral de revisión propuesto, no un requisito ya aprobado.

| Registro futuro | Control | Variante | Decisión |
|---|---|---|---|
| Fuente, variante, SHA y evidencia de licencia | Pendiente | Pendiente | Bloquear si hay dudas |
| GLB, triángulos, superficies, mapas y PCK | Pendiente | Pendiente | Justificar incremento |
| Física y cámara headless | Pendiente | Pendiente | Sin regresiones |
| Chrome, rendimiento y errores | Pendiente | Pendiente | Comparar en el mismo recorrido |
| Legibilidad, forma y profundidad en seis vistas | Pendiente | Pendiente | Revisión del propietario |

Si la mejora solo se aprecia ampliando la captura o empeora la lectura del personaje, conservar el control. Ante fallos de transparencia, volver al hueco opaco. Ante ruido de asfalto, retirar el mapa. No ampliar el tramo hasta decidir con las imágenes comparables.
