class_name BattleScreen
extends CanvasLayer
## Tela de batalha por turnos 1x1 com equipes de até 6 (F8, ADR-040). Abre via
## EventBus.battle_started (selvagem) ou arena_challenge_started (treinador ou
## líder). Cada ação do jogador vira um turno do BattleService; a ação do
## oponente vem da IaBatalha, que decide sem ver a escolha do jogador.
##
## Troca voluntária, item, Poké Bola que falha e fuga que falha gastam o turno
## (o oponente age). Troca forçada (ativo desmaiado) é livre.

const NIVEL_SELVAGEM_PADRAO: int = 5
const LINHAS_LOG: int = 30  ## guardadas na rolagem do log
const LINHAS_VISIVEIS_LOG: int = 3  ## altura da caixa do log
## Tela mais estreita que isto (celular em pé) ganha o painel compacto (QA-026).
const LARGURA_TELA_ESTREITA: float = 600.0
## Tela deitada mais baixa que isto (celular deitado) ganha o painel compacto em
## duas colunas (QA-032).
const ALTURA_TELA_BAIXA: float = 600.0
const MARGEM_TELA: float = 8.0
const ALTURA_BOTAO_TOQUE: float = 44.0
## Na tela deitada mais baixa que ALTURA_TELA_BOTAO_TOQUE os botões ficam com
## ALTURA_BOTAO_MINIMA e a fonte com FONTE_TELA_MUITO_BAIXA, senão não cabem.
const ALTURA_TELA_BOTAO_TOQUE: float = 375.0
const ALTURA_BOTAO_MINIMA: float = 40.0
const FONTE_TELA_ESTREITA: int = 16  ## textos e botões do painel (o tema usa 18)
const FONTE_TELA_MUITO_BAIXA: int = 14
## Ordem em que o botão de Poké Bola lista as bolas da mochila.
const BOLAS_EM_ORDEM: Array[String] = ["poke_bola", "grande_bola", "ultra_bola", "bola_mestra"]
const MENSAGEM_FALHA_AO_SALVAR: String = (
	"Vitória! Mas não foi possível salvar o jogo, então a conclusão ainda não está gravada.\n"
	+ "Tente salvar de novo, ou saia sem ver os créditos."
)

## Persiste o jogo (devolve true se gravou). Vazio = usa `salvar_jogo` da cena
## principal; os testes injetam o próprio.
var salvador: Callable = Callable()
## Gerador da próxima batalha (testes injetam um com semente fixa).
var gerador: RandomNumberGenerator = null

var _batalha: BattleService
var _criatura_mundo: Creature
var _arena: ArenaDef
var _vitoria_inedita: bool = false  ## 1ª vitória contra o desafio final nesta partida (E0-3)
var _vitoria_tratada: bool = false
## A gravação da conclusão falhou: a batalha fica aberta, só com as duas saídas.
var _salvamento_pendente: bool = false
var _botao_tentar_salvar: Button
var _botao_sair_sem_creditos: Button
var _painel_escolha: GridContainer
var _aberto: bool = false
var _botoes_ataque: Array[Button] = []
var _linhas_log: Array[String] = []
var _inst_jogador_exibida: CreatureInstance
var _especie_jogador_exibida: String = ""
var _inst_selvagem_exibida: CreatureInstance
var _tela_pequena: bool = false  ## celular, em pé ou deitado
var _tela_deitada: bool = false  ## celular deitado: painel em duas colunas
var _altura_botao: float = 0.0
var _meia_largura_da_cena: float
var _topo_da_cena: float
var _fundo_arena_da_cena: float
var _tema_tela_pequena: Theme

