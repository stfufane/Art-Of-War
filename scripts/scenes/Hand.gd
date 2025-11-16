class_name Hand extends Control

@onready var container: Control = $CardContainer

const CARD_SCENE: PackedScene = preload("res://scenes/HandCard.tscn")
const INITIAL_SCALE := Vector2(0.5, 0.5)
const START_POSITION := Vector2(500.0, -150.0)
const CARD_X_OFFSET := 100.0
const TWEEN_DURATION := 0.15
const MAX_CARDS := 6

var nb_cards := 0

func _ready() -> void:
    gui_input.connect(_on_gui_input)


func _on_gui_input(event: InputEvent) -> void:
    if !event.is_action_pressed(GameManager.LEFT_CLICK):
        return
    if nb_cards >= MAX_CARDS:
        for card in container.get_children():
            card.queue_free()
        nb_cards = 0
        return

    add_new_card()


func add_new_card() -> void:
    var new_card : HandCard = CARD_SCENE.instantiate()
    new_card.scale = INITIAL_SCALE
    new_card.position = START_POSITION
    new_card.mouse_entered.connect(_on_card_hovered.bind(new_card))
    new_card.mouse_exited.connect(_on_card_exited.bind(new_card))
    new_card.gui_input.connect(_on_card_clicked.bind(new_card))
    container.add_child(new_card)

    # Tween the arrival of the card
    create_tween().tween_property(new_card, "position", Vector2(nb_cards * CARD_X_OFFSET, 0.0), TWEEN_DURATION).set_trans(Tween.TRANS_QUAD)

    nb_cards += 1


func remove_card(card_to_delete: HandCard) -> void:
    card_to_delete.tree_exited.connect(func() -> void:
        nb_cards -= 1
        var card_idx := 0
        for card: HandCard in container.get_children():
            var new_x := card_idx * CARD_X_OFFSET
            card_idx += 1
            if new_x == card.position.x:
                continue
            create_tween().tween_property(card, "position:x", new_x, TWEEN_DURATION).set_trans(Tween.TRANS_QUAD)
    )
    card_to_delete.queue_free()


func _on_card_clicked(event: InputEvent, card: HandCard) -> void:
    if !event.is_action_pressed(GameManager.LEFT_CLICK):
        return

    card.mouse_entered.disconnect(_on_card_hovered.bind(card))
    card.mouse_exited.disconnect(_on_card_exited.bind(card))
    card.gui_input.disconnect(_on_card_clicked.bind(card))

    var tween := create_tween()
    tween.tween_property(card, "position:y", -400, TWEEN_DURATION * 3).set_trans(Tween.TRANS_CUBIC)
    tween.tween_callback(remove_card.bind(card))


func _on_card_hovered(card: HandCard) -> void:
    card.z_index = 1
    card.wobble()

    var tween := create_tween()
    tween.parallel().tween_property(card, "pivot_offset:y", -120, TWEEN_DURATION).set_trans(Tween.TRANS_LINEAR)
    tween.parallel().tween_property(card, "scale", Vector2(0.6, 0.6), TWEEN_DURATION).set_trans(Tween.TRANS_LINEAR)


func _on_card_exited(card: HandCard) -> void:
    card.z_index = 0
    card.reset_animation()

    var tween := create_tween()
    tween.parallel().tween_property(card, "pivot_offset:y", 0, TWEEN_DURATION).set_trans(Tween.TRANS_LINEAR)
    tween.parallel().tween_property(card, "scale", INITIAL_SCALE, TWEEN_DURATION).set_trans(Tween.TRANS_LINEAR)
