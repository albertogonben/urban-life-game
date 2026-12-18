# Producción artística · 0.0.3

1. Contrastar la propuesta con [dirección artística](ART_DIRECTION.md) y el presupuesto de 0 €. La investigación de [ART LAB 01](art/research/ASSET_RESEARCH.md) es histórica.
2. Verificar por archivo autor, procedencia, licencia, permisos, restricciones y créditos. Archivar evidencia en [licencias](ASSET_LICENSES.md).
3. Conservar originales y SHA-256 sin alterar las entregas. Lu tiene copia de casting, de laboratorio y activa. Los cuatro originales de Street están en art_lab/street_showcase/sources.
4. Adaptar en Blender 4.5.9 sólo en una copia de trabajo, con escala métrica. Ejecutable local Rivermont/.tools/blender-4.5.9-windows-x64/blender.exe. Para comandos propios utilizar BLENDER_PATH o -Blender en Build-Rivermont.ps1.
5. Conservar UV, imágenes, color de vértices, recorte alfa, profundidad, silueta y escalas. En street_showcase, textures/bake.py usa Python, Pillow y NumPy para escribir road, stone, plaster y wood en textures.
6. Si se necesita regenerar Street, en una copia que conserve la jerarquía ejecutar el comando inferior. Lee assets/environment/rivermont y sources, escribe blender/Brisa.blend y exports/street.glb del laboratorio. El modificador opcional --review reemplaza renders históricos en la copia. Lu pasa directamente de character_showcase/exports/radio_host_lu.glb al mismo nombre en assets/characters. No reexportar.
7. Comparar huellas, revisar diferencias y promocionar deliberadamente street.glb a assets/environment únicamente con aprobación. Godot extrae texturas al importar. Conservar imágenes y .import, nunca .godot.
8. Instanciar en scenes/world/neighborhood.tscn. El GLB mantiene grupos nombrados, UV y materiales compartidos. Duplicar nodos completos y asociar colisión. No cortar mallas por material. Comprobar nombres tree, bench, lamp, car y las superficies Leaves y Flowers.
9. Validar fachadas, contacto de pies, colisiones y cámara en nativo frente a [Street](art/validation/art-lab-02/) y [Lu](art/validation/lu/).
10. Exportar con tools/Export-Web.ps1 y revisar en Google Chrome, incluidos avisos y tamaño. Registrar evidencia en QA_REPORT.

~~~powershell
& $env:BLENDER_PATH --background --python-exit-code 1 --python art_lab/street_showcase/blender/build.py
Get-FileHash assets/environment/street.glb,assets/characters/radio_host_lu.glb
~~~

El generador histórico tools/build_rivermont.py escribe sólo la biblioteca anterior assets/environment/rivermont, art/rivermont y el mensajero en assets/characters/rivermont. Puede afectar a las entradas de producción de Street. El build.py de character_showcase genera Brisa, descartada. Ninguno publica sobre las dos rutas activas. No usar Lab.ps1 para compilar esta versión.
