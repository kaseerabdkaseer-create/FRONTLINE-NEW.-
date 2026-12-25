extends RefCounted

const MISSIONS := {
	"relay_belt": {
		"objective": "network", "hold_seconds": 32.0, "time_limit": 420.0,
		"player_alloy": 620.0, "player_energy": 360.0, "rival_resources": 420.0,
		"player_bonus_units": [], "rival_bonus_units": []
	},
	"blackout_protocol": {
		"objective": "central", "hold_seconds": 40.0, "time_limit": 480.0,
		"player_alloy": 480.0, "player_energy": 225.0, "rival_resources": 640.0,
		"player_bonus_units": ["engineer"], "rival_bonus_units": ["sentinel"]
	},
	"supply_line": {
		"objective": "network", "hold_seconds": 26.0, "time_limit": 360.0,
		"player_alloy": 820.0, "player_energy": 500.0, "rival_resources": 680.0,
		"player_bonus_units": ["surveyor"], "rival_bonus_units": ["sentinel", "aegis"]
	}
}

func get_mission(mission_id: String) -> Dictionary:
	var selected: Dictionary = MISSIONS.get(mission_id, MISSIONS["relay_belt"])
	return selected.duplicate(true)
