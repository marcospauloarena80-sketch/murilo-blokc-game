class_name ItensSegurados
extends RefCounted
## Efeitos dos itens segurados (consolidação 08/nov/2026, frente MOTOR). Lógica
## pura chamada pelo BattleService (e por CreatureInstance fora da batalha).
## O efeito vem de ItemDef.efeito_segurado, num vocabulário curto separado por ":":
##   tipo:<tipo>            golpes do tipo x1,2 (Carvão, Água Mística...)
##   gema:<tipo>            1º golpe do tipo x1,3, gasta a gema
##   fisico | especial      golpes físicos / especiais x1,1
##   super_efetivo          golpes super efetivos x1,2
##   escolha:<atk|spa|spe>  atributo x1,5, mas prende no 1º golpe usado
##   orbe_vida              golpes x1,3; perde 1/10 da vida a cada golpe que fere
##   sobras | lodo_negro    cura 1/16 por turno (Lodo: só Venenosos; fere os outros 1/8)
##   echarpe_foco           com vida cheia, aguenta um golpe com 1 de vida (gasta)
##   faixa_foco             10% de chance de aguentar com 1 de vida
##   critico                +1 estágio de crítico
##   critico_especie:<a,b>  +2 estágios só para as espécies listadas
##   garra_rapida           20% de chance de agir primeiro na mesma prioridade
##   cauda_lenta            age por último na mesma prioridade
##   lento                  Velocidade x0,5 (Esfera de Ferro: e Terrestre acerta Voador)
##   treino:<stat>          Velocidade x0,5 e +8 de treino no stat a cada XP ganho
##   precisao               precisão x1,1 | lente_zoom: x1,2 se o alvo já agiu
##   po_brilhante           precisão de quem ataca o dono x0,9
##   sino_concha            cura 1/8 do dano causado
##   capacete_rochoso       quem acerta golpe físico perde 1/6 da vida
##   colete_assalto         Defesa Especial x1,5; não deixa usar golpe de status
##   evolita                Defesa e Defesa Especial x1,5 se ainda pode evoluir
##   status_proprio:<st>    no fim do turno aplica o status no dono (Orbes)
##   farpa_grudenta         perde 1/8 da vida por turno
##   balao                  imune a Terrestre até levar um golpe (estoura)
##   apolice_fraqueza       golpe super efetivo recebido: Ataque e At. Especial +2 (gasta)
##   apolice_erro           errou um golpe: Velocidade +2 (gasta)
##   absorve:<tipo>:<stat>  levou golpe do tipo: stat +1 (gasta)
##   erva_branca            desfaz quedas de atributo (gasta)
##   amuleto_claro          o oponente não baixa os atributos do dono
##   capa_furtiva           protege dos efeitos extras dos golpes do oponente
##   clima:<clima>          o clima criado pelo dono dura 8 turnos
##   recuo10                golpe que fere: 10% de fazer o alvo recuar
##   guarda_chuva           sol e chuva não mudam o dano do dono nem o que ele leva
##   oculos_protecao        imune ao dano da tempestade de areia
##   alvo                   tira as imunidades de tipo do dono
##   dado_viciado           golpes de vários acertos batem 4 ou 5 vezes
##   metronomo              repetir o mesmo golpe: +20% por repetição (até x2)
##   especie_stat:<esp>:<stats>:<mult>  (Esfera de Luz, Pó Metálico, Pó Rápido)
##   ovo_sorte | compartilhador_xp | sino_calmante | pedra_eterna | esfera_fumaca
##   fruta_cura:<fração>:<limiar> | fruta_cura_pontos:<n>:<limiar>
##   fruta_status:<status|todos> | fruta_confusao | fruta_resiste:<tipo>
##   fruta_aperto:<stat|aleatorio> | fruta_critico | fruta_precisao | fruta_primeiro
##   fruta_revida:<fisico|especial> | fruta_defesa:<fisico|especial>:<stat>
##   fruta_enigma | fruta_pp
## Frutas, gemas, echarpe, apólices, ervas, balão e absorvedores são gastos ao agir.

const LIMIAR_APERTO: float = 0.25
const CHANCE_GARRA: float = 0.2
const CHANCE_FAIXA_FOCO: float = 0.1
const CHANCE_RECUO: float = 0.1
const TURNOS_CLIMA_ROCHA: int = 8


## Efeito segurado ativo do Pokémon ("" = nada ou item sem efeito implementado).
static func efeito(membro: CreatureInstance) -> String:
	if membro == null or membro.item_segurado == "":
		return ""
	var def := ItemRegistry.get_item(membro.item_segurado)
	if def == null or not def.pode_segurar():
		return ""
	return def.efeito_segurado


static func chave(membro: CreatureInstance) -> String:
	return efeito(membro).get_slice(":", 0)


