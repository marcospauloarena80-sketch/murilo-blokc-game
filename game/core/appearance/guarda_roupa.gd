class_name GuardaRoupa
extends RefCounted
## Guarda-roupa do Murilo (D16, W15): peças possuídas e a peça vestida em
## cada slot. Puro (não lê GameState): quem compra é LojaRoupas, quem desenha
## é AcessoriosPecas, como camadas voxel sobre o CorpoMurilo (o corpo-base não
## muda). Peças em data/roupas/pecas.json. Salvo dentro de
## CharacterAppearance.serializar() em "guarda_roupa"; save antigo sem o campo
## carrega vazio.

const CAMINHO: String = "res://data/roupas/pecas.json"
## Ordem também é a ordem em que as camadas são aplicadas sobre o corpo.
const SLOTS: Array[String] = [
	"chapeu", "oculos", "camisa", "calca", "tenis", "mochila", "acessorio"
]
const NOMES_SLOT: Dictionary = {
	"chapeu": "Chapéu",
	"oculos": "Óculos",
	"camisa": "Camisa",
	"calca": "Calça",
	"tenis": "Tênis",
	"mochila": "Mochila",
	"acessorio": "Acessório",
}

static var _pecas: Dictionary = {}

var vestido: Dictionary = {}  ## slot -> id da peça
var posse: Array[String] = []


## id -> {id, nome, slot, ginasio, preco, cores, forma, descricao}
static func pecas() -> Dictionary:
	if _pecas.is_empty():
		var dados: Variant = JSON.parse_string(FileAccess.get_file_as_string(CAMINHO))
		if dados is Dictionary:
			for bruto: Variant in (dados as Dictionary).get("pecas", []):
				var peca: Dictionary = bruto
				_pecas[String(peca["id"])] = peca
		else:
			push_error("Catálogo de roupas ausente ou inválido: %s" % CAMINHO)
	return _pecas


static func peca(id: String) -> Dictionary:
	return pecas().get(id, {})


static func existe(id: String) -> bool:
	return pecas().has(id)


func possui(id: String) -> bool:
	return posse.has(id)


## Entra no guarda-roupa (compra). false se a peça não existe ou já é sua.
func ganhar(id: String) -> bool:
	if not existe(id) or possui(id):
		return false
	posse.append(id)
	return true


## Veste no slot da peça, trocando a que estava. sem_posse: Criativo.
func vestir(id: String, sem_posse: bool = false) -> bool:
	if not existe(id) or not (sem_posse or possui(id)):
		return false
	vestido[String(peca(id)["slot"])] = id
	return true


func tirar(slot: String) -> void:
	vestido.erase(slot)


func no_slot(slot: String) -> String:
	return String(vestido.get(slot, ""))


## Peças vestidas na ordem de SLOTS (a ordem das camadas).
func vestidas() -> Array[String]:
	var lista: Array[String] = []
	for slot: String in SLOTS:
		if vestido.has(slot):
			lista.append(String(vestido[slot]))
	return lista


func serializar() -> Dictionary:
	return {"vestido": vestido.duplicate(), "posse": posse.duplicate()}


## Tolerante: ignora tipos errados, peças que não existem mais e peça vestida
## fora do próprio slot.
func carregar_serializado(dados: Variant) -> void:
	vestido = {}
	posse = []
	if not (dados is Dictionary):
		return
	var lista: Variant = (dados as Dictionary).get("posse", [])
	if lista is Array:
		for id: Variant in lista:
			if id is String and existe(id) and not posse.has(id):
				posse.append(id)
	var slots: Variant = (dados as Dictionary).get("vestido", {})
	if slots is Dictionary:
		for slot: Variant in slots:
			var id: Variant = slots[slot]
			if id is String and existe(id) and String(peca(id)["slot"]) == slot:
				vestido[slot] = id
