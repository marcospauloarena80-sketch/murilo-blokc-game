class_name LojaRoupas
extends RefCounted
## Lojas de roupas por ginásio (D16, W15): data/loja/catalogo_<tipo>.json, um
## por tipo (18). Preço em data/roupas/pecas.json; o catálogo diz quais peças,
## o mínimo de insígnias e se precisa da insígnia do próprio ginásio.
## Catálogo com "jogavel": false está definido mas sem geometria (a loja mostra
## "em produção"). As peças compradas vão para o GuardaRoupa da aparência.
##
## Qual ginásio a loja mostra (escolha simples, documentada): o ginásio
## "atual" da campanha = o próximo da sequência ainda não vencido (o último
## liberado; com todos vencidos, o último). O jogador pode trocar para
## qualquer ginásio já liberado (os anteriores). Fora da campanha: o Normal.

const PASTA: String = "res://data/loja/catalogo_%s.json"
## Abas da loja: quais slots cada uma mostra.
const SLOTS_ROUPAS: Array[String] = ["chapeu", "camisa", "calca", "tenis"]
const SLOTS_ACESSORIOS: Array[String] = ["oculos", "mochila", "acessorio"]

static var _catalogos: Dictionary = {}


static func catalogo(tipo: String) -> Dictionary:
	if not _catalogos.has(tipo):
		var caminho := PASTA % tipo
		var dados: Variant = null
		if FileAccess.file_exists(caminho):
			dados = JSON.parse_string(FileAccess.get_file_as_string(caminho))
		_catalogos[tipo] = dados if dados is Dictionary else {}
	return _catalogos[tipo]


static func ginasios_liberados() -> Array[String]:
	var campanha: Campanha = GameState.campanha
	if not campanha.ativa():
		return [CatalogoGinasios.PRIMEIRO]
	var ate := mini(campanha.ginasios_vencidos.size(), campanha.sequencia.size() - 1)
	var lista: Array[String] = []
	lista.assign(campanha.sequencia.slice(0, ate + 1))
	return lista


static func ginasio_atual() -> String:
	return ginasios_liberados()[-1]


static func jogavel(tipo: String) -> bool:
	return bool(catalogo(tipo).get("jogavel", false))


## Produtos do ginásio cujo slot está em `slots`: {peca, preco, insignias,
## requer_insignia_do_ginasio}.
static func produtos(tipo: String, slots: Array[String]) -> Array[Dictionary]:
	var lista: Array[Dictionary] = []
	for bruto: Variant in catalogo(tipo).get("produtos", []):
		var produto: Dictionary = bruto
		var peca := GuardaRoupa.peca(String(produto.get("peca", "")))
		if peca.is_empty() or not slots.has(String(peca["slot"])):
			continue
		(
			lista
			. append(
				{
					"peca": String(peca["id"]),
					"preco": int(peca["preco"]),
					"insignias": int(produto.get("insignias", 0)),
					"requer_insignia_do_ginasio":
					bool(produto.get("requer_insignia_do_ginasio", false)),
				}
			)
		)
	return lista


static func _produto(tipo: String, id: String) -> Dictionary:
	for p: Dictionary in produtos(tipo, SLOTS_ROUPAS + SLOTS_ACESSORIOS):
		if p["peca"] == id:
			return p
	return {}


## "" = pode comprar; senão, o motivo.
static func motivo_recusa(tipo: String, id: String) -> String:
	var p := _produto(tipo, id)
	var motivo := ""
	if ModoCriativo.ativo():
		motivo = "No Criativo as roupas já são livres no Guarda-roupa."
	elif p.is_empty() or not jogavel(tipo) or not AcessoriosPecas.tem_forma(id):
		motivo = "Peça em produção."
	elif not ginasios_liberados().has(tipo):
		motivo = "Loja de um ginásio ainda não liberado."
	elif GameState.aparencia_atual.guarda_roupa.possui(id):
		motivo = "Você já tem esta peça."
	elif GameState.insignias_conquistadas.size() < int(p["insignias"]):
		motivo = "Precisa de %d insígnia(s) para comprar." % int(p["insignias"])
	elif (
		bool(p["requer_insignia_do_ginasio"]) and not GameState.campanha.ginasios_vencidos.has(tipo)
	):
		motivo = "Precisa da %s." % CatalogoGinasios.nome_da_insignia(tipo)
	elif GameState.moedas < int(p["preco"]):
		motivo = "Moedas insuficientes."
	return motivo


static func comprar(tipo: String, id: String) -> String:
	var motivo := motivo_recusa(tipo, id)
	if motivo != "":
		return motivo
	GameState.moedas -= int(_produto(tipo, id)["preco"])
	GameState.aparencia_atual.guarda_roupa.ganhar(id)
	return ""
