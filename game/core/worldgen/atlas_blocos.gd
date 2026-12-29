class_name AtlasBlocos
extends RefCounted
## Texturas dos blocos (Ciclo 4, ADR-027). O PNG é gerado por código em
## tools/gerar_atlas.gd (pixel art própria, sem asset de terceiros) numa grade
## de COLUNAS x linhas de tiles LADO x LADO, na ordem de NOMES. Em tempo de
## execução vira um Texture2DArray (uma camada por tile, mipmaps por camada,
## sem vazar cor de um tile pro vizinho como num atlas comum).

const CAMINHO_PNG: String = "res://assets/textures/atlas_blocos.png"
const LADO: int = 32
const COLUNAS: int = 8
const NOMES: Array[String] = [
	"grama_topo",
	"grama_lado",
	"terra",
	"pedra",
	"tronco_lado",
	"tronco_topo",
	"folhas",
	"areia",
	"gelo",
	"ambar",
	"carvao",
	"ferrite",
	"cristal_dourado",
	"bau_lado",
	"bau_topo",
	"cama_topo",
	"cama_lado",
	"tocha",
	"tronco_raro_lado",
	"tronco_raro_topo",
	"capim",
	"flor_amarela",
	"flor_rosa",
	"flor_lumen",
	"muda",
	"cogumelo",
	"trigo_1",
	"trigo_2",
	"trigo_3",
	"terra_arada_topo",
	## Frente 8C (blocos de construção)
	"tabuas",
	"vidro",
	"porta_baixo",
	"porta_cima",
	## Missão 4 (acabamento do Ginásio Normal)
	"tijolo_pedra",
	"pedra_clara",
	"pedra_escura",
	"la_vermelha",
	"la_branca",
	"la_preta",
	"luminaria",
	"tabuas_escuras",
	"prateleira",
	"armario",
	"tela",
	## Missão 4b (exterior do Ginásio Normal, ADR-046)
	"janela_acesa",
	"cascata",
	"flor_vermelha",
	"telha_vermelha",
	"faixa_luz",
	## Missão G1 (identidade do Ginásio Normal, ADR-052)
	"trepadeira",
	"corrente",
	"placa",
	"medalhao",
	## Expansão do Ginásio Normal (mobiliário, ADR-053)
	"armario_emblema",
	"espelho",
	"pia",
	"toalha",
	"prateleira_bolas",
	"cabide",
	"maquina_cura",
	"maquina_venda",
	"cruz",
	"seta",
	## Arena monumental (ADR-055)
	"telao",
	"telao_claro",
	## Jornada dos 18 ginásios (frente MUNDO, ADR-061): temas das zonas 3-18
	"basalto",
	"magma",
	"neve_topo",
	"neve_lado",
	"grama_escura_topo",
	"grama_escura_lado",
	"lodo_toxico",
	"arenito",
	"marmore",
	"placa_metal",
	"painel_energia",
	"cristal_rosa",
	"cristal_ametista",
	"ardosia",
	"tatame",
	"nuvem",
	## Kit dos ginásios monumentais (Consolidação 2, F-004; tools/atlas_ginasios.gd)
	"la_laranja",
	"la_amarela",
	"la_verde",
	"la_lima",
	"telha_preta",
	"telha_verde",
	"faixa_brasa",
	"faixa_verde",
	"cascata_lava",
	"cascata_toxica",
	"cascata_energia",
	"vidro_estufa",
	"chama",
	"tijolo_vulcanico",
	"basalto_brasa",
	"tijolo_musgo",
	"folhas_floridas",
	"tabuas_claras",
]

static var _textura: Texture2DArray


static func indice(nome: String) -> int:
	return NOMES.find(nome)


static func textura_array() -> Texture2DArray:
	if _textura != null:
		return _textura
	var atlas: Image = (load(CAMINHO_PNG) as Texture2D).get_image()
	if atlas.is_compressed():
		atlas.decompress()
	atlas.convert(Image.FORMAT_RGBA8)
	var camadas: Array[Image] = []
	for i: int in range(NOMES.size()):
		var tile := atlas.get_region(Rect2i((i % COLUNAS) * LADO, (i / COLUNAS) * LADO, LADO, LADO))
		tile.generate_mipmaps()
		camadas.append(tile)
	_textura = Texture2DArray.new()
	_textura.create_from_images(camadas)
	return _textura
