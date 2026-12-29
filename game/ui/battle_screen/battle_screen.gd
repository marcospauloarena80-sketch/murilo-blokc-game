class_name BattleScreen
extends CanvasLayer
# gdlint: disable=max-file-lines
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
const MENSAGEM_FALHA_AO_SALVAR: String = (
	"Vitória! Mas não foi possível salvar o jogo, então a conclusão ainda não está gravada.\n"
	+ "Tente salvar de novo, ou saia sem ver os créditos."
)
## Fase de captura (ADR-060): cada bola errada tem esta chance de o selvagem fugir.
const CHANCE_FUGA_NA_CAPTURA: float = 0.25
## Batalha no local (ADR-060): o palco fica do tamanho real x 1,6.
const ESCALA_LOCAL: float = 1.6
## Tela cheia (BATALHA-UI): margem das placas na tela larga e largura máxima
## do painel de ações; placas dos combatentes.
const MARGEM_TELA_LARGA: float = 16.0
const MEIA_LARGURA_MAX_PAINEL: float = 560.0
const LARGURA_PLACA: float = 360.0
const LARGURA_PLACA_LIDER: float = 620.0
## Batalha de líder (estilo raid): efeitos maiores.
const INTENSIDADE_LIDER: float = 1.45
const FRASES_LIDER: Array[String] = [
	"Meu time de tipo %s treinou muito para este dia. Mostre do que você é capaz!",
	"Bem-vindo ao meu ginásio! Aqui o tipo %s manda. Pronto?",
	"Só quem vence o tipo %s leva a insígnia deste ginásio!",
]

## Persiste o jogo (devolve true se gravou). Vazio = usa `salvar_jogo` da cena
## principal; os testes injetam o próprio.
var salvador: Callable = Callable()
## Gerador da próxima batalha (testes injetam um com semente fixa).
var gerador: RandomNumberGenerator = null
## Dados da última entrada de líder mostrada (testes e relatório).
var ultima_intro: Dictionary = {}

var _batalha: BattleService
var _criatura_mundo: Creature
var _arena: ArenaDef
var _vitoria_inedita: bool = false  ## 1ª vitória contra o desafio final nesta partida (E0-3)
var _vitoria_tratada: bool = false
## A batalha já entrou no contador de 10 batalhas selvagens (uma vez só).
var _fim_contabilizado: bool = false
## Fase de captura (ADR-060, estilo GO): selvagem vencido fica enfraquecido em
## campo e o jogador lança bolas; cada erro tem 25% de chance de ele fugir.
var _fase_captura: bool = false
## Onde o encontro selvagem aconteceu (o mundo some com a criatura vencida).
var _local_encontro: Vector3 = Vector3.INF
var _botao_escudo: Button
var _mira: CapturaOverlay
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
var _tema_tela_pequena: Theme
## Batalha de líder (estilo raid): entrada, placa destacada e recompensas.
var _intro: IntroLider
var _intro_ativa: bool = false
var _tela_recompensa: TelaRecompensa
var _recompensas: Array[String] = []
var _membro_da_barra: Array[CreatureInstance] = [null, null]

@onready var _painel: PanelContainer = $Control/Painel
@onready var _colunas: BoxContainer = $Control/Painel/Margem/VBox
@onready var _acoes: GridContainer = $Control/Painel/Margem/VBox/Comandos/Acoes
@onready var _placa_oponente: PanelContainer = $Control/PlacaOponente
@onready var _placa_jogador: PanelContainer = $Control/PlacaJogador
@onready var _label_treinador: Label = $Control/PlacaOponente/Margem/VBox/LabelTreinador
@onready var _label_selvagem: Label = $Control/PlacaOponente/Margem/VBox/Linha/LabelSelvagem
@onready var _label_nivel_oponente: Label = _placa_oponente.find_child("LabelNivelOponente")
@onready var _label_tipos_oponente: Label = _placa_oponente.find_child("LabelTiposOponente")
@onready var _label_estado_oponente: Label = _placa_oponente.find_child("LabelEstadoOponente")
@onready var _label_equipe_oponente: Label = _placa_oponente.find_child("LabelEquipeOponente")
@onready var _barra_selvagem: ProgressBar = $Control/PlacaOponente/Margem/VBox/BarraSelvagem
@onready var _label_jogador: Label = $Control/PlacaJogador/Margem/VBox/Linha/LabelJogador
@onready var _label_nivel_jogador: Label = _placa_jogador.find_child("LabelNivelJogador")
@onready var _label_vida_jogador: Label = _placa_jogador.find_child("LabelVidaJogador")
@onready var _label_estado_jogador: Label = _placa_jogador.find_child("LabelEstadoJogador")
@onready var _barra_jogador: ProgressBar = $Control/PlacaJogador/Margem/VBox/BarraJogador
@onready var _log: RichTextLabel = $Control/Painel/Margem/VBox/Info/Log
@onready var _arena_container: Control = $Control/ArenaContainer
@onready var _arena_3d: Arena3D = $Control/ArenaContainer/SubViewport/Arena3D
@onready var _label_status: Label = $Control/Painel/Margem/VBox/Comandos/LabelStatus
@onready var _grid_ataques: GridContainer = $Control/Painel/Margem/VBox/Comandos/GridAtaques
@onready var _dica_golpes: Label = $Control/Painel/Margem/VBox/Comandos/DicaGolpes
@onready var _botao_trocar: Button = $Control/Painel/Margem/VBox/Comandos/Acoes/BotaoTrocar
@onready var _botao_pocao: Button = $Control/Painel/Margem/VBox/Comandos/Acoes/BotaoPocao
@onready var _botao_cubo: Button = $Control/Painel/Margem/VBox/Comandos/Acoes/BotaoCubo
@onready var _botao_fugir: Button = $Control/Painel/Margem/VBox/Comandos/Acoes/BotaoFugir
@onready var _botao_fechar: Button = $Control/Painel/Margem/VBox/Comandos/BotaoFechar


