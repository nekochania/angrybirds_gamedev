extends Node

var game
var failed := false
var predicted := PackedVector2Array()
var actual := PackedVector2Array()

func record_launch(shot: CharacterBody2D) -> void:
	actual.append(shot.global_position)
	shot.moved.connect(record_position)

func record_position(point: Vector2) -> void:
	actual.append(point)

func check_path() -> void:
	check(predicted.size() > 1 and predicted.size() == actual.size(), "Trajectory length including collision")
	var error := 0.0
	for i in mini(predicted.size(), actual.size()):
		error = maxf(error, predicted[i].distance_to(actual[i]))
	print("Trajectory samples ", actual.size(), " max error ", error)
	check(error < 0.1, "Trajectory diverged from flight")

func _ready() -> void:
	GameManager.discoveries = GameManager.Discoveries.new()
	GameManager.show_trajectory = true
	call_deferred("_test")

func check(ok: bool, message: String) -> void:
	if not ok:
		failed = true
		push_error(message)

func _test() -> void:
	get_tree().current_scene = null
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")
	await get_tree().scene_changed
	await snapshot("title")
	get_tree().current_scene.get_node("CenterContainer/VBoxContainer/JournalButton").pressed.emit()
	check(Journal.visible and get_tree().paused,"Open log")
	Journal.close()
	check(not get_tree().paused, "Menu restored after journal")
	get_tree().current_scene.get_node("CenterContainer/VBoxContainer/PlayButton").pressed.emit()
	await get_tree().scene_changed
	game = get_tree().current_scene
	game.camera.offset = Vector2(70, 0)
	game.camera.force_update_scroll()
	click(game.sling.get_global_transform_with_canvas().origin, true)
	check(game.sling.aiming, "Aim with camera offset")
	game.camera.offset = Vector2.ZERO
	game.camera.force_update_scroll()
	var key := InputEventKey.new()
	key.keycode = KEY_J
	key.pressed = true
	get_viewport().push_input(key)
	check(Journal.visible and get_tree().paused,"Journal shortcut")
	check(not game.sling.aiming and game.stock[0] == 2, "Journal cancels aim")
	key.keycode = KEY_ESCAPE
	get_viewport().push_input(key)
	check(not Journal.visible and not get_tree().paused,"Close journal with Escape")
	click(game.sling.get_global_transform_with_canvas().origin, true)
	check(game.sling.aiming, "Aim before pause")
	get_viewport().push_input(key)
	check(get_tree().paused,"Escape")
	check(not game.sling.aiming and game.stock[0] == 2, "Pause cancels aim")
	key.keycode = KEY_R
	get_viewport().push_input(key)
	check(get_tree().paused and get_tree().current_scene == game, "Restart blocked while paused")
	var journal_button: Button = game.get_node("PauseMenu").buttons.get_node("JournalButton")
	journal_button.grab_focus()
	key.keycode = KEY_J
	get_viewport().push_input(key)
	check(Journal.visible and get_tree().paused, "Journal opens over pause")
	key.keycode = KEY_ESCAPE
	get_viewport().push_input(key)
	check(not Journal.visible and get_tree().paused and GameManager.state == GameManager.State.PAUSED, "Escape preserves pause")
	check(get_viewport().gui_get_focus_owner() == journal_button, "Pause focus restored")
	journal_button.pressed.emit()
	Journal.get_node("Page/Close").pressed.emit()
	check(not Journal.visible and get_tree().paused, "Close button preserves pause")
	game.get_node("PauseMenu").buttons.get_node("SettingsButton").pressed.emit()
	var settings = game.get_node("PauseMenu/Overlay/SettingsMenu")
	check(settings.overlay.visible and settings.visible,"Pause settings")
	key.keycode = KEY_J
	get_viewport().push_input(key)
	check(not Journal.visible, "Journal blocked behind settings")
	settings.controls.get_node("BackButton").pressed.emit()
	game.get_node("PauseMenu").buttons.get_node("ResumeButton").pressed.emit()
	check(not get_tree().paused,"Resume")
	var origin: Vector2 = game.sling.get_global_transform_with_canvas().origin
	click(origin, true)
	var canceled := InputEventMouseButton.new()
	canceled.button_index = MOUSE_BUTTON_LEFT
	canceled.position = origin + Vector2(-90, 40)
	canceled.canceled = true
	get_viewport().push_input(canceled, true)
	check(not game.sling.aiming and game.stock[0] == 2, "Canceled drag spends no flask")
	click(origin, true)
	click(origin, false)
	check(not game.sling.aiming and game.stock[0] == 2, "Short click spends no flask")
	for i in 2:
		await aim(0,37,-9)
	check(GameManager.state==GameManager.State.DEFEAT,"Defeat on last miss")
	game.get_node("ResultMenu").controls.get_node("RestartButton").pressed.emit()
	await get_tree().scene_changed
	game = get_tree().current_scene
	check(game.stock==[2,0,0] and not get_tree().paused,"Retry")
	# Simulate a delayed collapse while the last throw's result animation plays.
	game.stock[0] = 1
	await aim(0, 37, -9, true)
	check(GameManager.state == GameManager.State.VICTORY, "Last target fell before the result menu")
	check(game.sling.girl.animation == &"win", "Late win animation")
	GameManager.play_level(0)
	await get_tree().scene_changed
	game = get_tree().current_scene
	for level in 3:
		if level>0:
			if failed:
				GameManager.play_level(level)
			else:
				game.get_node("ResultMenu").controls.get_node("RestartButton").pressed.emit()
			await get_tree().scene_changed
			game = get_tree().current_scene
		await get_tree().create_timer(3.0).timeout
		await snapshot("hall%d" % level)
		if level==2:
			Journal.open()
			await snapshot("journal")
			Journal.close()
		print("Level ",level+1," targets ",game.hall.targets)
		check(game.hall.targets==[3,3,4][level],"Unstable start")
		check(game.get_node("HUD/Stock").get_child_count()==3,"HUD count")
		check(game.get_node("HUD/Title").text==game.hall.title,"Hall title")
		if level == 1:
			var shortcut := InputEventKey.new()
			shortcut.keycode = KEY_3
			shortcut.pressed = true
			get_viewport().push_input(shortcut)
			check(game.selected == 2, "Select Glacies via InputMap")
		check(game.stock==[[2,0,0],[1,2,1],[2,1,1]][level],"Wrong inventory")
		match level:
			0:
				await aim(0,90,-40)
				check(game.hall.targets==0,"Domino chain")
				check(game.get_node("Effects").get_child_count()==0,"Temporary debris cleanup")
			1:
				await aim(1,80,-80)
				await aim(2,80,-73)
				check(game.hall.blocks.any(func(b): return b.profile == preload("res://resources/materials/metal.tres") and b.state == b.State.FROZEN),"Frozen support")
				await aim(0,80,-73)
				await aim(1,73,-77)
			2:
				check(game.hall.blocks.any(func(b): return b.profile == preload("res://resources/materials/alloy.tres")),"Strut collapsed before launch")
				await aim(1,80,-65)
				await aim(2,75,-101)
				await aim(0,75,-101)
				var remaining: Array = game.hall.blocks.filter(func(b): return b.is_target())
				if remaining.size()==1 and remaining[0].position.x<950:
					await aim(0,59,-91)
				else:
					await aim(0,75,-101)
		check(game.hall.targets==0,"Level %d unsolved" % (level+1))
		check(GameManager.state==GameManager.State.VICTORY,"Win")
	game.get_node("ResultMenu").controls.get_node("MenuButton").pressed.emit()
	await get_tree().scene_changed
	check(get_tree().current_scene.name=="MainMenu" and not get_tree().paused,"Return to menu")
	print("FAILED" if failed else "PASS")
	if failed:
		get_tree().quit(1)
	else:
		get_tree().quit()

