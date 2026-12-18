# Diseño técnico implementado

Godot 4.8.stable.official.6b1d9928d, GDScript, Compatibility (gl_compatibility), WebGL 2 y WebAssembly sin hilos. Sin plugins, texturas externas, servicios o dependencias de ejecución. La escena principal instancia barrio, jugador y HUD; la carga construye primitivas locales deterministas.

## Responsabilidades

- main.gd: configura InputMap antes de cargar hijos, Escape y captura mediante clic.
- player.gd: CharacterBody3D, cápsula radio 0.3 m / altura 1.8 m; caminar 3.4 m/s, correr 6.4 m/s; aceleración 16 m/s² y gravedad 22 m/s²; movimiento relativo al yaw real de la cámara; rotación suave del visual, frenada al liberar ratón, liberación al perder foco.
- orbit_camera.gd: rig independiente de rotación del modelo, anclaje suavizado con exponencial independiente del framerate; sensibilidad 0.0025 rad/píxel, pitch entre -0.85 y 0.38 rad; brazo 5.6 m con barrido esférico radio 0.22 m y margen 0.22 m, máscara capa 1, jugador excluido. Camera3D FOV 66°, near 0.12, far 150.
- humanoid.gd: articulaciones de brazos y piernas, respiración en reposo, balanceo alterno y oscilación de torso en caminar/correr. No usa esqueletos importados ni AnimationPlayer; los tres estados procedurales se derivan de velocidad efectiva. NPC usa el mismo modelo sin locomoción.
- neighborhood.gd: 8 conjuntos de fachadas, sólidos arquitectónicos, carretera principal y ramal visual, aceras de desnivel mínimo, jardines y límites físicos visibles. Composición editable por funciones y posiciones, sin generador infinito.
- geometry.gd: primitivas de 8 segmentos y materiales compartidos por color; colisión simple opcional. Los elementos ornamentales adosados a edificios comparten la envolvente sólida.
- hud.gd: controles, estado de ratón y FPS alternables F3. Escala con canvas_items.

## Rendimiento y límites

Un sol con sombras hasta 65 m, iluminación ambiente, sin GI, SSAO ni efectos costosos. MSAA 2×; sin transparencias en escaparates, que usan un color sólido. Modelado modular de baja complejidad sin imágenes grandes. La mayoría de primitivas comparten materiales; las geometrías se generan al iniciar y no están aún combinadas en MultiMesh. La optimización adicional depende del perfil real: no asumir 60 FPS por usar pocos polígonos.

Sólo escritorio con teclado y ratón. Sin mando, móvil, salto ni escaleras. La vía secundaria es una referencia visual y termina en fachadas; no representa otro distrito. La cámara puede acercarse al personaje junto a obstáculos; validar comodidad a mano. No hay interfaz de sensibilidad en esta PoC.

## Construcción reproducible

tools/ usa Godot vía parámetro o GODOT_PATH. Validate detecta errores en logs además del código de salida; exporta sólo si pasan las pruebas. Web preset sin extensión/hilos/PWA; el servidor TCP local envía MIME application/wasm y no exige aislamiento COOP/COEP. Usa loopback y cierra conexiones. ZIP creado con API .NET, index.html verificado en raíz. Las pruebas opcionales de navegador requieren Playwright instalado aparte; no es dependencia del juego.


## Instrumentación de QA web

La URL ?qa=1 habilita únicamente una lectura local de FPS, posición, estado de animación, órbita y visibilidad del contador en window.urbanLifeQA, cada 250 ms mediante JavaScriptBridge. Por defecto está desactivada. No envía datos ni requiere servicios. tests/browser-smoke.cjs utiliza esta lectura y eventos reales de navegador; guarda JSON y capturas en builds/qa. Los FPS se leen del motor y no se infieren del ritmo de requestAnimationFrame.