func _ready() -> void:
	visible = false
	for i in range(4):
		var botao := Button.new()
		botao.name = "BotaoGolpe%d" % i
		botao.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		botao.pressed.connect(_ao_atacar.bind(i))
		HudBatalha.barra_de_energia(botao)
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
	_botao_escudo = Button.new()
	_botao_escudo.name = "BotaoEscudo"
	_botao_escudo.pressed.connect(_ao_usar_escudo)
	_botao_pocao.add_sibling(_botao_escudo)
	_acoes.columns = 5  ## Trocar, Poção, Escudo, Poké Bola, Fugir numa linha só
	_botao_escudo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_dica_golpes.text = (
		"Golpes equipados · troque no Laboratório com o Disco de Golpe Rápido"
		+ " ou o Disco de Super Golpe"
	)
	_estilizar_hud()
	_botao_fechar.pressed.connect(_fechar)
	_botao_tentar_salvar = _criar_botao_de_falha(
		"BotaoTentarSalvar", "Tentar salvar novamente", _ao_tentar_salvar_de_novo
	)
	_botao_sair_sem_creditos = _criar_botao_de_falha(
		"BotaoSairSemCreditos", "Sair sem créditos", _ao_sair_sem_creditos
	)
	_tema_tela_pequena = Theme.new()
	_caber_na_tela()
	get_viewport().size_changed.connect(_caber_na_tela)
	_painel.resized.connect(_posicionar_placas)
	_placa_oponente.resized.connect(_posicionar_placas)
	_arena_3d.efeitos.impacto.connect(_ao_impacto)

	EventBus.battle_started.connect(_abrir)
	EventBus.arena_challenge_started.connect(_abrir_arena)


func _abrir(criatura: Creature) -> void:
	_sair_do_palco()
	_criatura_mundo = criatura
	_arena = null
	var nivel_selvagem: int = criatura.nivel if criatura.nivel > 0 else NIVEL_SELVAGEM_PADRAO
	var selvagem := CreatureInstance.new(criatura.especie.especie_id, nivel_selvagem)
	_batalha = BattleService.new(GameState.equipe_cubelins, selvagem, _novo_gerador())
	_local_encontro = criatura.global_position
	_entrar_no_local(criatura.global_position)
	criatura.visible = false  ## o corpo da arena toma o lugar dele, ali mesmo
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
	_local_encontro = Vector3.INF
	_entrar_no_palco(arena_id)
	if not _arena_3d.no_palco:
		## Treinador fora do ginásio: a batalha acontece ali, à frente do jogador.
		var jogador := get_tree().get_first_node_in_group("player") as Node3D
		## Dentro de um ginásio fora do campo: palco padrão (ADR-055).
		if jogador != null and not _dentro_de_ginasio(jogador.global_position):
			var frente := -jogador.global_transform.basis.z
			frente.y = 0.0
			_entrar_no_local(jogador.global_position + frente.normalized() * 5.0)
	_iniciar()
	if _eh_lider():
		_preparar_lider()


func _dentro_de_ginasio(pos: Vector3) -> bool:
	return PlantaGinasio.terreno_de_algum(floori(pos.x), floori(pos.z))


## ADR-055: desafio começado dentro da arena monumental acontece no campo de
## verdade: a Arena3D vai para o centro do campo e o jogador para a área do
## desafiante, de frente para o líder; os telões passam a mostrar a batalha.
func _entrar_no_palco(arena_id: String) -> void:
	_sair_do_palco()
	var jogador := get_tree().get_first_node_in_group("player") as Node3D
	var ginasio := get_tree().get_first_node_in_group(GinasioFisico.GRUPO) as GinasioFisico
	if jogador == null or ginasio == null:
		return
	var palco := ginasio.palco_da_arena(arena_id, jogador.global_position)
	if palco.is_empty():
		return
	_arena_3d.entrar_no_palco(palco["base"])
	var frente: Vector3 = palco["frente"]
	jogador.global_position = palco["desafiante"]
	jogador.rotation.y = atan2(-frente.x, -frente.z)
	if jogador is CharacterBody3D:
		(jogador as CharacterBody3D).velocity = Vector3.ZERO


func _base_do_local(alvo: Vector3, frente: Vector3) -> Transform3D:
	var base := Basis(frente, Vector3.UP, frente.cross(Vector3.UP))
	var centro := alvo - frente * Arena3D.POS_OPONENTE.x * ESCALA_LOCAL
	return Transform3D(base.scaled(Vector3.ONE * ESCALA_LOCAL), centro)


## Gira o palco em volta do selvagem (8 direções, começando pela do jogador)
## até achar um lado sem casa/árvore no meio nem na frente da câmera.
func _frente_mais_livre(alvo: Vector3, frente: Vector3) -> Vector3:
	var melhor := frente
	var nota_melhor := -1.0
	for passo in range(8):
		var tentativa := frente.rotated(Vector3.UP, passo * PI / 4.0)
		_arena_3d.entrar_no_palco(_base_do_local(alvo, tentativa))
		var nota := _arena_3d.espaco_livre()
		if nota >= 0.999:
			return tentativa
		if nota > nota_melhor + 0.01:
			nota_melhor = nota
			melhor = tentativa
	return melhor


## Batalha no lugar do encontro (ADR-060): sem trocar de cenário, a arena vai
## para o chão entre o jogador e o oponente — o Pokémon dele onde ele estava,
## o do jogador à frente do treinador — e a câmera enquadra os dois.
func _entrar_no_local(alvo: Vector3) -> void:
	_sair_do_palco()
	var jogador := get_tree().get_first_node_in_group("player") as Node3D
	if jogador == null or not jogador.is_inside_tree():
		return
	var frente := alvo - jogador.global_position
	frente.y = 0.0
	if frente.length_squared() < 0.01:
		frente = -jogador.global_transform.basis.z
		frente.y = 0.0
	frente = _frente_mais_livre(alvo, frente.normalized())
	var meia := Arena3D.POS_OPONENTE.x * ESCALA_LOCAL
	var centro := alvo - frente * meia
	_arena_3d.entrar_no_palco(_base_do_local(alvo, frente))
	_arena_3d.desobstruir_camera()
	var atras := centro - frente * (meia + 1.8)
	jogador.global_position = Vector3(atras.x, maxf(jogador.global_position.y, alvo.y), atras.z)
	jogador.rotation.y = atan2(-frente.x, -frente.z)
	if jogador is CharacterBody3D:
		(jogador as CharacterBody3D).velocity = Vector3.ZERO


