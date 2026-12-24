extends Node

var happiness := 80.0
var thirst := 20.0
var energy := 90.0
var sleepiness := 10.0
var is_sleeping := false
var sleep_time := 0.0
var sleep_duration := 120
var sleep_recovery_timer := 0.0

func _process(delta):
	
	if is_sleeping:
		sleep_time += delta
		sleep_recovery_timer += delta
		if sleep_recovery_timer >= 30.0:
			energy = minf(energy + 10.0, 100.0)
			sleep_recovery_timer += 30.0
		if sleep_time >= sleep_duration:
			is_sleeping = false
			sleep_time = 0.0
			sleep_recovery_timer = 0.0
		return
		
	
	happiness = maxf(happiness - delta * 0.15, 0.0) 
	thirst = minf(thirst + delta * 0.25, 100.0)
	energy = maxf(energy - delta * 0.12, 0.0)
	sleepiness = minf(sleepiness + delta *0.18, 100.0)
	
func give_water():
	thirst = maxf(thirst - 12.0, 0.0)
	happiness = minf(happiness + 3.0, 100.0)
	
func give_attention():
	happiness = minf(happiness + 15.0, 100.0)
	
func let_moki_rest():
	energy = minf(energy + 30.0, 100.0)
	sleepiness = maxf(sleepiness - 30.0, 0.0)
	
func start_sleep():
	if is_sleeping:
		return
		
	is_sleeping = true
	sleep_time = 0.0
	sleep_recovery_timer = 0.0
	
