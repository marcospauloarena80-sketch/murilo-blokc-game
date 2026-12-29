class_name AcoesGo
extends RefCounted
## Ações do estilo Pokémon GO e dos itens de batalha (consolidação 08/nov/2026,
## frente MOTOR), separadas do BattleService para caber no limite do gdlint.
## Lógica pura sobre o BattleService recebido (mesmo rng, mesmas mensagens).
##   rapido: usa o golpe rápido equipado (sem PP) e ganha AttackDef.energia;
##   super:  sem energia vira rápido (com aviso); com energia, gasta o custo e,
##           se o golpe tiver recarga, o Pokémon descansa no turno seguinte;
##   golpe:  ação clássica com PP (inalterada).
## Item de Escolha prende no primeiro golpe usado desde que o Pokémon entrou.


static func executar_acao_de_golpe(b: BattleService, lado: int, acao: Dictionary) -> void:
	var membro := b.membro_ativo(lado)
	if b.recarga[lado] > 0:
		b.recarga[lado] -= 1
		b.mensagens.append("%s precisa descansar!" % b.nome_do_lado(lado))
		return
	var modo := String(acao.get("tipo", "golpe"))
	var golpe_id := String(acao.get("golpe", ""))
	if modo == "super" and not b.pode_usar_super(lado):
		b.mensagens.append("%s não tem energia para o super ataque!" % b.nome_do_lado(lado))
		b.mensagens.append("%s usa o ataque rápido no lugar." % b.nome_do_lado(lado))
		modo = "rapido"
	if modo == "rapido":
		golpe_id = b.golpe_rapido_do_lado(lado)
	elif modo == "super":
		golpe_id = b.golpe_super_do_lado(lado)
	var travado := b.travado[lado]
	if travado != "" and golpe_id != travado:
		if travado == b.golpe_rapido_do_lado(lado):
			modo = "rapido"
			golpe_id = travado
		elif travado == b.golpe_super_do_lado(lado) and b.pode_usar_super(lado):
			modo = "super"
			golpe_id = travado
		elif modo == "golpe" and membro.pp_de(travado) > 0:
			golpe_id = travado
	var antes := b.mensagens.size()
	if not b.executar_golpe(lado, golpe_id, modo == "golpe"):
		return
	if ItensSegurados.chave(membro) == "escolha" and b.travado[lado] == "":
		b.travado[lado] = golpe_id
	var golpe := AttackRegistry.get_ataque(golpe_id)
	if golpe == null:
		return
	explicar_resultado(b, lado, golpe, antes)
	if modo == "rapido":
		b.somar_energia(membro, golpe.energia)
	elif modo == "super":
		b.somar_energia(membro, -golpe.custo_como_super())
		b.recarga[lado] = golpe.recarga


## Mensagens mais claras no log (Consolidação 2, B-005), sem mudar regra: o
## escudo que zerou ou reduziu o dano, o tipo de que o alvo é imune e o golpe
## de status que não fez nada. `antes` = tamanho do log antes do golpe.
static func explicar_resultado(b: BattleService, lado: int, golpe: AttackDef, antes: int) -> void:
	if not golpe.eh_dano() and b.mensagens.size() == antes + 1:
		b.mensagens.append("Mas não teve efeito!")
		return
	for i in range(antes, b.mensagens.size()):
		var linha := b.mensagens[i]
		if linha.begins_with("Não afetou "):
			var alvo := b.nome_do_lado(1 - lado)
			var tipo := TabelaTipos.nome(golpe.tipo)
			b.mensagens.insert(i + 1, "Golpes do tipo %s não afetam %s." % [tipo, alvo])
			return
		if b._fator_escudo < 1.0 and linha.contains(" perdeu ") and linha.ends_with(" de vida."):
			b.mensagens.insert(
				i + 1,
				(
					"O escudo bloqueou todo o dano!"
					if b._fator_escudo == 0.0
					else "O escudo reduziu o dano pela metade."
				)
			)
			return


