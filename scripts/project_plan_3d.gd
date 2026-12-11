extends Node3D

var project_title := "Projet"
var project_kind := "building"

func configure(title: String, kind: String) -> void:
	project_title = title
	project_kind = kind
	_build_scene()

func _ready() -> void:
	_build_scene()

func _material(color: Color, roughness: float = 0.82) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	return material

func _box(parent: Node3D, label: String, position: Vector3, dimensions: Vector3, material: Material) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	var instance := MeshInstance3D.new()
	instance.name = label
	instance.mesh = mesh
	instance.material_override = material
	instance.position = position
	parent.add_child(instance)
	return instance

func _build_scene() -> void:
	for child in get_children():
		child.queue_free()
	var ground_mat := _material(Color("#AEB8AA"))
	var concrete := _material(Color("#D7D5CC"))
	var wall := _material(Color("#E7E1D4"))
	var glass := _material(Color("#6D9EAD"), 0.28)
	var dark := _material(Color("#515A60"))
	var green := _material(Color("#68856A"))
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_energy = 1.25
	add_child(sun)
	var environment := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#DCE4E8")
	env.ambient_light_energy = 0.7
	environment.environment = env
	add_child(environment)
	var camera := Camera3D.new()
	camera.position = Vector3(26, 23, 30)
	camera.look_at(Vector3(0, 1, 0), Vector3.UP)
	camera.current = true
	camera.fov = 42
	add_child(camera)
	if project_kind == "road":
		_build_road(ground_mat, concrete, dark, green)
	else:
		_build_building(concrete, wall, glass, dark, green)
	var title := Label3D.new()
	title.text = project_title
	title.font_size = 32
	title.pixel_size = 0.004
	title.position = Vector3(-8, 5.2, -8)
	add_child(title)

func _build_building(concrete: Material, wall: Material, glass: Material, dark: Material, green: Material) -> void:
	_box(self, "Terrain", Vector3(0, -0.5, 0), Vector3(27, 0.5, 21), green)
	_box(self, "Dalle RDC", Vector3(0, 0.05, 0), Vector3(22, 0.18, 16), concrete)
	# Cutaway shell: the missing roof makes the interior rooms and circulation visible.
	_box(self, "Mur Nord", Vector3(0, 1.65, -8), Vector3(22, 3.2, 0.22), wall)
	_box(self, "Mur Ouest", Vector3(-11, 1.65, 0), Vector3(0.22, 3.2, 16), wall)
	_box(self, "Mur Est", Vector3(11, 1.65, 0), Vector3(0.22, 3.2, 16), wall)
	_box(self, "Mur Sud gauche", Vector3(-6.5, 1.65, 8), Vector3(9, 3.2, 0.22), wall)
	_box(self, "Mur Sud droite", Vector3(7, 1.65, 8), Vector3(8, 3.2, 0.22), wall)
	for x in [-3.7, 3.7]:
		_box(self, "Cloison transversale", Vector3(x, 1.15, 0), Vector3(0.14, 2.2, 15.8), wall)
	_box(self, "Cloison centrale", Vector3(0, 1.1, 0), Vector3(21.8, 2.1, 0.14), wall)
	for x in [-7.5, -0.5, 6.5]:
		_box(self, "Baie vitrée", Vector3(x, 1.65, -8.12), Vector3(2.5, 1.7, 0.08), glass)
	for x in [-7.5, 0, 7.5]:
		_box(self, "Mobilier intégré", Vector3(x, 0.62, -3.8), Vector3(2.3, 0.65, 0.9), dark)
		_box(self, "Comptoir", Vector3(x, 0.5, 4.0), Vector3(2.0, 0.7, 0.7), dark)
	for x in [-9.5, 9.5]:
		_box(self, "Arbre", Vector3(x, 1.0, -9.2), Vector3(1.3, 2.0, 1.3), green)

func _build_road(ground_mat: Material, concrete: Material, asphalt: Material, green: Material) -> void:
	_box(self, "Emprise", Vector3(0, -0.5, 0), Vector3(40, 0.5, 18), ground_mat)
	_box(self, "Chaussée", Vector3(0, -0.15, 0), Vector3(38, 0.18, 8), asphalt)
	_box(self, "Trottoir Nord", Vector3(0, 0.0, -5), Vector3(38, 0.25, 2), concrete)
	_box(self, "Trottoir Sud", Vector3(0, 0.0, 5), Vector3(38, 0.25, 2), concrete)
	for x in range(-17, 19, 4):
		_box(self, "Marquage axial", Vector3(x, -0.045, 0), Vector3(2, 0.025, 0.12), _material(Color("#F5E8A8")))
	for x in [-14, -5, 5, 14]:
		_box(self, "Arbre alignement", Vector3(x, 1.0, -7), Vector3(1.2, 2.0, 1.2), green)
		_box(self, "Arbre alignement", Vector3(x, 1.0, 7), Vector3(1.2, 2.0, 1.2), green)
