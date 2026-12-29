class_name IaBatalha
extends RefCounted
## Decisões do oponente (ADR-040, D22). A IA só usa o que o jogador também vê:
## tipos e vida do Pokémon ativo do jogador, os próprios golpes e PP. Nunca lê
## a ação escolhida pelo jogador nem a reserva da equipe dele.
##   facil   — golpe com PP sorteado, sem trocas;
##   media   — prefere o golpe de maior dano esperado (às vezes sorteia);
##   dificil — maior dano, finaliza quando pode, usa golpe de status com vida
##             cheia e troca quando o ativo está em clara desvantagem.
## Estilo Pokémon GO (frente MOTOR, 08/nov/2026): escolher_acao devolve
## {"tipo": "rapido"} ou {"tipo": "super"} — os mesmos 2 golpes equipados que o
## jogador tem, com a mesma barra de energia:
##   facil   — super assim que tiver energia, metade das vezes;
##   media   — super sempre que tiver energia (status só se for útil);
##   dificil — finaliza com o rápido quando ele basta (guarda energia), troca em
##             clara desvantagem e usa o super quando pode.
## A IA clássica (4 golpes com PP) continua em escolher_acao_classica.

const FACIL: String = "facil"
const MEDIA: String = "media"
const DIFICIL: String = "dificil"
const PERFIS: Array[String] = [FACIL, MEDIA, DIFICIL]

const RAPIDO: Dictionary = {"tipo": "rapido"}
const SUPER: Dictionary = {"tipo": "super"}


static func escolher_acao(batalha: BattleService, perfil: String) -> Dictionary:
	var super_util := _super_vale_a_pena(batalha)
	match perfil:
		DIFICIL:
			return _acao_dificil_go(batalha, super_util)
		MEDIA:
			return SUPER.duplicate() if super_util else RAPIDO.duplicate()
	if super_util and batalha.rng.randf() < 0.5:
		return SUPER.duplicate()
	return RAPIDO.duplicate()


static func _super_vale_a_pena(batalha: BattleService) -> bool:
	if not batalha.pode_usar_super(1):
		return false
	var golpe := AttackRegistry.get_ataque(batalha.golpe_super_do_lado(1))
	if golpe.eh_dano():
		return true
	var lista: Array[String] = [golpe.ataque_id]
	return _golpe_de_status_util(batalha, lista) != ""


static func _acao_dificil_go(batalha: BattleService, super_util: bool) -> Dictionary:
	var ativo := batalha.oponente_ativo()
	var alvo := batalha.jogador_ativo()
	var rapido := AttackRegistry.get_ataque(batalha.golpe_rapido_do_lado(1))
	if alvo != null and rapido != null and batalha.dano_esperado(1, rapido) >= alvo.vida_atual:
		return RAPIDO.duplicate()
	if batalha.de_treinador and alvo != null:
		var nota_atual := _nota_de_confronto(ativo, alvo)
		var reserva := _melhor_reserva(batalha)
		if reserva != -1 and nota_atual <= -1.0:
			var nota_reserva := _nota_de_confronto(batalha.equipe_oponente[reserva], alvo)
			if nota_reserva >= nota_atual + 1.5:
				return {"tipo": "troca", "indice": reserva}
	return SUPER.duplicate() if super_util else RAPIDO.duplicate()


## IA clássica: 4 golpes conhecidos, com PP ({"tipo": "golpe", "golpe": id}).
static func escolher_acao_classica(batalha: BattleService, perfil: String) -> Dictionary:
	var ativo := batalha.oponente_ativo()
	var golpes := _golpes_com_pp(ativo)
	if golpes.is_empty():
		return {"tipo": "golpe", "golpe": BattleService.GOLPE_LUTA}
	match perfil:
		DIFICIL:
			return _acao_dificil(batalha, golpes)
		MEDIA:
			if batalha.rng.randf() < 0.25:
				return _golpe(golpes[batalha.rng.randi_range(0, golpes.size() - 1)])
			return _golpe(_melhor_golpe_de_dano(batalha, golpes))
	return _golpe(golpes[batalha.rng.randi_range(0, golpes.size() - 1)])


## Quem entra quando o ativo do oponente desmaia.
static func escolher_substituto(batalha: BattleService, perfil: String) -> int:
	var melhor := -1
	var melhor_nota := -INF
	for i in range(batalha.equipe_oponente.size()):
		var membro := batalha.equipe_oponente[i]
		if membro.esta_desmaiado():
			continue
		if perfil == FACIL:
			return i
		var nota := _nota_de_confronto(membro, batalha.jogador_ativo())
		if nota > melhor_nota:
			melhor_nota = nota
			melhor = i
	return melhor