@onready var _painel: PanelContainer = $Control/Painel
@onready var _colunas: BoxContainer = $Control/Painel/Margem/VBox
@onready var _acoes: GridContainer = $Control/Painel/Margem/VBox/Comandos/Acoes
@onready var _label_jogador: Label = $Control/Painel/Margem/VBox/Info/LabelJogador
@onready var _label_selvagem: Label = $Control/Painel/Margem/VBox/Info/LabelSelvagem
@onready var _barra_jogador: ProgressBar = $Control/Painel/Margem/VBox/Info/BarraJogador
@onready var _barra_selvagem: ProgressBar = $Control/Painel/Margem/VBox/Info/BarraSelvagem
@onready var _log: RichTextLabel = $Control/Painel/Margem/VBox/Info/Log
@onready var _arena_container: Control = $Control/ArenaContainer
@onready var _arena_3d: Arena3D = $Control/ArenaContainer/SubViewport/Arena3D
@onready var _label_status: Label = $Control/Painel/Margem/VBox/Comandos/LabelStatus
@onready var _grid_ataques: VBoxContainer = $Control/Painel/Margem/VBox/Comandos/GridAtaques
@onready var _botao_trocar: Button = $Control/Painel/Margem/VBox/Comandos/Acoes/BotaoTrocar
@onready var _botao_pocao: Button = $Control/Painel/Margem/VBox/Comandos/Acoes/BotaoPocao
@onready var _botao_cubo: Button = $Control/Painel/Margem/VBox/Comandos/Acoes/BotaoCubo
@onready var _botao_fugir: Button = $Control/Painel/Margem/VBox/Comandos/Acoes/BotaoFugir
@onready var _botao_fechar: Button = $Control/Painel/Margem/VBox/Comandos/BotaoFechar


func _ready() -> void:
	visible = false
	for i in range(4):
		var botao := Button.new()
		botao.pressed.connect(_ao_atacar.bind(i))
		_grid_ataques.add_child(botao)
		_botoes_ataque.append(botao)
	_painel_escolha = GridContainer.new()
	_painel_escolha.name = "PainelEscolha"
	_painel_escolha.visible = false
	_grid_ataques.get_parent().add_child(_painel_escolha)
	_grid_ataques.get_parent().move_child(_painel_escolha, _grid_ataques.get_index() + 1)
	_botao_cubo.text = "Poké Bola"
	_ajustar_altura_do_log()

	_botao_trocar.pressed.connect(_ao_trocar)
	_botao_pocao.pressed.connect(_ao_usar_pocao)
	_botao_cubo.pressed.connect(_ao_usar_bola)
	_botao_fugir.pressed.connect(_ao_fugir)
	_botao_fechar.pressed.connect(_fechar)
	_botao_tentar_salvar = _criar_botao_de_falha(
		"BotaoTentarSalvar", "Tentar salvar novamente", _ao_tentar_salvar_de_novo
	)
	_botao_sair_sem_creditos = _criar_botao_de_falha(
		"BotaoSairSemCreditos", "Sair sem créditos", _ao_sair_sem_creditos
	)
	_meia_largura_da_cena = _painel.offset_right
	_topo_da_cena = _painel.offset_top
	_fundo_arena_da_cena = _arena_container.anchor_bottom
	_tema_tela_pequena = Theme.new()
	_caber_na_tela()
	get_viewport().size_changed.connect(_caber_na_tela)
	_painel.resized.connect(_encaixar_arena)

	EventBus.battle_started.connect(_abrir)
	EventBus.arena_challenge_started.connect(_abrir_arena)


func _abrir(criatura: Creature) -> void:
	_criatura_mundo = criatura
	_arena = null
	var nivel_selvagem: int = criatura.nivel if criatura.nivel > 0 else NIVEL_SELVAGEM_PADRAO
	var selvagem := CreatureInstance.new(criatura.especie.especie_id, nivel_selvagem)
	_batalha = BattleService.new(GameState.equipe_cubelins, selvagem, _novo_gerador())
	_iniciar()


func _abrir_arena(arena_id: String) -> void:
	_criatura_mundo = null
	_arena = ArenaRegistry.get_arena(arena_id)
	_batalha = BattleService.new(
		GameState.equipe_cubelins, _arena.construir_equipe(), _novo_gerador()
	)
	_batalha.de_treinador = true
	_batalha.escolher_substituto_oponente = func(b: BattleService) -> int:
		return IaBatalha.escolher_substituto(b, _perfil_ia())
	_vitoria_inedita = false
	_salvamento_pendente = false
	for membro: CreatureInstance in _batalha.equipe_oponente:
		CadernoRegistro.registrar_vista(membro.especie_id)  ## E0-5
	_iniciar()


func _iniciar() -> void:
	_vitoria_tratada = false
	if not ModoCriativo.ativo():
		_batalha.bonus_xp = GameState.campanha.bonus_xp()
	_esconder_escolhas()
	_limpar_log()
	if _arena != null:
		_adicionar_log("%s quer batalhar!" % _arena.guardiao_nome)
		_adicionar_log(
			"%s enviou %s!" % [_arena.guardiao_nome, _batalha.oponente_ativo().nome_exibido()]
		)
	else:
		_adicionar_log("Um %s selvagem apareceu!" % _batalha.oponente_ativo().nome_exibido())
	_aberto = true
	visible = true
	GameState.abrir_tela("batalha")
	_atualizar()


