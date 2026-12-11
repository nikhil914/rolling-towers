extends GutTest


func test_every_shipped_font_is_credited_with_its_licence() -> void:
	var names: PackedStringArray = []
	for entry: Dictionary in Credits.entries():
		names.append(str(entry["name"]))
	var fonts: PackedStringArray = Credits.shipped_fonts()
	assert_gt(fonts.size(), 0, "fonts found")
	for font: String in fonts:
		assert_has(names, font, font + " credited")


func test_entries_are_complete_and_licence_files_exist() -> void:
	for entry: Dictionary in Credits.entries():
		for key: String in ["role", "name", "by", "licence", "file"]:
			assert_true(entry.has(key), "%s has %s" % [entry.get("name"), key])
		assert_ne(str(entry["name"]), "", "name set")
		if str(entry["file"]) != "":
			assert_true(FileAccess.file_exists(str(entry["file"])), str(entry["file"]))


func test_licences_file_lists_every_font() -> void:
	var text: String = FileAccess.get_file_as_string("res://third_party/LICENSES.md")
	for font: String in Credits.shipped_fonts():
		assert_string_contains(text, font + ".ttf")
