extends GutTest
## Conjuntos temáticos dos 18 ginásios (D16, W15): toda peça de
## data/roupas/pecas.json tem geometria em AcessoriosPecas, desenha só nas
## partes do corpo listadas em PARTES (nas duas pernas/nos dois braços), usa
## só cores que existem nos dados e o conjunto inteiro de cada ginásio monta
## sobre o CorpoMurilo sem erro.

const CorpoScene := preload("res://entities/characters/corpo_murilo.tscn")
const PARTES_DO_CORPO: Array[String] = ["cabeca", "tronco", "braco", "perna"]
const MAGENTA := Color("#ff00ff")


func _montador(parte: String, esquerdo: bool) -> MontadorVoxel:
	match parte:
		"cabeca":
			return MuriloPecas.cabeca("neutro")
		"tronco":
			return MuriloPecas.tronco()
		"braco":
			return MuriloPecas.braco(esquerdo)
	return MuriloPecas.perna(esquerdo)


func _estado(m: MontadorVoxel) -> Array:
	return [m.get("_celulas"), m.get("_placas")]


func _sem_magenta(m: MontadorVoxel) -> bool:
	var celulas: Dictionary = m.get("_celulas")
	for dados: Array in celulas.values():
		if (dados[1] as Color).is_equal_approx(MAGENTA):
			return false
	for placa: Array in m.get("_placas"):
		if (placa[4] as Color).is_equal_approx(MAGENTA):
			return false
	return true


func test_as_73_pecas_tem_forma() -> void:
	var ids := GuardaRoupa.pecas().keys()
	assert_eq(ids.size(), 73, "catálogo com 73 peças")
	for id: String in ids:
		assert_true(AcessoriosPecas.tem_forma(id), "%s tem geometria" % id)


func test_cada_peca_desenha_so_nas_partes_dela() -> void:
	for id: String in GuardaRoupa.pecas():
		var partes: Array = AcessoriosPecas.PARTES.get(id, [])
		assert_false(partes.is_empty(), "%s registrada em PARTES" % id)
		for parte: String in PARTES_DO_CORPO:
			for esquerdo: bool in [true, false]:
				var base := _montador(parte, esquerdo)
				var vestido := _montador(parte, esquerdo)
				var ids: Array[String] = [id]
				AcessoriosPecas.vestir(vestido, parte, esquerdo, ids)
				var lado := "esq" if esquerdo else "dir"
				if partes.has(parte):
					assert_ne(_estado(vestido), _estado(base), "%s muda %s %s" % [id, parte, lado])
					assert_true(_sem_magenta(vestido), "%s: cor ausente nos dados" % id)
				else:
					assert_eq(_estado(vestido), _estado(base), "%s não mexe em %s" % [id, parte])


func test_conjunto_de_cada_ginasio_monta_no_corpo() -> void:
	var por_ginasio: Dictionary = {}
	for id: String in GuardaRoupa.pecas():
		var ginasio := String(GuardaRoupa.peca(id)["ginasio"])
		if not por_ginasio.has(ginasio):
			por_ginasio[ginasio] = []
		(por_ginasio[ginasio] as Array).append(id)
	assert_eq(por_ginasio.size(), 18, "18 ginásios")
	var nu := CorpoScene.instantiate() as CorpoMurilo
	add_child_autofree(nu)
	var malha_nua := (nu.get_node("Tronco") as MeshInstance3D).mesh
	for ginasio: String in por_ginasio:
		var corpo := CorpoScene.instantiate() as CorpoMurilo
		add_child(corpo)
		var aparencia := CharacterAppearance.new()
		for id: String in por_ginasio[ginasio]:
			assert_true(aparencia.guarda_roupa.vestir(id, true), id)
		corpo.aplicar_aparencia(aparencia)
		for caminho: String in CorpoMurilo.CAMINHOS:
			var malha := (corpo.get_node(caminho) as MeshInstance3D).mesh
			assert_not_null(malha, "%s: %s montado" % [ginasio, caminho])
			assert_gt(malha.get_surface_count(), 0, "%s: %s" % [ginasio, caminho])
		assert_ne(
			(corpo.get_node("Tronco") as MeshInstance3D).mesh.surface_get_arrays(0),
			malha_nua.surface_get_arrays(0),
			"%s veste" % ginasio
		)
		corpo.free()
