extends Node3D

const PlayerScene = preload("res://player.gd")
var local_player: CharacterBody3D
var remote_players: Dictionary = {}
var network := WebSocketPeer.new()
var player_id := ""
var server_url := "wss://YOUR-RENDER-SERVICE.onrender.com/ws"
var connected := false
var send_timer := 0.0

func _ready() -> void:
    _create_world()
    local_player = PlayerScene.new() as CharacterBody3D
    local_player.name = "LocalPlayer"
    add_child(local_player)
    _create_camera()
    _connect_server()

func _process(delta: float) -> void:
    network.poll()
    if network.get_ready_state() == WebSocketPeer.STATE_OPEN:
        if not connected:
            connected = true
        while network.get_available_packet_count() > 0:
            _handle_message(network.get_packet().get_string_from_utf8())
        send_timer += delta
        if send_timer >= 0.05:
            send_timer = 0.0
            var p := local_player.global_position
            network.send_text(JSON.stringify({"type":"move","x":p.x,"y":p.y,"z":p.z}))
    elif network.get_ready_state() == WebSocketPeer.STATE_CLOSED:
        connected = false

func _create_camera() -> void:
    var camera := Camera3D.new()
    camera.position = Vector3(0, 7, 10)
    camera.rotation_degrees = Vector3(-30, 0, 0)
    camera.current = true
    local_player.add_child(camera)

func _connect_server() -> void:
    if server_url.contains("YOUR-RENDER-SERVICE"):
        print("Deploy the server and set server_url in world.gd.")
        return
    var error := network.connect_to_url(server_url)
    if error != OK:
        push_warning("Could not connect to multiplayer server: %s" % error)

func _handle_message(raw: String) -> void:
    var data = JSON.parse_string(raw)
    if typeof(data) != TYPE_DICTIONARY:
        return
    match data.get("type", ""):
        "welcome":
            player_id = data.get("id", "")
            for p in data.get("players", []):
                if p.id != player_id:
                    _add_remote(p)
        "player_joined", "player_moved":
            var p = data.get("player", {})
            if p.get("id", "") != player_id:
                _add_remote(p)
        "player_left":
            var id = data.get("id", "")
            if remote_players.has(id):
                remote_players[id].queue_free()
                remote_players.erase(id)

func _add_remote(data: Dictionary) -> void:
    var id: String = data.get("id", "")
    if id == "":
        return
    if not remote_players.has(id):
        var body := MeshInstance3D.new()
        body.mesh = CapsuleMesh.new()
        var material := StandardMaterial3D.new()
        material.albedo_color = Color(0.2, 0.65, 1.0)
        body.material_override = material
        add_child(body)
        remote_players[id] = body
    remote_players[id].position = Vector3(data.get("x", 0.0), data.get("y", 0.0) + 1.0, data.get("z", 0.0))

func _create_world() -> void:
    var ground_body := StaticBody3D.new()
    var ground_shape := CollisionShape3D.new()
    var box := BoxShape3D.new()
    box.size = Vector3(200, 1, 200)
    ground_shape.shape = box
    ground_shape.position.y = -0.5
    ground_body.add_child(ground_shape)
    add_child(ground_body)

    var ground := MeshInstance3D.new()
    var plane := PlaneMesh.new()
    plane.size = Vector2(200, 200)
    ground.mesh = plane
    var ground_material := StandardMaterial3D.new()
    ground_material.albedo_color = Color(0.22, 0.48, 0.25)
    ground.material_override = ground_material
    ground.position.y = 0.01
    add_child(ground)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-55, -30, 0)
    add_child(sun)
