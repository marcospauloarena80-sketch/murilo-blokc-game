extends GutTest
## Diagnóstico medido da seleção rápido/super (Consolidação 2, B-001). Fora da
## suíte; rodar com -gtest=res://tools/bench/test_diagnostico_super.gd. Não
## muda o jogo: cria cada entrada do catálogo (CatalogoPokemon.especies()) nos
## níveis abaixo com CreatureInstance.new, como o jogo faz para selvagens,
## treinadores e lendários, e conta os golpes que ficam equipados. O dano
## efetivo vem de DanoEstimado (CalculoDano sem sorteio contra alvo neutro).
## A tabela sai no log (linhas "B001|").

const NIVEIS: Array[int] = [4, 10, 20, 30, 50]
const EXEMPLOS_POR_CASO: int = 6


func _struggle() -> AttackDef:
	var luta := AttackDef.new()
	luta.ataque_id = BattleService.GOLPE_LUTA
	luta.nome = "Struggle"
	luta.tipo = ""
	luta.categoria = "fisico"
	luta.poder = 50
	luta.precisao = 0
	return luta


## Super ofensivo de maior dano efetivo (desempate: energia, recarga, id).
func _melhor_ofensivo(inst: CreatureInstance) -> String:
	var melhor := ""
	var melhor_dano := -1.0
	for golpe_id: String in inst.golpes_super_possiveis():
		var def := AttackRegistry.get_ataque(golpe_id)
		if not def.eh_dano():
			continue
		var dano := DanoEstimado.de_golpe(inst, def)
		if melhor == "" or dano > melhor_dano + 0.0001:
			melhor = golpe_id
			melhor_dano = dano
	return melhor


func _medir_nivel(nivel: int, especies: Array) -> Dictionary:
	var r := {
		"nivel": nivel,
		"total": 0,
		"sem_super": 0,
		"super_status": 0,
		"super_ofensivo": 0,
		"super_le_rapido": 0,
		"sem_rapido": 0,
		"fora_da_ordem": 0,
		"ex_status": [],
		"ex_sem_super": [],
		"ex_fraco": [],
		"ex_ordem": [],
	}
	for especie: String in especies:
		var inst := CreatureInstance.new(especie, nivel)
		r["total"] += 1
		var rapido := AttackRegistry.get_ataque(inst.golpe_rapido)
		if rapido == null:
			r["sem_rapido"] += 1
			rapido = _struggle()
		var sup := AttackRegistry.get_ataque(inst.golpe_super)
		if sup == null:
			r["sem_super"] += 1
			_exemplo(r["ex_sem_super"], especie)
			continue
		if not sup.eh_dano():
			r["super_status"] += 1
			_exemplo(r["ex_status"], "%s (%s)" % [especie, sup.ataque_id])
			continue
		r["super_ofensivo"] += 1
		var d_rapido := DanoEstimado.de_golpe(inst, rapido)
		var d_super := DanoEstimado.de_golpe(inst, sup)
		if d_super <= d_rapido:
			r["super_le_rapido"] += 1
			_exemplo(
				r["ex_fraco"],
				(
					"%s: %s %.1f <= %s %.1f"
					% [especie, sup.ataque_id, d_super, rapido.ataque_id, d_rapido]
				)
			)
		var melhor := _melhor_ofensivo(inst)
		if melhor != "" and DanoEstimado.contra_alvo_neutro(inst, melhor) > d_super + 0.0001:
			r["fora_da_ordem"] += 1
			_exemplo(
				r["ex_ordem"],
				(
					"%s: equipado %s %.1f, maior dano %s %.1f"
					% [
						especie,
						sup.ataque_id,
						d_super,
						melhor,
						DanoEstimado.contra_alvo_neutro(inst, melhor)
					]
				)
			)
	return r


func _exemplo(lista: Array, texto: String) -> void:
	if lista.size() < EXEMPLOS_POR_CASO:
		lista.append(texto)


func test_tabela_por_nivel() -> void:
	var especies := CatalogoPokemon.especies().keys()
	especies.sort()
	print("B001|entradas no catálogo: %d" % especies.size())
	print(
		(
			"B001|| Nível | Entradas | Sem super | Super de status | Super ofensivo"
			+ " | Super ofensivo com dano efetivo <= rápido | Sem rápido (Struggle)"
			+ " | Super ofensivo que não é o de maior dano efetivo |"
		)
	)
	print("B001||---:|---:|---:|---:|---:|---:|---:|---:|")
	var resultados: Array[Dictionary] = []
	for nivel: int in NIVEIS:
		var r := _medir_nivel(nivel, especies)
		resultados.append(r)
		print(
			(
				"B001|| %d | %d | %d | %d | %d | %d | %d | %d |"
				% [
					nivel,
					r["total"],
					r["sem_super"],
					r["super_status"],
					r["super_ofensivo"],
					r["super_le_rapido"],
					r["sem_rapido"],
					r["fora_da_ordem"]
				]
			)
		)
	for r: Dictionary in resultados:
		print("B001|Nv.%d status: %s" % [r["nivel"], ", ".join(r["ex_status"])])
		print("B001|Nv.%d sem super: %s" % [r["nivel"], ", ".join(r["ex_sem_super"])])
		print("B001|Nv.%d super <= rápido: %s" % [r["nivel"], " ; ".join(r["ex_fraco"])])
		print("B001|Nv.%d fora da ordem: %s" % [r["nivel"], " ; ".join(r["ex_ordem"])])
		var soma: int = int(r["sem_super"]) + int(r["super_status"]) + int(r["super_ofensivo"])
		assert_eq(soma, int(r["total"]), "as três faixas cobrem todas as entradas")