static func _acao_dificil(batalha: BattleService, golpes: Array[String]) -> Dictionary:
	var ativo := batalha.oponente_ativo()
	var alvo := batalha.jogador_ativo()
	## Finaliza quando algum golpe derruba com folga.
	var melhor := _melhor_golpe_de_dano(batalha, golpes)
	var dano_melhor := _dano(batalha, melhor)
	if alvo != null and dano_melhor >= alvo.vida_atual:
		return _golpe(_mais_rapido_que_derruba(batalha, golpes, alvo.vida_atual, melhor))
	## Troca quando o ativo está em clara desvantagem e há alguém melhor.
	if batalha.de_treinador and alvo != null:
		var nota_atual := _nota_de_confronto(ativo, alvo)
		var reserva := _melhor_reserva(batalha)
		if reserva != -1 and nota_atual <= -1.0:
			var nota_reserva := _nota_de_confronto(batalha.equipe_oponente[reserva], alvo)
			if nota_reserva >= nota_atual + 1.5:
				return {"tipo": "troca", "indice": reserva}
	## Com vida cheia, prepara o terreno com um golpe de status útil.
	if ativo.vida_atual == ativo.vida_maxima_efetiva():
		var status := _golpe_de_status_util(batalha, golpes)
		if status != "":
			return _golpe(status)
	return _golpe(melhor)


static func _golpes_com_pp(membro: CreatureInstance) -> Array[String]:
	var lista: Array[String] = []
	for golpe_id: String in membro.ataques_conhecidos:
		if membro.pp_de(golpe_id) > 0:
			lista.append(golpe_id)
	return lista


static func _golpe(golpe_id: String) -> Dictionary:
	return {"tipo": "golpe", "golpe": golpe_id}


static func _dano(batalha: BattleService, golpe_id: String) -> float:
	var golpe := AttackRegistry.get_ataque(golpe_id)
	if golpe == null:
		return 0.0
	return batalha.dano_esperado(1, golpe)


static func _melhor_golpe_de_dano(batalha: BattleService, golpes: Array[String]) -> String:
	var melhor := golpes[0]
	var melhor_dano := -1.0
	for golpe_id: String in golpes:
		var dano := _dano(batalha, golpe_id)
		if dano > melhor_dano:
			melhor_dano = dano
			melhor = golpe_id
	return melhor


static func _mais_rapido_que_derruba(
	batalha: BattleService, golpes: Array[String], vida_alvo: int, padrao: String
) -> String:
	var escolhido := padrao
	var prioridade := AttackRegistry.get_ataque(padrao).prioridade
	for golpe_id: String in golpes:
		var golpe := AttackRegistry.get_ataque(golpe_id)
		if golpe.prioridade > prioridade and _dano(batalha, golpe_id) >= vida_alvo:
			escolhido = golpe_id
			prioridade = golpe.prioridade
	return escolhido


static func _golpe_de_status_util(batalha: BattleService, golpes: Array[String]) -> String:
	var alvo := batalha.jogador_ativo()
	for golpe_id: String in golpes:
		var golpe := AttackRegistry.get_ataque(golpe_id)
		if golpe.eh_dano() or golpe.efeito.contains("protecao") or golpe.efeito.contains("cura"):
			continue
		var efeitos := golpe.efeitos()
		var util := false
		for efeito: String in efeitos:
			if BattleService.STATUS_DO_EFEITO.has(efeito):
				util = util or (alvo != null and alvo.status == "")
			elif efeito.begins_with("proprio:"):
				var partes := efeito.split(":")
				util = util or batalha.estagio(1, partes[1]) < 2
			elif efeito.begins_with("clima:"):
				util = util or batalha.clima == ""
		if util:
			return golpe_id
	return ""


static func _melhor_reserva(batalha: BattleService) -> int:
	var melhor := -1
	var melhor_nota := -INF
	for i in range(batalha.equipe_oponente.size()):
		if i == batalha.indice_oponente or batalha.equipe_oponente[i].esta_desmaiado():
			continue
		var nota := _nota_de_confronto(batalha.equipe_oponente[i], batalha.jogador_ativo())
		if nota > melhor_nota:
			melhor_nota = nota
			melhor = i
	return melhor


## Positivo = vantagem do `meu` contra o `deles`: o quanto meus tipos ferem os
## dele menos o quanto os dele ferem os meus (log2 dos multiplicadores).
static func _nota_de_confronto(meu: CreatureInstance, deles: CreatureInstance) -> float:
	if deles == null:
		return 0.0
	var ataque := 0.0
	for tipo: String in meu.tipos():
		ataque = maxf(ataque, TabelaTipos.multiplicador(tipo, deles.tipos()))
	var defesa := 0.0
	for tipo: String in deles.tipos():
		defesa = maxf(defesa, TabelaTipos.multiplicador(tipo, meu.tipos()))
	return _log2(ataque) - _log2(defesa)


static func _log2(valor: float) -> float:
	if valor <= 0.0:
		return -3.0
	return log(valor) / log(2.0)
