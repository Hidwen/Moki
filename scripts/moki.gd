extends Node2D

@onready var pet_sprite: AnimatedSprite2D = $PetSprite

var bob_clock := 0.0
var blink_clock := 0.0
var next_blink_time := 4.0
var is_doing_something := false

#random time moving system
var idle_move_timer := 150.0
var is_idle_moving := false
var idle_target_x := 0
var idle_move_speed := 75.0

var is_dragging := false
#var drag_offset := Vector2.ZERO
#var drag_start_position := Vector2.ZERO
var has_dragged := false

var last_drag_position := Vector2.ZERO
var drag_start_mouse_position := Vector2i.ZERO
var drag_start_window_position := Vector2i.ZERO
#Settings functions:

func _ready():
	randomize()
	pet_sprite.play("idle")
	next_blink_time = randf_range(3.0,5.0)
	
	idle_move_timer = 40
	
	
func _process(delta):
	bob_clock += delta
	blink_clock += delta
	#_process_drag()
	
	#floating state:
	pet_sprite.position.y = sin(bob_clock * 2.0) * 5.0
	
	
	if is_doing_something:
		return
	update_idle_movement(delta)
	if blink_clock >= next_blink_time:
		blink_clock = 0.0
		next_blink_time = randf_range(3.0,5.0)
		play_blink()
		
	##blink stage and interval:
	#if blink_clock >= randf_range(3.0,5.0):
	#	blink_clock = 0.0
	#	
	#	# Up and down movement of moki
	#	pet_sprite.position.y = sin(bob_clock*2.0)*5.0
	#	
	#	#Realistic blink without affecting other animations
	#	if not is_doing_something and blink_clock >= next_blink_time:
	#		blink_clock = 0.0
	#		next_blink_time = randf_range(3.0,5.0)
	#		play_blink()
	#		
		
		
	#if not is_doing_something:
	#	pet_sprite.play("blink")
	#	await pet_sprite.animation_finished
	#	pet_sprite.play("idle")
		
func play_blink():
	is_doing_something = true
	pet_sprite.play("blink")
	
	await pet_sprite.animation_finished
	
	if is_inside_tree():
		pet_sprite.play("idle")
		is_doing_something = false
		
func _on_pet_area_input_event(_viewport, event, _shape_index):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed :
			if not is_doing_something:
				is_dragging = true
				has_dragged = false
				drag_start_mouse_position = DisplayServer.mouse_get_position()
				drag_start_window_position = DisplayServer.window_get_position()
			
		elif event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
			get_parent().show_pet_context_menu()
			
func _input(event):
	if not is_dragging:
		return
	if event is InputEventMouseMotion:
		var mouse_position = DisplayServer.mouse_get_position()
		var movement = mouse_position - drag_start_mouse_position
		
		if movement.length() > 5 :
			has_dragged = true
		#if drag_start_position.distance_to(get_global_mouse_position()) > 8:
		#	has_dragged = true
			
		if has_dragged:
			#var movement = new_position.x - global_position.x
			if movement.x > 1.0:
				pet_sprite.flip_h = false
			elif movement.x < -1.0:
				pet_sprite.flip_h = true
			#entire desktop window moving
			var screen_id = DisplayServer.window_get_current_screen()
			var screen_position = DisplayServer.screen_get_position(screen_id)
			var screen_size = DisplayServer.screen_get_size(screen_id)
			var window_size = DisplayServer.window_get_size()
			
			var new_position = drag_start_window_position + movement
			
			var min_x = screen_position.x
			var min_y = screen_position.y
			var max_x = screen_position.x + screen_size.x - window_size.x
			var max_y = screen_position.y + screen_size.y - window_size.y
			
			new_position.x = clampi(new_position.x, min_x, max_x)
			new_position.y = clampi(new_position.y, min_y, max_y)
			
			DisplayServer.window_set_position(new_position)
			
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
			is_dragging = false
		if not has_dragged:
			react_to_click()
			
func react_to_click():
	if is_doing_something:
		return
		
	get_parent().play_happy_sound()
	play_action("happy", 5.0)


func play_action(animation_name: String, duration: float):
	if is_doing_something:
		return
		
	is_doing_something = true
	
	pet_sprite.play(animation_name)
	await get_tree().create_timer(duration).timeout
	if is_inside_tree():
		pet_sprite.play("idle")
		is_doing_something = false
		
		
#func _process_drag():
#	if is_dragging:
#		global_position = get_global_mouse_position() + drag_offset
#		

#random idle movement:
func update_idle_movement(delta):
	if is_dragging:
		return
	if not is_idle_moving:
		idle_move_timer -= delta
		if idle_move_timer <= 0.0:
			start_idle_movement()
		return
	var current_position = DisplayServer.window_get_position()
	var next_x = move_toward(
		float(current_position.x),
		float(idle_target_x),
		idle_move_speed * delta
	)
	DisplayServer.window_set_position(
		Vector2i(roundi(next_x), current_position.y)
	 )
	if roundi(next_x) == idle_target_x:
		is_idle_moving = false
		idle_move_timer = 40
	
		
		
func start_idle_movement():
	var screen_id = DisplayServer.window_get_current_screen()
	var screen_position = DisplayServer.screen_get_position(screen_id)
	var screen_size = DisplayServer.screen_get_size(screen_id)
	var window_size = DisplayServer.window_get_size()
	var current_position = DisplayServer.window_get_position()
	var min_x = screen_position.x
	var max_x = screen_position.x + screen_size.x - window_size.x
	var left_space = current_position.x - min_x
	var right_space = max_x - current_position.x
	var direction = 1
		
	if left_space < 80:
		direction = 1
	elif right_space < 80:
		direction = -1
	else:
		direction = -1 if randi_range(0, 1) == 0 else 1
		
	var distance = randi_range(100, 180)
		
	idle_target_x = clampi(
		current_position.x + direction * distance,
		min_x,
		max_x
	)
	
	if idle_target_x != current_position.x:
		is_idle_moving = true
		
		if direction > 0:
			pet_sprite.flip_h = false
		else:
			pet_sprite.flip_h = true
