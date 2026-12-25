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
@onready var speech_bubble: PanelContainer = $PetUI/SpeechBubble
@onready var bubble_text: Label = $PetUI/SpeechBubble/BubbleText
#@onready var plant_label: Label = $PetUI/Menu/PlantLabel
#@onready var garden_status: Label = $PetUI/Menu/GardenStatus
#@onready var reminder_label: Label = $PetUI/Menu/ReminderLabel

# garden thing was confusing so removed.
#var plant_stage := 0
#var plant_water := 0

@onready var music_player: AudioStreamPlayer = $MusicPlayer
@onready var music_panel: PanelContainer = $PetUI/MusicPanel
@onready var now_playing_label: Label = $PetUI/MusicPanel/MusicContent/NowPlayingLabel
@onready var volume_slider: HSlider = $PetUI/MusicPanel/MusicContent/VolumeSlider

#sound effects:
@onready var sleep_sound: AudioStreamPlayer = $SleepSound
@onready var drink_sound: AudioStreamPlayer = $DrinkSound
@onready var happy_sound: AudioStreamPlayer = $HappySound
@onready var blink_sound: AudioStreamPlayer = $BlinkSound

var automatic_sleep_started := false

var reminders := [
	"Moki says: Time for water break!",
	"Moki says: Stretch your legs a little!",
	"Moki says: Take a moment to rest."
	
]

var larp_moki := [
	"I'm so goated.",
	"I'm sooo COOOL.",
	"Between you and me, you are the dumber one !",
	"Help ! It's a simulation.",
	"Everyone hates you ?",
	" Awwww !!! I'm so Cutee....",
	"I wanna go do some pvp.",
	"I am a cute potato !!",
	"We are inside a matrix.",
	"Antman recipe is a secret !! Ssshhh !",
	"Sponge Cake.",
	"Twinkle Twinkle Little Star.",
	"I HAVE SOO MUCH AURA !",
	"I love bumblebee.",
	"I'm a gummy bear ! Rawrrerr !",
	"You are the coolest person after me.",
	"First way to win is not to lose !",
	"The music feature is hella fire !",
	"Heavenly Honoured !!!",
	"Hidwen got some real good song choice.",
	"I love Sleeping.",
	"Are you a ender dragon?",
	"Peak Comeback Coming !!",
	"You are cute.",
	"Failure isnt a loss but learning step.",
	"A walk of mile starts with single step.",
	"You gain by working hard."
]

var larp_time := 0.0
var water_reminder_time := 0.0
var bubble_time_left := 0.0


func _ready():
	$PetUI/Menu/CloseButton.pressed.connect(_on_close_button_pressed)
	
	load_game()
	update_screen()
	menu.hide()
	pet_context_menu.id_pressed.connect(_on_pet_context_menu_id_pressed)
	pet_context_menu.set_item_id(0, 0)
	pet_context_menu.set_item_id(1, 1)
	
	randomize()
	speech_bubble.hide()
	music_panel.hide()
	change_music_volume(volume_slider.value)
	
func _on_close_button_pressed():
	menu.hide()

func _process(delta):
	#Seeing if moki needs auto sleep
	check_moki_energy()

	#finds when moki finishes auto sleep
	if automatic_sleep_started and not needs.is_sleeping:
		automatic_sleep_started = false
		speech_bubble.hide()

	update_needs_labels()
	update_bubble_position()

	#Hide the speech bubble after certain time
	if bubble_time_left > 0.0:
		bubble_time_left -= delta

		if bubble_time_left <= 0.0:
			speech_bubble.hide()

	#Random larp msg per 3 min
	larp_time += delta

	if larp_time >= 75.0:
		if not needs.is_sleeping and not $Moki.is_doing_something:
			larp_time = 0.0
			show_random_larp_message()

	#Water reminder in each 1 hr
	water_reminder_time += delta

	if water_reminder_time >= 3600.0:
		if not needs.is_sleeping and not $Moki.is_doing_something:
			water_reminder_time = 0.0
			show_water_reminder()
	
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
	if needs.is_sleeping:
		return
	needs.give_water()
	drink_sound.play()
	$Moki.play_action("drink", 2.0)
	update_screen()
	menu.hide()
	  
