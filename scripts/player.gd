extends CharacterBody2D

@onready var hitbox_collision_shape: CollisionShape2D = $Hitbox/HitboxShape2D

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var reload_timer: Timer = $ReloadTimer
@onready var right_wall_detector_2d: RayCast2D = $RightWallDetector2D
@onready var left_wall_detector_2d: RayCast2D = $LeftWallDetector2D

@export var acceleration = 400	
@export var deceleration = 400
@export var max_speed 	= 100
@export var slide_deceleration = 100
@export var wall_acceleration = 60
@export var wall_jump_velocity = 240

const JUMP_VELOCITY = -300
const MAX_JUMP_COUNT = 2

var status: PlayerState
var direction = 0 

var jump_count = 0

enum PlayerState {
	idle,
	move,
	jump,
	fall,
	duck,
	slide,
	wall,
	dead
}


func _ready() -> void:
	if is_on_floor():
		go_to_idle_state()
		return
	go_to_fall_state()

func _physics_process(delta: float) -> void: 
	match status:
		PlayerState.idle:
			idle_state(delta)
		PlayerState.move:
			walk_state(delta)
		PlayerState.jump:
			jump_state(delta)
		PlayerState.fall:
			fall_state(delta)
		PlayerState.duck:
			duck_state(delta)
		PlayerState.slide:
			slide_state(delta)
		PlayerState.dead:
			dead_state(delta)
		PlayerState.wall:
			wall_state(delta)
			
	move_and_slide()


func apply_gravity(delta: float):
	if not is_on_floor():
		velocity += get_gravity() * delta


func move(delta: float):
	update_direction()

	if direction:
		velocity.x = move_toward(velocity.x, direction * max_speed, acceleration * delta)
	else:
		velocity.x = move_toward(velocity.x, 0, deceleration * delta)


func go_to_idle_state():
	status = PlayerState.idle
	animated_sprite.play("idle")


func go_to_walk_state():
	status = PlayerState.move
	animated_sprite.play("move")


func go_to_jump_state():
	status = PlayerState.jump
	animated_sprite.play("jump")
	velocity.y = JUMP_VELOCITY
	jump_count += 1


func go_to_duck_state():
	status = PlayerState.duck
	animated_sprite.play("duck")
	set_small_collider()

func go_to_wall_state():
	status = PlayerState.wall
	animated_sprite.play("wall_slide")
	velocity = Vector2.ZERO
	jump_count = 0


func exit_from_duck_state():
	set_large_collider()


func go_to_fall_state():
	status = PlayerState.fall
	animated_sprite.play("fall")


func go_to_slide_state():
	status = PlayerState.slide
	animated_sprite.play("slide")
	set_small_collider()


func exit_from_slide_state():
	set_large_collider()


func go_to_dead_state():
	if status == PlayerState.dead:
		return
	
	self.status = self.PlayerState.dead
	self.animated_sprite.play("dead")
	self.hitbox_collision_shape.queue_free()
	self.velocity.x = 0 
	self.reload_timer.start()

func idle_state(delta: float):
	apply_gravity(delta)
	
	move(delta)
	if velocity.x != 0:
		go_to_walk_state()
		return
	
	if Input.is_action_just_pressed("jump"):
		go_to_jump_state()
		return
	
	if Input.is_action_pressed("duck"):
		go_to_duck_state()
		return


func player_can_jump() -> bool:
	return jump_count < MAX_JUMP_COUNT


func fall_state(delta: float):
	apply_gravity(delta)
	move(delta)

	if Input.is_action_just_pressed("jump") && player_can_jump():
		go_to_jump_state()
		return
 
	if is_on_floor():
		jump_count = 0
	
		if velocity.x == 0:
			go_to_idle_state()
		else:
			go_to_walk_state()
		return
		
	var anyWallIsCollinding: bool = left_wall_detector_2d.is_colliding() or\
		right_wall_detector_2d.is_colliding()
		
	if anyWallIsCollinding && self.is_on_wall():
		go_to_wall_state()
		return


func duck_state(delta: float):
	apply_gravity(delta)
	update_direction()
	if Input.is_action_just_released("duck"):
		exit_from_duck_state()
		go_to_idle_state()
		return


func walk_state(delta: float):
	apply_gravity(delta)
	move(delta)
	if velocity.x == 0:
		go_to_idle_state()
		return

	if Input.is_action_just_pressed("jump"):
		go_to_jump_state()
		return

	if Input.is_action_just_pressed("duck"):
		go_to_slide_state()
		return

	if !is_on_floor():
		jump_count += 1
		go_to_fall_state()
		return


func jump_state(delta: float):
	apply_gravity(delta)
	move(delta)
	if Input.is_action_just_pressed("jump") && player_can_jump():
		go_to_jump_state()
		return

	if velocity.y > 0:
		go_to_fall_state()
		return


func slide_state(delta: float):
	apply_gravity(delta)
	velocity.x = move_toward(velocity.x, 0, slide_deceleration * delta)

	if Input.is_action_just_released("duck"):
		exit_from_slide_state()
		go_to_walk_state()
		return

	if velocity.x == 0:
		exit_from_slide_state()
		go_to_duck_state()
		return


func dead_state(delta: float):
	apply_gravity(delta)


func wall_state(delta: float):
	velocity.y += wall_acceleration * delta

	if left_wall_detector_2d.is_colliding():
		animated_sprite.flip_h = false
		direction = 1
	elif right_wall_detector_2d.is_colliding():
		animated_sprite.flip_h = true
		direction = -1
	else:
		go_to_fall_state()
		return

	if is_on_floor():
		go_to_idle_state()
		return
	
	if Input.is_action_just_pressed("jump"):
		velocity.x = wall_jump_velocity * direction
		go_to_jump_state()
		return

func update_direction():
	direction = Input.get_axis("ui_left", "ui_right")
	
	if direction < 0:
		animated_sprite.flip_h = true
	elif direction > 0:
		animated_sprite.flip_h = false


func set_small_collider():
	self.collision_shape.shape.radius = 5
	self.collision_shape.shape.height = 10
	self.collision_shape.position.y = 3
	
	self.hitbox_collision_shape.shape.size.y = 10
	self.hitbox_collision_shape.position.y  = 3


func set_large_collider():
	self.collision_shape.shape.radius = 6
	self.collision_shape.shape.height = 16
	self.collision_shape.position.y = 0
	
	self.hitbox_collision_shape.shape.size.y  = 15
	self.hitbox_collision_shape.position.y  = 0
	


func _on_hitbox_area_entered(area: Area2D) -> void:
	if area.is_in_group("Enemies"):
		hit_enemy(area)
	elif area.is_in_group("LethalArea"):
		hit_lethal_area(area)
		
func hit_enemy(area: Area2D):
	if velocity.y > 0:
		area.get_parent().take_damage()
		go_to_jump_state()
	else: # status != PlayerState.dead:
		go_to_dead_state()


func _on_hitbox_body_entered(body: Node2D) -> void:
	if body.is_in_group("LethalArea"):
		go_to_dead_state()



func hit_lethal_area(_area: Area2D):
	go_to_dead_state()


func _on_reload_timer_timeout() -> void:
	get_tree().reload_current_scene()