func snapshot(label: String) -> void:
	if "--preview" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("res://.godot/"+label+".png")

func click(p: Vector2, down: bool) -> void:
	var event := InputEventMouseButton.new()
	event.position = p
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = down
	get_viewport().push_input(event,true)

func aim(index: int, x: int, y: int, late_collapse := false) -> void:
	if game.phase!=game.Phase.READY:
		return
	game.get_node("HUD/Stock").get_child(index).pressed.emit()
	check(game.selected==index,"Reagent selection")
	var start: Vector2 = game.sling.get_global_transform_with_canvas().origin
	click(start,true)
	var pull: Vector2 = Vector2(x,y)
	if OS.get_cmdline_user_args().has("--offset"):
		pull += Vector2(2,-2)
	var compare: bool = game.level == 0
	if compare:
		var motion := InputEventMouseMotion.new()
		motion.position = start - pull
		get_viewport().push_input(motion, true)
		await get_tree().physics_frame
		await get_tree().physics_frame
		var guide: Line2D = game.sling.guide
		predicted.clear()
		actual.clear()
		for point in guide.points:
			predicted.append(guide.to_global(point))
		game.sling.launched.connect(record_launch, CONNECT_ONE_SHOT)
		if pull.x > 50:
			await snapshot("aim")
	click(start-pull,false)
	var furthest := 0.0
	var previous := 0.0
	var returning := false
	var max_step := 0.0
	for tick in 650:
		await get_tree().physics_frame
		if late_collapse and game.phase == game.Phase.RESULT:
			late_collapse = false
			for block in game.hall.blocks.duplicate():
				if block.is_target():
					block.damage(block.hp)
		var offset: Vector2 = game.camera.position - game.camera.home
		check(game.camera.zoom==Vector2.ONE and offset.y==0,"Camera scale or height changed")
		check(offset.x>=0 and offset.x<=game.camera.MAX_PAN,"Pan out of bounds")
		max_step = maxf(max_step,absf(offset.x-previous))
		if offset.x < previous:
			returning = true
		if returning:
			check(offset.x<=previous,"Camera bounced on return")
		previous = offset.x
		furthest = maxf(furthest,offset.x)
		if game.level==0 and pull.x>50 and tick==20:
			check(game.camera.position == game.camera.home,"Short throw moved camera")
			await snapshot("flight")
		if game.level==0 and pull.x>50 and tick==53:
			await snapshot("collapse")
		if game.phase==game.Phase.READY or GameManager.state!=GameManager.State.PLAYING:
			break
	if compare:
		check_path()
	check(previous==0,"Camera did not settle")
	if game.level==0:
		check(furthest==0,"Camera moved on a short throw")
	elif game.level==2 and index==2:
		check(furthest>2,"No tracking on long throw")
	print("  ",index," ",pull," -> ",game.hall.targets," pan=",furthest," max step=",max_step)
