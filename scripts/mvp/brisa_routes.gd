extends RefCounted

# Public landmark IDs. Interior points use the existing room coordinates.
const POINTS := {
 &"studio_start": Vector3(0,-20,3.55),
 &"studio_exit": Vector3(0,-20,1),
 &"home_promenade": Vector3(13.5,0,2.5),
 &"market_entrance": Vector3(58.5,0,1.3),
 &"market_promenade": Vector3(58.5,0,2.5),
 &"market_counter": Vector3(20,-20,2.58),
 &"market_exit": Vector3(20,-20,6),
 &"market_returns": Vector3(60.35,0,2.35),
 &"plaza_neighbor": Vector3(108,0,9),
 &"bank_window": Vector3(77.06,0,2.5),
 &"loading_yard": Vector3(86,0,10.35),
 &"pond_mailbox": Vector3(245,0,20),
 &"olmos_mailbox": Vector3(189,0,39.5),
 &"arcade_collection": Vector3(57,0,139),
 &"terrace_collection": Vector3(65,0,163),
 &"boulevard_collection": Vector3(204,0,135),
 &"warehouse_collection": Vector3(233,0,164),
}

# Approach and turning points. The closures stay outside the destination catalogue.
const CLOSURES := {
 &"BR-N": [Vector3(161,0,-46), Vector3(161,0,-50), Vector3(165,0,-45)],
 &"BR-E": [Vector3(284,0,106), Vector3(288,0,106), Vector3(283,0,102)],
 &"BR-S": [Vector3(152,0,246), Vector3(152,0,250), Vector3(156,0,245)],
 &"BR-O": [Vector3(-8,0,49), Vector3(-12,0,49), Vector3(-7,0,53)],
}
