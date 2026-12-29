class_name LinhasLendarios
extends RefCounted
## Linhas do Desafio Lendário na Tela dos Ginásios (docs/15-LENDARIOS.md): logo
## abaixo de cada líder, os lendários do mundo na dificuldade da campanha, com o
## estado (bloqueado e por quê, disponível, conquistado com usos restantes) e o
## botão de desafio. A batalha usa o mesmo caminho dos desafios de arena.


static func adicionar(lista: VBoxContainer, tipo: String, desafiar: Callable) -> void:
	var campanha := GameState.campanha
	for item: Dictionary in Lendarios.do_mundo(tipo, campanha.dificuldade):
		var especie := String(item["especie"])
		var linha := HBoxContainer.new()
		linha.name = "Lendario_" + especie
		var rotulo := Label.new()
		rotulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		rotulo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		rotulo.text = (
			"    • %s %s (Ginásio %s, Nv.%d) — %s"
			% [
				"Mítico" if String(item["classe"]) == "mitico" else "Lendário",
				String(item["nome"]),
				TabelaTipos.nome(tipo),
				Lendarios.nivel_do_desafio(campanha, especie),
				texto_estado(campanha, especie)
			]
		)
		rotulo.modulate = Color(1.0, 0.85, 0.4)
		linha.add_child(rotulo)
		var botao := Button.new()
		botao.name = "DesafiarLendario"
		var treino := ModoCriativo.ativo()
		botao.text = "Treinar" if treino else "Desafiar"
		botao.disabled = not (
			campanha.ginasios_vencidos.has(tipo)
			if treino
			else Lendarios.motivo_bloqueio(campanha, especie) == ""
		)
		botao.pressed.connect(desafiar.bind(Lendarios.id_da_arena(especie)))
		linha.add_child(botao)
		lista.add_child(linha)


static func texto_estado(campanha: Campanha, especie: String) -> String:
	if campanha.lendarios.has(especie):
		return "Conquistado: " + Lendarios.texto_usos(campanha.lendarios[especie])
	var motivo := Lendarios.motivo_bloqueio(campanha, especie)
	return "Desafio aberto" if motivo == "" else motivo
