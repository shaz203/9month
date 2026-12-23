extends CharacterBody2D

var speed = 600
var gravity_force = 300
var jump_force=-250

var knockback_force = 200.0
var knockback_upward = -100.0

var player_health=20

var isattacking = false;
var invincible = false
var is_knocked_back = false
var flick_finish = true

func _physics_process(delta: float) -> void:
	movement()
	gravity(delta)
	jump()
	move_and_slide()

func _process(delta: float) -> void:
	attack()
	death()
	
	
func death():
	if player_health==0:
		queue_free()
		
	if invincible == true and flick_finish == true:
		$AnimatedSprite2D.visible = false
		flick_finish = false
		$Flicker.start()
		



func movement():
		# Movement for player
	var input_dir_2D=Input.get_vector("move_left","move_right","look_up","look_down")
	if not is_knocked_back:
		velocity.x = input_dir_2D.x*speed
	if velocity.x==0 and isattacking==false:
		$AnimatedSprite2D.play("idele")

func gravity(delta):
		# Add the gravity if not on the floor
	if not is_on_floor():
		velocity.y += gravity_force * delta
		
		
func jump():
	# jump of player
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y=jump_force
		
func attack():
	if Input.is_action_just_pressed("attack_low") and Input.is_action_pressed("look_up"):
			$AnimatedSprite2D.play("attack_high")
			$high_attack/CollisionShape2D.disabled= false
			isattacking=true
	elif  Input.is_action_just_pressed("attack_low"):
		$AnimatedSprite2D.play("attack_low")
		$attack_collision/CollisionShape2D.disabled = false
		isattacking = true


func _on_animated_sprite_2d_animation_finished() -> void:
	if  $AnimatedSprite2D.animation == "attack_low":
		isattacking= false;
		$attack_collision/CollisionShape2D.disabled = true
		$high_attack/CollisionShape2D.disabled = true
		
	if  $AnimatedSprite2D.animation == "attack_high":
		$high_attack/CollisionShape2D.disabled = true
		$attack_collision/CollisionShape2D.disabled = true
		isattacking= false;
		

func take_damage(dp, enemy_position):
	if invincible:
		return
	player_health-=dp
	invincible = true
	$Invincible.start()
	$Flicker.start()
	var direction = sign(global_position.x - enemy_position.x)
	velocity.x = direction * knockback_force
	velocity.y = knockback_upward

	is_knocked_back = true
	$Knockback.start()


func _on_invincible_timeout() -> void:
	invincible = false
	$AnimatedSprite2D.visible = true
	flick_finish =true


func _on_knockback_timeout() -> void:
	is_knocked_back = false


func _on_flicker_timeout() -> void:
	$AnimatedSprite2D.visible = true
	flick_finish = true
