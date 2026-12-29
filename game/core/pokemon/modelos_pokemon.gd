class_name ModelosPokemon
extends RefCounted
## Índice dos modelos 3D de Pokémon (W3, D1/D3): lê data/pokemon/modelos.json, gerado por
## tools/pokemon/converter_modelos.js --catalogo. Cada slug do catálogo aponta para um .glb
## (Cobblemon 99e7233, CC BY-NC), o pacote onde ele vai no build ("principal" ou "g1".."g9"),
## o baseScale do Cobblemon, a altura na pose de repouso e o nome real das animações.
## disponivel() diz se o .glb já pode ser carregado: no Web os pacotes g<N> chegam depois
## (PacotesModelos) e, até lá, a criatura fica em caixa.

const CAMINHO_INDICE: String = "res://data/pokemon/modelos.json"
const PACOTE_PRINCIPAL: String = "principal"

static var _modelos: Dictionary = {}
static var _lido: bool = false
static var _existe: Dictionary = {}  ## caminho -> true (só guarda positivos)
static var _ausentes_simulados: Dictionary = {}  ## pacote -> true (testes)


static func modelos() -> Dictionary:
	if not _lido:
		_lido = true
		var texto := FileAccess.get_file_as_string(CAMINHO_INDICE)
		var dados: Variant = JSON.parse_string(texto) if texto != "" else null
		if typeof(dados) == TYPE_DICTIONARY:
			_modelos = (dados as Dictionary).get("modelos", {})
		else:
			push_warning("ModelosPokemon: índice ausente ou inválido em " + CAMINHO_INDICE)
	return _modelos


## Entrada do índice ({} quando a espécie não tem modelo).
static func dados(slug: String) -> Dictionary:
	return modelos().get(slug, {})


static func tem_modelo(slug: String) -> bool:
	return modelos().has(slug)


## res:// do .glb ("" sem modelo).
static func caminho(slug: String) -> String:
	return String(dados(slug).get("glb", ""))


static func pacote(slug: String) -> String:
	return String(dados(slug).get("pacote", ""))


## "g3" -> 3; "principal" (ou vazio) -> 0.
static func geracao_do_pacote(nome_pacote: String) -> int:
	if nome_pacote.begins_with("g"):
		return nome_pacote.substr(1).to_int()
	return 0


## true quando o .glb pode ser carregado agora: está no pck principal, num pacote já
## carregado (load_resource_pack) ou no projeto (editor/testes).
static func disponivel(slug: String) -> bool:
	var d := dados(slug)
	if d.is_empty():
		return false
	if _ausentes_simulados.has(String(d.get("pacote", ""))):
		return false
	var arq := String(d.get("glb", ""))
	if _existe.has(arq):
		return true
	if arq != "" and ResourceLoader.exists(arq):
		_existe[arq] = true
		return true
	return false


## Só para testes: finge que o pacote ainda não chegou (ausente = true) ou que chegou.
static func simular_pacote_ausente(nome_pacote: String, ausente: bool = true) -> void:
	if ausente:
		_ausentes_simulados[nome_pacote] = true
	else:
		_ausentes_simulados.erase(nome_pacote)


## Relê o índice (após trocar o arquivo) e esquece o cache de existência.
static func recarregar() -> void:
	_lido = false
	_modelos = {}
	_existe = {}
