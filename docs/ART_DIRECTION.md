# Dirección artística · Rivermont

La referencia activa es el mensajero v5 facilitado en Rivermont/entrega_personaje_v5 y el kit arquitectónico de Rivermont/entrega/Rivermont_inicio.blend. Se mantiene la cara, cuello, ropa, pelo, esqueleto y clips aprobados: el GLB del jugador se copia sin modificar sus bytes.

Todo el contenido tridimensional visible sigue Blender → GLB → Godot. El mundo usa doce recursos exportados: cuatro variantes de edificio, banco, árbol, farola, papelera, jardinera, dos coches y un bloque unitario para pavimentos, marcas y límites. No se crean BoxMesh/CylinderMesh visibles en GDScript. Godot coloca instancias y añade colisiones simples; los rótulos siguen siendo texto nativo y la interfaz conserva su legibilidad.

Materiales base compartidos desde el archivo Rivermont: estuco terracota y arena, hormigón cálido, metal antracita, cristal azul oscuro, madera y verdes mate. Variantes de fachadas salvia, arena y tostado. Geometría de baja complejidad, bordes biselados y proporciones métricas; las copas conservan el facetado del atrezo. Coches originales sin marcas, con biseles y paleta de Rivermont.

El jugador usa el mensajero v5 rojo de 1.83 m, 22 huesos y animaciones esqueléticas idle/walk/run. El NPC reutiliza la misma malla y rig con variante de sudadera verde apagado, sólo idle y sin desplazamiento. No hay selección ni personalización de personajes.

Los edificios se derivan de los módulos originales de 3 m, ensamblados y ajustados a las parcelas existentes de 11×10 m. Son exteriores cerrados con cristales opacos; no se incorpora el interior de la maqueta. Los modelos se agrupan por material para reducir objetos de renderizado. La luz real de Godot no reproduce automáticamente el render de estudio de Blender.

Herramienta reproducible: tools/Build-Rivermont.ps1. Biblioteca nativa editable: art/rivermont/Rivermont_biblioteca.blend. Cada recurso y su número de triángulos/materiales figura en assets/environment/rivermont/manifest.json. La anatomía humana procede de MakeHuman CC0; ese origen sólo corresponde a cabeza y manos, no a arquitectura ni mobiliario. Ver ASSET_LICENSES.md.
