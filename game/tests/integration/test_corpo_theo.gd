extends GutTest
## ADR-057: o CorpoTheo usa os mesmos nós, pivôs e materiais do CorpoMurilo,
## mais a lente dos óculos, e cabe em 1 bloco de largura por 2,1 de altura.

const CorpoScene := preload("res://entities/characters/corpo_theo.tscn")
const CAMINHOS: Array[String] = [
	"Cabeca",
	"Tronco",
	"OmbroEsquerdo/BracoEsquerdo",
	"OmbroDireito/BracoDireito",
	"QuadrilEsquerdo/PernaEsquerda",
	"QuadrilDireito/PernaDireita",
]


func _corpo() -> CorpoTheo:
	var corpo := CorpoScene.instantiate() as CorpoTheo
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


func test_corpo_e_um_corpo_murilo_com_as_seis_malhas_e_os_pivos() -> void:
	var corpo := _corpo()

	assert_is(corpo, CorpoMurilo, "herda a montagem do Murilo")
	for caminho in CAMINHOS:
		var malha := corpo.get_node_or_null(caminho) as MeshInstance3D
		assert_not_null(malha, caminho)
		assert_gt(malha.mesh.get_surface_count(), 0, caminho)
	assert_eq((corpo.get_node("OmbroEsquerdo") as Node3D).position, Vector3(-0.37, 0.45, 0.0))
	assert_eq((corpo.get_node("QuadrilDireito") as Node3D).position, Vector3(0.14, -0.15, 0.0))


func test_corpo_cabe_no_bloco_com_os_pes_na_base() -> void:
	var corpo := _corpo()

	var caixa := _caixa_do_corpo(corpo)

	assert_almost_eq(caixa.position.y, -0.95, 0.001)
	assert_lte(caixa.end.y, 1.16, "tufos e óculos abaixo de 1,15")
	assert_gte(caixa.position.x, -0.501)
	assert_lte(caixa.end.x, 0.501)
	assert_gte(caixa.position.z, -0.501)
	assert_lte(caixa.end.z, 0.501)


func test_aparencia_tinge_pele_cabelo_camiseta_e_bermuda() -> void:
	var corpo := CorpoScene.instantiate() as CorpoTheo
	var aparencia := CharacterAppearance.new()
	aparencia.cor_pele = Color(0.1, 0.2, 0.3)
	aparencia.cor_cabelo = Color(0.4, 0.3, 0.2)
	aparencia.cor_camisa = Color(0.7, 0.7, 0.7)
	aparencia.cor_calca = Color(0.4, 0.3, 0.1)
	corpo.aplicar_aparencia(aparencia)
	add_child_autofree(corpo)

	assert_eq(corpo.mat_pele.albedo_color, Color(0.1, 0.2, 0.3))
	assert_eq(corpo.mat_cabelo.albedo_color, Color(0.4, 0.3, 0.2))
	assert_eq(corpo.mat_camisa.albedo_color, Color(0.7, 0.7, 0.7))
	assert_eq(corpo.mat_calca.albedo_color, Color(0.4, 0.3, 0.1))


func test_lente_e_um_material_proprio_e_a_cabeca_usa_ele() -> void:
	var corpo := _corpo()

	var materiais := corpo.materiais()
	assert_true(materiais.has("lente"))
	var lente := materiais["lente"] as StandardMaterial3D
	assert_lt(lente.roughness, 0.3, "vidro liso")
	var cabeca := corpo.get_node("Cabeca") as MeshInstance3D
	var achou := false
	for s in cabeca.mesh.get_surface_count():
		if cabeca.mesh.surface_get_material(s) == lente:
			achou = true
	assert_true(achou, "a cabeça tem a superfície das lentes")


func test_definir_faixa_so_guarda_a_cor_e_expressao_remonta_a_cabeca() -> void:
	var corpo := _corpo()
	var nos_antes := corpo.find_children("*", "", true, false).size()
	var cabeca := corpo.get_node("Cabeca") as MeshInstance3D
	var malha_antes: Mesh = cabeca.mesh

	corpo.definir_faixa(Color.RED)
	corpo.definir_expressao("feliz")

	assert_eq(corpo.cor_faixa, Color.RED)
	assert_eq(corpo.find_children("*", "", true, false).size(), nos_antes, "faixa não cria nó")
	assert_ne(cabeca.mesh, malha_antes)
