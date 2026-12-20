class_name BattleButton
extends PanelContainer


@onready var _button: SoundButton = %Button
@onready var _margin_container: MarginContainer = %MarginContainer
@onready var _skill_name_label: Label = %SkillNameLabel
@onready var _mana_cost_label: Label = %ManaCostLabel


func _ready() -> void:
	_skill_name_label.text = ""
	_mana_cost_label.text = ""


func set_labels(skill_name: String, mana_cost: String) -> void:
	_skill_name_label.text = skill_name
	_mana_cost_label.text = mana_cost


func set_pressed_binding(skill_binding: Callable) -> void:
	_button.pressed.connect(skill_binding)


func set_hovered_binding(skill_binding: Callable) -> void:
	_button.mouse_entered.connect(skill_binding)
	_button.focus_entered.connect(skill_binding)


func disable_button() -> void:
	_button.disabled = true
	_margin_container.modulate = Color(0.5, 0.5, 0.5, 1.0)


func focus_button() -> void:
	_button.focus_silently()


func silence_button() -> void:
	_button.silence_press()


func is_disabled() -> bool:
	return _button.disabled


func assign_top_neighbor(button: BattleButton) -> void:
	_button.focus_neighbor_top = _button.get_path_to(button._button)


func assign_bottom_neighbor(button: BattleButton) -> void:
	_button.focus_neighbor_bottom = _button.get_path_to(button._button)
