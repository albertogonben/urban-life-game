extends RefCounted

const Brisa = preload("res://scripts/mvp/brisa.gd")
const Points = preload("res://scripts/mvp/brisa_routes.gd").POINTS
const DISTRICT := Brisa.DISTRICT
const PLACES := {
 &"market":"Mercado Brisa", &"neighbor":"Plaza de Barrio Brisa", &"home":"Vivienda",
 &"bank":"Ventanilla del banco", &"box":"Zona de carga"}
const APPROACHES := {
 &"home":&"home_promenade", &"market":&"market_entrance", &"neighbor":&"plaza_neighbor",
 &"bank":&"bank_window", &"box":&"loading_yard", &"courier":&"loading_yard",
 &"box_drop":&"market_returns"}

# The cartography follows the D1 promenade and the D5 roads and footpaths.
const STREETS := [
 [[0,9],[164,9]], [[161,-50],[161,34],[215,34]], [[192,34],[192,167],[265,167]],
 [[-12,49],[94.5,49]], [[94.5,18],[94.5,176]], [[94.5,106],[288,106]],
 [[29,172],[94.5,172]], [[229,167],[229,211],[152,211],[152,250]]]
const FOOTPATHS := [
 [[192,34],[208,23],[220,20],[252,20]], [[245,20],[262,35],[262,103]],
 [[29,172],[37,149],[65,145],[82,155],[94.5,156]], [[65,145],[65,172]],
 [[94.5,140],[152,140],[192,135],[204,135]], [[152,140],[152,211]]]
const BLOCKS := [
 Rect2(0,-8,126,8), Rect2(0,18,90,8), Rect2(99,18,27,8),
 Rect2(140,-29,8,61), Rect2(177,-29,8,61), Rect2(16,60,74,8),
 Rect2(16,178,74,8), Rect2(105,91,69,8), Rect2(105,116,69,8),
 Rect2(13,127,68,8), Rect2(206,73,43,9), Rect2(229,147,37,12)]

# Approaches and turns from the measured D5 routes. Markers use the exact
# interaction targets while paths end on their walkable side.
const CORE_PATHS := [
 [&"home_promenade",&"market_entrance",&"market_promenade",&"market_returns",[64,2.5],&"bank_window",[82.5,2.5],[82.5,9]],
 [[64,2.5],[64,9],[82.5,9],[94.5,9],[105,9],&"plaza_neighbor"],
 [[82.5,9],&"loading_yard",[94.5,9]]]
const OPEN_PATHS := [
 [[105,9],[108,6.35],[115,6.35],[119,9],[161,9],[161,34],[192,34],[208,23],[220,20],&"pond_mailbox"],
 [[192,34],&"olmos_mailbox"],
 [[94.5,9],[94.5,140],[94.5,156],[82,155],[65,145],&"arcade_collection"],
 [[65,145],&"terrace_collection"],
 [[94.5,140],[152,140],[192,135],&"boulevard_collection"],
 [[192,34],[192,135],[192,167],[233,167],&"warehouse_collection"]]

var markers := {}
var position := Vector2.ZERO
var heading := 0.0
var objective: StringName
var stops: Array[StringName] = []
var waypoint: StringName
var path := PackedVector2Array()
var graphs: Array[AStar2D] = []
var nodes: Array[Dictionary] = []
var edges: Array[Array] = []
var last_position := Vector2.INF
var last_destination: StringName

func _init() -> void:
 for extended in [false,true]:
  var graph := AStar2D.new()
  var ids := {}
  var segments: Array[Vector2i] = []
  for line in CORE_PATHS + (OPEN_PATHS if extended else []):
   var previous := -1
   for stop: Variant in line:
    var point := project(Points[stop]) if stop is StringName else Vector2(stop[0],stop[1])
    if not ids.has(point):
     var id := graph.get_available_point_id()
     ids[point] = id
     graph.add_point(id,point)
    var current: int = ids[point]
    if previous != -1 and not graph.are_points_connected(previous,current):
     graph.connect_points(previous,current)
     segments.append(Vector2i(previous,current))
    previous = current
  graphs.append(graph)
  nodes.append(ids)
  edges.append(segments)

static func project(point: Vector3) -> Vector2:
 return Vector2(point.x,point.z)

static func map_position(point: Vector3, inside: bool, shop: bool) -> Vector2:
 if not inside:
  return project(point)
 if shop:
  return project(Brisa.MARKET) + Vector2(point.x-Brisa.SHOP.x,point.z-Points[&"market_exit"].z)
 return project(Brisa.HOME) + Vector2(point.x-Brisa.ROOM.x,-point.z)

func initialize(targets: Array[Brisa.Target]) -> void:
 for target in targets:
  var shop := target.id in [&"merchant",&"leave_market"]
  markers[target.id] = map_position(target.point,shop or target.id == &"leave_home",shop)

func active_destination() -> StringName:
 return objective if objective != &"" else waypoint

func update_route(player: Vector3, inside: bool, shop: bool, extended: bool,
 space: PhysicsDirectSpaceState3D) -> void:
 var destination := active_destination()
 if destination == last_destination and position.distance_squared_to(last_position) < .64:
  if not path.is_empty():
   path[0] = position
  return
 last_position = position
 last_destination = destination
 path.clear()
 if destination == &"":
  return
 if inside and destination in [&"leave_home",&"leave_market",&"merchant"]:
  path = PackedVector2Array([position,markers[destination]])
  return
 var goal: StringName = APPROACHES.get(destination,destination)
 var index := int(extended)
 if not Points.has(goal) or not nodes[index].has(project(Points[goal])):
  return
 var graph := graphs[index]
 var join := position
 var segment := Vector2i(-1,-1)
 var best := INF
 for edge: Vector2i in edges[index]:
  var point := Geometry2D.get_closest_point_to_segment(position,
   graph.get_point_position(edge.x),graph.get_point_position(edge.y))
  var distance := position.distance_squared_to(point)
  if distance >= best:
   continue
  if not inside and distance > .01:
   var ray := PhysicsRayQueryParameters3D.create(player+Vector3.UP*.65,Vector3(point.x,.65,point.y),5)
   if not space.intersect_ray(ray).is_empty():
    continue
  join = point
  segment = edge
  best = distance
 if segment.x == -1:
  return
 var start := graph.get_available_point_id()
 graph.add_point(start,join)
 graph.connect_points(start,segment.x)
 graph.connect_points(start,segment.y)
 path = graph.get_point_path(start,nodes[index][project(Points[goal])])
 graph.remove_point(start)
 path.insert(0,position)
