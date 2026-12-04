extends Node3D

var player: CharacterBody3D
var camera_pivot: Node3D
var move_dir := Vector2.ZERO
var speed := 4.5
var yaw := 0.0

func _ready():
    _make_environment()
    _make_world()
    _make_player()
    _make_ui()

func _make_environment():
    var world_env = WorldEnvironment.new()
    var env = Environment.new()
    env.background_mode = Environment.BG_SKY
    env.sky = Sky.new()
    env.sky.sky_material = ProceduralSkyMaterial.new()
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.75, 0.82, 0.95)
    env.ambient_light_energy = 0.8
    env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    world_env.environment = env
    add_child(world_env)

    var sun = DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -30, 0)
    sun.light_energy = 1.2
    sun.shadow_enabled = true
    add_child(sun)

func _mat(color: Color, roughness := 1.0) -> StandardMaterial3D:
    var m = StandardMaterial3D.new()
    m.albedo_color = color
    m.roughness = roughness
    return m

func _box(parent: Node3D, pos: Vector3, size: Vector3, color: Color):
    var mesh = MeshInstance3D.new()
    var shape = BoxMesh.new()
    shape.size = size
    mesh.mesh = shape
    mesh.position = pos
    mesh.material_override = _mat(color)
    parent.add_child(mesh)
    var body = StaticBody3D.new()
    body.position = pos
    var collision = CollisionShape3D.new()
    var box = BoxShape3D.new()
    box.size = size
    collision.shape = box
    body.add_child(collision)
    parent.add_child(body)
    return mesh

func _cylinder(parent: Node3D, pos: Vector3, radius: float, height: float, color: Color):
    var mesh = MeshInstance3D.new()
    var shape = CylinderMesh.new()
    shape.top_radius = radius
    shape.bottom_radius = radius
    shape.height = height
    mesh.mesh = shape
    mesh.position = pos
    mesh.material_override = _mat(color)
    parent.add_child(mesh)
    return mesh

func _make_tree(pos: Vector3):
    _cylinder(self, pos + Vector3(0, 1, 0), 0.18, 2.0, Color("#8b5a3c"))
    var crown = MeshInstance3D.new()
    var sphere = SphereMesh.new()
    sphere.radius = 1.0
    sphere.height = 2.0
    crown.mesh = sphere
    crown.position = pos + Vector3(0, 2.5, 0)
    crown.material_override = _mat(Color("#79bd82"))
    add_child(crown)

func _make_house(pos: Vector3, wall_color: Color):
    _box(self, pos + Vector3(0, 1.2, 0), Vector3(5, 2.4, 4), wall_color)
    var roof = _box(self, pos + Vector3(0, 2.8, 0), Vector3(5.6, 0.35, 4.6), Color("#b96f62"))
    roof.rotation_degrees.z = 0
    _box(self, pos + Vector3(0, 0.7, 2.03), Vector3(0.9, 1.4, 0.08), Color("#76513b"))
    _box(self, pos + Vector3(-1.5, 1.5, 2.04), Vector3(0.85, 0.75, 0.08), Color("#a9dce8"))
    _box(self, pos + Vector3(1.5, 1.5, 2.04), Vector3(0.85, 0.75, 0.08), Color("#a9dce8"))

func _make_world():
    # Grass island and sandy beach
    _box(self, Vector3(0, -0.35, 0), Vector3(70, 0.7, 70), Color("#91c982"))
    _box(self, Vector3(0, -0.22, -32), Vector3(70, 0.35, 8), Color("#f2d79b"))
    _box(self, Vector3(0, -0.45, -40), Vector3(70, 0.25, 10), Color("#55b9d5"))

    # Main path and small plaza
    _box(self, Vector3(0, 0.02, 3), Vector3(9, 0.12, 48), Color("#d7c6a6"))
    _box(self, Vector3(0, 0.04, 3), Vector3(11, 0.1, 8), Color("#e6d8bd"))

    # Houses
    _make_house(Vector3(-12, 0, 8), Color("#ffe0b8"))
    _make_house(Vector3(12, 0, 9), Color("#c7e6f2"))
    _make_house(Vector3(-12, 0, -8), Color("#e9c9e6"))

    # Park
    _box(self, Vector3(22, 0.03, -8), Vector3(18, 0.12, 18), Color("#a8d895"))
    for p in [Vector3(16,0,-14), Vector3(25,0,-14), Vector3(16,0,-3), Vector3(27,0,-4), Vector3(22,0,-10)]:
        _make_tree(p)
    _box(self, Vector3(22, 0.45, -8), Vector3(3, 0.8, 0.5), Color("#b98a5c"))
    _box(self, Vector3(22, 0.45, -8), Vector3(0.5, 0.8, 2), Color("#b98a5c"))

    # Beach palms
    for p in [Vector3(-25,0,-29), Vector3(-10,0,-29), Vector3(15,0,-29), Vector3(28,0,-30)]:
        _make_tree(p)

    # Decorative flower beds
    for i in range(12):
        var x = -5.0 + float(i) * 0.9
        _cylinder(self, Vector3(x, 0.18, 13), 0.16, 0.25, [Color("#ff9eb5"), Color("#fff0a6"), Color("#b7a6ff")][i % 3])

    # Simple sign
    _box(self, Vector3(0, 1.5, 20), Vector3(5, 2.4, 0.25), Color("#f4c5d5"))