static func parte(membro: CreatureInstance, indice: int) -> String:
	var partes := efeito(membro).split(":")
	return partes[indice] if partes.size() > indice else ""


static func segura(membro: CreatureInstance, chave_efeito: String) -> bool:
	return chave(membro) == chave_efeito


## --- Multiplicadores (estáticos, também usados pela IA via dano_esperado) ------


static func mult_poder(atacante: CreatureInstance, golpe: AttackDef, tipo_mult: float) -> float:
	match chave(atacante):
		"tipo":
			return 1.2 if parte(atacante, 1) == golpe.tipo else 1.0
		"gema":
			return 1.3 if parte(atacante, 1) == golpe.tipo else 1.0
		"fisico":
			return 1.1 if golpe.categoria == "fisico" else 1.0
		"especial":
			return 1.1 if golpe.categoria == "especial" else 1.0
		"super_efetivo":
			return 1.2 if tipo_mult > 1.0 else 1.0
		"orbe_vida":
			return 1.3
	return 1.0


static func mult_stat_ataque(atacante: CreatureInstance, golpe: AttackDef) -> float:
	var nome_stat := "atk" if golpe.categoria == "fisico" else "spa"
	match chave(atacante):
		"escolha":
			return 1.5 if parte(atacante, 1) == nome_stat else 1.0
		"especie_stat":
			return _mult_especie(atacante, nome_stat)
	return 1.0


static func mult_stat_defesa(alvo: CreatureInstance, golpe: AttackDef) -> float:
	var nome_stat := "def" if golpe.categoria == "fisico" else "spd"
	match chave(alvo):
		"colete_assalto":
			return 1.5 if nome_stat == "spd" else 1.0
		"evolita":
			return 1.5 if alvo.tem_evolucao() else 1.0
		"especie_stat":
			return _mult_especie(alvo, nome_stat)
	return 1.0


static func mult_velocidade(membro: CreatureInstance) -> float:
	match chave(membro):
		"escolha":
			return 1.5 if parte(membro, 1) == "spe" else 1.0
		"lento", "treino":
			return 0.5
		"especie_stat":
			return _mult_especie(membro, "spe")
	return 1.0


static func _mult_especie(membro: CreatureInstance, nome_stat: String) -> float:
	var especies := parte(membro, 1).split(",")
	if not especies.has(membro.especie_id) and not especies.has(membro.especie_def().especie_base):
		return 1.0
	return float(parte(membro, 3)) if parte(membro, 2).split(",").has(nome_stat) else 1.0


static func mult_precisao(
	atacante: CreatureInstance, alvo: CreatureInstance, alvo_ja_agiu: bool
) -> float:
	var mult := 1.0
	match chave(atacante):
		"precisao":
			mult *= 1.1
		"lente_zoom":
			mult *= 1.2 if alvo_ja_agiu else 1.0
	if segura(alvo, "po_brilhante"):
		mult *= 0.9
	return mult


## Estágios extras de crítico do item (0, 1 ou 2).
static func estagio_critico(atacante: CreatureInstance) -> int:
	match chave(atacante):
		"critico":
			return 1
		"critico_especie":
			var especies := parte(atacante, 1).split(",")
			if (
				especies.has(atacante.especie_id)
				or especies.has(atacante.especie_def().especie_base)
			):
				return 2
	return 0


## Imunidades de tipo mexidas pelo item do alvo (Balão, Alvo, Esfera de Ferro).
static func ajustar_multiplicador_tipo(
	golpe: AttackDef, alvo: CreatureInstance, mult: float
) -> float:
	var c := chave(alvo)
	if c == "balao" and golpe.tipo == "ground" and golpe.eh_dano():
		return 0.0
	if mult == 0.0 and (c == "alvo" or (c == "lento" and golpe.tipo == "ground")):
		var sem_imunidade := 1.0
		for tipo_alvo: String in alvo.tipos():
			var so_um: Array[String] = [tipo_alvo]
			var parcial := TabelaTipos.multiplicador(golpe.tipo, so_um)
			sem_imunidade *= parcial if parcial != 0.0 else 1.0
		return sem_imunidade
	return mult


static func ignora_clima(membro: CreatureInstance) -> bool:
	return segura(membro, "guarda_chuva")


static func imune_a_areia(membro: CreatureInstance) -> bool:
	return segura(membro, "oculos_protecao")


static func turnos_de_clima(membro: CreatureInstance, novo_clima: String, padrao: int) -> int:
	if chave(membro) == "clima" and parte(membro, 1) == novo_clima:
		return TURNOS_CLIMA_ROCHA
	return padrao


