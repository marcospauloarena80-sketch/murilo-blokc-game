class_name UsoItem
extends RefCounted
## Uso de um item num Pokémon fora da captura (W5, D10): remédios (vida, status,
## reanimar, PP), doces de experiência / Doce Raro e frutas de cura. Lógica pura
## sobre ItemDef + CreatureInstance: não mexe na mochila (quem chama gasta o
## item quando "ok" é true) nem na tela. A evolução por nível continua presa às
## 10 batalhas selvagens (CreatureInstance.evolucao_liberada), então doce nenhum
## pula essa regra.
## Consolidação 08/nov/2026 (frente MOTOR): vitaminas/penas/mochis (treino com
## teto), Mentas (natureza), item segurado (dar/tirar), Discos de troca de golpe
## (estilo GO) e itens de batalha (X Ataque e afins, usados pelo BattleService).

const PP_TODOS: int = 999


## O item faz algo quando usado num Pokémon (independe do alvo).
static func usavel_em_pokemon(def: ItemDef) -> bool:
	return (
		def != null
		and def.efeito_implementado
		and (
			def.revive
			or def.cura_pontos > 0
			or def.cura_fracao > 0.0
			or def.cura_status != ""
			or def.restaura_pp > 0
			or def.xp_concedido > 0
			or def.niveis_concedidos > 0
			or def.treino_stat != ""
			or def.treino_zerar
			or def.natureza != ""
		)
	)


## Itens que a tela de batalha pode oferecer: remédios de vida/status/PP/XP e
## itens de batalha (X Ataque...). Treino e Menta ficam fora (só no Laboratório).
static func usavel_em_batalha(def: ItemDef) -> bool:
	if def == null or not def.efeito_implementado:
		return false
	if def.eh_item_de_batalha():
		return true
	if def.treino_stat != "" or def.treino_zerar or def.natureza != "":
		return false
	return usavel_em_pokemon(def)


## --- Item segurado -------------------------------------------------------------


static func pode_segurar(def: ItemDef) -> bool:
	return def != null and def.pode_segurar()


## Dá o item para o Pokémon segurar. "devolvido" = item que ele segurava antes
## (quem chama devolve à mochila e gasta 1 do novo quando ok).
static func dar_para_segurar(def: ItemDef, alvo: CreatureInstance) -> Dictionary:
	if not pode_segurar(def) or alvo == null:
		return _falha("Este item não pode ser segurado.")
	if alvo.item_segurado == def.id:
		return _falha("%s já está segurando %s." % [alvo.nome_exibido(), def.nome])
	var anterior := alvo.item_segurado
	alvo.item_segurado = def.id
	var r := _sucesso("%s agora segura %s." % [alvo.nome_exibido(), def.nome])
	r["devolvido"] = anterior
	return r


static func tirar_item_segurado(alvo: CreatureInstance) -> Dictionary:
	if alvo == null or alvo.item_segurado == "":
		return _falha("Não está segurando nada.")
	var anterior := alvo.item_segurado
	alvo.item_segurado = ""
	var r := _sucesso("%s devolveu o item." % alvo.nome_exibido())
	r["devolvido"] = anterior
	return r


## --- Discos de troca de golpe (estilo GO) --------------------------------------


static func eh_disco(def: ItemDef) -> bool:
	return def != null and def.efeito_implementado and def.troca_golpe != ""


## Golpes do learnset que o disco pode equipar no lugar do atual (vazio = nada a
## trocar: a tela não deixa usar e o disco não é gasto).
static func golpes_para_troca(def: ItemDef, alvo: CreatureInstance) -> Array[String]:
	var lista: Array[String] = []
	if not eh_disco(def) or alvo == null:
		return lista
	var possiveis := (
		alvo.golpes_rapidos_possiveis()
		if def.troca_golpe == AttackDef.GO_RAPIDO
		else alvo.golpes_super_possiveis()
	)
	var atual := alvo.golpe_rapido if def.troca_golpe == AttackDef.GO_RAPIDO else alvo.golpe_super
	for golpe_id: String in possiveis:
		if golpe_id != atual:
			lista.append(golpe_id)
	return lista