func _novo_gerador() -> RandomNumberGenerator:
	if gerador != null:
		return gerador
	var novo := RandomNumberGenerator.new()
	novo.randomize()
	return novo


## Perfil da IA: selvagens agem ao acaso; treinadores e líderes jogam melhor.
func _perfil_ia() -> String:
	if _arena == null:
		return IaBatalha.FACIL
	if Campanha.eh_arena_de_campanha(_arena.arena_id):
		return GameState.campanha.perfil_ia()
	return IaBatalha.MEDIA


func _fechar() -> void:
	if _batalha != null and _batalha.resultado == BattleService.Resultado.DERROTA:
		_enviar_pro_refugio()
	if (
		_arena != null
		and _arena.arena_id == "coracao_dourado"
		and _batalha.resultado == BattleService.Resultado.VITORIA
		and _vitoria_inedita
	):
		if not _tentar_concluir_o_jogo():
			_atualizar()  ## mostra a falha com as duas saídas; a batalha segue aberta
			return
	_encerrar()


func _encerrar() -> void:
	_aberto = false
	visible = false
	_salvamento_pendente = false
	_inst_jogador_exibida = null
	_inst_selvagem_exibida = null
	_batalha = null
	_criatura_mundo = null
	_arena = null
	_esconder_escolhas()
	GameState.fechar_tela("batalha")
	EventBus.battle_ended.emit()


## Créditos só na 1ª vitória E só depois de a conclusão estar gravada no save
## (senão, voltar ao menu e continuar reabria os créditos). Devolve false se a
## gravação falhou: o registro da vitória (já feito, uma vez) fica como está e a
## tela espera "Tentar salvar novamente" ou "Sair sem créditos". Repetir a
## tentativa só regrava o jogo; não regista outra vitória nem premia de novo.
func _tentar_concluir_o_jogo() -> bool:
	if not _salvar_progresso():
		_salvamento_pendente = true
		return false
	_vitoria_inedita = false
	_salvamento_pendente = false
	EventBus.game_completed.emit()
	return true


func _ao_tentar_salvar_de_novo() -> void:
	if not _salvamento_pendente:
		return
	if _tentar_concluir_o_jogo():
		_encerrar()
	else:
		_atualizar()


## Sai sem créditos e sem dar a conclusão por gravada: o registro em memória é
## desfeito (senão um "Salvar" qualquer da pausa a gravaria sem ninguém ver os
## créditos) e uma vitória futura volta a valer como a primeira.
func _ao_sair_sem_creditos() -> void:
	if not _salvamento_pendente:
		return
	GameState.treinadores_vencidos.erase(_arena.arena_id)
	_vitoria_inedita = false
	EventBus.aviso.emit("Conclusão não salva. Vença o Guardião de novo para ver os créditos.")
	_encerrar()


func _criar_botao_de_falha(nome: String, texto: String, acao: Callable) -> Button:
	var botao := Button.new()
	botao.name = nome
	botao.text = texto
	botao.visible = false
	botao.pressed.connect(acao)
	_botao_fechar.get_parent().add_child(botao)
	return botao


func _salvar_progresso() -> bool:
	if salvador.is_valid():
		return bool(salvador.call())
	return SaveManager.salvar_pela_cena(get_tree().current_scene)


func _enviar_pro_refugio() -> void:
	## Derrota manda o jogador pro Refúgio, que já cura tudo (F9, ADR-022) —
	## sem perda de itens, só o trajeto de volta (docs/01-GDD.md §11). Dentro de
	## um ginásio com enfermeira, volta para o lado dela (auditoria QA-013).
	GameState.curar_no_refugio()
	var jogador := get_tree().get_first_node_in_group("player") as Player
	if jogador != null:
		jogador.global_position = _ponto_de_retorno(jogador.global_position)
		jogador.velocity = Vector3.ZERO


func _ponto_de_retorno(pos: Vector3) -> Vector3:
	var ginasio := get_tree().get_first_node_in_group(GinasioFisico.GRUPO) as GinasioFisico
	if ginasio != null:
		var perto := ginasio.posicao_perto_da_enfermeira(pos)
		if perto.is_finite():
			return perto
	return GameState.PONTO_REFUGIO


