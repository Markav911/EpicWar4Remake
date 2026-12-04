extends RefCounted

const VERSION := 1
var path: String

func _init(save_path: String = "user://progress.cfg") -> void:
	path = save_path

func load_wins() -> int:
	for candidate in [path, path + ".backup"]:
		var config := ConfigFile.new()
		if config.load(candidate) != OK:
			continue
		var wins = config.get_value("campaign", "wins", -1)
		if config.get_value("campaign", "version", -1) == VERSION and wins is int and wins >= 0:
			return wins
	return 0

func save_wins(wins: int) -> Error:
	var absolute := ProjectSettings.globalize_path(path)
	var temporary := absolute + ".pending"
	var backup := absolute + ".backup"
	var config := ConfigFile.new()
	config.set_value("campaign", "version", VERSION)
	config.set_value("campaign", "wins", wins)
	var error := config.save(temporary)
	if error != OK:
		return error
	if FileAccess.file_exists(absolute):
		var previous := ConfigFile.new()
		if previous.load(absolute) == OK and previous.get_value("campaign", "version", -1) == VERSION:
			var previous_wins = previous.get_value("campaign", "wins", -1)
			if previous_wins is int and previous_wins >= 0:
				error = DirAccess.rename_absolute(absolute, backup)
				if error != OK:
					return error
	return DirAccess.rename_absolute(temporary, absolute)
