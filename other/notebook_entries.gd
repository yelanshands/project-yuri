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
		"Locations" : ["Enemy"],
		"Tracker Color" : Color.BLUE_VIOLET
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
		"Locations" : ["Enemy"],
		"Tracker Color" : Color.BROWN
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
		"Locations" : ["Enemy"],
		"Tracker Color" : Color.BLUE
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
		"Locations" : ["Enemy"],
		"Tracker Color" : Color.YELLOW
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
		"Locations" : ["Enemy"],
		"Tracker Color" : Color.GREEN_YELLOW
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
		"Locations" : ["Enemy"],
		"Tracker Color" : Color.SADDLE_BROWN
	}
}

var enemies_list: Array[String] = []

func _ready() -> void:
	for enemy in enemies:
		enemies_list.append(enemy)
