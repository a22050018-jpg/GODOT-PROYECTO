extends CharacterBody2D

# === IDENTIFICADOR ===
@export var player_number: int = 1  

# === VIDAS ===
@export var max_lives := 3
var lives := 3
signal lives_changed(lives)

# === MOVIMIENTO ===
var SPEED = 80
const RUN_SPEED = 160
const JUMP_FORCE = -300
const GRAVITY = 900
const WALL_SLIDE_SPEED = 40
const WALL_JUMP_FORCE = Vector2(180, -260)

# === DAÑO / KNOCKBACK ===
var damage_percentage: int = 0
const MAX_DAMAGE = 999
signal damage_changed(percentage)

# === ATAQUE ===
@export var attack_damage: int = 10
@export var base_knockback: float = 250.0
@export var knockback_growth: float = 70.0
@export var crit_multiplier: float = 4.5
@export var crit_threshold: int = 250
@export var crit_chance: float = 0.1

# === ESTADOS ===
var is_facing_right = true
var in_knockback = false
var is_sneaking = false
var is_attacking = false
var is_respawning = false

# === REFERENCIAS ===
@onready var anim_tree: AnimationTree = $Sprite2D/AnimationTree
@onready var attack1: Area2D = $Attack1
var anim_state: AnimationNodeStateMachinePlayback


# =============================
# READY
# =============================
func _ready():
	lives = max_lives
	emit_signal("lives_changed", lives)
	emit_signal("damage_changed", damage_percentage)

	anim_tree.active = true
	anim_state = anim_tree.get("parameters/playback")

	attack1.body_entered.connect(_on_attack1_body_entered)


# =============================
# PHYSICS
# =============================
func _physics_process(delta):
	if in_knockback:
		if not is_on_floor():
			velocity.y += GRAVITY * delta
		velocity = lerp(velocity, Vector2.ZERO, 5.0 * delta)
		move_and_slide()
		return

	if not is_on_floor():
		velocity.y += GRAVITY * delta

	var input_dir := 0
	var jump_pressed := false
	var run_pressed := false
	var crouch_pressed := false
	var attack_pressed := false

	if player_number == 1:
		input_dir = Input.get_axis("move_left", "move_right")
		jump_pressed = Input.is_action_just_pressed("jump")
		run_pressed = Input.is_action_pressed("run")
		crouch_pressed = Input.is_action_pressed("crouch")
		attack_pressed = Input.is_action_just_pressed("attack")
	else:
		input_dir = Input.get_axis("move_left_p2", "move_right_p2")
		jump_pressed = Input.is_action_just_pressed("jump_p2")
		run_pressed = Input.is_action_pressed("run_p2")
		crouch_pressed = Input.is_action_pressed("crouch_p2")
		attack_pressed = Input.is_action_just_pressed("attack_p2")

	is_sneaking = crouch_pressed and is_on_floor()
	if is_sneaking:
		velocity.x = 0

	var current_speed = RUN_SPEED if run_pressed else SPEED

	if not is_sneaking and not is_attacking:
		velocity.x = input_dir * current_speed
		if (is_facing_right and velocity.x < 0) or (not is_facing_right and velocity.x > 0):
			scale.x *= -1
			is_facing_right = !is_facing_right

	if jump_pressed and is_on_floor() and not is_sneaking:
		velocity.y = JUMP_FORCE

	if attack_pressed and not is_attacking:
		start_attack()

	update_animations()
	move_and_slide()


# =============================
# ANIMACIONES
# =============================
func update_animations():
	if is_attacking:
		anim_state.travel("attack")
	elif velocity.x != 0:
		anim_state.travel("walk")
	else:
		anim_state.travel("idle")


func start_attack():
	is_attacking = true
	anim_state.travel("attack")
	velocity.x = 0
	await get_tree().create_timer(1.0).timeout
	is_attacking = false


# =============================
# DAÑO
# =============================
func take_damage(amount: int):
	damage_percentage = clamp(damage_percentage + amount, 0, MAX_DAMAGE)
	emit_signal("damage_changed", damage_percentage)


func apply_knockback(direction: Vector2, base_force: float):
	in_knockback = true
	var force = base_force * (1 + float(damage_percentage) / knockback_growth)

	if damage_percentage >= crit_threshold and randf() < crit_chance:
		force *= crit_multiplier

	velocity = direction.normalized() * force
	await get_tree().create_timer(0.25).timeout
	in_knockback = false


# =============================
# VIDAS / RESPAWN
# =============================
func lose_life():
	lives -= 1
	emit_signal("lives_changed", lives)

	if lives <= 0:
		die()
	else:
		respawn()


func respawn():
	if is_respawning:
		return

	is_respawning = true
	hide()
	set_physics_process(false)

	damage_percentage = 0
	emit_signal("damage_changed", damage_percentage)

	await get_tree().create_timer(4.0).timeout

	var spawn = get_tree().get_first_node_in_group("spawn_p" + str(player_number))
	if spawn:
		global_position = spawn.global_position

	velocity = Vector2.ZERO
	in_knockback = false

	show()
	set_physics_process(true)
	is_respawning = false


# =============================
# MUERTE / GANADOR
# =============================
func die():
	print(name, " quedó KO")

	# El ganador es el otro jugador
	GameManager.winner_player = 2 if player_number == 1 else 1

	# Cambiar a pantalla de ganador
	get_tree().change_scene_to_file(
		"res://Escenas/Pantalla ganar/Ganador.tscn"
	)

	queue_free()


# =============================
# HITBOX
# =============================
func _on_attack1_body_entered(body):
	if body == self:
		return
	if body.has_method("take_damage"):
		body.take_damage(attack_damage)
		var dir = Vector2(1, 0) if is_facing_right else Vector2(-1, 0)
		body.apply_knockback(dir, base_knockback)
