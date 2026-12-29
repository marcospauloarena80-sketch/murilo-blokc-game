class_name Insignias
extends RefCounted
## Insígnias dos 18 ginásios e medalhas de progresso (10.7/10.8, D18/D19).
## Pura: não lê o GameState; quem chama passa a lista de insígnias
## (GameState.insignias_conquistadas) ou os contadores (GameState.medalhas).
## Dados em data/campanha/insignias.json; ícones 32 x 32 na folha gerada por
## tools/gerar_insignias.gd, na ordem do campo "indice".

const ARQUIVO: String = "res://data/campanha/insignias.json"
const FOLHA: String = "res://assets/textures/insignias.png"
const LADO: int = 32
const COLUNAS: int = 6
const PREFIXO_GINASIO: String = "ginasio_"  ## o mesmo de Campanha.PREFIXO_GINASIO

## Contadores das medalhas (chaves de GameState.medalhas). A de captura por
## tipo usa "capturas_<tipo>".
const CAPTURAS: String = "capturas"
const SELVAGENS: String = "selvagens_vencidos"
const EVOLUCOES: String = "evolucoes"
const NIVEIS: Array[String] = ["", "Bronze", "Prata", "Ouro"]
## Medalhas gerais: id, nome, contador e limiares de bronze/prata/ouro.
const MEDALHAS_GERAIS: Array[Dictionary] = [
	{
		"id": "colecionador",
		"nome": "Colecionador",
		"contador": CAPTURAS,
		"limiares": [10, 50, 200],
		"texto": "Pokémon capturados"
	},
	{
		"id": "desafiante",
		"nome": "Desafiante",
		"contador": SELVAGENS,
		"limiares": [10, 50, 200],
		"texto": "Pokémon selvagens vencidos"
	},
	{
		"id": "cientista",
		"nome": "Cientista",
		"contador": EVOLUCOES,
		"limiares": [3, 15, 50],
		"texto": "Evoluções"
	},
]
const LIMIARES_POR_TIPO: Array[int] = [5, 20, 50]

static var _dados: Dictionary = {}
static var _folha: Texture2D
static var _texturas: Dictionary = {}


static func dados() -> Dictionary:
	if _dados.is_empty():
		var lido: Variant = JSON.parse_string(FileAccess.get_file_as_string(ARQUIVO))
		if lido is Dictionary:
			_dados = lido
		else:
			push_error("Insígnias ausentes ou inválidas: %s" % ARQUIVO)
	return _dados


## Os 18 tipos na ordem do estojo (campo "indice").
static func tipos() -> Array[String]:
	var lista: Array[String] = []
	lista.resize(dados().size())
	for tipo: String in dados():
		lista[int(dados()[tipo]["indice"])] = tipo
	return lista


static func insignia(tipo: String) -> Dictionary:
	return dados().get(tipo, {})


static func nome(tipo: String) -> String:
	return String(insignia(tipo).get("nome", ""))


static func lema(tipo: String) -> String:
	return String(insignia(tipo).get("lema", ""))


static func cor(tipo: String) -> Color:
	return Color(String(insignia(tipo).get("cor", "#ffffff")))


## Tipo do ginásio de uma arena ("ginasio_rock" -> "rock"); "" se não é ginásio.
static func tipo_da_arena(arena_id: String) -> String:
	if not arena_id.begins_with(PREFIXO_GINASIO):
		return ""
	var tipo := arena_id.trim_prefix(PREFIXO_GINASIO)
	return tipo if dados().has(tipo) else ""


## Tipos das insígnias conquistadas, na ordem do estojo.
static func conquistadas(insignias_do_jogador: Array[String]) -> Array[String]:
	var lista: Array[String] = []
	for tipo: String in tipos():
		if insignias_do_jogador.has(PREFIXO_GINASIO + tipo):
			lista.append(tipo)
	return lista


static func regiao(tipo: String) -> Rect2:
	var i := int(insignia(tipo).get("indice", 0))
	return Rect2(i % COLUNAS * LADO, i / COLUNAS * LADO, LADO, LADO)


static func textura(tipo: String) -> AtlasTexture:
	if _texturas.has(tipo):
		return _texturas[tipo]
	if _folha == null:
		_folha = load(FOLHA)
	var tex := AtlasTexture.new()
	tex.atlas = _folha
	tex.region = regiao(tipo)
	_texturas[tipo] = tex
	return tex


## --- Medalhas de progresso ---------------------------------------------------


static func registrar(contadores: Dictionary, chave: String, quantidade: int = 1) -> void:
	contadores[chave] = int(contadores.get(chave, 0)) + quantidade


## Uma captura conta no total e em cada tipo da espécie.
static func registrar_captura(contadores: Dictionary, tipos_da_especie: Array[String]) -> void:
	registrar(contadores, CAPTURAS)
	for tipo: String in tipos_da_especie:
		registrar(contadores, "capturas_" + tipo)


## 0 = nenhuma, 1 = bronze, 2 = prata, 3 = ouro.
static func nivel(valor: int, limiares: Array) -> int:
	var n := 0
	for limiar: Variant in limiares:
		if valor >= int(limiar):
			n += 1
	return n


## Todas as medalhas com o estado atual: gerais e uma de captura por tipo.
## Cada uma: id, nome, texto, valor, nivel (0..3) e proximo (limiar seguinte,
## 0 quando já é ouro).
static func medalhas(contadores: Dictionary) -> Array[Dictionary]:
	var lista: Array[Dictionary] = []
	for m: Dictionary in MEDALHAS_GERAIS:
		lista.append(
			_estado(m["id"], m["nome"], m["texto"], contadores.get(m["contador"], 0), m["limiares"])
		)
	for tipo: String in tipos():
		var nome_tipo := TabelaTipos.nome(tipo)
		lista.append(
			_estado(
				"tipo_" + tipo,
				"Especialista %s" % nome_tipo,
				"Capturas do tipo %s" % nome_tipo,
				contadores.get("capturas_" + tipo, 0),
				LIMIARES_POR_TIPO
			)
		)
	return lista


static func _estado(
	id: String, nome_m: String, texto: String, valor: Variant, limiares: Array
) -> Dictionary:
	var v := int(valor)
	var n := nivel(v, limiares)
	return {
		"id": id,
		"nome": nome_m,
		"texto": texto,
		"valor": v,
		"nivel": n,
		"proximo": int(limiares[n]) if n < limiares.size() else 0,
	}