## Troca o golpe equipado pelo escolhido. ok=false (disco não gasto) se o golpe
## não está na lista de golpes_para_troca.
static func trocar_golpe(def: ItemDef, alvo: CreatureInstance, golpe_id: String) -> Dictionary:
	if not golpes_para_troca(def, alvo).has(golpe_id):
		return _falha("Não há golpe válido para trocar.")
	var antigo := alvo.golpe_rapido if def.troca_golpe == AttackDef.GO_RAPIDO else alvo.golpe_super
	alvo.equipar_golpe(golpe_id)
	var nome_antigo := (
		AttackRegistry.get_ataque(antigo).nome
		if AttackRegistry.get_ataque(antigo) != null
		else "nada"
	)
	return _sucesso(
		(
			"%s trocou %s por %s!"
			% [alvo.nome_exibido(), nome_antigo, AttackRegistry.get_ataque(golpe_id).nome]
		)
	)


## Aplica o item. golpe_id escolhe o golpe dos itens de PP de um golpe só
## ("" = o golpe que perdeu mais PP). Devolve {"ok": bool, "texto": String}.
static func usar(def: ItemDef, alvo: CreatureInstance, golpe_id: String = "") -> Dictionary:
	if not usavel_em_pokemon(def) or alvo == null:
		return _falha("Este item não pode ser usado num Pokémon.")
	var nome := alvo.nome_exibido()
	if def.natureza != "":
		return _usar_menta(def, alvo)
	if def.revive:
		if not alvo.esta_desmaiado():
			return _falha("%s não está desmaiado." % nome)
		alvo.vida_atual = maxi(1, _cura(def, alvo))
		alvo.status = ""
		alvo.turnos_sono = 0
		_mudar_amizade(alvo, def.amizade_delta)
		return _sucesso("%s voltou com %d de vida!" % [nome, alvo.vida_atual])
	if alvo.esta_desmaiado():
		return _falha("%s está desmaiado: use um Reviver." % nome)

	var partes: Array[String] = []
	if def.niveis_concedidos > 0 or def.xp_concedido > 0:
		if alvo.nivel >= CreatureInstance.NIVEL_MAXIMO:
			return _falha("%s já está no nível máximo." % nome)
		var nivel_antes := alvo.nivel
		var xp := def.xp_concedido
		if def.niveis_concedidos > 0:
			xp += alvo.xp_para_proximo_nivel() - alvo.xp
			xp += _xp_dos_niveis_seguintes(alvo, def.niveis_concedidos - 1)
		alvo.ganhar_xp(xp)
		partes.append(
			(
				"%s ganhou %d de experiência" % [nome, xp]
				if alvo.nivel == nivel_antes
				else "%s subiu para o nível %d" % [nome, alvo.nivel]
			)
		)
		var destino := alvo.evolucao_pendente()
		if destino != "":
			partes.append("e já pode evoluir para %s" % CreatureRegistry.get_creature(destino).nome)

	var vida_max := alvo.vida_maxima_efetiva()
	var cura := _cura(def, alvo)
	if cura > 0 and alvo.vida_atual < vida_max:
		var antes := alvo.vida_atual
		alvo.vida_atual = mini(vida_max, alvo.vida_atual + cura)
		partes.append("recuperou %d de vida" % (alvo.vida_atual - antes))

	if _cura_o_status(def.cura_status, alvo.status):
		alvo.status = ""
		alvo.turnos_sono = 0
		partes.append("está curado")

	if def.restaura_pp > 0:
		var devolvidos := _restaurar_pp(def, alvo, golpe_id)
		if devolvidos > 0:
			partes.append("recuperou %d PP" % devolvidos)

	if def.treino_zerar and alvo.zerar_treino():
		partes.append("teve o treino zerado")
	if def.treino_stat != "":
		var teto := def.treino_teto if def.treino_teto > 0 else CreatureInstance.TREINO_TETO_STAT
		var aplicado := alvo.somar_treino(def.treino_stat, def.treino_pontos, teto)
		if aplicado != 0:
			partes.append(
				(
					"%s treino de %s (%d)"
					% [
						"ganhou" if aplicado > 0 else "perdeu",
						BattleService.NOMES_STAT.get(def.treino_stat, "Vida"),
						alvo.treino_de(def.treino_stat)
					]
				)
			)
		elif def.amizade_delta > 0 and alvo.amizade < CreatureInstance.AMIZADE_MAXIMA:
			partes.append("ficou mais amigo")

	if partes.is_empty():
		return _falha("Não teria efeito em %s." % nome)
	_mudar_amizade(alvo, def.amizade_delta)
	return _sucesso(", ".join(partes) + ".")


