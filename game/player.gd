extends CharacterBody3D

const SPEED := 7.0
const JUMP_VELOCITY := 4.5
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

func _ready() -> void:
    var shape := CollisionShape3D.new()
    var capsule := CapsuleShape3D.new()
    capsule.height = 2.0
    shape.shape = capsule
    add_child(shape)

    var visual := MeshInstance3D.new()
    var mesh := CapsuleMesh.new()
    mesh.height = 2.0
    visual.mesh = mesh
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.95, 0.72, 0.25)
    visual.material_override = material
    add_child(visual)

func _physics_process(delta: float) -> void:
    if not is_on_floor():
        velocity.y -= gravity * delta

    var input := Vector2(
        Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
        Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
    )
    var direction := Vector3(input.x, 0, input.y).normalized()
    velocity.x = direction.x * SPEED
    velocity.z = direction.z * SPEED

    if Input.is_action_just_pressed("jump") and is_on_floor():
        velocity.y = JUMP_VELOCITY
    move_and_slide()
