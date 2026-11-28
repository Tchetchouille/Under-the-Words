extends Node2D

@export var word : String
@export var text_color : Color
@export var outline_color : Color
@export var bold_font : FontFile

@onready var c_width = GlobalVariables.character_width
@onready var c_height = GlobalVariables.character_height

@onready var base_character = preload("res://Scenes/Levels/Bases/base_character.tscn")

# Using virtual grid coordinates, not the actual coordinates from the gamespace
@export var norm_position = {
	'x' : 0,
	'y' : 0
}
# Having a smaller hitbox allows to avoid false positive when checking for colisions
var collision_scale = 0.95
# used to avoid movement glitches
var can_move = true

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	create_body(word)

func _input(_event):
	if Input.is_action_pressed('move_up'):
		move('up')
	if Input.is_action_pressed('move_down'):
		move('down')
	if Input.is_action_pressed('move_left'):
		move('left')
	if Input.is_action_pressed('move_right'):
		move('right')


func create_body(string):
	var x = 0
	# Background
	# We multiply by 1.05 to have a margin
	var norm_width = string.split().size()
	$Background.size = Vector2(norm_width * c_width, c_height * 1.05)
	$TopSensor/CollisionShape2D.shape.size = Vector2(norm_width * c_width * collision_scale, c_height * collision_scale)
	$TopSensor/CollisionShape2D.position = Vector2(norm_width * c_width * 0.5, - c_height * 0.5)
	$BottomSensor/CollisionShape2D.shape.size = Vector2(norm_width * c_width * collision_scale, c_height * collision_scale)
	$BottomSensor/CollisionShape2D.position = Vector2(norm_width * c_width * 0.5, c_height * 1.5)
	$LeftSensor/CollisionShape2D.shape.size = Vector2(c_width * collision_scale, c_height * collision_scale)
	$LeftSensor/CollisionShape2D.position = Vector2(-c_width * 0.5, c_height * 0.5)
	$RightSensor/CollisionShape2D.shape.size = Vector2(c_width * collision_scale, c_height * collision_scale)
	$RightSensor/CollisionShape2D.position = Vector2(norm_width * c_width + c_width * 0.5, c_height * 0.5)
	# Text
	for character in string.split():
		var p_character = base_character.instantiate()
		var label = p_character.get_node('Control/Label')
		# In the case of the protag, I don't use special characters yet.
		label.text = character
		# Making it bold and colored
		label.add_theme_font_override('font', bold_font)
		label.add_theme_color_override('font_color', text_color)
		label.add_theme_color_override("font_outline_color", outline_color)
		p_character.position.x = x
		add_child(p_character)
		x += c_width

func move(direction):
	if can_move:
		can_move = false
		var collisions_list
		match direction:
			'up':
				collisions_list = $TopSensor.get_overlapping_bodies()
				if collisions_list.size() == 0:
					norm_position.y += -1
					$SoundEffects/Type.play()
				else:
					if "is_interactible" in collisions_list[0]:
						collisions_list[0].interact()
					else:
						bonk(0, -1)
			'down':
				collisions_list = $BottomSensor.get_overlapping_bodies()
				if collisions_list.size() == 0:
					norm_position.y += 1
					$SoundEffects/Type.play()
				else:
					if "is_interactible" in collisions_list[0]:
						collisions_list[0].interact()
					else:
						bonk(0, 1)
			'right':
				collisions_list = $RightSensor.get_overlapping_bodies()
				if collisions_list.size() == 0:
					norm_position.x += 1
					$SoundEffects/Type.play()
				else:
					if "is_interactible" in collisions_list[0]:
						collisions_list[0].interact()
					else:
						bonk(1, 0)
			'left':
				collisions_list = $LeftSensor.get_overlapping_bodies()
				if collisions_list.size() == 0:
					norm_position.x += -1
					$SoundEffects/Type.play()
				else:
					if "is_interactible" in collisions_list[0]:
						collisions_list[0].interact()
					else:
						bonk(-1, 0)
			_:
				pass
		# Updating position
		var tween = get_tree().create_tween()
		tween.tween_property(self, 'position', Vector2(norm_position.x * GlobalVariables.character_width, norm_position.y * GlobalVariables.character_height), 0.05)
		await tween.finished
		can_move = true


# Feedback when move not possible
func bonk(x, y):
	# Audio
	$SoundEffects/Bonk.play()
	# Visual
	var tween = get_tree().create_tween()
	tween.tween_property(self, 'position', Vector2((norm_position.x + x) * GlobalVariables.character_width, (norm_position.y + y) * GlobalVariables.character_height), 0.05)
	await tween.finished
	tween.stop()
	tween.tween_property(self, 'position', Vector2((norm_position.x + x) * GlobalVariables.character_width, (norm_position.y + y) * GlobalVariables.character_height), 0.05)
	await tween.finished