func _pode_agir() -> bool:
	if _batalha == null or _batalha.resultado != BattleService.Resultado.EM_ANDAMENTO:
		return false
	var jogador := _batalha.jogador_ativo()
	return jogador != null and not jogador.esta_desmaiado()


## Um turno completo: ação do jogador + ação da IA, depois log e animações.
func _jogar_turno(acao_jogador: Dictionary) -> void:
	var acao_oponente := IaBatalha.escolher_acao(_batalha, _perfil_ia())
	var vida_jogador := _vida_ativa(0)
	var vida_oponente := _vida_ativa(1)
	var jogador_antes := _batalha.jogador_ativo()
	var oponente_antes := _batalha.oponente_ativo()
	_batalha.executar_turno(acao_jogador, acao_oponente)
	for linha: String in _batalha.mensagens:
		_adicionar_log(linha)
	if _batalha.oponente_ativo() == oponente_antes and _vida_ativa(1) < vida_oponente:
		_arena_3d.investida(Arena3D.Lado.JOGADOR)
		_arena_3d.piscar_dano(Arena3D.Lado.OPONENTE)
	if _batalha.jogador_ativo() == jogador_antes and _vida_ativa(0) < vida_jogador:
		_arena_3d.investida(Arena3D.Lado.OPONENTE)
		_arena_3d.piscar_dano(Arena3D.Lado.JOGADOR)
	_tratar_vitoria_de_arena()
	if _batalha.precisa_trocar():
		_mostrar_troca(true)
	_atualizar()


func _vida_ativa(lado: int) -> int:
	var membro := _batalha.jogador_ativo() if lado == 0 else _batalha.oponente_ativo()
	return membro.vida_atual if membro != null else 0


func _ao_atacar(indice_ataque: int) -> void:
	if not _pode_agir():
		return
	var ativo := _batalha.jogador_ativo()
	if not ativo.tem_pp():
		_jogar_turno({"tipo": "golpe", "golpe": BattleService.GOLPE_LUTA})
		return
	if indice_ataque >= ativo.ataques_conhecidos.size():
		return
	var golpe_id: String = ativo.ataques_conhecidos[indice_ataque]
	if ativo.pp_de(golpe_id) <= 0:
		_adicionar_log("Não há PP para esse golpe!")
		return
	_jogar_turno({"tipo": "golpe", "golpe": golpe_id})


## Vitória contra o último membro: insígnia (líder) ou prêmio (treinador).
func _tratar_vitoria_de_arena() -> void:
	if _arena == null or _vitoria_tratada:
		return
	if _batalha.resultado != BattleService.Resultado.VITORIA:
		return
	_vitoria_tratada = true
	if Campanha.eh_arena_de_campanha(_arena.arena_id):
		_premiar_campanha()
		return
	if not _arena.da_insignia:
		_vitoria_inedita = not GameState.treinadores_vencidos.has(_arena.arena_id)
		_premiar_treinador()
	elif not GameState.tem_insignia(_arena.arena_id):
		GameState.conquistar_insignia(_arena.arena_id)
		_adicionar_log("Você conquistou a %s!" % ArenaRegistry.nome_da_insignia(_arena.arena_id))


## Ginásio ou treinador da campanha: insígnia e prêmio completo só na 1ª
## vitória; revanche paga uma fração, no máximo uma vez por dia de jogo.
func _premiar_campanha() -> void:
	if ModoCriativo.ativo():
		_adicionar_log("Treino no Criativo: sem prêmios nem insígnias.")
		return
	var id := _arena.arena_id
	var revanche_paga := Treinadores.revanche_liberada(id)
	Treinadores.registrar_vitoria(id)
	var premio := GameState.campanha.registrar_vitoria(id, revanche_paga)
	if _arena.da_insignia and not GameState.tem_insignia(id):
		GameState.conquistar_insignia(id)
		var tipo := id.trim_prefix(Campanha.PREFIXO_GINASIO)
		_adicionar_log("Você conquistou a %s!" % CatalogoGinasios.nome_da_insignia(tipo))
	var moedas := int(premio["moedas"])
	if moedas > 0:
		GameState.moedas += moedas
		_adicionar_log("Você ganhou %d moedas." % moedas)
	for item_id: String in premio["itens"]:
		LootSpawner.entregar_premio(item_id, int(premio["itens"][item_id]))
	if String(premio["trofeu"]) != "":
		_adicionar_log("Prêmio especial: %s!" % premio["trofeu"])
	EventBus.treinador_vencido.emit(id)


