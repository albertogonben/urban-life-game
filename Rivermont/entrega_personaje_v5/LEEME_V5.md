# Mensajero v5 · cuello corregido y retoque manual

Se corrige únicamente el borde inferior del cuello que sobresalía en picos sobre la capucha. Se conserva v4 y la región facial aprobada, junto con pelo, manos, ropa, esqueleto y acciones.

## Corrección

El borde abierto tenía 62 vértices a alturas entre 1,518 y 1,587 m. Se regulariza en una elipse continua a Z=1,510 m, dentro del cuello de la prenda. Se relajan dos filas cercanas del cuello y se ajustan los pesos del borde para que siga al hueso `neck`.

La edición se limita a la parte inferior y posterior del cuello. Se protegen el mentón, la mandíbula y todos los vértices por encima de Z=1,603 m o delante de Y=-0,025 m. No se añaden ni eliminan vértices, caras ni UV. La firma de la región protegida y de los demás objetos es idéntica antes y después; se conserva en `correccion_cuello_v5.json`.

## Archivos

- `Mensajero_v5_cuello.blend`: fuente editable; cabeza seleccionada y máscara de protección preparada.
- `mensajero_v5_animado.glb`: recurso con idle, walk y run.
- `v5_cuello.png`: detalle en reposo.
- `v5_cuello_corriendo.png`: detalle en un fotograma de carrera.
- `v5_frente.png` / `v5_espalda.png`: vistas completas.
- `correccion_cuello_v5.json`: comprobaciones de conservación del rostro y regularización del borde.

## Retocar tú mismo desde Blender

Sí, puedes modificar el modelo a mano. En este equipo no necesitas instalar Blender: ejecuta `Rivermont/.tools/blender-4.5.9-windows-x64/blender.exe`.

1. Abre `Mensajero_v5_cuello.blend` con **Archivo / File → Abrir / Open**.
2. Usa **Archivo / File → Guardar como / Save As** y crea una copia, por ejemplo `Mensajero_v5_manual.blend`.
3. En el listado de objetos selecciona **`Cabeza_v3 | anatomia y UV`**, que contiene cabeza y cuello. En esta copia ya está seleccionado.
4. Cambia **Modo Objeto / Object Mode** a **Modo Escultura / Sculpt Mode** con el selector de la esquina superior izquierda de la vista 3D.
5. La cara y el resto de la cabeza están protegidos por una máscara; la parte baja del cuello queda libre. Mantén **Mayús / Shift** mientras pasas el pincel para suavizar, con pasadas pequeñas y poca intensidad.
6. Gira alrededor del modelo con el botón central del ratón y acerca con la rueda. Guarda la copia cuando el resultado te guste.

La máscara se ha creado sólo para este objeto. Si seleccionas la ropa o el pelo estarás editando una pieza distinta. Evita borrar la máscara de la cabeza si quieres mantener protegida la cara. Para esta clase de retoque no hace falta usar Remesh ni Dyntopo: basta mover o suavizar los vértices existentes para conservar rig y UV.

### Alternativa precisa: Modo Edición

El grupo **`RETOQUE_CUELLO`** contiene los vértices permitidos del cuello. En Modo Edición, deselecciona todo, ve a Datos del objeto (triángulo verde) → Grupos de vértices, elige `RETOQUE_CUELLO` y pulsa Seleccionar. Con edición proporcional desactivada puedes usar **G** para mover los vértices y restringir el eje con **X**, **Y** o **Z**. Realiza movimientos de pocos milímetros y revisa también de perfil.

## Reproducir la corrección

Desde la carpeta Rivermont:

```powershell
& '.\.tools\blender-4.5.9-windows-x64\blender.exe' --background --python-exit-code 1 --python '.\corregir_cuello_v5.py'
```

El script parte del archivo nativo v4 y escribe sólo en `entrega_personaje_v5/`. No transfiere a código tus retoques manuales. Conserva tus ediciones con otro nombre y no regeneres sobre ellas.

## Procedencia y estado

Se mantienen los recursos y permisos de v4, con cabeza y manos derivadas de MakeHuman CC0. No se incorporan nuevos recursos externos. Se conserva la documentación legal en `LICENCIAS/`.

La carpeta sigue siendo de autoría y está excluida del juego con `.gdignore`. No se sustituye el humanoide de la PoC. Las imágenes son renders de Blender; no se atribuyen al nuevo recurso las mediciones de rendimiento de versiones anteriores del juego.