## Ajuste de ordem dentro da mesma prioridade: +0,5 age antes, -0,5 depois.
static func ajuste_de_ordem(b: BattleService, lado: int) -> float:
	var membro := b.membro_ativo(lado)
	match chave(membro):
		"garra_rapida":
			if b.rng.randf() < CHANCE_GARRA:
				b.mensagens.append("A Garra Rápida deixou %s agir primeiro!" % b.nome_do_lado(lado))
				return 0.5
		"cauda_lenta":
			return -0.5
	return 0.0


## --- Eventos da batalha ---------------------------------------------------------


static func consumir(b: BattleService, lado: int, texto: String = "") -> void:
	var membro := b.membro_ativo(lado)
	var def := ItemRegistry.get_item(membro.item_segurado)
	var nome_item := def.nome if def != null else membro.item_segurado
	membro.item_segurado = ""
	if texto == "":
		texto = "%s usou %s!" % [b.nome_do_lado(lado), nome_item]
	b.mensagens.append(texto)


## Fator de dano da fruta de resistência do alvo (gasta a fruta quando age).
static func fator_fruta_resistencia(
	b: BattleService, lado_alvo: int, golpe: AttackDef, tipo_mult: float
) -> float:
	var alvo := b.membro_ativo(lado_alvo)
	if chave(alvo) != "fruta_resiste" or parte(alvo, 1) != golpe.tipo:
		return 1.0
	if tipo_mult <= 1.0 and golpe.tipo != "normal":
		return 1.0
	consumir(b, lado_alvo, "%s comeu a fruta e enfraqueceu o golpe!" % b.nome_do_lado(lado_alvo))
	return 0.5


## Dano depois da Echarpe/Faixa do Foco: pode deixar o dono com 1 de vida.
static func dano_sobrevivido(b: BattleService, lado_alvo: int, dano: int) -> int:
	var alvo := b.membro_ativo(lado_alvo)
	if dano < alvo.vida_atual or alvo.vida_atual <= 1:
		return dano
	match chave(alvo):
		"echarpe_foco":
			if alvo.vida_atual == alvo.vida_maxima_efetiva():
				consumir(
					b,
					lado_alvo,
					"%s aguentou firme com a Echarpe do Foco!" % b.nome_do_lado(lado_alvo)
				)
				return alvo.vida_atual - 1
		"faixa_foco":
			if b.rng.randf() < CHANCE_FAIXA_FOCO:
				b.mensagens.append(
					"%s aguentou firme com a Faixa do Foco!" % b.nome_do_lado(lado_alvo)
				)
				return alvo.vida_atual - 1
	return dano


## Reações de quem levou um golpe que causou dano.
static func apos_receber_golpe(
	b: BattleService, lado_alvo: int, golpe: AttackDef, dano: int, tipo_mult: float
) -> void:
	var alvo := b.membro_ativo(lado_alvo)
	var lado_atacante := 1 - lado_alvo
	var atacante := b.membro_ativo(lado_atacante)
	if alvo == null or dano <= 0:
		return
	var c := chave(alvo)
	var p1 := parte(alvo, 1)
	var p2 := parte(alvo, 2)
	if not alvo.esta_desmaiado():
		match c:
			"balao":
				consumir(b, lado_alvo, "O Balão de %s estourou!" % b.nome_do_lado(lado_alvo))
			"apolice_fraqueza":
				if tipo_mult > 1.0:
					consumir(b, lado_alvo)
					b.mudar_estagio(lado_alvo, "atk", 2)
					b.mudar_estagio(lado_alvo, "spa", 2)
			"absorve":
				if p1 == golpe.tipo:
					consumir(b, lado_alvo)
					b.mudar_estagio(lado_alvo, p2, 1)
			"fruta_defesa":
				if p1 == golpe.categoria:
					consumir(b, lado_alvo)
					b.mudar_estagio(lado_alvo, p2, 1)
			"fruta_enigma":
				if tipo_mult > 1.0:
					consumir(b, lado_alvo)
					b.curar_membro(lado_alvo, int(alvo.vida_maxima_efetiva() / 4.0))
	if atacante == null or atacante.esta_desmaiado():
		return
	if c == "fruta_revida" and p1 == golpe.categoria:
		consumir(b, lado_alvo)
		_ferir(b, lado_atacante, 8, "foi ferido pela fruta")
	elif c == "capacete_rochoso" and golpe.categoria == "fisico":
		_ferir(b, lado_atacante, 6, "foi ferido pelo Capacete Rochoso")


## Efeitos em quem causou dano (Orbe da Vida, Sino de Concha, gema gasta).
static func apos_causar_dano(
	b: BattleService, lado: int, golpe: AttackDef, dano_total: int
) -> void:
	var atacante := b.membro_ativo(lado)
	if atacante == null or atacante.esta_desmaiado() or dano_total <= 0:
		return
	match chave(atacante):
		"gema":
			if parte(atacante, 1) == golpe.tipo:
				consumir(b, lado, "A gema de %s fortaleceu o golpe!" % b.nome_do_lado(lado))
		"orbe_vida":
			_ferir(b, lado, 10, "perdeu vida pelo Orbe da Vida")
		"sino_concha":
			b.curar_membro(lado, maxi(1, int(dano_total / 8.0)))


