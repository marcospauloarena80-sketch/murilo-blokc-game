class_name CatalogoGinasios
extends RefCounted
## Os 18 ginásios aprovados (D2, D7): líder, equipe e, no Normal, os
## treinadores intermediários. Dados em data/campanha/ginasios.json. Líder sem
## nome confirmado fica "" e aparece como "Líder do tipo X" (pendência).

const ARQUIVO: String = "res://data/campanha/ginasios.json"
const PRIMEIRO: String = "normal"

static var _dados: Dictionary = {}


static func dados() -> Dictionary:
	if _dados.is_empty():
		var lido: Variant = JSON.parse_string(FileAccess.get_file_as_string(ARQUIVO))
		if lido is Dictionary:
			_dados = lido
		else:
			push_error("Catálogo de ginásios ausente ou inválido: %s" % ARQUIVO)
	return _dados


static func tipos() -> Array[String]:
	var lista: Array[String] = []
	for tipo: String in dados():
		lista.append(tipo)
	return lista


static func ginasio(tipo: String) -> Dictionary:
	return dados().get(tipo, {})


static func nome_do_lider(tipo: String) -> String:
	var nome := String(ginasio(tipo).get("lider", ""))
	if nome != "":
		return nome
	return "Líder do tipo %s" % TabelaTipos.nome(tipo)


## Auditoria QA-014: o mesmo nome da insígnia no log, nas falas e nos dados
## ("Insígnia Normal", "Insígnia Pedra"), também para os ginásios sem prédio.
static func nome_da_insignia(tipo: String) -> String:
	return "Insígnia %s" % TabelaTipos.nome(tipo)


static func lider_confirmado(tipo: String) -> bool:
	return String(ginasio(tipo).get("lider", "")) != ""


static func equipe(tipo: String) -> Array[String]:
	var lista: Array[String] = []
	for especie: Variant in ginasio(tipo).get("equipe", []):
		lista.append(String(especie))
	return lista


## Treinadores "extra" (2 por ginásio sem intermediários aprovados, plano D12)
## só valem com "intermediarios_extras": true no ginásio — false os desliga.
static func intermediarios(tipo: String) -> Array[Dictionary]:
	var lista: Array[Dictionary] = []
	var extras := bool(ginasio(tipo).get("intermediarios_extras", false))
	for treinador: Variant in ginasio(tipo).get("intermediarios", []):
		if bool((treinador as Dictionary).get("extra", false)) and not extras:
			continue
		lista.append(treinador as Dictionary)
	return lista


## Itens do prêmio do líder (cada id vale 1; plano D8).
static func itens_do_lider(tipo: String) -> Array[String]:
	var lista: Array[String] = []
	for item: Variant in ginasio(tipo).get("itens", []):
		lista.append(String(item))
	return lista


static func intermediario(id: String) -> Dictionary:
	for tipo: String in dados():
		for treinador: Dictionary in intermediarios(tipo):
			if String(treinador.get("id", "")) == id:
				return treinador
	return {}


static func tipo_do_intermediario(id: String) -> String:
	for tipo: String in dados():
		for treinador: Dictionary in intermediarios(tipo):
			if String(treinador.get("id", "")) == id:
				return tipo
	return ""


## Força média da equipe (soma dos atributos-base), usada para ordenar a
## sequência do mais fácil ao mais difícil.
static func forca(tipo: String) -> float:
	var total := 0.0
	var membros := equipe(tipo)
	for especie: String in membros:
		var def := CreatureRegistry.get_creature(especie)
		if def != null:
			total += def.soma_base()
	return total / maxf(1.0, membros.size())