func _premiar_treinador() -> void:
	## Treinador de mundo (Ciclo 9, 9E): sem insígnia; recompensa uma vez por dia de jogo.
	var liberada := Treinadores.revanche_liberada(_arena.arena_id)
	Treinadores.registrar_vitoria(_arena.arena_id)
	EventBus.treinador_vencido.emit(_arena.arena_id)
	if not liberada:
		return
	for item_id: String in _arena.recompensa_itens:
		LootSpawner.entregar_premio(item_id, int(_arena.recompensa_itens[item_id]))


## Auditoria QA-009: a caixa do log mede LINHAS_VISIVEIS_LOG linhas exatas (a de
## baixo não sai cortada ao meio) e rola sozinha até a mais nova; as anteriores
## da batalha ficam na rolagem.
func _ajustar_altura_do_log() -> void:
	var fonte := _log.get_theme_font("normal_font")
	var linha := (
		fonte.get_height(_log.get_theme_font_size("normal_font_size"))
		+ _log.get_theme_constant("line_separation")
	)
	_log.custom_minimum_size.y = (
		LINHAS_VISIVEIS_LOG * linha + _log.get_theme_stylebox("normal").get_minimum_size().y
	)


## Auditoria QA-026: no celular em pé (375 px) o painel tinha a largura natural
## dos textos (526 px) e passava da tela. Em tela estreita ele ocupa a largura
## menos MARGEM_TELA, os textos e os botões quebram linha com fonte um pouco
## menor (cabe também na altura), as ações viram 2x2 e os botões têm
## ALTURA_BOTAO_TOQUE. Na tela larga (desktop e tablet) fica tudo como na cena.
##
## Auditoria QA-032: no celular deitado (812x375) o painel tinha 468 px de
## altura. Deitado, ele ocupa a largura toda e só a altura do conteúdo, em duas
## colunas: informações (1/3) e comandos (2/3, golpes inteiros numa linha e as
## 4 ações numa fileira). As escolhas ficam 2 por fileira (equipe de 6), o
## resultado vazio some durante a batalha e os golpes e ações apagados somem
## quando ela acaba. Na tela de 320 px de altura, fonte e botões um pouco menores.
## A arena 3D encolhe para a faixa acima do painel (_encaixar_arena).
func _caber_na_tela() -> void:
	var tela := get_viewport().get_visible_rect().size
	_tela_deitada = tela.y < ALTURA_TELA_BAIXA and tela.x > tela.y
	_tela_pequena = _tela_deitada or tela.x < LARGURA_TELA_ESTREITA
	var muito_baixa := _tela_deitada and tela.y < ALTURA_TELA_BOTAO_TOQUE
	_altura_botao = 0.0
	if _tela_pequena:
		_altura_botao = ALTURA_BOTAO_MINIMA if muito_baixa else ALTURA_BOTAO_TOQUE
	var fonte := FONTE_TELA_MUITO_BAIXA if muito_baixa else FONTE_TELA_ESTREITA
	for tipo: String in ["Label", "Button"]:
		_tema_tela_pequena.set_font_size("font_size", tipo, fonte)
	var meia := tela.x / 2.0 - MARGEM_TELA if _tela_pequena else _meia_largura_da_cena
	_painel.offset_left = -meia
	_painel.offset_right = meia
	_painel.offset_top = _painel.offset_bottom if _tela_deitada else _topo_da_cena
	_painel.theme = _tema_tela_pequena if _tela_pequena else null
	_colunas.vertical = not _tela_deitada
	for rotulo: Label in [_label_selvagem, _label_jogador, _label_status]:
		rotulo.autowrap_mode = (
			TextServer.AUTOWRAP_WORD_SMART if _tela_pequena else TextServer.AUTOWRAP_OFF
		)
	_acoes.columns = 2 if _tela_pequena and not _tela_deitada else 4
	_painel_escolha.columns = 2 if _tela_deitada else 1
	for botao: Node in _painel.find_children("*", "Button", true, false):
		_ajustar_botao(botao as Button)
	_encaixar_arena()


## Deitado, a arena ocupa só a faixa acima do painel (as criaturas não ficam
## cortadas atrás dele); nas outras telas fica com as medidas da cena.
func _encaixar_arena() -> void:
	_arena_container.anchor_bottom = 0.0 if _tela_deitada else _fundo_arena_da_cena
	_arena_container.offset_bottom = maxf(_painel.position.y, 1.0) if _tela_deitada else 0.0


