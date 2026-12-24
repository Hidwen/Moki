extends Node2D

@onready var needs = $Needs
@onready var reminder_timer: Timer = $ReminderTimer

@onready var menu: Control = $PetUI/Menu
@onready var pet_context_menu: PopupMenu = $PetUI/PetContextMenu

@onready var happy_label: Label = $PetUI/Menu/HappinessLabel
@onready var thirst_label: Label = $PetUI/Menu/ThirstLabel
@onready var energy_label: Label = $PetUI/Menu/EnergyLabel
@onready var sleep_label: Label = $PetUI/Menu/SleepLabel

@onready var reminder_label: Label = $PetUI/Menu/ReminderLabel

#@onready var plant_label: Label = $PetUI/Menu/PlantLabel
#@onready var garden_status: Label = $PetUI/Menu/GardenStatus
#@onready var reminder_label: Label = $PetUI/Menu/ReminderLabel

# garden thing was confusing so removed.
#var plant_stage := 0
#var plant_water := 0

var automatic_sleep_started := false

var reminders := [
	"Moki says: Time for water break!",
	"Moki says: Stretch your legs a little!",
	"Moki says: Take a moment to rest."
	
]

func _ready():
	$PetUI/Menu/CloseButton.pressed.connect(_on_close_button_pressed)
	
	load_game()
	update_screen()
	menu.hide()
	pet_context_menu.id_pressed.connect(_on_pet_context_menu_id_pressed)
	pet_context_menu.set_item_id(0, 0)
	pet_context_menu.set_item_id(1, 1)
	
func _on_close_button_pressed():
	menu.hide()

func _process(_delta):
	check_moki_energy()
	if automatic_sleep_started and not needs.is_sleeping:
		automatic_sleep_started = false
		reminder_label.hide()
	update_needs_labels()
	
func update_needs_labels():
	happy_label.text = "Happiness: %d%%" % int(needs.happiness)
	thirst_label.text = "Thirst: %d%%" % int(needs.thirst)
	energy_label.text = "Energy: %d%%" % int(needs.energy)
	sleep_label.text = "Sleepiness: %d%%" % int(needs.sleepiness)
	 

func update_screen():
	update_needs_labels()
	#match plant_stage:
	#	0:
	#		plant_label.text = "🌱"
	#		garden_status.text = "A little seed is seeking water."
	#	1:
	#		plant_label.text = "🪴"
	#		garden_status.text = "The little plant is rising!"
	#	2:
	#		plant_label.text = "🌼"
	#		garden_status.text = "You plant has bloomed ." 

func _on_water_button_pressed():
	needs.give_water()
	$Moki.play_action("drink", 3.0)
	update_screen()
	menu.hide()
	  
func _on_play_button_pressed():
	needs.give_attention() 
	$Moki.play_action("happy", 5.0)
	update_screen()
	menu.hide()
  
func _on_rest_button_pressed():
	needs.let_moki_rest() 
	$Moki.play_action("sleep", 6.0)
	update_screen()
	menu.hide()


#func _on_garden_water_button_pressed():
#	plant_water += 1
#	if plant_water >=2 and plant_stage < 2:
#		plant_stage +=1
#		plant_water = 0
#	update_screen()
	


func _on_reminder_timer_timeout():
	var message_index = randi_range(0, reminders.size() - 1)
	reminder_label.text = reminders[message_index]
	reminder_label.show()

func _on_save_button_pressed():
	save_game()
	reminder_label.text = "Your progress has been saved."
	reminder_label.show()
	
func save_game():
	var progress = {
		"happiness": needs.happiness,
		"thirst": needs.thirst,
		"energy": needs.energy,
		"sleepiness": needs.sleepiness,
		#"plant_stage": plant_stage,
		#"plant_water": plant_water
	}
	#temp stroing file outside project directory
	var file = FileAccess.open("user://moki_save.json", FileAccess.WRITE)

	if file:
		file.store_string(JSON.stringify(progress))
		file.close()
	
func load_game():
	if not FileAccess.file_exists("user://moki_save.json"):
		return
	
	var file = FileAccess.open("user://moki_save.json", FileAccess.READ)
	
	if file == null:
		return
	var saved_text = file.get_as_text()
	file.close()
	
	var progress = JSON.parse_string(saved_text)
	if typeof(progress) != TYPE_DICTIONARY:
		return
		
	needs.happiness = float(progress.get("happiness", 80.0))
	needs.thirst = float(progress.get("thirst", 20.0))
	needs.energy = float(progress.get("energy", 90.0))
	needs.sleepiness = float(progress.get("sleepiness", 10.0))
	#plant_stage = int(progress.get("plant_stage", 0))
	#plant_water	= int(progress.get("plant_water", 0))
	
func _notification(what):
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_game()
		get_tree().quit()
		
		
		


func _on_quit_button_pressed():
	save_game()
	get_tree().quit()
	
func show_pet_context_menu():
	pet_context_menu.position = get_viewport().get_mouse_position()
	pet_context_menu.popup()

func _on_pet_context_menu_id_pressed(id: int):
	match id:
		0:
			menu.show()
		1:
			save_game()
			get_tree().quit()
			
func _unhandled_input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE and menu.visible:
			menu.hide()
			get_viewport().set_input_as_handled()
			
func check_moki_energy():
	if needs.energy < 10.0 and not automatic_sleep_started:
		automatic_sleep_started = true
		needs.start_sleep()
		reminder_label.text = "SLEEP TIME! IM SO TIRED."
		reminder_label.show()
		$Moki.play_action("sleep", 120.0)
