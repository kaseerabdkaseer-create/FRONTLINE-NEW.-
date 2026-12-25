extends RefCounted

# Original gameplay layouts. Coordinates stay inside the 140 x 140 playable field.
# Every theatre has three Relay objectives and three finite resource deposits.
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
				Vector3(-26.0, 0.0, -28.0),
				Vector3(26.0, 0.0, 28.0),
				Vector3(0.0, 0.0, -44.0)
			]
	return {
		"sites": sites,
		"deposits": deposits,
		"player_start": player_start,
		"rival_start": rival_start
	}
