extends Node2D

const WORLD_SIZE := Vector2(2200, 1500)
const PLAYER_SPEED := 245.0
const ENEMY_SPEED := 105.0

var player := Vector2(1100, 750)
var enemy := Vector2(1580, 750)
var campfire := Vector2(1100, 750)
var flint_positions: Array[Vector2] = []
var iron_positions: Array[Vector2] = []
var trees: Array[Vector2] = []
var flint_count := 0
var iron_count := 0
var game_over := false
var escaped := false
var move_vector := Vector2.ZERO
var touch_buttons: Dictionary = {}
var message := "ENCUENTRA 5 PEDERNALES Y 5 HIERROS"
var message_timer := 5.0

func _ready() -> void:
    randomize()
    for i in range(34):
        var p := Vector2(randf_range(90, WORLD_SIZE.x - 90), randf_range(90, WORLD_SIZE.y - 90))
        if p.distance_to(player) > 230 and p.distance_to(campfire) > 170:
            trees.append(p)
    for i in range(5):
        flint_positions.append(_random_item_position())
        iron_positions.append(_random_item_position())
    _make_touch_controls()
    queue_redraw()

func _random_item_position() -> Vector2:
    var p := Vector2.ZERO
    while p.distance_to(player) < 300 or p.distance_to(campfire) < 190:
        p = Vector2(randf_range(100, WORLD_SIZE.x - 100), randf_range(100, WORLD_SIZE.y - 100))
    return p

func _process(delta: float) -> void:
    if game_over or escaped:
        queue_redraw()
        return

    var direction := Vector2(
        Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left"),
        Input.get_action_strength("ui_down") - Input.get_action_strength("ui_up")
    )
    direction += move_vector
    if direction.length() > 1.0:
        direction = direction.normalized()

    player += direction * PLAYER_SPEED * delta
    player.x = clampf(player.x, 35, WORLD_SIZE.x - 35)
    player.y = clampf(player.y, 35, WORLD_SIZE.y - 35)

    if enemy.distance_to(player) > 28.0:
        enemy += (player - enemy).normalized() * ENEMY_SPEED * delta

    if enemy.distance_to(player) < 34.0:
        game_over = true
        message = "TUNG TUNG SAHUR TE ENCONTRO"

    _collect_items()
    if message_timer > 0.0:
        message_timer -= delta
    queue_redraw()

func _collect_items() -> void:
    for i in range(flint_positions.size() - 1, -1, -1):
        if player.distance_to(flint_positions[i]) < 42.0:
            flint_positions.remove_at(i)
            flint_count += 1
            _show_message("PEDERNAL CONSEGUIDO")

    for i in range(iron_positions.size() - 1, -1, -1):
        if player.distance_to(iron_positions[i]) < 42.0:
            iron_positions.remove_at(i)
            iron_count += 1
            _show_message("HIERRO CONSEGUIDO")

    if flint_count >= 5 and iron_count >= 5 and player.distance_to(campfire) < 100.0:
        escaped = true
        message = "¡LA LUZ LO AHUYENTA! HAS SOBREVIVIDO"

func _show_message(value: String) -> void:
    message = value
    message_timer = 2.0

func _make_touch_controls() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    var panel := Control.new()
    panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    layer.add_child(panel)

    var specs := [
        ["UP", Vector2(105, 395)],
        ["DOWN", Vector2(105, 485)],
        ["LEFT", Vector2(55, 440)],
        ["RIGHT", Vector2(155, 440)]
    ]

    for spec in specs:
        var b := Button.new()
        b.text = spec[0]
        b.position = spec[1]
        b.size = Vector2(68, 48)
        b.modulate = Color(0.78, 0.86, 0.78, 0.82)
        panel.add_child(b)
        b.button_down.connect(_set_touch.bind(spec[0].to_lower(), true))
        b.button_up.connect(_set_touch.bind(spec[0].to_lower(), false))

