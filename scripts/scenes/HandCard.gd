class_name HandCard extends Control

@onready var animation_player : AnimationPlayer = $AnimationPlayer


func wobble() -> void:
    animation_player.play(&"wobble")


func reset_animation() -> void:
    animation_player.stop()
