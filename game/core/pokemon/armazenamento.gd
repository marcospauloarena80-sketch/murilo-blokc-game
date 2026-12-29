class_name Armazenamento
extends RefCounted
## Regras da equipe e do depósito em caixas (ADR-043). A tela do Laboratório só
## chama estas funções: equipe de 1 a 6, nunca vazia, sem duplicar instância,
## favorito e lendário protegidos contra soltar (soltar dá doces: Doces). Cada
## função devolve "" quando deu certo ou o motivo de não ter feito nada.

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


## Companheiro = o primeiro da equipe (Companheiro segue equipe_cubelins[0]).
## Da equipe: vai para a frente. Do depósito: entra na equipe na frente; com a
## equipe cheia, troca de lugar com o companheiro atual (que vai ao depósito).
static func tornar_companheiro(instancia: CreatureInstance) -> String:
	var equipe := GameState.equipe_cubelins
	if equipe.find(instancia) == 0:
		return "%s já é o seu companheiro." % instancia.nome_exibido()
	if instancia.esta_desmaiado():
		return "%s está desmaiado e precisa descansar antes." % instancia.nome_exibido()
	var i := equipe.find(instancia)
	if i > 0:
		equipe.remove_at(i)
	else:
		var j := GameState.deposito_cubelins.find(instancia)
		if j < 0:
			return "Esse Pokémon não está com você."
		GameState.deposito_cubelins.remove_at(j)
		if equipe.size() >= GameState.MAX_EQUIPE:
			var antigo: CreatureInstance = equipe.pop_front()
			GameState.deposito_cubelins.append(antigo)
	equipe.insert(0, instancia)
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
	var motivo := motivo_nao_soltar(instancia)
	if motivo != "":
		return motivo
	var ganho := ganho_ao_soltar(instancia)
	GameState.deposito_cubelins.erase(instancia)
	## Os doces entram só depois que o Pokémon saiu (C3, Bloco E).
	Doces.adicionar(Doces.linha(instancia.especie_id), ganho)
	Doces.registrar(
		(
			"Soltou %s: +%s de %s"
			% [
				instancia.nome_exibido(),
				Doces.quantidade(ganho),
				Doces.nome_da_linha(instancia.especie_id)
			]
		)
	)
	return ""


## Por que este Pokémon não pode ser solto ("" = pode): favorito, lendário
## conquistado, ou fora do depósito (equipe e companheiro vão ao depósito antes).
static func motivo_nao_soltar(instancia: CreatureInstance) -> String:
	if instancia.favorito:
		return "Favoritos não podem ser soltos. Tire a estrela antes."
	if Lendarios.eh_restrito(instancia.especie_id):
		return "Lendários conquistados não podem ser soltos."
	if not GameState.deposito_cubelins.has(instancia):
		return "Só Pokémon do depósito podem ser soltos."
	return ""


## Doces que soltar este Pokémon dá agora: 1/2/3 pelo estágio, limitado ao que
## ainda cabe no saldo da linha (999). Lendário não é solto: 0.
static func ganho_ao_soltar(instancia: CreatureInstance) -> int:
	if Lendarios.eh_restrito(instancia.especie_id):
		return 0
	var chave := Doces.linha(instancia.especie_id)
	return mini(clampi(instancia.especie_def().estagio, 1, 3), Doces.LIMITE - Doces.saldo(chave))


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
