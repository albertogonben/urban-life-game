# Diseño técnico · 0.0.3

Godot 4.8.stable.official.6b1d9928d, Compatibility, física a 60 Hz. Ventana de referencia de 1280 × 720, WebGL 2 y WebAssembly sin hilos. El arranque de project.godot es scenes/main/main.tscn. Ningún recurso jugable se carga de builds ni de art_lab.

## Composición

| Nodo | Responsabilidad |
|---|---|
| UrbanLife | scripts/main.gd registra entradas físicas y captura, aplica la vista de Lu e instrumenta sólo con ?qa=1 |
| BarrioBrisa | scenes/world/neighborhood.tscn instancia street.glb. scripts/neighborhood.gd configura alfa, repite objetos y define cajas mediante scripts/rivermont_assets.gd |
| Player | scenes/player/player.tscn, CharacterBody3D capa 2 sobre 1, cápsula de radio 0,30 m y altura 1,80 m, snap de 0,35 m |
| Visual | scripts/humanoid.gd instancia el modelo, resuelve Skeleton3D y AnimationPlayer, aplica filtro y pistas de apoyo |
| CameraRig | scenes/camera/orbit_camera.tscn y scripts/orbit_camera.gd. Seguimiento global con SpringArm3D, esfera de 0,22 m, margen de 0,22 m sobre capa 1 |
| HUD | scripts/hud.gd, CanvasLayer con ventana de 120 tiempos, refresco del panel cada 300 ms y sesiones locales |

## Contrato de personaje

Se usa el nodo Visual como configuración serializada en la escena. Para un solo modelo evita otro registro de recursos. Se exponen character_id, display_name, model_scene (PackedScene), model_scale, facing_degrees, clip_names, support_mm, walk_stride y run_stride. Lu usa escala 1 y giro de 180° para mirar a −Z. El adaptador espera una malla principal, un esqueleto y un reproductor. Otro rig requeriría comprobar esas condiciones, calibrar el contacto y verificar que no comparte pistas incompatibles. No existe selector.

player.gd limita la entrada a longitud uno y la rota según la cámara. Marcha 1,6 m/s, carrera 4,5 m/s, aceleración 18 y frenada 29 m/s². La velocidad horizontal real tras move_and_slide alimenta la cadencia y evita andar contra una pared. Giro máximo 16 rad/s. Clips parado, andar y correr en bucle, 20 muestras verticales por ciclo, zancadas de 1,65 y 2,42 m. Transición de 110 ms o 130 ms entre locomociones con transferencia de fase. Histéresis a 2,12 y 2,48 m/s.

La vista inicial parte de yaw −1,32, pitch −0,035 rad, FOV 61° y distancia de 3,2 m. R sigue la orientación actual y recupera pitch −0,10 y distancia. Zoom de 1,8 a 6 m, inclinación limitada a [−0,85, 0,38]. Liberar el ratón suspende el desplazamiento manual.

## Empaquetado y medición

El preset Web selecciona la escena y explícitamente el script de colisiones para incluir la dependencia indirecta. La exportación comprueba el listado del PCK y añade avisos externos. Visibilidad y sólidos son independientes. Los edificios y extremos se aproximan con cajas, con horizonte sólo visual. Para otro distrito se puede instanciar otra escena de mundo sin alterar Player.

F8 conserva un tiempo por fotograma y suma desplazamiento horizontal de física. Al cerrar ordena los tiempos, informa P50, P95, P99 por rango, máximo, pausas, distancia y contadores de render del último instante. Un cero no disponible figura como N/D. F9 usa descarga o portapapeles. Sin envío de datos. El modo explícito --bench o ?bench=1 sustituye temporalmente la entrada por un recorrido de prueba.
