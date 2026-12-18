# Diseño técnico implementado

Godot 4.8.stable.official.6b1d9928d, GDScript, Compatibility (gl_compatibility), WebGL 2 y WebAssembly sin hilos. Sin plugins, texturas externas, servicios o dependencias de ejecución. La escena principal instancia barrio, jugador y HUD; importa la biblioteca Blender de Rivermont y ensambla instancias deterministas.

## Responsabilidades

- main.gd: configura InputMap antes de cargar hijos, Escape y captura mediante clic.
- player.gd: CharacterBody3D, cápsula radio 0.3 m / altura 1.8 m; caminar 1.6 m/s, correr 4.5 m/s; aceleración 16 m/s² y gravedad 22 m/s²; movimiento relativo al yaw real de la cámara; rotación suave del visual, frenada al liberar ratón, liberación al perder foco.
- orbit_camera.gd: rig independiente de rotación del modelo, anclaje suavizado con exponencial independiente del framerate; sensibilidad 0.0025 rad/píxel, pitch entre -0.85 y 0.38 rad; brazo inicial 3.2 m, zoom suavizado entre 1.8 y 6 m, rueda con captura activa; R restablece distancia y pitch y orienta detrás del cuerpo. SpringArm con barrido esférico radio 0.22 m y margen 0.22 m, máscara capa 1, jugador excluido. Anclaje de torso a 1.30 m y pitch inicial -0.10 rad. Camera3D FOV 70°, near 0.12, far 150.
- humanoid.gd: instancia el GLB Rivermont v5, obtiene AnimationPlayer/Skeleton3D, mezcla idle/walk/run durante 0.18 s y ajusta speed_scale a los pasos de autoría (1.1/3.5 m/s). Frente -Z ya preparado en el GLB; no se añade giro extra. El estado deriva de velocidad efectiva: idle ≤0.15, walk ≤2.5, run >2.5 m/s. NPC con variante de materiales independiente, mismo rig y sólo reposo.
- neighborhood.gd: 8 conjuntos de fachadas, sólidos arquitectónicos, carretera principal y ramal visual, aceras de desnivel mínimo, jardines y límites físicos visibles. Composición editable por funciones y posiciones, sin generador infinito.
- geometry.gd: caché de materiales por color para pavimento y señalización; ya no crea mallas primitivas. rivermont_assets.gd: caché de PackedScene GLB, instancias y colisiones BoxShape separadas de los visuales. Todas las mallas visibles se exportan desde Blender.
- hud.gd: controles, estado de ratón y FPS alternables F3. Escala con canvas_items.

## Rendimiento y límites

Un sol con sombras hasta 65 m, iluminación ambiente, sin GI, SSAO ni efectos costosos. MSAA 2×; sin transparencias en escaparates, con paneles opacos, reflejos geométricos y exposición en relieve. Modelado modular de baja complejidad sin imágenes grandes. Los GLB agrupan mallas por material y se reutilizan como PackedScene. Edificios de 5 592 a 13 212 triángulos y 11–12 superficies; mensajero v5: 65 010 triángulos, 22 huesos. Dos instancias del personaje; se conservó su geometría aprobada sin decimarla. El bloque unitario se escala para pavimentos y señalización. Todavía no hay LOD ni MultiMesh. La optimización adicional depende del perfil real: no asumir 60 FPS por usar pocos polígonos.

Sólo escritorio con teclado y ratón. Sin mando, móvil, salto ni escaleras. La vía secundaria es una referencia visual y termina en fachadas; no representa otro distrito. La cámara puede acercarse al personaje junto a obstáculos; validar comodidad a mano. No hay interfaz de sensibilidad en esta PoC.

## Construcción reproducible

tools/ usa Godot vía parámetro o GODOT_PATH. Validate detecta errores en logs además del código de salida; exporta sólo si pasan las pruebas. Web preset sin extensión/hilos/PWA; el servidor TCP local envía MIME application/wasm y no exige aislamiento COOP/COEP. Usa loopback y cierra conexiones. ZIP creado con API .NET, index.html verificado en raíz. Las pruebas opcionales de navegador requieren Playwright instalado aparte; no es dependencia del juego.


## Instrumentación de QA web

La URL ?qa=1 habilita únicamente una lectura local de FPS, posición, estado de animación, órbita y visibilidad del contador en window.urbanLifeQA, cada 250 ms mediante JavaScriptBridge. Por defecto está desactivada. No envía datos ni requiere servicios. tests/browser-smoke.cjs utiliza esta lectura y eventos reales de navegador; guarda JSON y capturas en builds/qa. Los FPS se leen del motor y no se infieren del ritmo de requestAnimationFrame.

## Fuente gráfica unificada

La fuente de autoría del entorno es el kit Blender local Rivermont y sus materiales; tools/build_rivermont.py genera la biblioteca y un catálogo .blend editable, sin sobrescribir ninguna entrega anterior. tools/Build-Rivermont.ps1 acepta -Blender o BLENDER_PATH y usa como alternativa el Blender portátil ya presente en Rivermont/.tools. No es necesario instalar Blender para jugar o exportar los GLB existentes. El código de generación requiere el archivo nativo original; el catálogo derivado por sí solo sirve para editar los recursos exportados. Rivermont/.gdignore y art/rivermont/.gdignore excluyen originales y herramientas del importador y del PCK.

Cada exportación copia las licencias y procedencia MakeHuman al directorio web licenses/makehuman. La base anatómica CC0 no se usa para objetos urbanos. No se han incorporado recursos nuevos de Internet.
