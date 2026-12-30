extends Node

var enemies: Dictionary = {
	"Enemy" : { 
		"Description" : "Tall, big, strong",
		"Height" : "6'7",
		"Health" : 100,
		"Strength" : 200,
		"Speed" : 130,
		"Attacks" : ["Claw", "Stomp", "Screech"],
		"Rewards" :{
			"Consumable" : 1,
			"Weapon" : 1
			},
		"Locations" : ["Enemy"]
	},
		"poop" : { 
		"Description" : "Tall, big, strong",
		"Height" : "6'7",
		"Health" : 100,
		"Strength" : 200,
		"Speed" : 130,
		"Attacks" : ["Claw", "Stomp", "Screech"],
		"Rewards" : {
			"Consumable" : 1,
			"Weapon" : 1
			},
		"Locations" : ["Enemy"]
	},
		"bloop" : { 
		"Description" : "Tall, big, strong",
		"Height" : "6'7",
		"Health" : 100,
		"Strength" : 200,
		"Speed" : 130,
		"Attacks" : ["Claw", "Stomp", "Screech"],
		"Rewards" : {
			"Consumable" : 1,
			"Weapon" : 1
			},
		"Locations" : ["Enemy"]
	}
}

var enemies_list: Array[String] = [
	"Enemy",
	"poop",
	"bloop"
]
