extends StaticBody2D

@export var word : String = "door"
@export var text_color : Color
@export var outline_color : Color
@export var bold_font : FontFile

@onready var c_width = GlobalVariables.character_width
@onready var c_height = GlobalVariables.character_height

@onready var base_character = preload("res://Scenes/Levels/Bases/base_character.tscn")

var is_interactible = true

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var word_length = word.split().size() * c_width
	$CollisionShape2D.shape.size = Vector2(word_length, c_height)
	$CollisionShape2D.position = Vector2(word_length * 0.5, c_height * 0.5)
	create_body(word)

func create_body(string):
	var x = 0
	# Background
	# We multiply by 1.05 to have a margin
	$Background.size = Vector2(string.split().size() * c_width * 0.97, c_height * 1.05)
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

func interact():
	$SoundEffects/ChangeScene.play()
