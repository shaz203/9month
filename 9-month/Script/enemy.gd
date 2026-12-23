extends CharacterBody2D

@onready var player_node: CharacterBody2D = get_parent().get_node("player")

var Head_health =10
var Body_health=20
var gravity_force = 300
var damage= 10
var speed = 300

var knockback_force = 200.0
var knockback_upward = -100.0
var is_knocked_back = false

@export var patrol_speed = 150.0
@export var patrol_distance = 300.0
var patrol_direction = 1
var starting_position: Vector2

var player_detect=false

enum State{ 
	PATROL,
	CHASE,
	RETURN,
	DEATH
}
var current_state = State.PATROL

func _ready() -> void:
	starting_position = global_position


func _physics_process(delta: float) -> void:
	gravity(delta)
	check_state(delta)
	move_and_slide()


func check_state(delta):
	
	match  current_state:
		
		State.CHASE:
			chase_player(delta)
			
		State.PATROL:
			patrol()
		
		State.RETURN:
			return_po()
			
		State.DEATH:
			Death()

func change_state(new_state):
	if current_state == new_state:
		return
	current_state = new_state



func chase_player(delta):
	if player_detect:
		var direction = (player_node.global_position - global_position).normalized()
		velocity = lerp(velocity,direction*speed,8.5*delta)
		
func patrol():
	$AnimatedSprite2D.play("Idele")
	velocity.x = patrol_direction * patrol_speed

	if global_position.x >= starting_position.x + patrol_distance:
		patrol_direction = -1
	elif global_position.x <= starting_position.x - patrol_distance:
		patrol_direction = 1

func return_po():
	velocity.x = patrol_direction * patrol_speed
	if global_position.x >= starting_position.x + patrol_distance:
		patrol_direction = -1
	elif global_position.x <= starting_position.x - patrol_distance:
		patrol_direction = 1
	if  global_position == starting_position:
		change_state(State.PATROL)
	


func Death():
	if Body_health == 0 or Head_health == 0:
		queue_free()
		

func gravity(delta):
		# Add the gravity if not on the floor
	if not is_on_floor():
		velocity.y += gravity_force * delta
		
func Knockback(player_position):
	var direction = sign(global_position.x - player_position.x)
	velocity.x = direction * knockback_force
	velocity.y = knockback_upward

	is_knocked_back = true
	$Knockback.start()
	
	

func _on_body_area_entered(area: Area2D) -> void:
	if area.get_collision_layer_value(3):
		Body_health=Body_health-10
		Knockback(area.position)
		if Body_health == 0:
			change_state(State.DEATH)

func _on_head_area_entered(area: Area2D) -> void:
	if area.get_collision_layer_value(3):
		Head_health=Head_health-10
		Knockback(area.position)
		if  Head_health == 0:
			change_state(State.DEATH)

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		body.take_damage(damage, global_position)

func _on_knockback_timeout() -> void:
	is_knocked_back = false
	
func _on_detection_body_entered(body: Node2D) -> void:
	if body == player_node:
		player_detect=true
		change_state(State.CHASE)
		print("PLAYER DETECTED")

func _on_detection_body_exited(body: Node2D) -> void:
	if body == player_node:
		player_detect = false
		change_state(State.RETURN)
