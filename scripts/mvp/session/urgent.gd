extends RefCounted

const POINTS := [&"arcade_collection",&"terrace_collection",&"boulevard_collection",&"warehouse_collection"]
const WAIT := 120.0
const PENALTY := 2

# Walking metres. Index 0 is loading_yard, followed by POINTS in order.
# Upper triangle, calibrated in tests/mvp/district_route.gd.
const METRES := [
 [0.0,197.72,205.68,245.68,309.68],
 [0.0,0.0,27.91,167.95,231.89],
 [0.0,0.0,0.0,175.91,239.82],
 [0.0,0.0,0.0,0.0,87.89],
]

static func leg(from: int, to: int) -> float:
 return METRES[mini(from,to)][maxi(from,to)] if from != to else 0.0

static func quote(points: Array) -> Dictionary:
 var stops: Array[int] = []
 for id in points:
  stops.append(POINTS.find(id)+1)
 var metres := _shortest_return(0,stops)
 var hundreds := floori(metres/100.0)
 return {"seconds":ceili(metres/2.5+8*points.size()+30),
  "pay":8+4*points.size()+4*hundreds,"xp":4+2*points.size()+hundreds}

static func _shortest_return(from: int, remaining: Array[int]) -> float:
 if remaining.is_empty():
  return leg(from,0)
 var shortest := INF
 for next in remaining:
  var rest := remaining.duplicate()
  rest.erase(next)
  shortest = minf(shortest,leg(from,next)+_shortest_return(next,rest))
 return shortest
