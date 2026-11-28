extends Node2D

@export var lvl_text : Array[String]

@onready var c_width = GlobalVariables.character_width
@onready var c_height = GlobalVariables.character_height

@onready var base_character = preload("res://Scenes/Levels/Bases/base_character.tscn")
@onready var base_text_edge = preload("res://Scenes/Levels/Bases/text_edge.tscn")

var spawn_list = {
	"door" = preload("res://Scenes/Objects/door.tscn"),
	"girl" = preload("res://Scenes/Characters/protagonist.tscn")
}

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	LevelManager.map = make_level(lvl_text)

# Creates level from array of strings
func make_level(txt):
	var lvl_map = []
	# Toggled if the word is in brackets
	var special_word = false
	# Allows us to target some characters as spawner for entities
	# Holds the name of special words
	var entity = ""
	# The first line of the map is just an edge
	var top_edge = base_text_edge.instantiate()
	lvl_map.append([top_edge])
	var y = 0
	for line in txt:
		var lvl_line = []
		# The first character of a line is just an edge
		var left_edge = base_text_edge.instantiate()
		lvl_line.append(left_edge)
		var x = 0
		for character in line.split():
			match character:
				'[':
					special_word = true
				']':
					special_word = false
					var word_length = entity.split().size()
					lvl_line[x - word_length].is_spawner = true
					lvl_line[x - word_length].spawn_target = entity
					entity = ""
				_:
					var lvl_character = base_character.instantiate()
					var label = lvl_character.get_node('Control/Label')
					# Adds letter if currently parsing a special word.
					# Clears entity if we are done with the special word.
					if special_word:
						entity += character
						label.text = " "
					else:
						label.text = character
					lvl_line.append(lvl_character)
			x += 1
		# The last character of a line is just an edge
		var right_edge = base_text_edge.instantiate()
		lvl_line.append(right_edge)
		# We then add the line to the map
		lvl_map.append(lvl_line)
		y += 1
	# The last line of the map is just an edge
	var bottom_edge = base_text_edge.instantiate()
	lvl_map.append([bottom_edge])
	
	var norm_map_width = longest_row(lvl_map)
	var map_width = norm_map_width * c_width
	var row_count = 0
	for row in lvl_map:
		# If the row has an odd number of character we shift it by half a character
		var uneven_shift = 0
		if row.size() % 2 != 0:
			uneven_shift = -0.5 * c_width
		var el_count = 0
		for element in row:
			add_child(element)
			var el_x = 0
			var el_y = 0
			if element is StaticBody2D:
				var collision = element.get_child(0)
				# The final + c_width acts as padding for the longest line
				var collision_width = (map_width - (row.size() * c_width)) * 0.5 + c_width
				collision.shape.size = Vector2(collision_width, c_height)
				el_x = el_count * c_width - row.size() * c_width * 0.5 + collision_width * 0.5
				el_y = (row_count + 0.5) * c_height
				# Special cases
				# Firts and last rows are a single edge
				if row_count == 0 or row_count == lvl_map.size()-1:
					el_x = 0
					collision.shape.size = Vector2(collision_width * 2, c_height)
				# First elements are displaced in other direction
				elif el_count == 0:
					# Not sure why the last + c_width is needed but it works
					el_x = el_count * c_width - row.size() * c_width * 0.5 - collision_width * 0.5 + c_width

			elif element is Node2D:
				el_x = el_count * c_width - row.size() * c_width * 0.5
				el_y = row_count * c_height
				# Check if we need to spawn something
				if element.is_spawner:
					var new_instance = spawn_list[element.spawn_target].instantiate()
					new_instance.position = Vector2(el_x + uneven_shift, el_y)
					add_child(new_instance)
			element.position.x = el_x + uneven_shift
			element.position.y = el_y
			el_count += 1
		row_count += 1
	return lvl_map
	

func longest_row(arr):
	var biggest_length = 0
	for row in arr:
		var length = row.size()
		if biggest_length < length:
			biggest_length = length
	return biggest_length