func _set_touch(direction: String, pressed: bool) -> void:
    touch_buttons[direction] = pressed
    move_vector = Vector2(
        float(touch_buttons.get("right", false)) - float(touch_buttons.get("left", false)),
        float(touch_buttons.get("down", false)) - float(touch_buttons.get("up", false))
    )
    if move_vector.length() > 1.0:
        move_vector = move_vector.normalized()

func _draw() -> void:
    var view := get_viewport_rect().size
    var camera_offset := player - view / 2.0
    draw_rect(Rect2(-camera_offset, WORLD_SIZE), Color(0.035, 0.065, 0.045))

    for t in trees:
        var p := t - camera_offset
        draw_circle(p + Vector2(7, 10), 29, Color(0.012, 0.02, 0.015, 0.7))
        draw_circle(p, 31, Color(0.035, 0.10, 0.055))
        draw_circle(p + Vector2(-7, -8), 18, Color(0.07, 0.16, 0.08))

    var fire_p := campfire - camera_offset
    draw_circle(fire_p, 44, Color(0.85, 0.25, 0.035, 0.16))
    draw_circle(fire_p, 23, Color(0.24, 0.11, 0.045))
    draw_colored_polygon(PackedVector2Array([
        fire_p + Vector2(-12, 8),
        fire_p + Vector2(0, -28),
        fire_p + Vector2(13, 8)
    ]), Color(1.0, 0.39, 0.06))

    for p in flint_positions:
        draw_circle(p - camera_offset, 10, Color(0.45, 0.48, 0.47))
        draw_circle(p - camera_offset + Vector2(-3, -3), 4, Color(0.75, 0.78, 0.75))

    for p in iron_positions:
        draw_circle(p - camera_offset, 11, Color(0.48, 0.27, 0.19))
        draw_circle(p - camera_offset + Vector2(-3, -3), 4, Color(0.78, 0.48, 0.32))

    var ep := enemy - camera_offset
    draw_circle(ep, 23, Color(0.012, 0.012, 0.015))
    draw_circle(ep + Vector2(-7, -5), 3, Color(0.85, 0.08, 0.06))
    draw_circle(ep + Vector2(7, -5), 3, Color(0.85, 0.08, 0.06))

    var pp := player - camera_offset
    draw_circle(pp + Vector2(0, 8), 16, Color(0, 0, 0, 0.4))
    draw_circle(pp, 13, Color(0.72, 0.78, 0.67))
    draw_circle(pp + Vector2(-4, -3), 3, Color(0.05, 0.05, 0.05))
    draw_circle(pp + Vector2(4, -3), 3, Color(0.05, 0.05, 0.05))

    draw_rect(Rect2(16, 14, 255, 62), Color(0, 0, 0, 0.68))
    draw_string(ThemeDB.fallback_font, Vector2(28, 38), "PEDERNAL: %d/5" % flint_count, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color(0.85, 0.88, 0.82))
    draw_string(ThemeDB.fallback_font, Vector2(28, 63), "HIERRO: %d/5" % iron_count, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color(0.85, 0.88, 0.82))

    if message_timer > 0.0 or game_over or escaped:
        var box := Rect2(view.x / 2.0 - 260, 24, 520, 42)
        draw_rect(box, Color(0, 0, 0, 0.72))
        draw_string(ThemeDB.fallback_font, Vector2(box.position.x + 15, box.position.y + 27), message, HORIZONTAL_ALIGNMENT_CENTER, 490, 17, Color(0.95, 0.9, 0.78))

    if game_over or escaped:
        draw_rect(Rect2(Vector2.ZERO, view), Color(0, 0, 0, 0.72))
        var end_text := "FIN DE LA PARTIDA" if game_over else "¡HAS SOBREVIVIDO!"
        draw_string(ThemeDB.fallback_font, view / 2.0 + Vector2(-125, 0), end_text, HORIZONTAL_ALIGNMENT_CENTER, 300, 26, Color(1, 0.9, 0.75))
        draw_string(ThemeDB.fallback_font, view / 2.0 + Vector2(-155, 42), "Reinicia el juego para intentarlo otra vez.", HORIZONTAL_ALIGNMENT_CENTER, 360, 14, Color(0.8, 0.8, 0.8))
