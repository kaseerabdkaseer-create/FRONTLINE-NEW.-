extends RefCounted

# Original gameplay layouts. The playable theatre spans 552 x 552 world units with remote resource outposts.
# Every theatre has three Relay objectives and five finite resource deposits, including two remote caches.
func get_map(map_id: String) -> Dictionary:
	var player_start := Vector3(-24.0, 0.0, 0.0)
	var rival_start := Vector3(24.0, 0.0, 0.0)
	var sites: Array[Vector3] = [
		Vector3(-7.0, 0.0, -10.5),
		Vector3(0.0, 0.0, 0.0),
		Vector3(7.0, 0.0, 10.5)
	]
	var deposits: Array[Vector3] = [
		Vector3(-17.0, 0.0, -8.0),
		Vector3(17.0, 0.0, 8.0),
		Vector3(0.0, 0.0, -22.0)
	]
	match map_id:
		"frostline":
			player_start = Vector3(-30.0, 0.0, -28.0)
			rival_start = Vector3(30.0, 0.0, 28.0)
			sites = [
				Vector3(-12.0, 0.0, -20.0),
				Vector3(0.0, 0.0, 0.0),
				Vector3(12.0, 0.0, 20.0)
			]
			deposits = [
				Vector3(-28.0, 0.0, -12.0),
				Vector3(28.0, 0.0, 12.0),
				Vector3(0.0, 0.0, 42.0)
			]
		"redstone":
			player_start = Vector3(-25.0, 0.0, -32.0)
			rival_start = Vector3(25.0, 0.0, 32.0)
			sites = [
				Vector3(-18.0, 0.0, 2.0),
				Vector3(0.0, 0.0, 0.0),
				Vector3(18.0, 0.0, -2.0)
			]
			deposits = [
				Vector3(-32.0, 0.0, -22.0),
				Vector3(32.0, 0.0, 22.0),
				Vector3(0.0, 0.0, -42.0)
			]
		"greenbelt":
			player_start = Vector3(-32.0, 0.0, -3.0)
			rival_start = Vector3(32.0, 0.0, 3.0)
			sites = [
				Vector3(-14.0, 0.0, -22.0),
				Vector3(0.0, 0.0, 0.0),
				Vector3(14.0, 0.0, 22.0)
			]
			deposits = [
				Vector3(-36.0, 0.0, 4.0),
				Vector3(36.0, 0.0, -4.0),
				Vector3(0.0, 0.0, 43.0)
			]
		"harbor_district":
			player_start = Vector3(-34.0, 0.0, 0.0)
			rival_start = Vector3(34.0, 0.0, 0.0)
			sites = [
				Vector3(-12.0, 0.0, -18.0),
				Vector3(0.0, 0.0, 0.0),
				Vector3(12.0, 0.0, 18.0)
			]
			deposits = [
				Vector3(-28.0, 0.0, -12.0),
				Vector3(26.0, 0.0, 28.0),
				Vector3(0.0, 0.0, -44.0)
			]
	var remote_pair: Array[Vector3] = [Vector3(-178.0, 0.0, 166.0), Vector3(180.0, 0.0, -164.0)]
	match map_id:
		"frostline":
			remote_pair = [Vector3(-188.0, 0.0, 174.0), Vector3(186.0, 0.0, -172.0)]
		"redstone":
			remote_pair = [Vector3(-202.0, 0.0, -145.0), Vector3(202.0, 0.0, 142.0)]
		"greenbelt":
			remote_pair = [Vector3(-190.0, 0.0, 24.0), Vector3(190.0, 0.0, -24.0)]
		"harbor_district":
			remote_pair = [Vector3(-12.0, 0.0, 205.0), Vector3(12.0, 0.0, -205.0)]
	deposits.append_array(remote_pair)
	return {
		"sites": sites,
		"deposits": deposits,
		"player_start": player_start,
		"rival_start": rival_start
	}
