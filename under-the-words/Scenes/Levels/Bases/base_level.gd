extends Node2D

@export var lvl_text : Array[String]

@onready var c_width = GlobalVariables.character_width
@onready var c_height = GlobalVariables.character_height

@onready var base_character = preload("res://Scenes/Levels/Bases/base_character.tscn")



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	LevelManager.map = make_level(lvl_text)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


# Creates level from array of strings
func make_level(strings):
	# Temporary array of the spatialized string
	var temp_map = []
	# Will be used to mesure center the lines of text.
	var longest_width = 0
	var y = 0
	# For each string in the array
	for i in strings.size():
		var string = strings[i]
		var x = 0
		var temp_line = []
		var line = []
		var characters = string.split()
		# For each character in the string
		# This will allow us to detect special words.
		var special_word = false
		var entity = ""
		for j in characters.size():
			var character = characters[j]
			# Setting the text of label of the scene
			# Checking if the character is part of a special word.
			match character:
				'[':
					special_word = true
				']':
					special_word = false
					print(entity)
					entity = ""
				_:
					var lvl_character = base_character.instantiate()
					var label = lvl_character.get_node('Control/Label')
					if special_word:
						label.text = " "
						entity += character
					else:
						label.text = character
					# In any case we add the character to the map as is
					temp_line.append(character)
					line.append(lvl_character)
					lvl_character.position.x = x
					lvl_character.position.y = y
					# Updating x coordinate
					x += c_width
		
		for c in line:
			add_child(c)
		# Updating y coordinate
		y += c_height
		# Adding line to map
		temp_map.append(temp_line)
		# Checking if line is the longest
	return temp_map
