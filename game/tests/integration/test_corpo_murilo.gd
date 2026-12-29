extends GutTest
## ADR-056: o corpo do jogador passa a ser o CorpoMurilo (voxel). Os caminhos
## que player.gd anima continuam os mesmos, a caixa cabe em 1 × 2 blocos com
## os pés na base da cápsula e a aparência do criador segue valendo.

const PlayerScene := preload("res://entities/player/player.tscn")
const CorpoScene := preload("res://entities/characters/corpo_murilo.tscn")
const CAMINHOS: Array[String] = [
	"Cabeca",
	"Tronco",
	"OmbroEsquerdo/BracoEsquerdo",
	"OmbroDireito/BracoDireito",
	"QuadrilEsquerdo/PernaEsquerda",
	"QuadrilDireito/PernaDireita",
]
const MATERIAIS: Array[String] = [
	"pele", "cabelo", "camisa", "calca", "detalhe", "borracha", "metal", "olhos"
]


func _corpo() -> CorpoMurilo:
	var corpo := CorpoScene.instantiate() as CorpoMurilo
	add_child_autofree(corpo)
	return corpo


func _caixa_do_corpo(corpo: Node3D) -> AABB:
	var caixa := AABB()
	var primeira := true
	for no: Node in corpo.find_children("*", "MeshInstance3D"):
		var malha := no as MeshInstance3D
		var local := malha.get_aabb()
		for i in 8:
			var ponto: Vector3 = corpo.to_local(malha.to_global(local.get_endpoint(i)))
			if primeira:
				caixa = AABB(ponto, Vector3.ZERO)
				primeira = false
			else:
				caixa = caixa.expand(ponto)
	return caixa


func test_player_instancia_o_corpo_murilo_nos_caminhos_antigos() -> void:
	var player := PlayerScene.instantiate() as Player
	add_child_autofree(player)  # sem ChunkManager a física fica desligada

	assert_is(player.get_node("Corpo"), CorpoMurilo)
	for caminho in CAMINHOS:
		var malha := player.get_node_or_null("Corpo/" + caminho) as MeshInstance3D
		assert_not_null(malha, caminho)
		assert_not_null(malha.mesh, caminho + " tem malha")
		assert_gt(malha.mesh.get_surface_count(), 0, caminho + " tem superfícies")


func test_pivos_ficam_onde_o_corpo_antigo_tinha() -> void:
	var corpo := _corpo()

	assert_eq((corpo.get_node("OmbroEsquerdo") as Node3D).position, Vector3(-0.37, 0.45, 0.0))
	assert_eq((corpo.get_node("OmbroDireito") as Node3D).position, Vector3(0.37, 0.45, 0.0))
	assert_eq((corpo.get_node("QuadrilEsquerdo") as Node3D).position, Vector3(-0.14, -0.15, 0.0))
	assert_eq((corpo.get_node("QuadrilDireito") as Node3D).position, Vector3(0.14, -0.15, 0.0))


func test_corpo_cabe_em_um_bloco_de_largura_e_dois_de_altura() -> void:
	var corpo := _corpo()

	var caixa := _caixa_do_corpo(corpo)

	assert_almost_eq(caixa.position.y, -0.95, 0.001, "pés na base da cápsula")
	assert_lte(caixa.end.y, 1.16, "topo do boné abaixo do pivô da câmera (1,2)")
	assert_gte(caixa.position.x, -0.501, "1 bloco de largura")
	assert_lte(caixa.end.x, 0.501)
	assert_gte(caixa.position.z, -0.501, "aba do boné dentro do bloco")
	assert_lte(caixa.end.z, 0.501, "mochila dentro do bloco")


func test_aplicar_aparencia_tinge_os_quatro_materiais_antes_e_depois() -> void:
	var corpo := CorpoScene.instantiate() as CorpoMurilo
	var aparencia := CharacterAppearance.new()
	aparencia.cor_pele = Color(0.1, 0.2, 0.3)
	aparencia.cor_cabelo = Color(0.9, 0.1, 0.1)
	corpo.aplicar_aparencia(aparencia)
	add_child_autofree(corpo)

	assert_eq(corpo.mat_pele.albedo_color, Color(0.1, 0.2, 0.3))
	assert_eq(corpo.mat_cabelo.albedo_color, Color(0.9, 0.1, 0.1))

	aparencia.cor_camisa = Color(0.4, 0.5, 0.6)
	aparencia.cor_calca = Color(0.7, 0.8, 0.9)
	corpo.aplicar_aparencia(aparencia)

	assert_eq(corpo.mat_camisa.albedo_color, Color(0.4, 0.5, 0.6))
	assert_eq(corpo.mat_calca.albedo_color, Color(0.7, 0.8, 0.9))
	var cabeca := corpo.get_node("Cabeca") as MeshInstance3D
	var achou_pele := false
	for s in cabeca.mesh.get_surface_count():
		if cabeca.mesh.surface_get_material(s) == corpo.mat_pele:
			achou_pele = true
	assert_true(achou_pele, "a cabeça usa o material da pele")


func test_materiais_sao_distintos_e_os_olhos_nao_tem_sombreamento() -> void:
	var corpo := _corpo()

	var materiais := corpo.materiais()
	var vistos: Array = []
	for nome in MATERIAIS:
		assert_true(materiais.has(nome), nome)
		assert_false(vistos.has(materiais[nome]), nome + " é um material próprio")
		vistos.append(materiais[nome])
		assert_true((materiais[nome] as StandardMaterial3D).vertex_color_use_as_albedo, nome)
	var olhos := materiais["olhos"] as StandardMaterial3D
	assert_eq(olhos.shading_mode, BaseMaterial3D.SHADING_MODE_UNSHADED)
	assert_gt((materiais["metal"] as StandardMaterial3D).metallic, 0.5)


func test_definir_expressao_remonta_a_cabeca() -> void:
	var corpo := _corpo()
	var cabeca := corpo.get_node("Cabeca") as MeshInstance3D
	var antes: Mesh = cabeca.mesh

	corpo.definir_expressao("feliz")

	assert_eq(corpo.expressao, "feliz")
	assert_ne(cabeca.mesh, antes, "cabeça nova")
	var tronco := corpo.get_node("Tronco") as MeshInstance3D
	assert_not_null(tronco.mesh)


func test_corpo_inteiro_tem_poucas_chamadas_de_desenho() -> void:
	var corpo := _corpo()

	var superficies := 0
	var vertices := 0
	for no: Node in corpo.find_children("*", "MeshInstance3D"):
		var malha := (no as MeshInstance3D).mesh as ArrayMesh
		superficies += malha.get_surface_count()
		for s in malha.get_surface_count():
			vertices += malha.surface_get_array_len(s)
	assert_lte(superficies, 24, "superfícies = chamadas de desenho")
	assert_lt(vertices, 20000, "vértices do corpo inteiro")
	assert_eq(corpo.find_children("*", "", true, false).size(), 10, "10 nós abaixo do Corpo")
