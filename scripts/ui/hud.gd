extends CanvasLayer

const Reaction = preload("res://scripts/game/reaction.gd")

signal chosen(index: int)

@onready var buttons := $Stock.get_children()

var notification: Tween
var pending: Array[String] = []

func _ready() -> void:
	GameManager.discoveries.discovered.connect(_notify)
	for i in buttons.size():
		buttons[i].pressed.connect(chosen.emit.bind(i))

func configure(caption: String, reagents: Array[Reaction]) -> void:
	for i in buttons.size():
		buttons[i].icon = reagents[i].texture
	$Title.text = caption

func update_stock(stock: Array[int], selected: int, ready_to_throw: bool) -> void:
	for i in buttons.size():
		buttons[i].text = str(stock[i])
		buttons[i].disabled = stock[i] == 0 or not ready_to_throw
		buttons[i].set_pressed_no_signal(i == selected)

func _notify(description: String) -> void:
	pending.append(description)
	if pending.size() == 1:
		_show_next.call_deferred()

func _show_next() -> void:
	if notification:
		notification.kill()
	var headline: String = pending.pop_front()
	if not pending.is_empty():
		headline += "   +%d" % pending.size()
		pending.clear()
	$Discovery.text = headline + "    [J]"
	$Discovery.modulate.a = 1.0
	$Discovery.show()
	notification = create_tween()
	notification.tween_interval(1.6)
	notification.tween_property($Discovery, "modulate:a", 0.0, 0.35)
	notification.tween_callback($Discovery.hide)
