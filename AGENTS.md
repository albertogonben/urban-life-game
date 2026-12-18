# Instrucciones permanentes

- Producto: Urban Life Game; PoC 0.0.1 de exploración urbana para todos los públicos. Presupuesto adicional: cero euros.
- Godot 4.8, GDScript, Compatibility, exportación web sin hilos. Mantener compatibilidad con Windows PowerShell 5.1 en tools/.
- No ampliar la PoC con misiones, economía, experiencia, profesiones, inventario, compras, guardado, selección, personalización, salud, interiores, conducción, tráfico, peatones autónomos, ciclo día/noche, multijugador, backend o cloud.
- Movimiento en scripts/player.gd; cámara en scripts/orbit_camera.gd; presentación GLB y AnimationPlayer en scripts/humanoid.gd; mundo en scripts/neighborhood.gd; instancias GLB y colisiones en scripts/rivermont_assets.gd; materiales compartidos en scripts/geometry.gd; UI en scripts/hud.gd. Conservar escenas y metadatos .uid.
- Reutilizar escenas sin crear sistemas de futuras versiones. Metros como unidad; +Y arriba; frente del humanoide -Z. Mundo capa 1; jugador capa 2. Toda geometría sólida transitable u obstáculo lleva colisión; cámara barre esfera sobre capa 1.
- Mantener paleta, proporciones humanas y arte Low Poly original. Antes de incorporar recursos externos verificar origen y permisos de uso, modificación y redistribución, registrar evidencia y atribución en docs/ASSET_LICENSES.md. No pagar ni incorporar recursos sin licencia verificable.
- Inspeccionar git status antes de modificar. No sobrescribir trabajo ajeno. Trabajar en rama específica. No fusionar en main, hacer push ni publicar sin autorización.
- Ejecutar tools/Validate.ps1 y Export-Web.ps1 tras cambios relevantes; actualizar QA con resultados reales. Registrar por separado pruebas físicas headless y gráficas en navegador; no inventar FPS ni compatibilidad.
- Actualizar documentación cuando cambien controles, arquitectura, alcance, licencias, limitaciones o herramientas. No versionar .godot/, builds/, credenciales ni temporales. No modificar proyectos vecinos ni test-godot.

- Fuente visual activa: Rivermont v5 para humanoides y kit Blender Rivermont para objetos. Todos los modelos visibles siguen Blender → GLB → Godot, incluidos los bloques de pavimento. Mantener el personaje aprobado sin reexportarlo o alterar su cara durante cambios de entorno. Generador de entorno: tools/build_rivermont.py; salida nativa en art/rivermont/. No sobrescribir las entregas originales de Rivermont/. Conservar sus .gdignore y copias legales; incluir avisos MakeHuman en la exportación web.

- Validaciones en navegador: usar exclusivamente Google Chrome hasta nueva indicacion expresa del propietario. No ejecutar pruebas en Firefox, Edge, Chromium independiente u otros navegadores para ahorrar tiempo y recursos. Las pruebas de motor y fisica siguen permitidas cuando correspondan al cambio.
