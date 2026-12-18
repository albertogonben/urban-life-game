# Dirección artística · Rivermont

La referencia activa es el mensajero v5 facilitado en Rivermont/entrega_personaje_v5 y el kit arquitectónico de Rivermont/entrega/Rivermont_inicio.blend. Se mantiene la cara, cuello, ropa, pelo, esqueleto y clips aprobados: el GLB del jugador se copia sin modificar sus bytes.

Todo el contenido tridimensional visible sigue Blender → GLB → Godot. El mundo usa diecinueve recursos exportados: cuatro tipologías de edificio, banco, tres árboles, farola, papelera, jardinera, dos coches, losas, terraza, pizarra, registro, horizonte y un bloque unitario para pavimentos, marcas y límites. No se crean BoxMesh/CylinderMesh visibles en GDScript. Godot coloca instancias y añade colisiones simples; los rótulos siguen siendo texto nativo y la interfaz conserva su legibilidad.

Materiales base compartidos desde el archivo Rivermont: estuco terracota y arena, hormigón cálido, metal antracita, cristal azul oscuro, madera y verdes mate. Variantes de fachadas salvia, arena y tostado. Geometría de baja complejidad, bordes biselados y proporciones métricas; las copas conservan el facetado del atrezo. Coches originales sin marcas, con biseles y paleta de Rivermont.

El jugador usa el mensajero v5 rojo de 1.83 m, 22 huesos y animaciones esqueléticas idle/walk/run. El NPC reutiliza la misma malla y rig con variante de sudadera verde apagado, sólo idle y sin desplazamiento. No hay selección ni personalización de personajes.

Los edificios se derivan de los módulos originales de 3 m, ensamblados y ajustados a las parcelas existentes de 11×10 m. Son exteriores cerrados con cristales opacos; no se incorpora el interior de la maqueta. Los modelos se agrupan por material para reducir objetos de renderizado. La luz real de Godot no reproduce automáticamente el render de estudio de Blender.

Herramienta reproducible: tools/Build-Rivermont.ps1. Biblioteca nativa editable: art/rivermont/Rivermont_biblioteca.blend. Cada recurso y su número de triángulos/materiales figura en assets/environment/rivermont/manifest.json. La anatomía humana procede de MakeHuman CC0; ese origen sólo corresponde a cabeza y manos, no a arquitectura ni mobiliario. Ver ASSET_LICENSES.md.

## Dirección aprobada para V0.0.2

Se han inspeccionado las tres imágenes de docs/art/references. poc-v0.0.2-target.png es el concepto aprobado facilitado por el propietario, generado con IA; no es una captura ni se incorpora al escenario como textura. Las dos WEBP documentan el estado anterior real. Prioridades: presencia del personaje, coherencia, arquitectura y profundidad.

La nueva cámara parte de 3.2 m, FOV 70°, objetivo a 1.30 m y pitch -0.10 rad. El café terracota tiene tres plantas y balcones; farmacia salvia más estrecha con contraventanas; mercado ocre bajo con linterna y cubierta inclinada; librería tostada con huecos anchos y ático retranqueado. Rótulos, toldos y paneles dan identidad a locales exclusivamente decorativos. Materiales del kit Rivermont, árboles de copa redonda, vertical y extendida, terraza y pavimento con juntas. El horizonte es geometría GLB fuera de los límites físicos; no amplía la zona jugable.

Se conserva la identidad y el modelo v5 completo. Se revisan transiciones nativas de 0.18 s, orientación interpolada y reproducción ligada a velocidad real; no se reexportan animaciones ni se modifica la cara. La referencia tiene vegetación más orgánica, escaparates profundos y detalle más rico: no se afirma equivalencia artística. La aceptación corresponde al propietario.
