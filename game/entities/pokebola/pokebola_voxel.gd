class_name PokebolaVoxel
extends RefCounted
## Modelo 3D próprio das Poké Bolas (ADR-060): esfera de voxels (cubinhos de
## 1/20 m, 0,5 m de diâmetro) pintada por Bolas.cor_da_superficie — faixa,
## botão e padrão de cada uma das 48 bolas. Uma malha por bola, em cache.

const RAIO_VOXELS: int = 5
const LADO: float = 0.05

static var _malhas: Dictionary = {}


static func criar(bola_id: String) -> MeshInstance3D:
	var no := MeshInstance3D.new()
	no.name = "Pokebola"
	no.mesh = malha(bola_id)
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.roughness = 0.45
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	no.material_override = material
	return no


static func malha(bola_id: String) -> ArrayMesh:
	if _malhas.has(bola_id):
		return _malhas[bola_id]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var r := float(RAIO_VOXELS)
	for x in range(-RAIO_VOXELS, RAIO_VOXELS):
		for y in range(-RAIO_VOXELS, RAIO_VOXELS):
			for z in range(-RAIO_VOXELS, RAIO_VOXELS):
				var c := Vector3(x + 0.5, y + 0.5, z + 0.5)
				var d := c.length()
				if d > r or d < r - 1.6:
					continue  ## só a casca
				var cor := Bolas.cor_da_superficie(bola_id, c.normalized())
				_cubo(st, c * LADO, cor)
	st.generate_normals()
	var m := st.commit()
	_malhas[bola_id] = m
	return m


static func _cubo(st: SurfaceTool, centro: Vector3, cor: Color) -> void:
	var h := LADO / 2.0
	var faces := [
		[Vector3(1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, 1)],
		[Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(0, 1, 0)],
		[Vector3(0, 1, 0), Vector3(0, 0, 1), Vector3(1, 0, 0)],
		[Vector3(0, -1, 0), Vector3(1, 0, 0), Vector3(0, 0, 1)],
		[Vector3(0, 0, 1), Vector3(1, 0, 0), Vector3(0, 1, 0)],
		[Vector3(0, 0, -1), Vector3(0, 1, 0), Vector3(1, 0, 0)],
	]
	st.set_color(cor)
	for f: Array in faces:
		var n: Vector3 = f[0]
		var a: Vector3 = f[1]
		var b: Vector3 = f[2]
		var o := centro + n * h
		var v := [o - a * h - b * h, o + a * h - b * h, o + a * h + b * h, o - a * h + b * h]
		for i: int in [0, 2, 1, 0, 3, 2]:
			st.add_vertex(v[i])