func _on_play_button_pressed():
	if needs.is_sleeping:
		return
	needs.give_attention() 
	happy_sound.play()
	$Moki.play_action("happy", 5.0)
	update_screen()
	menu.hide()
  
func _on_rest_button_pressed():
	if needs.is_sleeping:
		return
	needs.let_moki_rest() 
	sleep_sound.play()
	$Moki.play_action("sleep", 6.0)
	update_screen()
	menu.hide()
	await get_tree().create_timer(6.0).timeout
	if is_inside_tree():
		sleep_sound.stop()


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
		if event.keycode == KEY_ESCAPE:
			if music_panel.visible:
				music_panel.hide()
				menu.hide()
				get_viewport().set_input_as_handled()
		elif menu.visible:
			menu.hide()
			get_viewport().set_input_as_handled()
			
func check_moki_energy():
	if needs.energy < 10.0 and not automatic_sleep_started:
		automatic_sleep_started = true
		needs.start_sleep()
		reminder_label.text = "SLEEP TIME! IM SO TIRED."
		reminder_label.show()
		sleep_sound.play()
		$Moki.play_action("sleep", 120.0)
		
		await get_tree().create_timer(120.0).timeout
		if is_inside_tree():
			sleep_sound.stop()

func show_bubble(message: String, duration: float = 6.0):
	bubble_text.text = message
	speech_bubble.show()
	bubble_time_left = duration
	
func update_bubble_position():
	speech_bubble.position = $Moki.global_position + Vector2(-110, -125)

func show_random_larp_message():
	if needs.is_sleeping:
		return

	if $Moki.is_doing_something:
		return

	var message_index = randi_range(0, larp_moki.size() - 1)
	show_bubble(larp_moki[message_index])
	blink_sound.play()
	
func show_water_reminder():
	if needs.is_sleeping:
		return

	show_bubble("DRINK TIME! DRINK WATER? ", 7.0)
	$Moki.play_action("drink", 3.0)


#Music system:

func play_genre(genre: String, file_path: String):
	var music_file = load(file_path) as AudioStream
	
	if music_file == null:
		now_playing_label.text = "Could not load music."
		return
	music_player.stream = music_file
	music_player.play()
	now_playing_label.text = "NowPlaying :  " + genre
	
func play_love():
	play_genre("Love", "res://assets/music/love.mp3")
	
func play_phonk():
	play_genre("Phonk", "res://assets/music/phonk.mp3")
	
func play_nostalgic():
	play_genre("Nostalgic", "res://assets/music/nostalgic.mp3")
	
func play_motivation():
	play_genre("Motivation", "res://assets/music/motivation.mp3")
	
func play_productive():
	play_genre("Productive", "res://assets/music/productive.mp3")
	
func pause_music():
	music_player.stream_paused = true
	
func resume_music():
	if music_player.stream != null:
		music_player.stream_paused = false
		
func stop_music():
	music_player.stop()
	now_playing_label.text = "Music Stopped"
	
func change_music_volume(value: float):
	if value <= 0.0:
		music_player.volume_db = -80.0
	else:
		music_player.volume_db = linear_to_db(value/100.0)
		
func open_music_panel():
	menu.hide()
	music_panel.show()
	
func close_music_panel():
	menu.show()
	music_panel.hide()


func _on_music_button_pressed():
	open_music_panel()


func _on_love_button_pressed() :
	play_love()


func _on_phonk_button_pressed():
	play_phonk()


func _on_nostalgic_button_pressed() :
	play_nostalgic()


func _on_motivation_button_pressed() :
	play_motivation()


func _on_productive_button_pressed() :
	play_productive()


func _on_play_music_button_pressed() :
	resume_music()

func _on_pause_music_button_pressed():
	pause_music()

func _on_stop_music_button_pressed() :
	stop_music()


func _on_volume_slider_value_changed(value: float):
	if value <= 0.0:
		music_player.volume_db = -80.0
	else:
		music_player.volume_db = linear_to_db(value / 100.0)


#sound effects:
func play_happy_sound():
	happy_sound.play()
	
	await get_tree().create_timer(5.5).timeout
	
	if is_inside_tree():
		happy_sound.stop()
