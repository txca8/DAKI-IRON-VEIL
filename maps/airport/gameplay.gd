extends Node3D
## Gameplay half of the Airport map: collision (in the scene) and spawn data.


func spawn_points() -> Array[Transform3D]:
	var out: Array[Transform3D] = []
	for p: Vector3 in [
	Vector3(-53, 0.05, -32),
	Vector3(-52, 0.05, -32),
	Vector3(-51, 0.05, -32),
	Vector3(-50, 0.05, -32),
	Vector3(-53, 0.05, -12),
	Vector3(-52, 0.05, -12),
	Vector3(-51, 0.05, -12),
	Vector3(-50, 0.05, -12),
	Vector3(-53, 0.05, 12),
	Vector3(-52, 0.05, 12),
	Vector3(-51, 0.05, 12),
	Vector3(-50, 0.05, 12),
	Vector3(-53, 0.05, 36),
	Vector3(-52, 0.05, 36),
	Vector3(-51, 0.05, 36),
	Vector3(-50, 0.05, 36),
	Vector3(53, 0.05, -32),
	Vector3(52, 0.05, -32),
	Vector3(51, 0.05, -32),
	Vector3(50, 0.05, -32),
	Vector3(53, 0.05, -12),
	Vector3(52, 0.05, -12),
	Vector3(51, 0.05, -12),
	Vector3(50, 0.05, -12),
	Vector3(53, 0.05, 12),
	Vector3(52, 0.05, 12),
	Vector3(51, 0.05, 12),
	Vector3(50, 0.05, 12),
	Vector3(53, 0.05, 36),
	Vector3(52, 0.05, 36),
	Vector3(51, 0.05, 36),
	Vector3(50, 0.05, 36)]:
		out.append(Transform3D(Basis(Vector3.UP, -PI / 2.0 if p.x < 0.0 else PI / 2.0), p))
	return out


func pickup_spots() -> Array:
	var out := [
		{"weapon": &"rail_sniper", "position": Vector3(-8.0, 0.30000000000000004, -24.0), "respawn_ticks": 7200},
		{"weapon": &"arc_launcher", "position": Vector3(-33.0, 0.30000000000000004, 15.0), "respawn_ticks": 5400},
	]
	for p: Vector3 in [Vector3(-38, 0, -18), Vector3(11, 0, -19), Vector3(29, 0, -16), Vector3(-40, 0, 14)]:
		out.append({"weapon": &"grenade", "position": p, "respawn_ticks": 1200})
	return out


func flag_bases() -> Array:
	return [Vector3(-46.800000000000004, 0.05, 1), Vector3(46.800000000000004, 0.05, 1)]
