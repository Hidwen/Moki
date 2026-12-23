extends Node2D

@onready var needs = $Needs


@onready var happy_label: Label = $PetUI/Menu/HappinessLabel
@onready var thirst_label: Label = $PetUI/Menu/ThirstLabel
@onready var energy_label: Label = $PetUI/Menu/EnergyLabel
@onready var sleep_label: Label = $PetUI/Menu/SleepLabel

func _process(_delta):
	update_labels()
	
func update_labels():
	happy_label.text = "Happiness: %d%%" % int(needs.happiness)
	thirst_label.text = "Thirst: %d%%" % int(needs.thirst)
	energy_label.text = "Energy: %d%%" % int(needs.energy)
	sleep_label.text = "Sleepiness: %d%%" % int(needs.sleepiness)
	 
func _on_water_button_pressed():
	needs.give_water()
	  
func _on_play_button_pressed():
	needs.give_attention() 
  
func _on_rest_button_pressed():
	needs.let_moki_rest() 


func _on_garden_water_button_pressed() -> void:
	pass # Replace with function body.


func _on_reminder_timer_timeout() -> void:
	pass # Replace with function body.
