extends RefCounted

const MISSIONS := {
	"relay_belt": {
		"objective": "network", "hold_seconds": 65.0, "time_limit": 900.0,
		"player_alloy": 620.0, "player_energy": 360.0, "rival_resources": 420.0,
		"player_bonus_units": [], "rival_bonus_units": []
	},
	"blackout_protocol": {
		"objective": "central", "hold_seconds": 80.0, "time_limit": 960.0,
		"player_alloy": 480.0, "player_energy": 225.0, "rival_resources": 640.0,
		"player_bonus_units": ["engineer"], "rival_bonus_units": ["sentinel"]
	},
	"supply_line": {
		"objective": "network", "hold_seconds": 55.0, "time_limit": 720.0,
		"player_alloy": 820.0, "player_energy": 500.0, "rival_resources": 680.0,
		"player_bonus_units": ["surveyor"], "rival_bonus_units": ["sentinel", "aegis"]
	},
	"frontier_hold": {
		"objective": "network", "hold_seconds": 90.0, "time_limit": 1080.0,
		"player_alloy": 900.0, "player_energy": 620.0, "rival_resources": 820.0,
		"player_bonus_units": ["engineer", "sentinel"], "rival_bonus_units": ["engineer", "sentinel"]
	},
	"frontier_survey": {
		"objective": "network", "hold_seconds": 180.0, "opening_seconds": 420.0, "time_limit": 2700.0,
		"player_alloy": 450.0, "player_energy": 270.0, "rival_resources": 760.0,
		"player_bonus_units": [], "rival_bonus_units": []
	}
}

func get_mission(mission_id: String) -> Dictionary:
	var selected: Dictionary = MISSIONS.get(mission_id, MISSIONS["relay_belt"])
	return selected.duplicate(true)