func _ajustar_botao(botao: Button) -> void:
	botao.autowrap_mode = (
		TextServer.AUTOWRAP_WORD_SMART if _tela_pequena else TextServer.AUTOWRAP_OFF
	)
	botao.custom_minimum_size.y = _altura_botao
	if botao.get_parent() == _acoes:
		botao.size_flags_horizontal = (
			Control.SIZE_EXPAND_FILL if _tela_pequena else Control.SIZE_FILL
		)


func _limpar_log() -> void:
	_linhas_log.clear()
	_log.text = ""


func _adicionar_log(linha: String) -> void:
	_linhas_log.append(linha)
	while _linhas_log.size() > LINHAS_LOG:
		_linhas_log.remove_at(0)
	_log.text = "\n".join(_linhas_log)


func _indices_para_troca() -> Array[int]:
	var indices: Array[int] = []
	for i in range(_batalha.equipe.size()):
		if i != _batalha.indice_ativo and not _batalha.equipe[i].esta_desmaiado():
			indices.append(i)
	return indices


func _ao_trocar() -> void:
	if _batalha == null or _batalha.resultado != BattleService.Resultado.EM_ANDAMENTO:
		return
	_mostrar_troca(_batalha.precisa_trocar())


func _mostrar_troca(forcada: bool) -> void:
	var opcoes: Array[Dictionary] = []
	for i: int in _indices_para_troca():
		var membro := _batalha.equipe[i]
		(
			opcoes
			. append(
				{
					"texto":
					(
						"%s Nv.%d — HP %d/%d"
						% [
							membro.nome_exibido(),
							membro.nivel,
							membro.vida_atual,
							membro.vida_maxima_efetiva()
						]
					),
					"acao": _escolher_troca.bind(i),
				}
			)
		)
	_mostrar_escolhas(opcoes, not forcada)


func _escolher_troca(indice: int) -> void:
	_esconder_escolhas()
	if _batalha == null or _batalha.resultado != BattleService.Resultado.EM_ANDAMENTO:
		return
	if _batalha.precisa_trocar():
		## Troca forçada: o oponente já agiu ao derrubar o ativo.
		_batalha.mensagens.clear()
		_batalha.trocar_ativo(indice)
		for linha: String in _batalha.mensagens:
			_adicionar_log(linha)
		_atualizar()
		return
	_jogar_turno({"tipo": "troca", "indice": indice})


func _mostrar_escolhas(opcoes: Array[Dictionary], com_voltar: bool) -> void:
	_esconder_escolhas()
	for opcao: Dictionary in opcoes:
		var botao := Button.new()
		botao.text = String(opcao["texto"])
		botao.pressed.connect(opcao["acao"] as Callable)
		botao.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_ajustar_botao(botao)
		_painel_escolha.add_child(botao)
	if com_voltar:
		var voltar := Button.new()
		voltar.name = "BotaoVoltar"
		voltar.text = "Voltar"
		voltar.pressed.connect(_esconder_escolhas)
		voltar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_ajustar_botao(voltar)
		_painel_escolha.add_child(voltar)
	_painel_escolha.visible = true
	_grid_ataques.visible = false


func _esconder_escolhas() -> void:
	if _painel_escolha == null:
		return
	for filho: Node in _painel_escolha.get_children():
		_painel_escolha.remove_child(filho)
		filho.queue_free()
	_painel_escolha.visible = false
	_grid_ataques.visible = true


func _contar_item(item_id: String) -> int:
	return (
		GameState.inventario_hotbar.contar(item_id) + GameState.inventario_mochila.contar(item_id)
	)


func _consumir_item(item_id: String) -> bool:
	if GameState.inventario_hotbar.remover(item_id, 1):
		return true
	return GameState.inventario_mochila.remover(item_id, 1)


## Auditoria QA-015: todas as poções da mochila (não só a Poção de Cura), na
## ordem do ItemRegistry; cada uma cura o próprio cura_pontos.
func _pocoes_disponiveis() -> Array[String]:
	var lista: Array[String] = []
	for item_id: String in ItemRegistry.todos_os_ids():
		var def := ItemRegistry.get_item(item_id)
		if def.eh_pocao and def.cura_pontos > 0 and _contar_item(item_id) > 0:
			lista.append(item_id)
	return lista


