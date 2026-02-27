extends Area2D

var speed = 70
var direction = 1

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

# Called when the node enters the scene tree for the first time.
#func _ready() -> void:
	#pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	self.position.x += self.speed * delta * self.direction
	
	
func set_direction(current_direction: float) -> void:
	self.direction = current_direction
	self.animated_sprite_2d.flip_h = current_direction < 0
	
	
func set_bone_position(current_position: Vector2) -> void:
	self.position = current_position


func _on_self_destruct_timer_timeout() -> void:
	self.queue_free()


func _on_area_entered(_area: Area2D) -> void:
	self.queue_free()


func _on_body_entered(_body: Node2D) -> void:
	self.queue_free()
