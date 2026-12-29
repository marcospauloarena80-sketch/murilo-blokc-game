class_name CorpoMurilo
extends Node3D
## Corpo voxel do Murilo, o treinador da capa (ADR-056). Seis malhas montadas
## em código a partir das grades de MuriloPecas (cabeça com boné, cabelo e
## rosto; tronco com colete, alças, cinto e mochila; braços com manga e luva;
## pernas com jeans e tênis), penduradas nos mesmos pivôs e nomes de nó que o
## corpo antigo (corpo_blocos.tscn): Cabeca, Tronco, OmbroEsquerdo/BracoEsquerdo,
## OmbroDireito/BracoDireito, QuadrilEsquerdo/PernaEsquerda e
## QuadrilDireito/PernaDireita. player.gd anima os pivôs e não precisou mudar.
##
## Materiais: pele, cabelo, camisa e calca têm albedo = cor escolhida no criador
## e a cor por vértice é só um fator de tom; detalhe, metal, borracha e olhos
## levam a cor real por vértice. Quem usa o corpo chama aplicar_aparencia(),
## antes ou depois de entrar na árvore (mesmo contrato do CorpoBlocos).
## Peças do guarda-roupa (D16, W15) entram como camadas por cima das grades
## (AcessoriosPecas); sem peças vestidas a malha é a mesma de antes.

const CAMINHOS: Dictionary = {
	"Cabeca": "cabeca",
	"Tronco": "tronco",
	"OmbroEsquerdo/BracoEsquerdo": "braco",
	"OmbroDireito/BracoDireito": "braco",
	"QuadrilEsquerdo/PernaEsquerda": "perna",
	"QuadrilDireito/PernaDireita": "perna",
}

var mat_pele: StandardMaterial3D = _material_tintado(0.85)
var mat_cabelo: StandardMaterial3D = _material_tintado(0.75)
var mat_camisa: StandardMaterial3D = _material_tintado(1.0)
var mat_calca: StandardMaterial3D = _material_tintado(0.95)
var expressao: String = "neutro"
var _vestidas: Array[String] = []

var _materiais: Dictionary = {
	"pele": mat_pele,
	"cabelo": mat_cabelo,
	"camisa": mat_camisa,
	"calca": mat_calca,
	"detalhe": _material_fixo(0.9, 0.0),
	"borracha": _material_fixo(0.5, 0.0),
	"metal": _material_fixo(0.3, 0.8),
	"olhos": _material_olhos(),
}


func _ready() -> void:
	for caminho: String in CAMINHOS:
		_montar(caminho)


func aplicar_aparencia(aparencia: CharacterAppearance) -> void:
	mat_pele.albedo_color = aparencia.cor_pele
	mat_cabelo.albedo_color = aparencia.cor_cabelo
	mat_camisa.albedo_color = aparencia.cor_camisa
	mat_calca.albedo_color = aparencia.cor_calca
	var vestidas := aparencia.guarda_roupa.vestidas()
	if vestidas != _vestidas:
		_vestidas = vestidas
		if is_inside_tree():
			for caminho: String in CAMINHOS:
				_montar(caminho)


func definir_expressao(nova: String) -> void:
	## "neutro" (sorriso pequeno da capa) ou "feliz" (sorriso aberto): só a
	## cabeça é remontada.
	expressao = nova
	if is_inside_tree():
		_montar("Cabeca")


## Nome do material -> StandardMaterial3D (pra testes e pro estúdio).
func materiais() -> Dictionary:
	return _materiais


func _montar(caminho: String) -> void:
	var no := get_node(caminho) as MeshInstance3D
	var peca: String = CAMINHOS[caminho]
	var montador: MontadorVoxel
	match peca:
		"cabeca":
			montador = MuriloPecas.cabeca(expressao)
		"tronco":
			montador = MuriloPecas.tronco()
		"braco":
			montador = MuriloPecas.braco(caminho.begins_with("OmbroEsquerdo"))
		_:
			montador = MuriloPecas.perna(caminho.begins_with("QuadrilEsquerdo"))
	if not _vestidas.is_empty():
		var esquerdo := caminho.contains("Esquerd")
		AcessoriosPecas.vestir(montador, peca, esquerdo, _vestidas)
	no.mesh = montador.construir(_materiais, MuriloPecas.DESLOCAMENTO[peca])


static func _material_tintado(aspereza: float) -> StandardMaterial3D:
	var material := _material_fixo(aspereza, 0.0)
	material.albedo_color = Color.WHITE
	return material


static func _material_fixo(aspereza: float, metalico: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	material.roughness = aspereza
	material.metallic = metalico
	return material


static func _material_olhos() -> StandardMaterial3D:
	## Sem sombreamento o rosto não some quando a cabeça fica na sombra.
	var material := _material_fixo(1.0, 0.0)
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return material