static func _usar_menta(def: ItemDef, alvo: CreatureInstance) -> Dictionary:
	var mesma := alvo.natureza == def.natureza
	if mesma or (Naturezas.eh_neutra(alvo.natureza) and Naturezas.eh_neutra(def.natureza)):
		return _falha("%s já tem esse jeito." % alvo.nome_exibido())
	var vida_perdida := alvo.vida_maxima_efetiva() - alvo.vida_atual
	alvo.natureza = def.natureza
	if not alvo.esta_desmaiado():
		alvo.vida_atual = maxi(1, alvo.vida_maxima_efetiva() - vida_perdida)
	return _sucesso("%s mudou de jeito: %s." % [alvo.nome_exibido(), def.nome])


static func _cura(def: ItemDef, alvo: CreatureInstance) -> int:
	return def.cura_pontos + ceili(def.cura_fracao * alvo.vida_maxima_efetiva())


static func _cura_o_status(cura_status: String, status: String) -> bool:
	if cura_status == "" or status == "":
		return false
	## "envenenado" cura também o envenenamento grave.
	return cura_status == "todos" or status.begins_with(cura_status)


## Experiência de mais "niveis" níveis depois do próximo (Doce Raro sobe 1: 0).
static func _xp_dos_niveis_seguintes(alvo: CreatureInstance, niveis: int) -> int:
	if niveis <= 0:
		return 0
	var c := alvo.especie_def().crescimento
	var de := mini(alvo.nivel + 1, CreatureInstance.NIVEL_MAXIMO)
	var ate := mini(de + niveis, CreatureInstance.NIVEL_MAXIMO)
	return CreatureInstance.experiencia_total(c, ate) - CreatureInstance.experiencia_total(c, de)


static func _pp_maximo(golpe_id: String) -> int:
	var ataque := AttackRegistry.get_ataque(golpe_id)
	return ataque.pp if ataque != null else 0


## Devolve PP a um golpe (o escolhido ou o que mais perdeu) ou a todos.
static func _restaurar_pp(def: ItemDef, alvo: CreatureInstance, golpe_id: String) -> int:
	var golpes: Array[String] = []
	if def.restaura_pp_todos_golpes:
		golpes.assign(alvo.ataques_conhecidos)
	elif golpe_id != "" and alvo.ataques_conhecidos.has(golpe_id):
		golpes.append(golpe_id)
	else:
		var maior_perda := 0
		for g: String in alvo.ataques_conhecidos:
			var perda := _pp_maximo(g) - alvo.pp_de(g)
			if perda > maior_perda:
				maior_perda = perda
				golpes = [g]
	var total := 0
	for g: String in golpes:
		var maximo := _pp_maximo(g)
		var novo := mini(
			maximo, alvo.pp_de(g) + (maximo if def.restaura_pp >= PP_TODOS else def.restaura_pp)
		)
		total += maxi(0, novo - alvo.pp_de(g))
		alvo.pp[g] = maxi(novo, alvo.pp_de(g))
	return total


static func _mudar_amizade(alvo: CreatureInstance, delta: int) -> void:
	alvo.amizade = clampi(alvo.amizade + delta, 0, CreatureInstance.AMIZADE_MAXIMA)


static func _sucesso(texto: String) -> Dictionary:
	return {"ok": true, "texto": texto}


static func _falha(texto: String) -> Dictionary:
	return {"ok": false, "texto": texto}