func _sair_do_palco() -> void:
	if not _arena_3d.no_palco:
		return
	_arena_3d.sair_do_palco()
	for placar: Node in get_tree().get_nodes_in_group(PlacarArena.GRUPO):
		(placar as PlacarArena).encerrar_batalha()


func _iniciar() -> void:
	_vitoria_tratada = false
	_fim_contabilizado = false
	_fase_captura = false
	_limpar_modo_lider()
	_membro_da_barra = [null, null]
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
	var origem := _ocultar_companheiro()
	_atualizar()
	if origem.is_finite():
		_arena_3d.entrar_de(Arena3D.Lado.JOGADOR, origem)


## Consolidação 2, B-006: um só Pokémon visível. Esconde o companheiro do mundo
## e devolve onde ele estava (INF = sem entrada), para o corpo da arena sair
## dali quando é o mesmo Pokémon que começa a batalha.
func _ocultar_companheiro() -> Vector3:
	var comp := get_tree().get_first_node_in_group(Companheiro.GRUPO) as Companheiro
	if comp == null:
		return Vector3.INF
	var origem := Vector3.INF
	var amigo := comp.criatura
	if is_instance_valid(amigo) and amigo.visible and amigo.instancia == _batalha.jogador_ativo():
		origem = amigo.global_position
	comp.ocultar_em_batalha(true)
	return origem


func _mostrar_companheiro() -> void:
	var comp := get_tree().get_first_node_in_group(Companheiro.GRUPO) as Companheiro
	if comp != null:
		comp.ocultar_em_batalha(false)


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
	_fechar_mira()
	_fase_captura = false
	if is_instance_valid(_criatura_mundo) and not _criatura_mundo.is_queued_for_deletion():
		_criatura_mundo.visible = true
	_aberto = false
	visible = false
	_salvamento_pendente = false
	_inst_jogador_exibida = null
	_inst_selvagem_exibida = null
	_batalha = null
	_criatura_mundo = null
	_arena = null
	_esconder_escolhas()
	_limpar_modo_lider()
	_sair_do_palco()
	_mostrar_companheiro()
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
	if _intro_ativa:
		return false
	var jogador := _batalha.jogador_ativo()
	return jogador != null and not jogador.esta_desmaiado()


## Um turno completo: ação do jogador + ação da IA, depois log e animações.
func _jogar_turno(acao_jogador: Dictionary) -> void:
	var acao_oponente := IaBatalha.escolher_acao(_batalha, _perfil_ia())
	var nomes: Array[String] = [_batalha._nome(0), _batalha._nome(1)]
	var golpes: Array[String] = [
		_batalha.golpe_da_acao(0, acao_jogador), _batalha.golpe_da_acao(1, acao_oponente)
	]
	_batalha.executar_turno(acao_jogador, acao_oponente)
	for linha: String in _batalha.mensagens:
		_adicionar_log(linha)
	_animar_golpes_do_turno(nomes, golpes)
	_contabilizar_fim()
	_tratar_vitoria_de_arena()
	if _batalha.precisa_trocar():
		_mostrar_troca(true)
	_atualizar()


## Cada "X usou Y!" do turno vira a animação própria do golpe (BATALHA-UI),
## na ordem em que aconteceram; erro/proteção = sem impacto.
func _animar_golpes_do_turno(nomes: Array[String], golpes: Array[String]) -> void:
	var linhas := _batalha.mensagens
	for i in range(linhas.size()):
		for lado: int in [0, 1]:
			if not linhas[i].begins_with(nomes[lado] + " usou "):
				continue
			var golpe_id := golpes[lado]
			var ataque := AttackRegistry.get_ataque(golpe_id)
			if ataque == null or not linhas[i].ends_with(" %s!" % ataque.nome):
				golpe_id = BattleService.GOLPE_LUTA
			var seguinte := linhas[i + 1] if i + 1 < linhas.size() else ""
			var falhou := (
				seguinte.contains("errou")
				or seguinte.contains("se protegeu do golpe")
				or seguinte.begins_with("Mas falhou")
				or seguinte.begins_with("Não afetou")
			)
			_arena_3d.animar_golpe(lado, golpe_id, not falhou)


## Estilo GO (frente MOTOR, 08/nov): botão 0 = ataque rápido (ganha energia),
## botão 1 = super ataque (gasta energia; sem energia o botão fica apagado).
func _ao_atacar(indice_ataque: int) -> void:
	if not _pode_agir():
		return
	if indice_ataque == 1:
		if not _batalha.pode_usar_super(0):
			_adicionar_log("Falta energia para o super ataque!")
			return
		_jogar_turno({"tipo": "super"})
		return
	if indice_ataque == 0:
		_jogar_turno({"tipo": "rapido"})


## Vitória contra o último membro: insígnia (líder) ou prêmio (treinador).
## Regra das 10 batalhas (ADR-060): quando o resultado fecha, conta a batalha
## selvagem para quem esteve em campo e evolui quem completou o contador e já
## tem o nível. Roda antes de _atualizar para a arena mostrar o flash.
func _contabilizar_fim() -> void:
	if _fim_contabilizado or _batalha.resultado == BattleService.Resultado.EM_ANDAMENTO:
		return
	_fim_contabilizado = true
	_abrir_fase_de_captura()
	_animar_fim()
	if (
		_arena == null
		and (
			_batalha.resultado
			in [BattleService.Resultado.VITORIA, BattleService.Resultado.CAPTUROU]
		)
	):
		Insignias.registrar(GameState.medalhas, Insignias.SELVAGENS)  ## medalha Desafiante
	for membro: CreatureInstance in ContadorEvolucao.registrar_batalha(_batalha, _arena == null):
		_adicionar_log(
			(
				"%s: %d/%d batalhas selvagens."
				% [
					membro.nome_exibido(),
					membro.batalhas_selvagens,
					CreatureInstance.BATALHAS_NECESSARIAS
				]
			)
		)
	for membro: CreatureInstance in ContadorEvolucao.oferecer_equipe():
		_adicionar_log(
			"%s já pode evoluir! O aviso aparece ao fim da batalha." % membro.nome_exibido()
		)


