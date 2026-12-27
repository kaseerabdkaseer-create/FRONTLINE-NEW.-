extends RefCounted

# Small, deterministic strategy layer. It scores fictional Relay objectives and
# keeps orders stable so the rival reads as an opponent rather than a waypoint spinner.

func role_for_unit(kind: String, capture_value: float, siege_value: float) -> String:
	if kind in ["aegis", "medevac_heli"]:
		return "support"
	if kind in ["skyguard", "falcon"]:
		return "air_defense"
	if kind == "viper_heli":
		return "assault"
	if kind == "scout_drone":
		return "recon"
	if capture_value >= 0.75:
		return "capture"
	if siege_value >= 0.90:
		return "assault"
	return "escort"


func should_keep_assignment(context: Dictionary, role: String, is_guard_candidate: bool) -> bool:
	var owner := int(context.get("owner", 0))
	var visible_player_presence := int(context.get("player_presence", 0))

	# A site under direct pressure stays a valid task for its assigned force.
	if visible_player_presence > 0:
		return true

	# Neutral and player-held sites still need to be captured or contested.
	if owner != -1:
		return true

	# Once the rival owns a quiet site, only its selected guard remains there.
	return is_guard_candidate


func should_hold_guard(context: Dictionary, distance_to_site: float, is_guard_candidate: bool) -> bool:
	return (
		is_guard_candidate
		and int(context.get("owner", 0)) == -1
		and int(context.get("player_presence", 0)) == 0
		and distance_to_site <= 6.6
	)


func choose_base_action(snapshot: Dictionary) -> String:
	var bank := float(snapshot.get("bank", 0.0))
	var elapsed := float(snapshot.get("elapsed", 0.0))
	var workshops := int(snapshot.get("workshops", 0))
	var hangars := int(snapshot.get("hangars", 0))
	var research_labs := int(snapshot.get("research_labs", 0))
	var bastions := int(snapshot.get("bastions", 0))
	var warehouses := int(snapshot.get("warehouses", 0))
	var player_air := int(snapshot.get("player_air", 0))
	if workshops == 0 and bank >= 400.0:
		return "workshop"
	if player_air > 0 and hangars == 0 and bank >= 600.0:
		return "hangar"
	if research_labs == 0 and elapsed >= 75.0 and bank >= 600.0:
		return "research_lab"
	if hangars == 0 and elapsed >= 120.0 and bank >= 720.0:
		return "hangar"
	if bastions < 2 and elapsed >= 60.0 and bank >= 500.0:
		return "bastion"
	if warehouses == 0 and elapsed >= 90.0 and bank >= 450.0:
		return "warehouse"
	if workshops < 2 and elapsed >= 180.0 and bank >= 650.0:
		return "workshop"
	if bastions < 3 and elapsed >= 210.0 and bank >= 760.0:
		return "bastion"
	return "none"


func choose_economy_action(snapshot: Dictionary) -> String:
	var bank := float(snapshot.get("bank", 0.0))
	var extractor_count := int(snapshot.get("extractors", 0))
	var generator_count := int(snapshot.get("generators", 0))
	var free_deposits := int(snapshot.get("free_deposits", 0))
	if free_deposits > 0 and extractor_count < 2 and bank >= 980.0:
		return "extractor"
	if free_deposits > 0 and extractor_count < 3 and bank >= 1500.0:
		return "extractor"
	if generator_count < 2 and bank >= 820.0:
		return "generator"
	if generator_count < 3 and bank >= 1450.0:
		return "generator"
	return "none"



func score_objective(context: Dictionary, role: String) -> float:
	var score := float(context.get("distance", 100.0))
	var owner := int(context.get("owner", 0))
	var assigned := int(context.get("assigned", 0))
	var rival_presence := int(context.get("rival_presence", 0))
	var player_presence := int(context.get("player_presence", 0))
	var player_air_presence := int(context.get("player_air_presence", 0))
	var capture_assignments := int(context.get("capture_assignments", 0))
	var is_current := bool(context.get("current", false))

	match role:
		"capture":
			if owner == -1:
				score += 17.0
			elif owner == 0:
				score -= 11.0
			else:
				score -= 4.0
			score += float(assigned) * 8.0
			score += float(player_presence) * 3.8
		"support":
			if owner == -1:
				score -= 2.5
			elif owner == 0:
				score -= 4.5
			else:
				score -= 5.0
			score += float(assigned) * 4.8
			score -= float(mini(player_presence, 3)) * 4.0
			score -= float(mini(capture_assignments, 2)) * 2.5
		"air_defense":
			if owner == -1:
				score += 2.0
			elif owner == 0:
				score -= 2.0
			else:
				score -= 5.0
			score += float(assigned) * 5.0
			score -= float(mini(player_air_presence, 3)) * 12.0
		"assault":
			if owner == -1:
				score += 15.0
			elif owner == 0:
				score -= 2.0
			else:
				score -= 10.0
			score += float(assigned) * 4.5
			score -= float(mini(player_presence, 3)) * 5.0
		_:
			if owner == -1:
				score += 2.0
			elif owner == 0:
				score -= 3.0
			else:
				score -= 8.0
			score += float(assigned) * 5.0
			score += float(rival_presence) * 2.2
			score -= float(mini(player_presence, 3)) * 3.5
			score -= float(mini(capture_assignments, 3)) * 2.0

	if is_current:
		score -= 6.0
	return score