func _ao_usar_pocao() -> void:
	if not _pode_agir():
		return
	var opcoes: Array[Dictionary] = []
	for pocao: String in _pocoes_disponiveis():
		var texto := "%s (%d)" % [ItemRegistry.get_item(pocao).nome, _contar_item(pocao)]
		opcoes.append({"texto": texto, "acao": _usar_pocao.bind(pocao)})
	_mostrar_escolhas(opcoes, true)


func _usar_pocao(pocao: String) -> void:
	_esconder_escolhas()
	if not _pode_agir() or not _consumir_item(pocao):
		return
	_jogar_turno({"tipo": "item", "cura": ItemRegistry.get_item(pocao).cura_pontos})


func _bolas_disponiveis() -> Array[String]:
	var lista: Array[String] = []
	for bola: String in BOLAS_EM_ORDEM:
		if _contar_item(bola) > 0:
			lista.append(bola)
	return lista


func _ao_usar_bola() -> void:
	if not _pode_agir() or _arena != null:
		return
	var opcoes: Array[Dictionary] = []
	for bola: String in _bolas_disponiveis():
		var def := ItemRegistry.get_item(bola)
		(
			opcoes
			. append(
				{
					"texto": "%s (%d)" % [def.nome if def != null else bola, _contar_item(bola)],
					"acao": _lancar_bola.bind(bola),
				}
			)
		)
	_mostrar_escolhas(opcoes, true)


func _lancar_bola(bola: String) -> void:
	_esconder_escolhas()
	_usar_bola_com_sorteio(bola, _batalha.rng.randf() if _batalha != null else 1.0)


func _usar_bola_com_sorteio(bola: String, sorteio: float) -> void:
	if not _pode_agir() or _arena != null:
		return
	if not _consumir_item(bola):
		return
	var alvo := _batalha.oponente_ativo()
	var sucesso := CaptureService.tentar_capturar(alvo, CaptureService.bonus_da_bola(bola), sorteio)
	_arena_3d.animar_captura(sucesso)
	var nome_bola := ItemRegistry.get_item(bola).nome
	if sucesso:
		_batalha.capturar()
		_adicionar_log("Peguei! %s foi capturado!" % alvo.especie_def().nome)
		alvo.registrar("Capturado com %s no Nv.%d" % [nome_bola, alvo.nivel])
		var vai_para_equipe := GameState.equipe_cubelins.size() < GameState.MAX_EQUIPE
		GameState.adicionar_cubelin(alvo)
		_adicionar_log(
			"Foi para a equipe." if vai_para_equipe else "Equipe cheia: foi para o depósito."
		)
		EventBus.creature_captured.emit(alvo.especie_id)
		if _criatura_mundo != null:
			_criatura_mundo.queue_free()
		_atualizar()
		return
	_adicionar_log("Ah, não! %s escapou da %s!" % [alvo.especie_def().nome, nome_bola])
	_jogar_turno({"tipo": "nada"})


func _ao_fugir() -> void:
	_fugir_com_sorteio(_batalha.rng.randf() if _batalha != null else 1.0)


func _fugir_com_sorteio(sorteio: float) -> void:
	if not _pode_agir() or _arena != null:
		return
	if _batalha.tentar_fugir(sorteio):
		_adicionar_log("Você fugiu em segurança!")
		_atualizar()
		return
	_adicionar_log("Não conseguiu fugir!")
	_jogar_turno({"tipo": "nada"})


func _process(_delta: float) -> void:
	if visible:
		_atualizar()


func _texto_membro(membro: CreatureInstance) -> String:
	var tipos: Array[String] = []
	for tipo: String in membro.tipos():
		tipos.append(TabelaTipos.nome(tipo))
	var texto := (
		"%s Nv.%d [%s] — HP %d/%d"
		% [
			membro.nome_exibido(),
			membro.nivel,
			"/".join(tipos),
			membro.vida_atual,
			membro.vida_maxima_efetiva()
		]
	)
	if membro.status != "":
		texto += " (%s)" % BattleService.NOMES_STATUS[membro.status]
	return texto