## O item de batalha teria efeito agora no ativo do lado.
static func pode_usar_item_batalha(b: BattleService, lado: int, item_id: String) -> bool:
	var def := ItemRegistry.get_item(item_id)
	var membro := b.membro_ativo(lado)
	if def == null or not def.eh_item_de_batalha() or membro == null or membro.esta_desmaiado():
		return false
	var partes := def.efeito_batalha.split(":")
	match partes[0]:
		"estagio":
			return b.estagio(lado, partes[1]) < 6
		"critico":
			return b.critico_extra[lado] < 2
		"guarda":
			return b.guarda[lado] <= 0
	return false


static func usar_item_batalha(b: BattleService, lado: int, item_id: String) -> bool:
	if not pode_usar_item_batalha(b, lado, item_id):
		b.mensagens.append("Não teria efeito.")
		return false
	var def := ItemRegistry.get_item(item_id)
	var partes := def.efeito_batalha.split(":")
	b.mensagens.append("Usou %s em %s!" % [def.nome, b.nome_do_lado(lado)])
	match partes[0]:
		"estagio":
			b.mudar_estagio(lado, partes[1], int(partes[2]))
		"critico":
			b.critico_extra[lado] = 2
			b.mensagens.append("%s está concentrado para acertos críticos!" % b.nome_do_lado(lado))
		"guarda":
			b.guarda[lado] = BattleService.TURNOS_GUARDA
			b.mensagens.append("A equipe está protegida contra quedas de atributo!")
	return true


## Frutas Lansat, Micle e Custap (ItensSegurados.verificar_frutas).
static func aplicar_bonus_de_fruta(b: BattleService, lado: int, efeito_fruta: String) -> void:
	match efeito_fruta:
		"fruta_critico":
			b.critico_extra[lado] = maxi(b.critico_extra[lado], 2)
			b.mensagens.append("%s está concentrado!" % b.nome_do_lado(lado))
		"fruta_precisao":
			b.precisao_extra[lado] = true
			b.mensagens.append("A precisão de %s melhorou!" % b.nome_do_lado(lado))
		"fruta_primeiro":
			b.age_primeiro[lado] = true
			b.mensagens.append("%s vai agir primeiro!" % b.nome_do_lado(lado))


## Compartilhador de XP: quem o segura na equipe (fora de campo) ganha metade.
static func dar_experiencia_compartilhada(
	b: BattleService, ativo: CreatureInstance, ganho: int
) -> void:
	for membro: CreatureInstance in b.equipe:
		if membro == ativo or membro.esta_desmaiado():
			continue
		if ItensSegurados.segura(membro, "compartilhador_xp"):
			var parte_xp := maxi(1, int(ganho / 2.0))
			membro.ganhar_xp(parte_xp)
			b.mensagens.append("%s ganhou %d de experiência." % [membro.nome_exibido(), parte_xp])


## Número de acertos do golpe (Dado Viciado: vários acertos batem 4 ou 5 vezes).
static func numero_de_golpes(b: BattleService, lado: int, golpe: AttackDef) -> int:
	if golpe.efeito.contains("dois_golpes"):
		return 2
	if not golpe.efeito.contains("multiplos_golpes"):
		return 1
	if ItensSegurados.segura(b.membro_ativo(lado), "dado_viciado"):
		return 4 if b.rng.randf() < 0.5 else 5
	var sorteio := b.rng.randf()
	if sorteio < 0.35:
		return 2
	if sorteio < 0.70:
		return 3
	if sorteio < 0.85:
		return 4
	return 5


## Chance de crítico pelo estágio: golpe de crítico alto, item e Golpe Certeiro.
static func chance_de_critico(b: BattleService, lado: int, golpe: AttackDef) -> float:
	var nivel_critico := 1 if golpe.efeito.contains("critico_alto") else 0
	nivel_critico += ItensSegurados.estagio_critico(b.membro_ativo(lado)) + b.critico_extra[lado]
	return BattleService.CHANCES_CRITICO[mini(
		nivel_critico, BattleService.CHANCES_CRITICO.size() - 1
	)]
