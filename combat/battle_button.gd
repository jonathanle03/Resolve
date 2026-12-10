class_name BattleButton
extends PanelContainer


@onready var _button: Button = %Button
@onready var _margin_container: MarginContainer = %MarginContainer
@onready var _skill_name_label: Label = %SkillNameLabel
@onready var _mana_cost_label: Label = %ManaCostLabel


func _ready() -> void:
	_skill_name_label.text = ""
	_mana_cost_label.text = ""
	_button.mouse_entered.connect(_on_button_mouse_entered)
	_button.focus_entered.connect(_on_button_mouse_entered)


func set_labels(skill_name: String, mana_cost: String) -> void:
	_skill_name_label.text = skill_name
	_mana_cost_label.text = mana_cost


func set_binding(skill_binding: Callable) -> void:
	_button.pressed.connect(skill_binding)


func disable_button() -> void:
	_button.disabled = true
	_margin_container.modulate = Color(0.5, 0.5, 0.5, 1.0)


func focus_button() -> void:
	_button.grab_focus.call_deferred()


func is_disabled() -> bool:
	return _button.disabled


func _on_button_mouse_entered() -> void:
	AudioManager.play_audio(load("uid://c8ltryiqtxybg"), &"SFX", -6.0)
