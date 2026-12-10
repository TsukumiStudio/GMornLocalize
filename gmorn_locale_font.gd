extends Node

var _font: FontVariation
var _default_base: Font
var _paths := {}


func configure(font: FontVariation, paths: Dictionary) -> void:
	if _font != null:
		_font.base_font = _default_base
	_font = font
	_default_base = font.base_font
	_paths = paths.duplicate()
	apply()


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED:
		apply()


func apply() -> void:
	if _font == null:
		return
	# 端末のロケールを直接使うと、実際に採用された翻訳の地域と書体がずれる。
	var translation := TranslationServer.get_translation_object(TranslationServer.get_locale())
	var path: String = _paths.get(translation.locale, "") if translation != null else ""
	var base := _default_base
	if not path.is_empty():
		var localized := load(path) as Font
		if localized != null:
			base = localized
	if _font.base_font != base:
		_font.base_font = base
