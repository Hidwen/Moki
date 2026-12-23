extends Node

var happiness := 80.0
var thirst := 20.0
var energy := 90.0
var sleepiness := 10.0

func _process(delta):
	happiness = maxf(happiness - delta * 0.15, 0.0) 
	thirst = minf(thirst + delta * 0.25, 100.0)
	energy = maxf(energy - delta * 0.12, 0.0)
	sleepiness = minf(sleepiness + delta *0.18, 100.0)
	
func give_water():
	thirst = maxf(thirst - 35.0, 0.0)
	happiness = minf(happiness + 5.0, 100.0)
	
func give_attention():
	happiness = minf(happiness + 15.0, 100.0)
	
func let_moki_rest():
	energy = minf(energy + 30.0, 100.0)
	sleepiness = maxf(sleepiness - 30.0, 0.0)
	
	
