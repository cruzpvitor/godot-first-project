extends CharacterBody2D

enum SkeletonState {
	walk,
	dead,
	attack
}

const SPINNING_BONE = preload("uid://c3bwc4lkfcq8m")

@onready var bone_start_position: Node2D = $BoneStartPosition

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var hitbox: Area2D = $Hitbox

# detectors
@onready var wall_detector: RayCast2D = $Detectors/WallDetector
@onready var ground_detector: RayCast2D = $Detectors/GroundDetector
@onready var player_detector: RayCast2D = $Detectors/PlayerDetector

const SPEED = 10.0
const JUMP_VELOCITY = -400.0

var direction = 1

var can_attack: bool = true

var status: SkeletonState

func _ready() -> void:
	go_to_walk_state()
	
func _physics_process(delta: float) -> void:
	# Add the graty.
	if not is_on_floor():
		velocity += get_gravity() * delta

	match status:
		SkeletonState.walk:
			walk_state(delta)
		SkeletonState.dead:
			dead_state(delta)
		SkeletonState.attack:
			attack_state(delta)

	move_and_slide()

func go_to_walk_state():
	status = SkeletonState.walk
	animated_sprite.play("walk")
	
func go_to_dead_state():
	status = SkeletonState.dead
	animated_sprite.play("dead")
	
	hitbox.process_mode = Node.PROCESS_MODE_DISABLED
	hitbox.queue_free() # destroy hitbox
	
	velocity = Vector2.ZERO
	
func go_to_attack_state():
	status = SkeletonState.attack
	animated_sprite.play("attack")
	velocity = Vector2.ZERO
	can_attack = true
	

func walk_state(_delta: float):
	if animated_sprite.frame == 3 or animated_sprite.frame == 4:
		velocity.x = SPEED * direction
	else:
		velocity.x = 0
	
	
	if wall_detector.is_colliding() || !ground_detector.is_colliding():
		direction *= -1
		scale.x *= -1
	
	if player_detector.is_colliding():
		go_to_attack_state()
		return
	
	#if animated_sprite.frame == 5:
		#reload_timer.start()
		#velocity.x = (SPEED * direction) * 0.30

func attack_state(_delta: float) -> void:
	if self.animated_sprite.frame == 2 && can_attack:
		throw_bone()
		can_attack = false
		
	#status = SkeletonState.attack
	#animated_sprite.play("attack")

func dead_state(_delta: float):
	#velocity.x = 0
	pass

func take_damage():
	go_to_dead_state()

func throw_bone():
	var new_bone = SPINNING_BONE.instantiate()
	add_sibling(new_bone)
	new_bone.position = self.bone_start_position.global_position
	new_bone.set_direction(self.direction)
	
func _on_animated_sprite_2d_animation_finished() -> void:
	if animated_sprite.animation == "attack":
		go_to_walk_state()
		return
	
