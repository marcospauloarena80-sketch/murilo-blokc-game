extends GutTest
## ADR-056: o montador de voxels do avatar só emite faces expostas, agrupa por
## material, grava oclusão nos cantos e usa a ordem de vértices do Godot.


func _um_material() -> Dictionary:
	return {"a": StandardMaterial3D.new(), "b": StandardMaterial3D.new()}


func _normal_geometrica(malha: ArrayMesh, superficie: int, triangulo: int) -> Vector3:
	var arrays: Array = malha.surface_get_arrays(superficie)
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var a: Vector3 = vertices[indices[triangulo * 3]]
	var b: Vector3 = vertices[indices[triangulo * 3 + 1]]
	var c: Vector3 = vertices[indices[triangulo * 3 + 2]]
	return (b - a).cross(c - a).normalized()


func test_uma_celula_tem_seis_faces_e_duas_coladas_dez() -> void:
	var m := MontadorVoxel.new()
	m.encher(Vector3i.ZERO, Vector3i.ONE, "a", Color.WHITE)
	assert_eq(m.contar_faces_expostas(), 6)

	m.encher(Vector3i(1, 0, 0), Vector3i.ONE, "a", Color.WHITE)
	assert_eq(m.contar_faces_expostas(), 10)

	var malha := m.construir(_um_material())
	assert_eq(malha.get_surface_count(), 1)
	assert_eq(malha.surface_get_array_len(0), 40, "4 vértices por face")
	assert_eq(malha.surface_get_array_index_len(0), 60, "6 índices por face")


func test_uma_superficie_por_material_com_o_material_pedido() -> void:
	var m := MontadorVoxel.new()
	var materiais := _um_material()
	m.encher(Vector3i.ZERO, Vector3i(2, 1, 1), "a", Color.RED)
	m.encher(Vector3i(0, 1, 0), Vector3i(1, 1, 1), "b", Color.BLUE)

	var malha := m.construir(materiais)

	assert_eq(malha.get_surface_count(), 2)
	var achados: Array = [malha.surface_get_material(0), malha.surface_get_material(1)]
	assert_true(achados.has(materiais["a"]))
	assert_true(achados.has(materiais["b"]))


func test_placa_acrescenta_quatro_vertices_fora_da_superficie() -> void:
	var m := MontadorVoxel.new()
	m.encher(Vector3i.ZERO, Vector3i.ONE, "a", Color.WHITE)
	m.placa(
		"a",
		Vector3(0.5, 0.5, -MontadorVoxel.FOLGA_PLACA),
		Vector3i(0, 0, -1),
		Vector2(0.5, 0.5),
		Color.BLACK
	)

	var malha := m.construir(_um_material())

	assert_eq(malha.surface_get_array_len(0), 28, "6 faces + 1 placa")
	var caixa := malha.get_aabb()
	assert_lt(caixa.position.z, 0.0, "a placa fica à frente da face -Z")


func test_oclusao_escurece_o_canto_concavo() -> void:
	## Um L: as células (0,0,0), (1,0,0) e (1,1,0). Na face de cima de (0,0,0)
	## o canto encostado em (1,1,0) fica mais escuro que o canto livre.
	var m := MontadorVoxel.new()
	m.ruido = {"a": 0.0}
	m.encher(Vector3i.ZERO, Vector3i(2, 1, 1), "a", Color.WHITE)
	m.encher(Vector3i(1, 1, 0), Vector3i.ONE, "a", Color.WHITE)

	var malha := m.construir(_um_material())
	var arrays: Array = malha.surface_get_arrays(0)
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var cores: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var escuro: float = 2.0
	var claro: float = 0.0
	for i in vertices.size():
		var v: Vector3 = vertices[i] / MontadorVoxel.U
		if not is_equal_approx(v.y, 1.0) or v.x > 1.0 + 0.001:
			continue
		if is_equal_approx(v.x, 1.0):
			escuro = minf(escuro, cores[i].r)
		elif is_equal_approx(v.x, 0.0):
			claro = maxf(claro, cores[i].r)
	assert_lt(escuro, claro, "canto côncavo %s < canto livre %s" % [escuro, claro])


func test_ordem_dos_vertices_segue_a_box_mesh_do_godot() -> void:
	var m := MontadorVoxel.new()
	m.encher(Vector3i.ZERO, Vector3i.ONE, "a", Color.WHITE)
	var malha := m.construir(_um_material())
	var caixa := BoxMesh.new()
	var arrays_caixa: Array = caixa.get_mesh_arrays()
	var vertices: PackedVector3Array = arrays_caixa[Mesh.ARRAY_VERTEX]
	var normais: PackedVector3Array = arrays_caixa[Mesh.ARRAY_NORMAL]
	var indices: PackedInt32Array = arrays_caixa[Mesh.ARRAY_INDEX]
	## Na BoxMesh, a normal geométrica do 1º triângulo aponta pro mesmo lado
	## que a normal declarada (ou pro oposto): o montador tem de seguir igual.
	var a: Vector3 = vertices[indices[0]]
	var b: Vector3 = vertices[indices[1]]
	var c: Vector3 = vertices[indices[2]]
	var sinal_caixa: float = signf((b - a).cross(c - a).dot(normais[indices[0]]))
	var arrays: Array = malha.surface_get_arrays(0)
	var normais_m: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var indices_m: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	for t in range(indices_m.size() / 3):
		var normal_m: Vector3 = normais_m[indices_m[t * 3]]
		var sinal_m: float = signf(_normal_geometrica(malha, 0, t).dot(normal_m))
		assert_eq(sinal_m, sinal_caixa, "triângulo %d" % t)


func test_limites_e_deslocamento() -> void:
	var m := MontadorVoxel.new()
	m.encher(Vector3i(-2, 0, -1), Vector3i(4, 3, 2), "a", Color.WHITE)
	assert_eq(m.limites(), AABB(Vector3(-2, 0, -1), Vector3(4, 3, 2)))

	var cabeca := MontadorVoxel.new()
	cabeca.encher(Vector3i.ZERO, Vector3i(9, 9, 9), "a", Color.WHITE)
	var malha := cabeca.construir(_um_material(), Vector3(-4.5, 0.0, -4.5))
	var caixa := malha.get_aabb()
	assert_almost_eq(caixa.position.x, -0.225, 0.001)
	assert_almost_eq(caixa.end.x, 0.225, 0.001)
	assert_almost_eq(caixa.position.z, -0.225, 0.001)
	assert_almost_eq(caixa.position.y, 0.0, 0.001)
	assert_almost_eq(caixa.end.y, 0.45, 0.001)


func test_pintar_so_muda_a_cor_e_esvaziar_remove() -> void:
	var m := MontadorVoxel.new()
	m.encher(Vector3i.ZERO, Vector3i(2, 2, 2), "a", Color.WHITE)
	m.pintar(Vector3i.ZERO, Vector3i(1, 1, 1), Color.RED)
	m.pintar(Vector3i(5, 5, 5), Vector3i.ONE, Color.RED)
	assert_eq(m.cor_de(Vector3i.ZERO), Color.RED)
	assert_eq(m.material_de(Vector3i.ZERO), "a")
	assert_false(m.tem(Vector3i(5, 5, 5)), "pintar não cria célula")

	m.esvaziar(Vector3i.ZERO, Vector3i(1, 2, 2))
	assert_false(m.tem(Vector3i.ZERO))
	assert_true(m.tem(Vector3i(1, 1, 1)))
