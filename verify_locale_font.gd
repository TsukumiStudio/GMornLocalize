extends SceneTree

const FONTS := preload("res://addons/gmorn_localize/gmorn_locale_font.gd")
const TEST_FONT := "user://gmorn_test_locale_font.tres"

func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var base := FontVariation.new()
	var alternate := FontVariation.new()
	var font := FontVariation.new()
	font.base_font = base
	if ResourceSaver.save(alternate, TEST_FONT) != OK:
		push_error("検証用の書体を保存できない")
		quit(1)
		return

	var translated := Translation.new()
	translated.locale = "zh_TW"
	translated.add_message("probe", "probe")
	var default_translation := Translation.new()
	default_translation.locale = "en"
	default_translation.add_message("probe", "probe")
	TranslationServer.add_translation(translated)
	TranslationServer.add_translation(default_translation)
	TranslationServer.set_locale("zh_HK")
	var service := FONTS.new()
	service.configure(font, {"zh_TW": TEST_FONT})
	root.add_child(service)
	var changed := font.base_font != null and font.base_font.resource_path == TEST_FONT

	TranslationServer.set_locale("en")
	await process_frame
	var restored := font.base_font == base
	service.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_FONT))
	if not changed or not restored:
		push_error("実際に採用された翻訳で書体が切り替わらないか、既定の書体に戻らない")
		quit(1)
		return
	print("GMORN LOCALE FONT VERIFY: PASS")
	quit(0)
