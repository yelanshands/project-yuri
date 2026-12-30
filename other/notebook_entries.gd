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
	"Poop" : { 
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
	"Bloop" : { 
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
	"Pooks" : { 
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
	"Slime" : { 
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
	"Big Werewolf" : { 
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

var enemies_list: Array[String] = []

func _ready() -> void:
	for enemy in enemies:
		enemies_list.append(enemy)
