extends SceneTree
const Store = preload("res://catalog_store.gd")

func _initialize() -> void:
	verify.call_deferred()
func verify() -> void:
	var ok := Store.load_catalog()
	if not ok:
		printerr(Store.error_message)
		quit(1)
		return
	var g = load("res://game_server.gd").new()
	var def := Store.get_card("urban_copycat")
	var source: Dictionary = g._new_card_state(def)
	source["current_attack"] = 4
	source["current_health"] = 3
	source["max_health"] = 5
	g.boards[0].append(source)
	g._resolve_stat_matching_end_turn(1)
	ok = ok and g.boards[1].is_empty() and g.boards[0].size() == 1
	g._resolve_stat_matching_end_turn(0)
	ok = ok and g.boards[0].size() == 2
	var token: Dictionary = g.boards[0].back()
	ok = ok and token.current_attack == 4 and token.current_health == 3 and token.max_health == 3 and token.definition.keywords.is_empty()
	ok = ok and token.definition.card_id == "urban_copycat_double" and token.definition.effect_data.is_empty()
	source.silenced = true
	g._resolve_stat_matching_end_turn(0)
	ok = ok and g.boards[0].size() == 2
	var play := {"card_id":"urban_copycat", "catalog_version":Store.version}
	var illegal := {"card_id":"urban_copycat_double","catalog_version":Store.version}
	ok = ok and Store.validate_deck([play,play,play,play,play]).error.is_empty()
	ok = ok and not Store.validate_deck([play,play,play,play,illegal]).error.is_empty()
	g.free()
	print("LEGACY COPYCAT ", "PASS" if ok else "FAIL")
	quit(0 if ok else 1)
