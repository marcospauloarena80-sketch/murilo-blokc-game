class_name Armazenamento
extends RefCounted
## Regras da equipe e do depósito em caixas (ADR-043). A tela do Laboratório só
## chama estas funções: equipe de 1 a 6, nunca vazia, sem duplicar instância,
## favorito protegido contra soltar. Cada função devolve "" quando deu certo ou
## o motivo de não ter feito nada.

const ORDEM_NUMERO: String = "numero"
const ORDEM_NOME: String = "nome"
const ORDEM_NIVEL: String = "nivel"


static func depositar(instancia: CreatureInstance) -> String:
	var i := GameState.equipe_cubelins.find(instancia)
	if i < 0:
		return "Esse Pokémon não está na equipe."
	if GameState.equipe_cubelins.size() <= 1:
		return "A equipe precisa de pelo menos um Pokémon."
	GameState.equipe_cubelins.remove_at(i)
	if not GameState.deposito_cubelins.has(instancia):
		GameState.deposito_cubelins.append(instancia)
	EventBus.team_changed.emit()
	return ""


static func retirar(instancia: CreatureInstance) -> String:
	var i := GameState.deposito_cubelins.find(instancia)
	if i < 0:
		return "Esse Pokémon não está no depósito."
	if GameState.equipe_cubelins.size() >= GameState.MAX_EQUIPE:
		return "A equipe já tem %d Pokémon." % GameState.MAX_EQUIPE
	GameState.deposito_cubelins.remove_at(i)
	if not GameState.equipe_cubelins.has(instancia):
		GameState.equipe_cubelins.append(instancia)
	EventBus.team_changed.emit()
	return ""


static func mover_para_caixa(instancia: CreatureInstance, caixa: int) -> String:
	if not GameState.deposito_cubelins.has(instancia):
		return "Só Pokémon do depósito ficam em caixas."
	if caixa < 0 or caixa >= CreatureInstance.MAX_CAIXAS:
		return "Caixa inválida."
	instancia.caixa = caixa
	return ""


static func soltar(instancia: CreatureInstance) -> String:
	if instancia.favorito:
		return "Favoritos não podem ser soltos. Tire a estrela antes."
	var i := GameState.deposito_cubelins.find(instancia)
	if i < 0:
		return "Só Pokémon do depósito podem ser soltos."
	GameState.deposito_cubelins.remove_at(i)
	return ""


## Filtro: {"texto", "tipo", "caixa" (-1 = todas), "favoritos", "evolui", "ordem"}.
static func filtrar(lista: Array[CreatureInstance], filtro: Dictionary) -> Array[CreatureInstance]:
	var texto := String(filtro.get("texto", "")).strip_edges().to_lower()
	var tipo := String(filtro.get("tipo", ""))
	var caixa := int(filtro.get("caixa", -1))
	var resultado: Array[CreatureInstance] = []
	for instancia: CreatureInstance in lista:
		if texto != "" and not _nome_bate(instancia, texto):
			continue
		if tipo != "" and not instancia.tipos().has(tipo):
			continue
		if caixa >= 0 and instancia.caixa != caixa:
			continue
		if bool(filtro.get("favoritos", false)) and not instancia.favorito:
			continue
		if bool(filtro.get("evolui", false)) and instancia.especie_def().evolucoes.is_empty():
			continue
		resultado.append(instancia)
	ordenar(resultado, String(filtro.get("ordem", ORDEM_NUMERO)))
	return resultado


static func _nome_bate(instancia: CreatureInstance, texto: String) -> bool:
	return (
		instancia.nome_exibido().to_lower().contains(texto)
		or instancia.especie_def().nome.to_lower().contains(texto)
	)


static func ordenar(lista: Array[CreatureInstance], ordem: String) -> void:
	match ordem:
		ORDEM_NOME:
			lista.sort_custom(
				func(a: CreatureInstance, b: CreatureInstance) -> bool:
					return a.nome_exibido().naturalnocasecmp_to(b.nome_exibido()) < 0
			)
		ORDEM_NIVEL:
			lista.sort_custom(
				func(a: CreatureInstance, b: CreatureInstance) -> bool: return a.nivel > b.nivel
			)
		_:
			lista.sort_custom(
				func(a: CreatureInstance, b: CreatureInstance) -> bool:
					return a.especie_def().numero_dex < b.especie_def().numero_dex
			)
