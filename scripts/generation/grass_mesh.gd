@tool
extends MultiMeshInstance3D


@export var reload: bool = false
@export var inp_amount: int = 1

@export var target_mesh: MeshInstance3D
@export var inp_mesh: MeshInstance3D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_reload_func(inp_amount)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if reload :
		_reload_func(inp_amount)


func _reload_func(amount: int) :
	var MM: MultiMesh = MultiMesh.new()
		
	MM.use_colors = true
	MM.use_custom_data = true
		
	MM.transform_format = MultiMesh.TRANSFORM_3D
		
	MM.instance_count = 10000
	MM.mesh = inp_mesh.mesh
	
	print(target_mesh.scale)
	
	for i: int in range(amount) :
		MM.set_instance_transform(i, 
		_create_transform(Vector3(randf_range(target_mesh.scale.x,(target_mesh.scale.x) * -1),0,randf_range(target_mesh.scale.z,(target_mesh.scale.z) * -1))))
		
	
	material_override = inp_mesh.material_override
	multimesh = MM
	
	reload = false

func _create_transform(pos: Vector3) -> Transform3D:
	var base: Basis = Basis.from_euler(Vector3(0,0,0))
	return Transform3D(base, pos)
	