func _abrir_fase_de_captura() -> void:
	if _arena != null or _batalha.resultado != BattleService.Resultado.VITORIA:
		return
	var alvo := _batalha.oponente_ativo()
	alvo.vida_atual = 1  ## enfraquecido, não desmaiado: dá para capturar
	_fase_captura = true
	_adicionar_log(
		"%s está enfraquecido! Lance uma Poké Bola para capturar." % alvo.especie_def().nome
	)


## Vitória: o vencedor comemora; derrota: o Pokémon do jogador cai.
func _animar_fim() -> void:
	match _batalha.resultado:
		BattleService.Resultado.VITORIA:
			_arena_3d.comemorar(Arena3D.Lado.JOGADOR)
			if _arena != null:
				_arena_3d.desmaiar(Arena3D.Lado.OPONENTE)
		BattleService.Resultado.DERROTA:
			_arena_3d.desmaiar(Arena3D.Lado.JOGADOR)
			_arena_3d.comemorar(Arena3D.Lado.OPONENTE)


func _ao_usar_escudo() -> void:
	if not _pode_agir() or _batalha.escudos_restantes() <= 0:
		return
	_arena_3d.escudo(Arena3D.Lado.JOGADOR, _batalha.fator_do_proximo_escudo())
	_jogar_turno({"tipo": "escudo"})


func _tratar_vitoria_de_arena() -> void:
	if _arena == null or _vitoria_tratada:
		return
	if _batalha.resultado != BattleService.Resultado.VITORIA:
		return
	_vitoria_tratada = true
	_recompensas.clear()
	if Campanha.eh_arena_de_campanha(_arena.arena_id):
		_premiar_campanha()
	elif not _arena.da_insignia:
		_vitoria_inedita = not GameState.treinadores_vencidos.has(_arena.arena_id)
		_premiar_treinador()
	elif not GameState.tem_insignia(_arena.arena_id):
		GameState.conquistar_insignia(_arena.arena_id)
		var insignia := ArenaRegistry.nome_da_insignia(_arena.arena_id)
		_adicionar_log("Você conquistou a %s!" % insignia)
		_recompensas.append(insignia)
	if _eh_lider():
		_mostrar_recompensas()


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
		_recompensas.append(CatalogoGinasios.nome_da_insignia(tipo))
	var moedas := int(premio["moedas"])
	if moedas > 0:
		GameState.moedas += moedas
		_adicionar_log("Você ganhou %d moedas." % moedas)
		_recompensas.append("%d moedas" % moedas)
	for item_id: String in premio["itens"]:
		LootSpawner.entregar_premio(item_id, int(premio["itens"][item_id]))
		_recompensas.append(_texto_item(item_id, int(premio["itens"][item_id])))
	if String(premio["trofeu"]) != "":
		_adicionar_log("Prêmio especial: %s!" % premio["trofeu"])
		_recompensas.append("Prêmio especial: %s" % premio["trofeu"])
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


## Tela cheia (BATALHA-UI, 08/nov/2026): a Arena3D ocupa a tela inteira e a
## HUD fica por cima, como num jogo de Pokémon — placa do oponente no canto de
## cima, placa do jogador acima do painel (deitado: as duas em cima) e o painel
## de ações embaixo (log + golpes 2x2 + ações). Herdado das auditorias QA-026
## e QA-032: no celular (em pé ou deitado) os textos quebram linha com fonte
## menor, os botões têm ALTURA_BOTAO_TOQUE (ALTURA_BOTAO_MINIMA na tela de
## 320 px) e os golpes/ações apagados somem quando a batalha acaba.
func _caber_na_tela() -> void:
	var tela := get_viewport().get_visible_rect().size
	_tela_deitada = tela.y < ALTURA_TELA_BAIXA and tela.x > tela.y
	_tela_pequena = _tela_deitada or tela.x < LARGURA_TELA_ESTREITA
	var muito_baixa := _tela_deitada and tela.y < ALTURA_TELA_BOTAO_TOQUE
	_altura_botao = ALTURA_BOTAO_TOQUE
	if _tela_pequena and muito_baixa:
		_altura_botao = ALTURA_BOTAO_MINIMA
	var fonte := FONTE_TELA_MUITO_BAIXA if muito_baixa else FONTE_TELA_ESTREITA
	for tipo: String in ["Label", "Button", "RichTextLabel"]:
		_tema_tela_pequena.set_font_size("font_size", tipo, fonte)
	_tema_tela_pequena.set_font_size("normal_font_size", "RichTextLabel", fonte)
	var tema := _tema_tela_pequena if _tela_pequena else null
	for no: Control in [_painel, _placa_oponente, _placa_jogador]:
		no.theme = tema
	var margem := MARGEM_TELA if _tela_pequena else MARGEM_TELA_LARGA
	var meia := minf(tela.x / 2.0 - margem, MEIA_LARGURA_MAX_PAINEL)
	_painel.offset_left = -meia
	_painel.offset_right = meia
	_painel.offset_top = -margem
	_painel.offset_bottom = -margem
	_colunas.vertical = tela.x < LARGURA_TELA_ESTREITA
	(_colunas.get_node("Comandos") as Control).size_flags_stretch_ratio = (
		2.6 if _tela_deitada else 1.5
	)
	_compactar_placas()
	_log.visible = true
	for rotulo: Label in [_label_status, _dica_golpes]:
		rotulo.autowrap_mode = (
			TextServer.AUTOWRAP_WORD_SMART if _tela_pequena else TextServer.AUTOWRAP_OFF
		)
	_acoes.columns = 3 if tela.x < LARGURA_TELA_ESTREITA else 5  ## + Escudo (ADR-060)
	_painel_escolha.columns = 2 if _tela_deitada or not _tela_pequena else 1
	for botao: Node in _painel.find_children("*", "Button", true, false):
		_ajustar_botao(botao as Button)
	_ajustar_altura_do_log()
	if _tela_deitada:
		_log.custom_minimum_size.y = _log.custom_minimum_size.y * 2.0 / 3.0  ## 2 linhas
	_arena_3d.ajustar_enquadramento(tela)
	_posicionar_placas()


