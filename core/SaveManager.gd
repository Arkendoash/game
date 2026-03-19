## SaveManager.gd
## Static save/load helper.  Stores up to 3 JSON save files in user://.
## Usage:
##   var ok   = SaveManager.save(slot, data_dict)
##   var data = SaveManager.load_slot(slot)   # null if empty
##   var meta = SaveManager.all_saves()       # Array of {slot, name, …}

extends Node

const SAVE_DIR  := "user://saves/"
const MAX_SLOTS := 3


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(SAVE_DIR)


# ---------------------------------------------------------------------------
# Public API
# ---------------------------------------------------------------------------

func save(slot: int, data: Dictionary) -> bool:
	assert(slot >= 1 and slot <= MAX_SLOTS, "Invalid save slot")
	data["_saved_at"] = Time.get_datetime_string_from_system()
	var path := _slot_path(slot)
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		push_error("SaveManager: cannot write to %s" % path)
		return false
	file.store_string(JSON.stringify(data, "\t"))
	return true


func load_slot(slot: int) -> Variant:
	var path := _slot_path(slot)
	if not FileAccess.file_exists(path):
		return null
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return null
	var result: Variant = JSON.parse_string(file.get_as_text())
	return result   # Dictionary or null on parse error


func delete_slot(slot: int) -> void:
	var path := _slot_path(slot)
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)


func slot_exists(slot: int) -> bool:
	return FileAccess.file_exists(_slot_path(slot))


func has_any_save() -> bool:
	for s in range(1, MAX_SLOTS + 1):
		if slot_exists(s):
			return true
	return false


## Returns an Array of Dictionaries, one per existing slot.
## Each dict has: slot, name, qi_rank, body_stage, saved_at
func all_saves() -> Array:
	var result := []
	for s in range(1, MAX_SLOTS + 1):
		var data = load_slot(s)
		if data is Dictionary:
			result.append({
				"slot":       s,
				"name":       data.get("name",       "???"),
				"qi_rank":    data.get("qi_rank",    0),
				"body_stage": data.get("body_stage", 0),
				"saved_at":   data.get("_saved_at",  ""),
			})
	return result


# ---------------------------------------------------------------------------
# Internal
# ---------------------------------------------------------------------------

func _slot_path(slot: int) -> String:
	return SAVE_DIR + "slot_%d.json" % slot
