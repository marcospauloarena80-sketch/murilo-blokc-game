class_name PassosEvolucao
extends RefCounted
## Ficha do Laboratório: com o contador de 10 batalhas completo, o que ainda
## falta em cada caminho de evolução (a evolução por nível não tem botão).


static func do_pokemon(instancia: CreatureInstance) -> Array[String]:
	var passos: Array[String] = []
	if instancia.evolucao_pendente() != "":
		passos.append('» Pronto para evoluir! Toque em "Evoluir" para aceitar.')
		return passos
	for evolucao: Dictionary in instancia.especie_def().evolucoes:
		var alvo := CreatureRegistry.get_creature(String(evolucao.get("para", "")))
		if alvo != null:
			var passo := _passo(instancia, evolucao)
			if passo != "":
				passos.append("» %s: %s" % [alvo.nome, passo])
	return passos


static func _passo(instancia: CreatureInstance, evolucao: Dictionary) -> String:
	var valor: Variant = evolucao.get("valor", "")
	match String(evolucao.get("metodo", "")):
		"nivel", "especial":
			var falta := int(valor) - instancia.nivel
			if falta <= 0:
				return ""
			return (
				(
					"falta chegar no nível %d (faltam %d). Evolui sozinho ao subir de nível"
					+ " vencendo batalhas ou usando Doce Raro aqui."
				)
				% [int(valor), falta]
			)
		"pedra":
			var pedra := ItemRegistry.get_item(String(valor))
			return "use %s aqui no Laboratório." % (pedra.nome if pedra else String(valor))
		"troca":
			return "use o botão Troca simulada."
		"amizade":
			return (
				"amizade %d/%d (cresce batalhando junto)."
				% [instancia.amizade, CreatureInstance.AMIZADE_EVOLUCAO]
			)
	return ""
