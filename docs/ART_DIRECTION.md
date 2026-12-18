# Dirección artística de Urban Life Game

## Barrio Brisa · 0.0.3

La [calle de ART LAB 02](art/ART_LAB_02_REPORT.md) fija la paleta, profundidad de escaparates, toldos, balcones, asfalto y aceras con textura, recorte de hojas y flores, mobiliario y coches decorativos. Luz cálida, cielo procedural y sombras cercanas. Mantener el contraste entre Mercado Brisa, café y floristería. Contrastar cada cambio con las [vistas anteriores](art/validation/art-lab-02/) y la [entrega](art/validation/poc-v0.0.3/).

Valoración previa del propietario sobre 10 para Lu en laboratorio. Calidad visual 6, coherencia 8, reposo 8, marcha 8, carrera 8, cambios de dirección 7, naturalidad 7, cámara y zoom 9, fluidez 9. Decisión cerrada para V1.

## Referencia oficial de personajes · Lu Arantes

Desde el 18 de diciembre de 2026, Lu Arantes de Kayque Rotondo es la referencia aprobada para todo personaje jugable y NPC futuro. Comparar [frente](art/validation/lu/final-front.png), [perfil](art/validation/lu/final-side.png) y [lectura en juego](art/validation/lu/09-browser.png) bajo la misma iluminación. Priorizar la colección del autor. Exigir proporciones humanas similares, siluetas distinguibles, caras estilizadas y vestuario urbano contemporáneo. Mantener el nivel de detalle low poly texturizado, la escala del píxel y la respuesta de los materiales. No mezclar colecciones sin revisión visual.

Usar como referencia 1.726 triángulos, un material y atlas integrado de 256 × 512. Registrar procedencia, licencia de uso, modificación y redistribución, coste cero y huella antes de incorporar otro modelo. Para el arte nuevo mantener Blender → GLB 2.0 → Godot. Lu se integra directamente desde el GLB aprobado sin reexportarlo. Trabajar en metros, +Y arriba, frente efectivo −Z. Preferir rig compatible de 19 articulaciones y clips cíclicos en el sitio. Verificar reposo, marcha, carrera, apoyos y transiciones con la cápsula y cámara existentes en Chrome. Los números de Lu sirven de referencia para comparar propuestas.

La [integración en Character Showcase](art/LU_ARANTES.md) queda aislada. Estas directrices sustituyen la referencia humana de Rivermont para trabajos futuros.

## Archivo de la PoC 0.0.2 · Rivermont
La referencia de esa PoC es el mensajero v5 facilitado en Rivermont/entrega_personaje_v5 y el kit arquitectónico de Rivermont/entrega/Rivermont_inicio.blend. Se mantiene la cara, cuello, ropa, pelo, esqueleto y clips aprobados: el GLB del jugador se copia sin modificar sus bytes.

Todo el contenido tridimensional visible sigue Blender → GLB → Godot. El mundo usa diecinueve recursos exportados: cuatro tipologías de edificio, banco, tres árboles, farola, papelera, jardinera, dos coches, losas, terraza, pizarra, registro, horizonte y un bloque unitario para pavimentos, marcas y límites. No se crean BoxMesh/CylinderMesh visibles en GDScript. Godot coloca instancias y añade colisiones simples; los rótulos siguen siendo texto nativo y la interfaz conserva su legibilidad.

Materiales base compartidos desde el archivo Rivermont: estuco terracota y arena, hormigón cálido, metal antracita, cristal azul oscuro, madera y verdes mate. Variantes de fachadas salvia, arena y tostado. Geometría de baja complejidad, bordes biselados y proporciones métricas; las copas conservan el facetado del atrezo. Coches originales sin marcas, con biseles y paleta de Rivermont.

El jugador usa el mensajero v5 rojo de 1.83 m, 22 huesos y animaciones esqueléticas idle/walk/run. El NPC reutiliza la misma malla y rig con variante de sudadera verde apagado, sólo idle y sin desplazamiento. No hay selección ni personalización de personajes.

Los edificios se derivan de los módulos originales de 3 m, ensamblados y ajustados a las parcelas existentes de 11×10 m. Son exteriores cerrados con cristales opacos; no se incorpora el interior de la maqueta. Los modelos se agrupan por material para reducir objetos de renderizado. La luz real de Godot no reproduce automáticamente el render de estudio de Blender.

Herramienta reproducible: tools/Build-Rivermont.ps1. Biblioteca nativa editable: art/rivermont/Rivermont_biblioteca.blend. Cada recurso y su número de triángulos/materiales figura en assets/environment/rivermont/manifest.json. La anatomía humana procede de MakeHuman CC0; ese origen sólo corresponde a cabeza y manos, no a arquitectura ni mobiliario. Ver ASSET_LICENSES.md.

## Dirección aprobada para V0.0.2

Se han inspeccionado las tres imágenes de docs/art/references. poc-v0.0.2-target.png es el concepto aprobado facilitado por el propietario, generado con IA; no es una captura ni se incorpora al escenario como textura. Las dos WEBP documentan el estado anterior real. Prioridades: presencia del personaje, coherencia, arquitectura y profundidad.

La nueva cámara parte de 3.2 m, FOV 70°, objetivo a 1.30 m y pitch -0.10 rad. El café terracota tiene tres plantas y balcones; farmacia salvia más estrecha con contraventanas; mercado ocre bajo con linterna y cubierta inclinada; librería tostada con huecos anchos y ático retranqueado. Rótulos, toldos y paneles dan identidad a locales exclusivamente decorativos. Materiales del kit Rivermont, árboles de copa redonda, vertical y extendida, terraza y pavimento con juntas. El horizonte es geometría GLB fuera de los límites físicos; no amplía la zona jugable.

Se conserva la identidad y el modelo v5 completo. Se revisan transiciones nativas de 0.18 s, orientación interpolada y reproducción ligada a velocidad real; no se reexportan animaciones ni se modifica la cara. La referencia tiene vegetación más orgánica, escaparates profundos y detalle más rico: no se afirma equivalencia artística. La aceptación corresponde al propietario.