## Celular: placas mais baixas (margens e fontes menores; deitado, sem a
## linha "Pokémon selvagem"/treinador, que o líder mantém).
func _compactar_placas() -> void:
	var vertical := 4 if _tela_pequena else 8
	for placa: Control in [_placa_oponente, _placa_jogador]:
		var margem := placa.get_node("Margem") as MarginContainer
		margem.add_theme_constant_override("margin_top", vertical)
		margem.add_theme_constant_override("margin_bottom", vertical + 2)
		(margem.get_node("VBox") as VBoxContainer).add_theme_constant_override(
			"separation", 2 if _tela_pequena else 4
		)
	var nome := 17 if _tela_pequena else 20
	_label_jogador.add_theme_font_size_override("font_size", nome)
	if not _eh_lider():
		_label_selvagem.add_theme_font_size_override("font_size", nome)
	_label_treinador.visible = not _tela_deitada or _eh_lider()


## Placas dos combatentes (chamado também quando o painel muda de altura).
func _posicionar_placas() -> void:
	var tela := get_viewport().get_visible_rect().size
	var margem := MARGEM_TELA if _tela_pequena else MARGEM_TELA_LARGA
	var em_pe := tela.x < LARGURA_TELA_ESTREITA
	var lider := _eh_lider()
	var largura_op := LARGURA_PLACA_LIDER if lider else LARGURA_PLACA
	var largura_jog := LARGURA_PLACA
	if em_pe:
		largura_op = tela.x - 2.0 * margem
		largura_jog = largura_op
	elif _tela_deitada:
		largura_op = minf(largura_op, tela.x * (0.52 if lider else 0.42))
		largura_jog = minf(largura_jog, tela.x * 0.4)
	else:
		largura_op = minf(largura_op, tela.x - 2.0 * margem)
	## Oponente: canto de cima à esquerda (líder: em cima, no centro e larga).
	var centro := lider and not em_pe and not _tela_deitada
	_ancorar(_placa_oponente, Vector2(0.5 if centro else 0.0, 0.0))
	_placa_oponente.offset_left = -largura_op / 2.0 if centro else margem
	_placa_oponente.offset_right = _placa_oponente.offset_left + largura_op
	_placa_oponente.offset_top = margem
	_placa_oponente.offset_bottom = margem
	## Jogador: acima do painel, à direita (deitado: canto de cima à direita).
	if _tela_deitada:
		_ancorar(_placa_jogador, Vector2(1.0, 0.0))
		_placa_jogador.grow_vertical = Control.GROW_DIRECTION_END
		_placa_jogador.offset_top = margem
		_placa_jogador.offset_bottom = margem
	else:
		_ancorar(_placa_jogador, Vector2(1.0, 1.0))
		_placa_jogador.grow_vertical = Control.GROW_DIRECTION_BEGIN
		var acima := -(_painel.size.y + 2.0 * margem)
		_placa_jogador.offset_top = acima
		_placa_jogador.offset_bottom = acima
	_placa_jogador.offset_right = -margem
	_placa_jogador.offset_left = -margem - largura_jog
	## Faixa livre da arena: entre as placas de cima e o painel (em pé, até a
	## placa do jogador, que fica logo acima do painel).
	var topo := margem + _placa_oponente.size.y
	if _tela_deitada:
		topo = maxf(topo, margem + _placa_jogador.size.y)
	var fundo := tela.y - _painel.size.y - margem
	if em_pe:
		fundo -= _placa_jogador.size.y + margem
	_arena_3d.enquadrar_faixa(tela, topo, fundo)


func _ancorar(no: Control, ancora: Vector2) -> void:
	no.anchor_left = ancora.x
	no.anchor_right = ancora.x
	no.anchor_top = ancora.y
	no.anchor_bottom = ancora.y


func _ajustar_botao(botao: Button) -> void:
	botao.autowrap_mode = (
		TextServer.AUTOWRAP_WORD_SMART if _tela_pequena else TextServer.AUTOWRAP_OFF
	)
	botao.custom_minimum_size.y = _altura_botao
	if botao.get_parent() == _acoes:
		botao.size_flags_horizontal = Control.SIZE_EXPAND_FILL


## Placas e painel com a borda dourada do tema; líder com borda de destaque.
func _estilizar_hud() -> void:
	for placa: PanelContainer in [_placa_oponente, _placa_jogador, _painel]:
		placa.add_theme_stylebox_override("panel", HudBatalha.estilo_placa())
	_label_treinador.add_theme_color_override("font_color", HudBatalha.COR_BORDA)
	_label_treinador.add_theme_font_size_override("font_size", 14)
	for rotulo: Label in [_label_selvagem, _label_jogador]:
		rotulo.add_theme_font_size_override("font_size", 20)
	for rotulo: Label in [_label_estado_oponente, _label_estado_jogador]:
		rotulo.add_theme_color_override("font_color", Color(1.0, 0.6, 0.85))
	for rotulo: Label in [_label_tipos_oponente, _label_vida_jogador, _label_equipe_oponente]:
		rotulo.add_theme_font_size_override("font_size", 15)
	_dica_golpes.add_theme_font_size_override("font_size", 14)
	_dica_golpes.add_theme_color_override("font_color", HudBatalha.COR_BORDA)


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
						"%s Nv.%d — PS %d/%d"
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
		if (
			_contar_item(item_id) > 0
			and (def.eh_pocao and def.cura_pontos > 0 or _remedio_de_batalha(def))
		):
			lista.append(item_id)
	return lista


