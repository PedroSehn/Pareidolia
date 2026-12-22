class_name ColliderMaterial
## Descobre o material visível de um colisor atingido por um raio.


## Material do objeto, ou null. Em malhas com vários materiais, vale o primeiro.
static func find(collider: Object) -> Material:
	# CSG com colisão: o próprio nó é o colisor e guarda o material.
	if collider is CSGShape3D:
		var csg_material: Variant = collider.get("material")
		if csg_material is Material:
			return csg_material
		return (collider as CSGShape3D).material_override
	# Corpo físico: procura a primeira malha filha.
	if collider is Node:
		for child: Node in (collider as Node).get_children():
			if child is MeshInstance3D:
				var mesh_instance := child as MeshInstance3D
				if mesh_instance.material_override:
					return mesh_instance.material_override
				return mesh_instance.get_active_material(0)
	return null