func _atualizar() -> void:
	if _batalha == null:
		return

	var jogador := _batalha.jogador_ativo()
	var pode_agir := _pode_agir()

	if jogador != null:
		_label_jogador.text = _texto_membro(jogador)
	var oponente := _batalha.oponente_ativo()
	_sincronizar_arena(jogador, oponente)
	_barra_selvagem.max_value = oponente.vida_maxima_efetiva()
	_barra_selvagem.value = oponente.vida_atual
	if jogador != null:
		_barra_jogador.max_value = jogador.vida_maxima_efetiva()
		_barra_jogador.value = jogador.vida_atual
	if _arena != null:
		_label_selvagem.text = (
			"%s (%d/%d): %s"
			% [
				_arena.guardiao_nome,
				_batalha.capazes_restantes_oponente(),
				_batalha.equipe_oponente.size(),
				_texto_membro(oponente)
			]
		)
	else:
		_label_selvagem.text = "Selvagem: " + _texto_membro(oponente)

	_atualizar_botoes_de_golpe(jogador, pode_agir)

	var em_andamento := _batalha.resultado == BattleService.Resultado.EM_ANDAMENTO
	var eh_arena := _arena != null
	## QA-032: deitado não cabem, junto do Fechar, os golpes e ações já apagados.
	var mostra_comandos := em_andamento or not _tela_deitada
	_acoes.visible = mostra_comandos
	_grid_ataques.visible = mostra_comandos and not _painel_escolha.visible
	_botao_trocar.disabled = not em_andamento or _indices_para_troca().is_empty()
	_botao_pocao.disabled = not pode_agir or _pocoes_disponiveis().is_empty()
	_botao_cubo.visible = not eh_arena
	_botao_cubo.disabled = not pode_agir or _bolas_disponiveis().is_empty()
	_botao_fugir.visible = not eh_arena
	_botao_fugir.disabled = not pode_agir

	_botao_fechar.visible = not em_andamento and not _salvamento_pendente
	_botao_tentar_salvar.visible = _salvamento_pendente
	_botao_sair_sem_creditos.visible = _salvamento_pendente
	_label_status.text = MENSAGEM_FALHA_AO_SALVAR if _salvamento_pendente else _texto_resultado()
	_label_status.visible = _label_status.text != "" or not _tela_deitada

	if _batalha.resultado == BattleService.Resultado.VITORIA and _criatura_mundo != null:
		EventBus.creature_defeated.emit(oponente.especie_id)
		if is_instance_valid(_criatura_mundo):
			_criatura_mundo.queue_free()
		_criatura_mundo = null


func _atualizar_botoes_de_golpe(jogador: CreatureInstance, pode_agir: bool) -> void:
	var sem_pp := jogador != null and not jogador.tem_pp()
	for i in range(4):
		var botao: Button = _botoes_ataque[i]
		if sem_pp and i == 0:
			botao.text = "Struggle (sem PP)"
			botao.visible = true
			botao.disabled = not pode_agir
		elif not sem_pp and jogador != null and i < jogador.ataques_conhecidos.size():
			var golpe_id: String = jogador.ataques_conhecidos[i]
			var ataque := AttackRegistry.get_ataque(golpe_id)
			botao.text = (
				"%s (%s) PP %d/%d"
				% [ataque.nome, TabelaTipos.nome(ataque.tipo), jogador.pp_de(golpe_id), ataque.pp]
			)
			botao.visible = true
			botao.disabled = not pode_agir or jogador.pp_de(golpe_id) <= 0
		else:
			botao.visible = false


func _sincronizar_arena(jogador: CreatureInstance, oponente: CreatureInstance) -> void:
	## Remonta as criaturas 3D só quando mudam (troca, próximo do treinador);
	## mesma instância com espécie nova é evolução e ganha o flash.
	if jogador != null:
		if jogador != _inst_jogador_exibida:
			_arena_3d.trocar_corpo(Arena3D.Lado.JOGADOR, jogador.especie_def())
		elif jogador.especie_id != _especie_jogador_exibida:
			_arena_3d.evoluir_jogador(jogador.especie_def())
		_inst_jogador_exibida = jogador
		_especie_jogador_exibida = jogador.especie_id
	if oponente != _inst_selvagem_exibida:
		_arena_3d.trocar_corpo(Arena3D.Lado.OPONENTE, oponente.especie_def())
		_inst_selvagem_exibida = oponente


func _texto_resultado() -> String:
	match _batalha.resultado:
		BattleService.Resultado.VITORIA:
			return "Vitória!"
		BattleService.Resultado.DERROTA:
			return "Seus Pokémon desmaiaram..."
		BattleService.Resultado.FUGIU:
			return "Fugiu da batalha."
		BattleService.Resultado.CAPTUROU:
			return "Pokémon capturado!"
		_:
			return ""