## Frutas que agem sozinhas (vida baixa, status, confusão). Chamada depois de
## dano, de status novo e no fim do turno.
static func verificar_frutas(b: BattleService, lado: int) -> void:
	var membro := b.membro_ativo(lado)
	if membro == null or membro.esta_desmaiado():
		return
	var vida_max := float(membro.vida_maxima_efetiva())
	var fracao_vida := membro.vida_atual / vida_max
	var p1 := parte(membro, 1)
	var p2 := parte(membro, 2)
	match chave(membro):
		"fruta_cura":
			if fracao_vida <= float(p2):
				consumir(b, lado)
				b.curar_membro(lado, maxi(1, int(vida_max * float(p1))))
		"fruta_cura_pontos":
			if fracao_vida <= float(p2):
				consumir(b, lado)
				b.curar_membro(lado, int(p1))
		"fruta_status":
			var alvo_status := p1
			if (
				membro.status != ""
				and (alvo_status == "todos" or membro.status.begins_with(alvo_status))
			):
				consumir(b, lado)
				membro.status = ""
				membro.turnos_sono = 0
				b.mensagens.append("%s está curado!" % b.nome_do_lado(lado))
		"fruta_confusao":
			if b.esta_confuso(lado):
				consumir(b, lado)
				b.curar_confusao(lado)
		"fruta_aperto":
			if fracao_vida <= LIMIAR_APERTO:
				var nome_stat := p1
				var delta := 1
				if nome_stat == "aleatorio":
					var opcoes: Array[String] = ["atk", "def", "spa", "spd", "spe"]
					nome_stat = opcoes[b.rng.randi_range(0, opcoes.size() - 1)]
					delta = 2
				consumir(b, lado)
				b.mudar_estagio(lado, nome_stat, delta)
		"fruta_critico", "fruta_precisao", "fruta_primeiro":
			if fracao_vida <= LIMIAR_APERTO:
				var efeito_fruta := chave(membro)
				consumir(b, lado)
				AcoesGo.aplicar_bonus_de_fruta(b, lado, efeito_fruta)


## Leppa: devolve 10 PP ao golpe que zerou (modo clássico com PP).
static func verificar_pp(b: BattleService, lado: int, golpe_id: String) -> void:
	var membro := b.membro_ativo(lado)
	if chave(membro) != "fruta_pp" or membro.pp_de(golpe_id) > 0:
		return
	consumir(b, lado)
	var maximo := AttackRegistry.get_ataque(golpe_id).pp
	membro.pp[golpe_id] = mini(maximo, 10)


## Fim do turno: Sobras, Lodo Negro, Orbes, Farpa Grudenta.
static func fim_do_turno(b: BattleService, lado: int) -> void:
	var membro := b.membro_ativo(lado)
	if membro == null or membro.esta_desmaiado():
		return
	match chave(membro):
		"sobras":
			if membro.vida_atual < membro.vida_maxima_efetiva():
				b.curar_membro(lado, maxi(1, int(membro.vida_maxima_efetiva() / 16.0)))
		"lodo_negro":
			if membro.tipos().has("poison"):
				if membro.vida_atual < membro.vida_maxima_efetiva():
					b.curar_membro(lado, maxi(1, int(membro.vida_maxima_efetiva() / 16.0)))
			else:
				_ferir(b, lado, 8, "foi ferido pelo Lodo Negro")
		"status_proprio":
			if membro.status == "":
				b.aplicar_status(lado, parte(membro, 1))
		"farpa_grudenta":
			_ferir(b, lado, 8, "foi ferido pela Farpa Grudenta")
	verificar_frutas(b, lado)


## Bloqueia queda de atributo causada pelo oponente (Amuleto Claro).
static func bloqueia_queda(membro: CreatureInstance) -> bool:
	return segura(membro, "amuleto_claro")


## Erva Branca: desfaz as quedas de atributo do dono, uma vez.
static func depois_de_queda(b: BattleService, lado: int) -> void:
	var membro := b.membro_ativo(lado)
	if not segura(membro, "erva_branca"):
		return
	consumir(b, lado)
	b.desfazer_quedas(lado)


static func protege_de_efeito_extra(membro: CreatureInstance) -> bool:
	return segura(membro, "capa_furtiva")


static func _ferir(b: BattleService, lado: int, divisor: int, texto: String) -> void:
	var membro := b.membro_ativo(lado)
	var dano := maxi(1, int(membro.vida_maxima_efetiva() / float(divisor)))
	membro.vida_atual = maxi(0, membro.vida_atual - dano)
	b.mensagens.append("%s %s!" % [b.nome_do_lado(lado), texto])
