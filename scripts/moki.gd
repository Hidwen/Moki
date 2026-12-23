extends Node2D

@onready var pet_sprite: AnimatedSprite2D = $PetSprite

var bob_clock := 0.0
var blink_clock := 0.0
var is_doing_something := false

var is_dragging := false
var drag_offset := Vector2.ZERO

#Settings functions:

func _ready():
	pet_sprite.play("idle")
	
func _process(delta):
	bob_clock += delta
	blink_clock += delta
	_process_drag()
	
	#floating state:
	pet_sprite.position.y = sin(bob_clock * 2.0) * 5.0
	
	#blink stage and interval:
	if blink_clock >= randf_range(3.0,5.0):
		blink_clock = 0.0
		
	if not is_doing_something:
		pet_sprite.play("blink")
		await pet_sprite.animation_finished
		pet_sprite.play("idle")
		
func _on_pet_area_input_event(_viewport, event, _shape_index):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				is_dragging = true
				drag_offset = global_position - get_global_mouse_position()
			else:
				is_dragging = false
				
			
func react_to_click():
	if is_doing_something:
		return
		
	is_doing_something = true
	pet_sprite.play("happy")
	await pet_sprite.animation_finished
	pet_sprite.play("idle")
	is_doing_something = false
	
func _process_drag():
	if is_dragging:
		global_position = get_global_mouse_position() + drag_offset
		