func _make_player():
    player = CharacterBody3D.new()
    player.name = "Player"
    player.position = Vector3(0, 1.2, 12)
    add_child(player)

    var capsule = CapsuleMesh.new()
    capsule.radius = 0.42
    capsule.height = 1.8
    var body_mesh = MeshInstance3D.new()
    body_mesh.mesh = capsule
    body_mesh.position.y = 0.9
    body_mesh.material_override = _mat(Color("#f3b8a2"))
    player.add_child(body_mesh)

    var head = MeshInstance3D.new()
    var head_mesh = SphereMesh.new()
    head_mesh.radius = 0.38
    head_mesh.height = 0.76
    head.mesh = head_mesh
    head.position = Vector3(0, 1.95, 0)
    head.material_override = _mat(Color("#ffd6bd"))
    player.add_child(head)

    var hair = MeshInstance3D.new()
    var hair_mesh = SphereMesh.new()
    hair_mesh.radius = 0.4
    hair_mesh.height = 0.45
    hair.mesh = hair_mesh
    hair.position = Vector3(0, 2.18, -0.04)
    hair.material_override = _mat(Color("#684b43"))
    player.add_child(hair)

    var collider = CollisionShape3D.new()
    var cap_shape = CapsuleShape3D.new()
    cap_shape.radius = 0.42
    cap_shape.height = 1.8
    collider.shape = cap_shape
    collider.position.y = 0.9
    player.add_child(collider)

    camera_pivot = Node3D.new()
    camera_pivot.position = Vector3(0, 2.0, 0)
    player.add_child(camera_pivot)
    var cam = Camera3D.new()
    cam.position = Vector3(0, 3.2, 7.5)
    cam.rotation_degrees.x = -18
    cam.current = true
    camera_pivot.add_child(cam)

func _make_ui():
    var layer = CanvasLayer.new()
    add_child(layer)
    var panel = HBoxContainer.new()
    panel.anchor_left = 0.02
    panel.anchor_top = 0.72
    panel.anchor_right = 0.38
    panel.anchor_bottom = 0.96
    panel.add_theme_constant_override("separation", 8)
    layer.add_child(panel)

    _add_move_button(panel, "◀", Vector2(-1, 0))
    var vertical = VBoxContainer.new()
    panel.add_child(vertical)
    _add_move_button(vertical, "▲", Vector2(0, -1))
    _add_move_button(vertical, "▼", Vector2(0, 1))
    _add_move_button(panel, "▶", Vector2(1, 0))

    var hint = Label.new()
    hint.text = "DREAM LIFE  •  Explore your town"
    hint.position = Vector2(20, 18)
    hint.add_theme_font_size_override("font_size", 22)
    hint.add_theme_color_override("font_color", Color("#ffffff"))
    layer.add_child(hint)

func _add_move_button(parent: Control, caption: String, direction: Vector2):
    var b = Button.new()
    b.text = caption
    b.custom_minimum_size = Vector2(64, 58)
    b.add_theme_font_size_override("font_size", 24)
    b.button_down.connect(func(): move_dir += direction)
    b.button_up.connect(func(): move_dir -= direction)
    parent.add_child(b)

func _physics_process(delta):
    if not is_instance_valid(player):
        return
    var input_dir = move_dir
    if Input.is_action_pressed("ui_left"): input_dir.x -= 1
    if Input.is_action_pressed("ui_right"): input_dir.x += 1
    if Input.is_action_pressed("ui_up"): input_dir.y -= 1
    if Input.is_action_pressed("ui_down"): input_dir.y += 1

    var forward = Vector3(input_dir.x, 0, input_dir.y)
    if forward.length() > 1:
        forward = forward.normalized()
    player.velocity.x = forward.x * speed
    player.velocity.z = forward.z * speed
    if not player.is_on_floor():
        player.velocity.y -= 18.0 * delta
    else:
        player.velocity.y = 0
    if forward.length() > 0.1:
        player.rotation.y = atan2(forward.x, forward.z)
    player.move_and_slide()
