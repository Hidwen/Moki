extends Node2D

@onready var pet_sprite: AnimatedSprite2D = $PetSprite

var bob_clock := 0.0
var blink_clock := 0.0
var next_blink_time := 4.0
var is_doing_something := false

var is_dragging := false
var drag_offset := Vector2.ZERO

#Settings functions:

func _ready():
	randomize()
	pet_sprite.play("idle")
	next_blink_time = randf_range(3.0,5.0)
	
	
func _process(delta):
	bob_clock += delta
	blink_clock += delta
	#_process_drag()
	
	#floating state:
	pet_sprite.position.y = sin(bob_clock * 2.0) * 5.0
	
	#blink stage and interval:
	if blink_clock >= randf_range(3.0,5.0):
		blink_clock = 0.0
		
		# Up and down movement of moki
		pet_sprite.position.y = sin(bob_clock*2.0)*5.0
		
		#Realistic blink without affecting other animations
		if not is_doing_something and blink_clock >= next_blink_time:
			blink_clock = 0.0
			next_blink_time = randf_range(3.0,5.0)
			play_blink()
			
		
		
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
		if event.button_index == MOUSE_BUTTON_LEFT :
			react_to_click()
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			get_parent().show_pet_context_menu()
			
			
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
