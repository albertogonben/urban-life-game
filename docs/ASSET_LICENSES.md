# Recursos, procedencia y licencias

Revisión: 18 de diciembre de 2026. Presupuesto consumido: 0 €. No se descargó ni incorporó ningún paquete gráfico externo.

| Recurso incorporado | Origen / archivos | Derechos y atribución |
|---|---|---|
| Edificios, árboles, bancos, farolas, coches y mobiliario | Geometría original escrita para este proyecto: scripts/neighborhood.gd y geometry.gd | Sin recurso de terceros ni atribución externa; código fuente completo en el repositorio |
| Personaje, NPC y animaciones | Originales: scripts/humanoid.gd; escenas de jugador y residente | Sin recurso de terceros; sin modelos o animaciones importados |
| Icono de ciudad | SVG original assets/ui/icon.svg | Sin recursos gráficos externos ni atribución externa |
| Cielo, materiales y UI | Parámetros y código originales; primitivas y fuente de interfaz integrada de Godot | Motor Godot bajo MIT; fuente integrada del motor bajo sus licencias incluidas por Godot |

No se declara CC0 el código original ni se inventa una licencia general del repositorio. El propietario decide su licencia de distribución. Los recursos originales están incluidos para reproducir y modificar esta PoC.

## Fuentes gratuitas investigadas, no incorporadas

- Kenney City Kit (Commercial): https://kenney.nl/assets/city-kit-commercial — página oficial indica CC0. El paquete ofrece edificios, pero esta PoC usa arquitectura original para mantener una escala peatonal y una paleta únicas.
- Quaternius Ultimate Animated Character Pack: https://quaternius.com/packs/ultimatedanimatedcharacter.html — página oficial indica CC0, uso personal y comercial, FBX/OBJ/Blend. Se opta por personaje articulado original coherente con la geometría del barrio, sin conversión/importación.
- CC0: https://creativecommons.org/publicdomain/zero/1.0/ — permite copiar, modificar y distribuir sin obligación de atribución, sujeto a derechos ajenos a copyright. No hay contenido de esos paquetes en la entrega; no se transfiere su licencia a los recursos originales.

## Motor y tipografía

Godot: https://godotengine.org/license/ y https://github.com/godotengine/godot/blob/master/COPYRIGHT.txt. La herramienta tools/Write-Notices.gd genera THIRD_PARTY_NOTICES.txt a partir de Engine.get_license_text(), get_copyright_info() y get_license_info() del Godot instalado. Incluye texto MIT del motor, avisos de componentes y sus licencias (incluidas fuentes integradas). Se conserva en el ZIP. Los avisos del editor pueden incluir componentes no usados por la plantilla web; se mantiene este conjunto conservador completo. No se presupone que el exportador cree automáticamente un archivo de licencias.

Toda futura incorporación debe conservar autor, enlace directo, versión/fecha, licencia verificada, permisos de modificación y redistribución y obligaciones de atribución. No usar marcas o diseños de otros videojuegos.
