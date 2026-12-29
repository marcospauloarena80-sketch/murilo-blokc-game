extends GutTest
## ADR-058: os GLB de Marina, Rafael, Helena e André existem e têm o que o
## pipeline promete (2 materiais nearest, 1 skin com o esqueleto padrão, 5
## animações, caixa de 1 x 2 m) — lidos pelo GLTFDocument, sem instanciar.

const PASTA: String = "res://assets/models/personagens/"
## ADR-058 (treinadores) e ADR-059 (NPCs de apoio).
const NOMES: Array = [
	"marina",
	"rafael",
	"helena",
	"andre",
	"lina",
	"construtor",
	"comerciante",
	"refugio",
	"lia",
	"dora",
	"bento",
	"rock_recepcao",
	"rock_enfermeira",
	"rock_vendedor",
	## NPCS-ACABAMENTO: guardiões, treinadores de mundo e treinadores do Ginásio Pedra.
	"guardiao_pedra",
	"guardiao_brasa",
	"guardiao_gota",
	"guardiao_faisca",
	"guardiao_final",
	"treinador_tico",
	"treinador_bia",
	"rock_mineira",
	"rock_alpinista",
	"rock_lider",
]


func _estado(nome: String) -> GLTFState:
	var doc := GLTFDocument.new()
	var estado := GLTFState.new()
	assert_eq(doc.append_from_file(PASTA + nome + ".glb", estado), OK, "%s.glb abre" % nome)
	return estado


func test_arquivos_existem_com_fontes_editaveis() -> void:
	for nome: String in NOMES:
		assert_true(FileAccess.file_exists(PASTA + nome + ".glb"), nome + ".glb")
		for sufixo: String in [
			".bbmodel", "_atlas.png", "_rosto.png", "_modelo.json", "_registro.json"
		]:
			assert_true(FileAccess.file_exists(PASTA + "fontes/" + nome + sufixo), nome + sufixo)
	assert_true(FileAccess.file_exists(PASTA + "fontes/.gdignore"), "fontes fora do import")


func test_glb_tem_dois_materiais_nearest_uma_skin_e_cinco_animacoes() -> void:
	for nome: String in NOMES:
		var estado := _estado(nome)
		assert_eq(estado.get_materials().size(), 2, "%s: atlas e rosto" % nome)
		for material: Material in estado.get_materials():
			var padrao := material as BaseMaterial3D
			assert_eq(
				padrao.texture_filter, BaseMaterial3D.TEXTURE_FILTER_NEAREST, "%s: nearest" % nome
			)
			assert_not_null(padrao.albedo_texture, "%s: textura embutida" % nome)
			assert_eq(padrao.albedo_texture.get_size(), Vector2(256, 256), "%s: 256 x 256" % nome)
		assert_eq(estado.get_skins().size(), 1, "%s: uma skin" % nome)
		assert_eq(estado.get_meshes().size(), 1, "%s: uma malha" % nome)
		var nomes_anim: Array = []
		for anim: GLTFAnimation in estado.get_animations():
			nomes_anim.append(anim.original_name)
		for esperado: String in ["idle", "walk", "greet", "confident", "surprised"]:
			assert_true(nomes_anim.has(esperado), "%s: %s" % [nome, esperado])


func test_glb_tem_os_ossos_do_esqueleto_padrao() -> void:
	for nome: String in NOMES:
		var estado := _estado(nome)
		var nomes: Array = []
		for no: GLTFNode in estado.get_nodes():
			nomes.append(no.original_name)
		for osso: String in [
			"raiz", "corpo", "cabeca", "braco_dir", "braco_esq", "perna_dir", "perna_esq"
		]:
			assert_true(nomes.has(osso), "%s: nó %s" % [nome, osso])
