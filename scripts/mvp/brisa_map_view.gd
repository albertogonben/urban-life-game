extends Control

const Navigation = preload("res://scripts/mvp/brisa_navigation.gd")
const MINT := Color("71f1d2")
const GOLD := Color("ffda81")
const LAND := Color("233c3d")
const ROAD := Color("537277")
const TRAIL := Color("79948b")
const WATER := Color("27495d")
const BLOCK := Color("3b5350")
const INK := Color("101f2a")
const RADIUS := 74.0
const DISTRICT_CENTER := Navigation.DISTRICT.position+Navigation.DISTRICT.size*.5

var navigation: Navigation
var mini := false
var zoom := 1.0
var center := DISTRICT_CENTER
var selected: StringName
var clip := PackedVector2Array()
var caption_style := StyleBoxFlat.new()

func _ready() -> void:
 clip_contents = not mini
 if mini:
  for i in 64:
   clip.append(pivot()+Vector2.from_angle(TAU*i/64.0)*RADIUS)
 caption_style.bg_color = INK
 caption_style.set_corner_radius_all(8)

func pivot() -> Vector2:
 return Vector2(RADIUS,RADIUS) if mini else size*.5

func scale_map() -> float:
 if mini:
  return 1.42
 return maxf(.1,minf(size.x-46,size.y-32)/Navigation.DISTRICT.size.x)*zoom

func screen_point(point: Vector2) -> Vector2:
 return pivot()+(point-(navigation.position if mini else center))*scale_map()

func shape(points: PackedVector2Array, tint: Color) -> void:
 if not mini:
  draw_colored_polygon(points,tint)
  return
 var bounds := Rect2(points[0],Vector2.ZERO)
 var within := true
 for point in points:
  bounds = bounds.expand(point)
  within = within and point.distance_squared_to(pivot()) < (RADIUS-1)*(RADIUS-1)
 if not bounds.intersects(Rect2(0,0,RADIUS*2,RADIUS*2)):
  return
 if within:
  draw_colored_polygon(points,tint)
  return
 for polygon in Geometry2D.intersect_polygons(points,clip):
  if polygon.size() >= 3 and not Geometry2D.triangulate_polygon(polygon).is_empty():
   draw_colored_polygon(polygon,tint)

func area(rect: Rect2, tint: Color) -> void:
 var at := screen_point(rect.position)
 var end := screen_point(rect.end)
 shape(PackedVector2Array([at,Vector2(end.x,at.y),end,Vector2(at.x,end.y)]),tint)

func line(from: Vector2, to: Vector2, tint: Color, width: float) -> void:
 if not mini:
  draw_line(from,to,tint,width,true)
  return
 var normal := (to-from).normalized().orthogonal()*width*.5
 if normal != Vector2.ZERO:
  shape(PackedVector2Array([from+normal,to+normal,to-normal,from-normal]),tint)

func streets(lines: Array, tint: Color, width: float) -> void:
 for street: Array in lines:
  for i in range(1,street.size()):
   var a: Array = street[i-1]
   var b: Array = street[i]
   line(screen_point(Vector2(a[0],a[1])),screen_point(Vector2(b[0],b[1])),tint,width)

func _draw() -> void:
 if not navigation:
  return
 if mini:
  draw_circle(pivot(),RADIUS,INK,true,-1,true)
 else:
  draw_rect(Rect2(Vector2.ZERO,size),INK)
 area(Rect2(288,-50,20,300),WATER)
 area(Navigation.DISTRICT,LAND)
 for block in Navigation.BLOCKS:
  area(block,BLOCK)
 area(Rect2(97,1,25,16),Color("3c5650"))
 area(Rect2(54,145,22,24),BLOCK)
 area(Rect2(226,160,40,17),BLOCK)
 streets(Navigation.STREETS,ROAD,scale_map()*8.5)
 area(Rect2(228,4.5,12,29),WATER)
 streets(Navigation.FOOTPATHS,TRAIL,scale_map()*3.5)
 area(Rect2(228,17.8,12,4.4),Color("a19273"))
 for i in range(1,navigation.path.size()):
  line(screen_point(navigation.path[i-1]),screen_point(navigation.path[i]),
   GOLD if navigation.objective != &"" else MINT,3.0 if mini else 4.0)
 for id: StringName in Navigation.PLACES:
  if id != navigation.active_destination() and id != navigation.objective:
   pin(id,Color("c4d5c9"))
 for id in navigation.stops:
  if id != navigation.objective:
   pin(id,GOLD if navigation.objective != &"" else Color("c4d5c9"))
 if navigation.active_destination() != &"":
  pin(navigation.active_destination(),GOLD if navigation.objective != &"" else MINT,true)
 draw_player()
 var font := get_theme_default_font()
 if mini:
  draw_arc(pivot(),RADIUS-1,0,TAU,64,Color("68858c"),2,true)
  draw_circle(Vector2(RADIUS,12),11,INK,true,-1,true)
  draw_string(font,Vector2(RADIUS-5,17),"N",HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color.WHITE)
  var caption := tr("M · Mapa")
  var width := font.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x
  draw_style_box(caption_style,Rect2(RADIUS-width*.5-10,153,width+20,24))
  draw_string(font,Vector2(RADIUS-width*.5,170),caption,HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color.WHITE)
 else:
  draw_circle(Vector2(27,27),16,INK,true,-1,true)
  draw_string(font,Vector2(21,33),"N",HORIZONTAL_ALIGNMENT_LEFT,-1,17,Color.WHITE)

func pin(id: StringName, tint: Color, active := false) -> void:
 var at := screen_point(navigation.markers[id])
 var radius := 6.0 if active else 4.0
 var offset := at-pivot()
 if mini and offset.length() > RADIUS-10:
  if not active:
   return
  at = pivot()+offset.normalized()*(RADIUS-10)
  if at.y < 21 and absf(at.x-RADIUS) < 14:
   at.y = 25
  var angle := offset.angle()+PI/2
  var pointer := PackedVector2Array([Vector2(0,-8),Vector2(6,5),Vector2(-6,5)])
  draw_set_transform(at,angle)
  draw_colored_polygon(pointer,tint)
  draw_set_transform(Vector2.ZERO)
  return
 if not mini and id == selected:
  draw_arc(at,11,0,TAU,24,Color.WHITE,1.4,true)
 draw_circle(at,radius+2,INK,true,-1,true)
 if not active and id in [&"market",&"bank"]:
  draw_rect(Rect2(at-Vector2.ONE*radius,Vector2.ONE*(radius*2)),tint)
  if id == &"bank":
   draw_line(at+Vector2(-3,0),at+Vector2(3,0),INK,1)
 else:
  draw_circle(at,radius,tint,true,-1,true)
 if active:
  draw_circle(at,2.1,INK,true,-1,true)

func draw_player() -> void:
 var point := screen_point(navigation.position)
 var arrow := PackedVector2Array([Vector2(0,-10),Vector2(6,7),Vector2(0,4),Vector2(-6,7)])
 draw_set_transform(point,navigation.heading)
 draw_polyline(arrow+PackedVector2Array([arrow[0]]),INK,3,true)
 draw_colored_polygon(arrow,MINT)
 draw_set_transform(Vector2.ZERO)