## Remédios, frutas e itens de PP do Cobblemon (W5, UsoItem) e itens de batalha
## (X Ataque...); vitaminas e Mentas ficam fora (UsoItem.usavel_em_batalha).
## Reanimar e doces de experiência ficam fora da batalha (Laboratório).
func _remedio_de_batalha(def: ItemDef) -> bool:
	return (
		UsoItem.usavel_em_batalha(def)
		and not def.revive
		and def.xp_concedido == 0
		and def.niveis_concedidos == 0
	)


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
	if not _pode_agir():
		return
	var def := ItemRegistry.get_item(pocao)
	if def.eh_item_de_batalha():
		## X Ataque e afins: só gasta quando teria efeito agora (MOTOR).
		if not _batalha.pode_usar_item_batalha(0, pocao):
			_adicionar_log("%s não teria efeito agora." % def.nome)
			return
		if _consumir_item(pocao):
			_jogar_turno({"tipo": "item_batalha", "item": pocao})
		return
	if not (def.eh_pocao and def.cura_pontos > 0):
		## Remédio/fruta: aplica no ativo; recusado (sem efeito) não gasta nem passa o turno.
		var r := UsoItem.usar(def, _batalha.jogador_ativo())
		_adicionar_log(String(r["texto"]))
		if bool(r["ok"]) and _consumir_item(pocao):
			_jogar_turno({"tipo": "nada"})
		return
	if not _consumir_item(pocao):
		return
	_jogar_turno({"tipo": "item", "cura": def.cura_pontos})


func _bolas_disponiveis() -> Array[String]:
	var lista: Array[String] = []
	## Ordem do catálogo de bolas (Bolas, ADR-060): básicas primeiro.
	for bola: String in Bolas.ids():
		if _contar_item(bola) > 0:
			lista.append(bola)
	return lista


func _ao_usar_bola() -> void:
	if not (_pode_agir() or _fase_captura) or _arena != null:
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
	if not _arena_3d.animacoes_ligadas:
		_usar_bola_com_sorteio(bola, _batalha.rng.randf() if _batalha != null else 1.0)
		return
	## Mira estilo GO: o jogador solta a bola no tempo do anel.
	_fechar_mira()
	_mira = CapturaOverlay.new()
	_mira.name = "Mira"
	$Control.add_child(_mira)
	_painel.visible = false  ## a fileira da mira ficava por cima dos comandos
	_mira.lancado.connect(
		func(anel: float, curva: bool, fruta: String) -> void:
			_fechar_mira()
			if fruta != "" and not _consumir_item(fruta):
				fruta = ""
			var rotulo := Lancamento.classificar(anel)
			if rotulo != "":
				_adicionar_log(
					"%s!%s" % [Lancamento.texto(rotulo), " Bola curva!" if curva else ""]
				)
			_usar_bola_com_sorteio(
				bola, _batalha.rng.randf(), Lancamento.multiplicador(anel, curva, fruta)
			)
	)
	_mira.cancelado.connect(_fechar_mira)


func _fechar_mira() -> void:
	if is_instance_valid(_mira):
		_mira.queue_free()
		_painel.visible = true
	_mira = null


func _usar_bola_com_sorteio(bola: String, sorteio: float, lancamento: float = 1.0) -> void:
	if not (_pode_agir() or _fase_captura) or _arena != null:
		return
	if not _consumir_item(bola):
		return
	var alvo := _batalha.oponente_ativo()
	var bonus := CaptureService.bonus_da_bola(bola, alvo, contexto_de_captura()) * lancamento
	var sucesso := CaptureService.tentar_capturar(alvo, bonus, sorteio)
	_arena_3d.animar_captura(sucesso, bola)
	var nome_bola := ItemRegistry.get_item(bola).nome
	if sucesso:
		var inedita := not GameState.especies_capturadas.has(alvo.especie_id)
		_fase_captura = false
		_batalha.capturar()
		Bolas.aplicar_pos_captura(bola, alvo)
		if inedita and _arena_3d.animacoes_ligadas:
			RegistroPokedex.mostrar($Control, alvo.especie_def())
		_contabilizar_fim()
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
	if _fase_captura:
		if _batalha.rng.randf() < CHANCE_FUGA_NA_CAPTURA:
			_fase_captura = false
			_adicionar_log("%s fugiu!" % alvo.especie_def().nome)
			if is_instance_valid(_criatura_mundo):
				_criatura_mundo.queue_free()
		_atualizar()
		return
	_jogar_turno({"tipo": "nada"})


## Contexto das regras das bolas (Bolas.multiplicador): turno, noite, bioma
## e água do lugar do encontro, Pokédex e o maior nível da equipe.
func contexto_de_captura() -> Dictionary:
	var alvo := _batalha.oponente_ativo()
	var maior := 0
	for membro: CreatureInstance in GameState.equipe_cubelins:
		maior = maxi(maior, membro.nivel)
	var ctx := {
		"turno": _batalha.turno,
		"noite": GameState.eh_noite(),
		"caverna": false,
		"na_agua": false,
		"habitat": "",
		"fora_de_batalha": _batalha.resultado != BattleService.Resultado.EM_ANDAMENTO,
		"ja_capturada": GameState.especies_capturadas.has(alvo.especie_id),
		"maior_nivel_equipe": maior,
		"peso_hg": alvo.especie_def().peso * 10.0,
	}
	if _local_encontro != Vector3.INF:
		var p := _local_encontro
		ctx["habitat"] = WorldGenerator.bioma_em(int(p.x), int(p.z))
		ctx["caverna"] = p.y < float(WorldGenerator.NIVEL_AGUA) - 4.0
		var cm := get_tree().get_first_node_in_group("chunk_manager") as ChunkManager
		if cm != null:
			ctx["na_agua"] = (
				cm.get_block(Vector3i(floori(p.x), floori(p.y + 0.3), floori(p.z))) == 16
			)
	return ctx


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


