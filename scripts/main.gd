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
	
