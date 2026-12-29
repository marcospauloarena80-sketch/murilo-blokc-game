class_name DocesFicha
extends RefCounted
## Doces na ficha do Laboratório (Bloco E, E-005): saldo e registro, botões de
## uso com confirmação e o texto de soltar mostrando o que o jogador recebe.
## A lógica é de Doces e Armazenamento; aqui só texto e botões.

const LINHAS_REGISTRO: int = 3


## Linhas extras da ficha: saldo da linha, por que não solta e registro.
static func texto(alvo: CreatureInstance) -> String:
	var chave := Doces.linha(alvo.especie_id)
	var linhas: Array[String] = [
		(
			"\nDoces de %s: %d (máximo %d)"
			% [Doces.nome_da_linha(chave), Doces.saldo(chave), Doces.LIMITE]
		)
	]
	if GameState.deposito_cubelins.has(alvo):
		var motivo := Armazenamento.motivo_nao_soltar(alvo)
		linhas.append(
			(
				(
					"Soltar dá %s de %s."
					% [
						Doces.quantidade(Armazenamento.ganho_ao_soltar(alvo)),
						Doces.nome_da_linha(chave)
					]
				)
				if motivo == ""
				else "Não pode ser solto: %s" % motivo
			)
		)
	var registro := Doces.registro()
	if not registro.is_empty():
		linhas.append("Registro de doces: " + "; ".join(registro.slice(-LINHAS_REGISTRO)))
	return "\n".join(PackedStringArray(linhas))


## Botões de uso na ficha: +1 nível (sempre) e +1 batalha (quem evolui e ainda
## não completou o contador). Desabilitados, mostram o motivo na dica.
static func adicionar_botoes(tela: LaboratorioScreen, alvo: CreatureInstance) -> void:
	var nome := Doces.nome_da_linha(alvo.especie_id)
	var nivel := tela._botao_acao(
		(
			"Subir 1 nível (%d Doces de %s)" % [Doces.custo_nivel(alvo.nivel), nome]
			if alvo.nivel < CreatureInstance.NIVEL_MAXIMO
			else "Nível máximo"
		),
		pedir_nivel.bind(tela, alvo)
	)
	nivel.name = "BotaoDoceNivel"
	nivel.tooltip_text = Doces.motivo_recusa_nivel(alvo)
	nivel.disabled = nivel.tooltip_text != ""
	if alvo.tem_evolucao() and not alvo.evolucao_liberada():
		var batalha := tela._botao_acao(
			"+1 batalha selvagem (%d Doces de %s)" % [Doces.POR_BATALHA, nome],
			pedir_batalha.bind(tela, alvo)
		)
		batalha.name = "BotaoDoceBatalha"
		batalha.tooltip_text = Doces.motivo_recusa_contador(alvo)
		batalha.disabled = batalha.tooltip_text != ""


static func pedir_nivel(tela: LaboratorioScreen, alvo: CreatureInstance) -> void:
	var chave := Doces.linha(alvo.especie_id)
	var custo := Doces.custo_nivel(alvo.nivel)
	tela._pedir_confirmacao(
		(
			"Gastar %d doces de %s para %s subir do Nv.%d para o Nv.%d? Sobram %d."
			% [
				custo,
				Doces.nome_da_linha(chave),
				alvo.nome_exibido(),
				alvo.nivel,
				alvo.nivel + 1,
				Doces.saldo(chave) - custo
			]
		),
		_confirmar_nivel.bind(tela, alvo)
	)


static func _confirmar_nivel(tela: LaboratorioScreen, alvo: CreatureInstance) -> void:
	tela._mensagem.text = String(Doces.subir_nivel(alvo)["texto"])
	EventBus.team_changed.emit()
	tela._atualizar()


static func pedir_batalha(tela: LaboratorioScreen, alvo: CreatureInstance) -> void:
	var chave := Doces.linha(alvo.especie_id)
	var texto := "Gastar %d doces de %s para somar 1 batalha selvagem a %s (de %d/%d para %d/%d)?"
	texto += " Isso não evolui sozinho. Sobram %d."
	tela._pedir_confirmacao(
		(
			texto
			% [
				Doces.POR_BATALHA,
				Doces.nome_da_linha(chave),
				alvo.nome_exibido(),
				alvo.batalhas_selvagens,
				CreatureInstance.BATALHAS_NECESSARIAS,
				alvo.batalhas_selvagens + 1,
				CreatureInstance.BATALHAS_NECESSARIAS,
				Doces.saldo(chave) - Doces.POR_BATALHA
			]
		),
		_confirmar_batalha.bind(tela, alvo)
	)


static func _confirmar_batalha(tela: LaboratorioScreen, alvo: CreatureInstance) -> void:
	var motivo := Doces.somar_batalha(alvo)
	tela._mensagem.text = (
		motivo
		if motivo != ""
		else (
			"%s: %d/%d batalhas selvagens."
			% [alvo.nome_exibido(), alvo.batalhas_selvagens, CreatureInstance.BATALHAS_NECESSARIAS]
		)
	)
	tela._atualizar()


## Pergunta de soltar com o que o jogador recebe (ou o motivo de não poder).
static func pergunta_soltar(confirmacao: Control, alvo: CreatureInstance) -> void:
	var pergunta := confirmacao.get_child(0) as Label
	pergunta.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pergunta.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var chave := Doces.linha(alvo.especie_id)
	var ganho := Armazenamento.ganho_ao_soltar(alvo)
	pergunta.text = (
		(
			"Soltar %s na natureza? Você recebe %s de %s (saldo %d para %d)."
			+ " Não dá para desfazer."
		)
		% [
			alvo.nome_exibido(),
			Doces.quantidade(ganho),
			Doces.nome_da_linha(chave),
			Doces.saldo(chave),
			Doces.saldo(chave) + ganho
		]
	)


## Solta e devolve a mensagem da tela: o que entrou, ou o motivo da recusa.
static func soltar(alvo: CreatureInstance) -> String:
	var chave := Doces.linha(alvo.especie_id)
	var ganho := Armazenamento.ganho_ao_soltar(alvo)
	var nome := alvo.nome_exibido()
	var motivo := Armazenamento.soltar(alvo)
	if motivo != "":
		return motivo
	return (
		"%s foi solto. +%s de %s (saldo %d)."
		% [nome, Doces.quantidade(ganho), Doces.nome_da_linha(chave), Doces.saldo(chave)]
	)