func _atualizar() -> void:
	if _batalha == null:
		return
	for linha: String in DesafioLendario.vigiar_batalha(_batalha):  ## frente LENDARIOS
		_adicionar_log(linha)

	var jogador := _batalha.jogador_ativo()
	var pode_agir := _pode_agir()
	var oponente := _batalha.oponente_ativo()
	_sincronizar_arena(jogador, oponente)
	_atualizar_placas(jogador, oponente)

	_atualizar_botoes_de_golpe(jogador, pode_agir)
	if _arena_3d.no_palco and jogador != null:
		var restam := Vector2i(_capazes(_batalha.equipe), _batalha.capazes_restantes_oponente())
		for placar: Node in get_tree().get_nodes_in_group(PlacarArena.GRUPO):
			(placar as PlacarArena).mostrar_batalha(jogador, oponente, restam)

	var em_andamento := _batalha.resultado == BattleService.Resultado.EM_ANDAMENTO
	var eh_arena := _arena != null
	## QA-032: deitado não cabem, junto do Fechar, os golpes e ações já apagados.
	var mostra_comandos := em_andamento or not _tela_pequena
	## Deitado, a lista de escolhas (equipe de 6) ocupa o lugar das ações.
	_acoes.visible = mostra_comandos and not (_tela_deitada and _painel_escolha.visible)
	_grid_ataques.visible = mostra_comandos and not _painel_escolha.visible
	_botao_trocar.disabled = not em_andamento or _indices_para_troca().is_empty()
	_botao_pocao.disabled = not pode_agir or _pocoes_disponiveis().is_empty()
	_botao_cubo.visible = not eh_arena
	_botao_cubo.disabled = not (pode_agir or _fase_captura) or _bolas_disponiveis().is_empty()
	_botao_escudo.text = "Escudo (%d)" % _batalha.escudos_restantes()
	_botao_escudo.visible = em_andamento
	_botao_escudo.disabled = not pode_agir or _batalha.escudos_restantes() <= 0
	_botao_fugir.visible = not eh_arena
	_botao_fugir.disabled = not pode_agir

	_botao_fechar.visible = (
		not em_andamento and not _salvamento_pendente and _tela_recompensa == null
	)
	_botao_tentar_salvar.visible = _salvamento_pendente
	_botao_sair_sem_creditos.visible = _salvamento_pendente
	_label_status.text = MENSAGEM_FALHA_AO_SALVAR if _salvamento_pendente else _texto_resultado()
	_label_status.visible = _label_status.text != ""

	if _batalha.resultado == BattleService.Resultado.VITORIA and _criatura_mundo != null:
		EventBus.creature_defeated.emit(oponente.especie_id)
		if is_instance_valid(_criatura_mundo):
			_criatura_mundo.queue_free()
		_criatura_mundo = null


## Placas: nome, nível, tipos, vida (barra que muda de cor), estado e, contra
## treinador/líder, quantos da equipe ainda lutam.
func _atualizar_placas(jogador: CreatureInstance, oponente: CreatureInstance) -> void:
	_label_selvagem.text = oponente.nome_exibido()
	_label_nivel_oponente.text = "Nv.%d" % oponente.nivel
	_label_tipos_oponente.text = HudBatalha.texto_tipos(oponente)
	_label_estado_oponente.text = _texto_estado(oponente)
	_mostrar_vida(_barra_selvagem, 1, oponente)
	if _arena != null:
		_label_treinador.text = (
			"%s · Resistência" % _arena.guardiao_nome if _eh_lider() else _arena.guardiao_nome
		)
		_label_equipe_oponente.text = (
			"Equipe %d/%d"
			% [_batalha.capazes_restantes_oponente(), _batalha.equipe_oponente.size()]
		)
	else:
		_label_treinador.text = "Pokémon selvagem"
		_label_equipe_oponente.text = ""
	_label_equipe_oponente.visible = _label_equipe_oponente.text != ""
	_label_estado_oponente.visible = _label_estado_oponente.text != ""
	_placa_jogador.visible = jogador != null
	if jogador == null:
		return
	_label_jogador.text = jogador.nome_exibido()
	_label_nivel_jogador.text = "Nv.%d" % jogador.nivel
	_label_vida_jogador.text = "PS %d/%d" % [jogador.vida_atual, jogador.vida_maxima_efetiva()]
	_label_estado_jogador.text = _texto_estado(jogador)
	_label_estado_jogador.visible = _label_estado_jogador.text != ""
	_mostrar_vida(_barra_jogador, 0, jogador)


func _texto_estado(membro: CreatureInstance) -> String:
	if membro.esta_desmaiado():
		return "Desmaiado"
	if membro.status != "":
		return String(BattleService.NOMES_STATUS[membro.status])
	return ""


## Barra de vida: sem animação (headless) acompanha a vida na hora; com
## animação, espera o golpe acertar (sinal impacto) e desce devagar. Troca de
## Pokémon ou fila vazia acertam a barra na hora.
func _mostrar_vida(barra: ProgressBar, lado: int, membro: CreatureInstance) -> void:
	barra.max_value = membro.vida_maxima_efetiva()
	var trocou := _membro_da_barra[lado] != membro
	_membro_da_barra[lado] = membro
	var esperando := _arena_3d.animacoes_ligadas and _arena_3d.tempo_ate_livre() > 0.0
	if trocou or not esperando or membro.vida_atual > barra.value:
		if not barra.has_meta("tween") or not (barra.get_meta("tween") as Tween).is_valid():
			barra.value = membro.vida_atual
	HudBatalha.pintar_barra(barra, HudBatalha.cor_da_vida(barra.value / maxf(barra.max_value, 1.0)))


func _ao_impacto(lado_alvo: int) -> void:
	var barra := _barra_jogador if lado_alvo == 0 else _barra_selvagem
	var membro := _membro_da_barra[lado_alvo]
	if membro == null:
		return
	var tween := barra.create_tween()
	tween.tween_property(barra, "value", float(membro.vida_atual), 0.45).set_trans(Tween.TRANS_QUAD)
	barra.set_meta("tween", tween)


static func _capazes(equipe: Array[CreatureInstance]) -> int:
	var total := 0
	for membro: CreatureInstance in equipe:
		if not membro.esta_desmaiado():
			total += 1
	return total


