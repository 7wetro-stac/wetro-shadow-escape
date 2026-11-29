class_name HUD
extends Control

var _player: Stickman
var _popup := ""
var _popup_timer := 0.0
var _shown_score := 0

func _ready() -> void:
	_player = _find_player()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	if is_instance_valid(_player):
		_player.score_keeper.perfect_landing.connect(_on_perfect)

func _on_perfect(_points: int) -> void:
	popup("PERFECT LANDING")

func _find_player() -> Stickman:
	var node := get_tree().root.find_child("Player", true, false)
	return node as Stickman

func _process(delta: float) -> void:
	if _popup_timer > 0.0:
		_popup_timer -= delta
	var score := _player.score_keeper.score if is_instance_valid(_player) else 0
	_shown_score = int(lerpf(float(_shown_score), float(score), clampf(1.0 - exp(-12.0 * delta), 0.0, 1.0)))
	queue_redraw()

func popup(text: String) -> void:
	_popup = text
	_popup_timer = 1.1

func _draw() -> void:
	var w := size.x
	_draw_style_bar(Vector2(16.0, 16.0), Vector2(190.0, 22.0), 1.0, Tuning.STAMINA_COLOR, "STAMINA", _player.stamina / Tuning.STAMINA.max if is_instance_valid(_player) else 1.0)
	var charge := _player.charge if is_instance_valid(_player) and _player.state_name == &"crouch_charge" else 0.0
	_draw_style_bar(Vector2(16.0, 44.0), Vector2(190.0, 18.0), 1.0, Tuning.CHARGE_COLOR, "CHARGE", charge)
	_draw_score(w)
	_draw_popup(w)

func _draw_style_bar(pos: Vector2, sz: Vector2, _a: float, color: Color, label: String, frac: float) -> void:
	draw_string(ThemeDB.fallback_font, pos + Vector2(0.0, -4.0), label, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 11, Color(0.9, 0.95, 1.0, 0.85))
	draw_rect(Rect2(pos, sz), Color(0.03, 0.04, 0.07, 0.85))
	draw_rect(Rect2(pos + Vector2(2.0, 2.0), Vector2((sz.x - 4.0) * clampf(frac, 0.0, 1.0), sz.y - 4.0)), color)
	draw_rect(Rect2(pos, sz), Color(0.85, 0.92, 1.0, 0.5), false, 1.5)

func _draw_score(w: float) -> void:
	if not is_instance_valid(_player):
		return
	var combo := _player.score_keeper.combo
	draw_string(ThemeDB.fallback_font, Vector2(w - 210.0, 30.0), "SCORE %d" % _shown_score, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 22, Tuning.SCORE_COLOR)
	draw_string(ThemeDB.fallback_font, Vector2(w - 210.0, 54.0), "COMBO x%d" % combo, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 18, Tuning.SCORE_COLOR)

func _draw_popup(w: float) -> void:
	if _popup_timer <= 0.0:
		return
	var alpha := clampf(_popup_timer, 0.0, 1.0)
	draw_string(ThemeDB.fallback_font, Vector2(w * 0.5 - 90.0, size.y * 0.32), _popup, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 26, Color(Tuning.SCORE_COLOR.r, Tuning.SCORE_COLOR.g, Tuning.SCORE_COLOR.b, alpha))
