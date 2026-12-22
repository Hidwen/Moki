extends Node2D

@onready var pet_sprite: AnimatedSprite2D = $PetSprite

var bob_clock := 0.0
var blink_clock := 0.0
var is_doing_something := false

#Settings functions:

func _ready():
	pet_sprite.play("idle")
	
func _process(delta):
	bob_clock += delta
	blink_clock += delta
	
	#floating state:
	pet_sprite.position.y = sin(bob_clock * 2.0) * 5.0