## Dois botões grandes (estilo GO): ataque rápido e super ataque, na cor do
## tipo, com nome, tipo, poder e energia; o super mostra a barra de energia
## até o custo. A dica diz onde trocar os golpes equipados.
func _atualizar_botoes_de_golpe(jogador: CreatureInstance, pode_agir: bool) -> void:
	for i in range(2, _botoes_ataque.size()):
		_botoes_ataque[i].visible = false
	var rapido := _botoes_ataque[0]
	var super_botao := _botoes_ataque[1]
	_dica_golpes.visible = jogador != null and not _tela_deitada
	if jogador == null:
		rapido.visible = false
		super_botao.visible = false
		return
	var ataque_rapido := AttackRegistry.get_ataque(_batalha.golpe_rapido_do_lado(0))
	var energia := _batalha.energia_do_lado(0)
	rapido.visible = true
	rapido.disabled = not pode_agir
	if _batalha.esta_recarregando(0):
		rapido.text = "DESCANSANDO\n%s recupera o fôlego" % jogador.nome_exibido()
	else:
		rapido.text = HudBatalha.texto_rapido(ataque_rapido)
	_pintar_golpe(rapido, ataque_rapido.tipo if ataque_rapido != null else "normal")
	var ataque_super := AttackRegistry.get_ataque(_batalha.golpe_super_do_lado(0))
	super_botao.visible = true
	var barra := HudBatalha.barra_de_energia(super_botao)
	barra.visible = ataque_super != null
	if ataque_super == null:
		super_botao.text = HudBatalha.texto_sem_super(jogador.nivel_do_proximo_golpe_ofensivo())
		super_botao.disabled = true
		_pintar_golpe(super_botao, "normal")
		return
	var custo := maxi(_batalha.custo_do_super(0), 1)
	super_botao.text = HudBatalha.texto_super(ataque_super, energia, custo)
	super_botao.disabled = not pode_agir or not _batalha.pode_usar_super(0)
	barra.max_value = custo
	barra.value = mini(energia, custo)
	_pintar_golpe(super_botao, ataque_super.tipo)


func _pintar_golpe(botao: Button, tipo: String) -> void:
	if botao.get_meta("tipo", "") != tipo:
		botao.set_meta("tipo", tipo)
		HudBatalha.pintar_botao_golpe(botao, tipo)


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


## --- Batalha de líder (estilo raid, BATALHA-UI) ---


## Líder de ginásio ou guardião (dá insígnia); treinador comum não.
func _eh_lider() -> bool:
	return _arena != null and _arena.da_insignia


func _tipo_do_lider() -> String:
	var tipo := _arena.arena_id.trim_prefix(Campanha.PREFIXO_GINASIO)
	if TabelaTipos.eh_tipo(tipo):
		return tipo
	return _arena.elemento if TabelaTipos.eh_tipo(_arena.elemento) else ""


## Entrada especial (câmera + faixa com nome, frase e equipe), placa de
## resistência destacada, cenário com a cor do ginásio e efeitos maiores. A
## equipe e os níveis são os mesmos de sempre (só muda a apresentação).
func _preparar_lider() -> void:
	var tipo := _tipo_do_lider()
	var nome_tipo := TabelaTipos.nome(tipo) if tipo != "" else "lendário"
	var titulo := (
		"LÍDER DO GINÁSIO %s" % nome_tipo.to_upper()
		if Campanha.eh_arena_de_campanha(_arena.arena_id)
		else "GUARDIÃO DA ARENA"
	)
	var frase := FRASES_LIDER[absi(_arena.arena_id.hash()) % FRASES_LIDER.size()] % nome_tipo
	var equipe: Array[CreatureDef] = []
	for membro: CreatureInstance in _batalha.equipe_oponente:
		equipe.append(membro.especie_def())
	ultima_intro = {
		"titulo": titulo, "nome": _arena.guardiao_nome, "frase": frase, "equipe": equipe.size()
	}
	_arena_3d.intensidade = INTENSIDADE_LIDER
	_arena_3d.decorar_ginasio(tipo)
	var borda := HudBatalha.estilo_placa(HudBatalha.COR_BORDA_LIDER, 4)
	_placa_oponente.add_theme_stylebox_override("panel", borda)
	_barra_selvagem.custom_minimum_size.y = 24.0
	_label_selvagem.add_theme_font_size_override("font_size", 20 if _tela_pequena else 24)
	_label_treinador.visible = true
	_posicionar_placas()
	_intro = IntroLider.new(titulo, _arena.guardiao_nome, frase, equipe)
	_intro_ativa = true
	_intro.concluida.connect(_ao_concluir_intro)
	$Control.add_child(_intro)
	_arena_3d.entrada_do_lider(IntroLider.DURACAO_S)
	_intro.iniciar(_arena_3d.animacoes_ligadas)


func _ao_concluir_intro() -> void:
	_intro_ativa = false
	_intro = null
	if _batalha != null:
		_adicionar_log("Derrote os %d Pokémon do líder!" % _batalha.equipe_oponente.size())
		_atualizar()


func _limpar_modo_lider() -> void:
	if is_instance_valid(_intro):
		_intro.queue_free()
	_intro = null
	_intro_ativa = false
	ultima_intro = {}
	if is_instance_valid(_tela_recompensa):
		_tela_recompensa.queue_free()
	_tela_recompensa = null
	_arena_3d.intensidade = 1.0
	_arena_3d.limpar_decoracao()
	_placa_oponente.add_theme_stylebox_override("panel", HudBatalha.estilo_placa())
	_barra_selvagem.custom_minimum_size.y = 14.0
	_compactar_placas()
	_posicionar_placas()


## Resultado + recompensas do líder; com animação, espera a fila da arena
## (o último golpe e a comemoração) antes de abrir.
func _mostrar_recompensas() -> void:
	var linhas: Array[String] = _recompensas.duplicate()
	if linhas.is_empty():
		linhas.append("Revanche vencida! (prêmios só na primeira vitória ou uma vez por dia)")
	_tela_recompensa = TelaRecompensa.new(
		"VITÓRIA!", "Você venceu %s!" % _arena.guardiao_nome, linhas
	)
	_tela_recompensa.visible = false
	_tela_recompensa.continuar.connect(_ao_continuar_recompensa)
	$Control.add_child(_tela_recompensa)
	var espera := _arena_3d.tempo_ate_livre() + 0.4 if _arena_3d.animacoes_ligadas else 0.0
	if espera <= 0.0:
		_tela_recompensa.visible = true
		return
	var tela := _tela_recompensa
	get_tree().create_timer(espera).timeout.connect(
		func() -> void:
			if is_instance_valid(tela):
				tela.visible = true
				tela.animar()
	)


func _ao_continuar_recompensa() -> void:
	if is_instance_valid(_tela_recompensa):
		_tela_recompensa.queue_free()
	_tela_recompensa = null
	_fechar()


func _texto_item(item_id: String, quantidade: int) -> String:
	var def := ItemRegistry.get_item(item_id)
	return "%d× %s" % [quantidade, def.nome if def != null else item_id]
