extends Node
## Sonda de teste: só existe em build de DEPURAÇÃO rodando na Web. Expõe pro
## navegador automatizado o estado do jogo (chamar window.muriloEstado() e ler
## window.muriloUltimoEstado, porque callback do JavaScriptBridge não devolve
## valor pro JS), girar/apontar a câmera (muriloGirar, muriloMirar), porque o
## navegador automatizado não recebe Pointer Lock, e achar blocos por tipo
## (muriloProcurar). Serve pra validar o Golden Path jogando de verdade
## (ADR-027). Em build de release (o publicado) ela se remove no _ready.

const INCLINACAO_BRACO: float = 0.0872665  ## 5° fixos do SpringArm3D em player.tscn
const QUADROS_GUARDADOS: int = 240

var _cb_estado: JavaScriptObject
var _cb_girar: JavaScriptObject
var _cb_mirar: JavaScriptObject
var _cb_procurar: JavaScriptObject
var _cb_bloco: JavaScriptObject
var _cb_hora: JavaScriptObject
var _cb_spawnar: JavaScriptObject
var _cb_especies: JavaScriptObject
var _cb_medir: JavaScriptObject
var _cb_limpar: JavaScriptObject
var _cb_teleportar: JavaScriptObject
var _cb_dar: JavaScriptObject
var _cb_dar_cubelin: JavaScriptObject
var _cb_matar: JavaScriptObject
## Frente 5D (áudio)
var _cb_audio: JavaScriptObject
## Frente 8A (crescimento)
var _cb_crescimento: JavaScriptObject
## Missão 4: câmera livre para as capturas das vistas do ginásio.
var _cb_camera: JavaScriptObject
var _camera_sonda: Camera3D
var _cb_clicar: JavaScriptObject
## Missão 5 (ADR-047): marca a jornada atual como concluída (desbloqueio).
var _cb_concluir: JavaScriptObject
var _cb_batalhar: JavaScriptObject
var _cb_equipe: JavaScriptObject
var _cb_animacao: JavaScriptObject
var _janela: JavaScriptObject
## Consolidação 2, D-003: ensaio do spawn por degraus (só em tempo de execução).
var _cb_spawn_parametros: JavaScriptObject
var _cb_preencher: JavaScriptObject
var _cb_contar: JavaScriptObject
var _cb_arena: JavaScriptObject
## Missão 3: tempos dos últimos quadros, para média e pior quadro (travadas).
var _quadros_ms: PackedFloat32Array = PackedFloat32Array()


func _ready() -> void:
	if not (OS.is_debug_build() and OS.has_feature("web")):
		queue_free()
		return
	_cb_estado = JavaScriptBridge.create_callback(_estado)
	_cb_girar = JavaScriptBridge.create_callback(_girar)
	_janela = JavaScriptBridge.get_interface("window")
	_janela.muriloEstado = _cb_estado
	_janela.muriloGirar = _cb_girar
	_cb_mirar = JavaScriptBridge.create_callback(_mirar)
	_cb_procurar = JavaScriptBridge.create_callback(_procurar)
	_janela.muriloMirar = _cb_mirar
	_janela.muriloProcurar = _cb_procurar
	_cb_bloco = JavaScriptBridge.create_callback(_bloco)
	_janela.muriloBloco = _cb_bloco
	_cb_hora = JavaScriptBridge.create_callback(_hora)
	_janela.muriloHora = _cb_hora
	_cb_spawnar = JavaScriptBridge.create_callback(_spawnar)
	_janela.muriloSpawnar = _cb_spawnar
	_cb_especies = JavaScriptBridge.create_callback(_especies)
	_janela.muriloEspecies = _cb_especies
	_cb_medir = JavaScriptBridge.create_callback(_medir)
	_janela.muriloMedir = _cb_medir
	_cb_limpar = JavaScriptBridge.create_callback(_limpar_criaturas)
	_janela.muriloLimparCriaturas = _cb_limpar
	_cb_teleportar = JavaScriptBridge.create_callback(_teleportar)
	_janela.muriloTeleportar = _cb_teleportar
	_cb_animacao = JavaScriptBridge.create_callback(_animacao)
	_janela.muriloAnimacao = _cb_animacao
	_cb_dar = JavaScriptBridge.create_callback(_dar)
	_janela.muriloDar = _cb_dar
	_cb_matar = JavaScriptBridge.create_callback(_matar)
	_janela.muriloMatar = _cb_matar
	_cb_dar_cubelin = JavaScriptBridge.create_callback(_dar_cubelin)
	_janela.muriloDarCubelin = _cb_dar_cubelin
	## Frente 5D (áudio)
	_cb_audio = JavaScriptBridge.create_callback(_audio)
	_janela.muriloAudio = _cb_audio
	## Frente 8A (crescimento)
	_cb_crescimento = JavaScriptBridge.create_callback(_acelerar_crescimento)
	_janela.muriloAcelerarCrescimento = _cb_crescimento
	## Missão 4 (câmera livre)
	_cb_camera = JavaScriptBridge.create_callback(_camera)
	_janela.muriloCamera = _cb_camera
	_cb_clicar = JavaScriptBridge.create_callback(_clicar)
	_janela.muriloClicar = _cb_clicar
	_cb_concluir = JavaScriptBridge.create_callback(_concluir_campanha)
	_janela.muriloConcluirCampanha = _cb_concluir
	## ADR-060 (universo Pokémon)
	_cb_batalhar = JavaScriptBridge.create_callback(_batalhar)
	_janela.muriloBatalhar = _cb_batalhar
	_cb_equipe = JavaScriptBridge.create_callback(_equipe)
	_janela.muriloEquipe = _cb_equipe
	## D-003 (ensaio por degraus do spawn)
	_cb_spawn_parametros = JavaScriptBridge.create_callback(_spawn_parametros)
	_janela.muriloSpawnParametros = _cb_spawn_parametros
	_cb_preencher = JavaScriptBridge.create_callback(_preencher)
	_janela.muriloPreencher = _cb_preencher
	_cb_contar = JavaScriptBridge.create_callback(_contar_criaturas)
	_janela.muriloContarCriaturas = _cb_contar
	## H-004 (câmera da batalha)
	_cb_arena = JavaScriptBridge.create_callback(_arena_da_batalha)
	_janela.muriloArena = _cb_arena


func _process(delta: float) -> void:
	_quadros_ms.append(delta * 1000.0)
	if _quadros_ms.size() > QUADROS_GUARDADOS:
		_quadros_ms.remove_at(0)


func _jogador() -> Player:
	return get_tree().get_first_node_in_group("player") as Player


func _estado(_args: Array) -> void:
	var dados: Dictionary = {
		"estado": GameState.State.keys()[GameState.current_state],
		"hotbar": GameState.inventario_hotbar.serializar(),
		"mochila": GameState.inventario_mochila.serializar(),
		"quest": GameState.quest_atual_id,
		"progresso": GameState.progresso_quest_atual,
		"concluidas": GameState.quests_concluidas,
		"equipe": GameState.equipe_cubelins.size(),
		"vida": GameState.vida_atual,
		"modo": GameState.modo,
		"moedas": GameState.moedas,
		"campanha": GameState.campanha.serializar(),
		"especies_equipe":
		GameState.equipe_cubelins.map(
			func(m: CreatureInstance) -> String: return "%s nv%d" % [m.especie_id, m.nivel]
		),
		"vistas": GameState.especies_vistas.size(),
		## Missão 4: vida da equipe, para conferir a cura do Centro Pokémon.
		"vida_equipe": GameState.equipe_cubelins.map(_vida_de),
	}
	var sob_mouse := get_viewport().gui_get_hovered_control()
	dados["sob_mouse"] = str(sob_mouse.get_path()) if sob_mouse != null else "nada"
	dados["modo_mouse"] = Input.mouse_mode
	var jogador := _jogador()
	if jogador != null:
		var p := jogador.global_position
		dados["pos"] = [snappedf(p.x, 0.01), snappedf(p.y, 0.01), snappedf(p.z, 0.01)]
		dados["fisica"] = jogador.is_physics_processing()
		dados["no_chao"] = jogador.is_on_floor()
		dados["velocidade"] = [
			snappedf(jogador.velocity.x, 0.01), snappedf(jogador.velocity.z, 0.01)
		]
		dados["progresso_quebra"] = snappedf(jogador._progresso_quebra, 0.01)
		## Nome e tipo do alvo sob a mira, como o HUD mostra (Ciclo 5, 5E).
		dados["alvo"] = {"nome": jogador.alvo_mirado, "tipo": jogador.alvo_tipo}
		dados["acoes"] = {
			"quebrar": Input.is_action_pressed("quebrar"),
			"frente": Input.is_action_pressed("mover_frente"),
			"pular": Input.is_action_pressed("pular"),
			"correr": Input.is_action_pressed("correr"),
			"agachar": Input.is_action_pressed("agachar"),
		}
		## Controles de toque (ADR-051): olhar, voo, botão contextual e anel de quebra.
		dados["yaw"] = snappedf(jogador.rotation.y, 0.001)
		dados["pitch"] = snappedf(jogador.camera_pivot.rotation.x, 0.001)
		dados["voando"] = jogador.poderes.voando
		dados["acao_contextual"] = jogador.acao_contextual()
		dados["fracao_quebra"] = snappedf(jogador.fracao_quebra(), 0.01)
		dados["hotbar_selecionado"] = GameState.hotbar_selecionado
		dados["telas"] = GameState.telas_abertas
		var mira := jogador._raycast_mira()
		if mira.is_empty():
			dados["mira"] = "nada"
		else:
			var alvo: Node = mira["collider"]
			var ponto: Vector3 = mira["position"]
			dados["mira"] = {
				"grupo":
				(
					"npc"
					if alvo.is_in_group("npc")
					else ("criatura" if alvo.is_in_group("creature") else "bloco")
				),
				"ponto":
				[snappedf(ponto.x, 0.01), snappedf(ponto.y, 0.01), snappedf(ponto.z, 0.01)],
				"distancia": snappedf(ponto.distance_to(jogador.global_position), 0.01),
			}
	var criaturas: Array = []
	for no: Node in get_tree().get_nodes_in_group("creature"):
		var criatura := no as Creature
		if criatura == null or criatura.especie == null:
			continue
		var c := criatura.global_position
		(
			criaturas
			. append(
				{
					"especie": criatura.especie.especie_id,
					"pos": [snappedf(c.x, 0.1), snappedf(c.y, 0.1), snappedf(c.z, 0.1)],
				}
			)
		)
	dados["criaturas"] = criaturas
	var npcs: Array = []
	for no: Node in get_tree().get_nodes_in_group("npc"):
		var npc := no as Npc
		if npc == null or npc.def == null:
			continue
		var n := npc.global_position
		npcs.append(
			{
				"id": npc.def.npc_id,
				"pos": [snappedf(n.x, 0.1), snappedf(n.y, 0.1), snappedf(n.z, 0.1)]
			}
		)
	dados["npcs"] = npcs
	dados["nos_no_grupo_creature"] = get_tree().get_nodes_in_group("creature").size()
	dados["tempo_jogo"] = snappedf(GameState.tempo_de_jogo_seg, 0.1)
	var spawner := get_tree().current_scene.get_node_or_null("CreatureSpawner")
	if spawner != null:
		dados["spawner_timer"] = snappedf(float(spawner.get("_tempo_desde_spawn")), 0.1)
	dados["eh_noite"] = GameState.eh_noite()
	var cm := get_tree().get_first_node_in_group("chunk_manager") as ChunkManager
	if cm != null:
		dados["area_pronta"] = cm.area_pronta
		dados["chunks_com_malha"] = cm._chunks_com_malha.size()
		dados["filas"] = [cm._fila_geracao.size(), cm._fila_malha.size(), cm._fila_sujos.size()]
	_janela.muriloUltimoEstado = JSON.stringify(dados)


func _girar(args: Array) -> void:
	var jogador := _jogador()
	if jogador != null and args.size() >= 2:
		jogador.girar_camera(float(args[0]), float(args[1]), 0.01)


func _mirar(args: Array) -> void:
	## Aponta a câmera pro centro do bloco (x, y, z): gira o corpo (yaw) e o
	## pivô (pitch), descontando a inclinação fixa de ~5° do braço da câmera.
	var jogador := _jogador()
	if jogador == null or args.size() < 3:
		return
	var alvo := Vector3(float(args[0]) + 0.5, float(args[1]) + 0.5, float(args[2]) + 0.5)
	var braco: Node3D = jogador.get_node("CameraPivot/SpringArm3D")
	var d := alvo - braco.global_position
	jogador.rotation.y = atan2(-d.x, -d.z)
	var pitch := atan2(d.y, Vector2(d.x, d.z).length()) + INCLINACAO_BRACO
	jogador.camera_pivot.rotation.x = clampf(
		pitch, CameraLookMath.PITCH_MIN, CameraLookMath.PITCH_MAX
	)


func _procurar(args: Array) -> void:
	## Bloco mais próximo do jogador com o id pedido, num raio; resultado em
	## window.muriloUltimaBusca ([x, y, z] ou vazio).
	var jogador := _jogador()
	var cm := get_tree().get_first_node_in_group("chunk_manager") as ChunkManager
	var achado: Array = []
	if jogador != null and cm != null and args.size() >= 2:
		var id := int(args[0])
		var raio := int(args[1])
		var dy_min := int(args[2]) if args.size() >= 3 else -4
		var dy_max := int(args[3]) if args.size() >= 4 else 7
		## dy é relativo aos pés do jogador (centro da cápsula fica 0,95 acima).
		var centro := Vector3i((jogador.global_position - Vector3(0, 0.95, 0)).floor())
		var melhor := INF
		for dx in range(-raio, raio + 1):
			for dz in range(-raio, raio + 1):
				for dy in range(dy_min, dy_max + 1):
					var pos := centro + Vector3i(dx, dy, dz)
					if cm.get_block(pos) != id:
						continue
					var dist := Vector3(pos).distance_to(jogador.global_position)
					if dist < melhor:
						melhor = dist
						achado = [pos.x, pos.y, pos.z]
	_janela.muriloUltimaBusca = JSON.stringify(achado)


func _bloco(args: Array) -> void:
	## id do bloco em (x, y, z), em window.muriloUltimoBloco.
	var cm := get_tree().get_first_node_in_group("chunk_manager") as ChunkManager
	var id := -1
	if cm != null and args.size() >= 3:
		id = cm.get_block(Vector3i(int(args[0]), int(args[1]), int(args[2])))
	_janela.muriloUltimoBloco = id


func _hora(args: Array) -> void:
	## Pula o relógio pra fase pedida do ciclo (0 = início do dia, 0,7 = noite).
	## Só pra testar conteúdo de dia/noite sem esperar o ciclo real.
	if args.size() >= 1:
		GameState.ciclo_dia_noite_seg = float(args[0]) * GameState.DURACAO_CICLO_SEG


func _spawnar(args: Array) -> void:
	## Força N tentativas do spawner real e conta quantas criaturas existem
	## depois (window.muriloUltimoSpawn).
	var spawner := get_tree().current_scene.get_node_or_null("CreatureSpawner")
	var n := int(args[0]) if args.size() >= 1 else 1
	if spawner != null:
		for i: int in range(n):
			spawner.call("_tentar_spawnar")
	_janela.muriloUltimoSpawn = get_tree().get_nodes_in_group("creature").size()
	if spawner != null:
		_janela.muriloMotivoSpawn = str(spawner.get("ultimo_motivo_sem_spawn"))


func _especies(args: Array) -> void:
	## Diagnóstico do spawn: elementos do bioma e espécies candidatas pro período
	## (window.muriloUltimasEspecies).
	var periodo := str(args[0]) if args.size() >= 1 else "dia"
	var bioma_id := str(args[1]) if args.size() >= 2 else "floresta_cubica"
	var bioma := BiomeRegistry.get_bioma(bioma_id)
	var dados: Dictionary = {
		"bioma_nulo": bioma == null,
		"elementos": Array(bioma.elementos_cubelin) if bioma != null else [],
		"ids": CreatureRegistry.todos_os_ids(),
	}
	var spawner := get_tree().current_scene.get_node_or_null("CreatureSpawner")
	if spawner != null:
		var nomes: Array = []
		for def: CreatureDef in spawner.call("_especies_do_periodo_e_bioma", periodo, bioma_id):
			nomes.append(def.especie_id)
		dados["candidatas"] = nomes
	var budew := CreatureRegistry.get_creature("budew")
	if budew != null:
		dados["budew"] = [budew.tipos, budew.periodo_spawn, budew.pode_ser_selvagem]
	_janela.muriloUltimasEspecies = JSON.stringify(dados)


func _medir(_args: Array) -> void:
	## Custo real de CPU (não depende de o painel do navegador estar visível):
	## tempo de _process e de física do último quadro e quanto custa remontar a
	## malha do chunk do jogador (window.muriloUltimaMedida).
	var dados: Dictionary = {
		"process_ms": snappedf(Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, 0.01),
		"fisica_ms":
		snappedf(Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0, 0.01),
		"fps": Engine.get_frames_per_second(),
		"objetos_desenhados": Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME),
		"primitivas": Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),
		"chamadas_desenho": Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
		## Missão 3: memória, nós e quadros (média e pior dos últimos 240).
		"memoria_mb": snappedf(Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0, 0.1),
		"nos": Performance.get_monitor(Performance.OBJECT_NODE_COUNT),
		"objetos": Performance.get_monitor(Performance.OBJECT_COUNT),
		"memoria_video_mb":
		snappedf(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0, 0.1),
	}
	if not _quadros_ms.is_empty():
		var soma := 0.0
		var pior := 0.0
		for ms: float in _quadros_ms:
			soma += ms
			pior = maxf(pior, ms)
		dados["quadro_medio_ms"] = snappedf(soma / _quadros_ms.size(), 0.01)
		dados["quadro_pior_ms"] = snappedf(pior, 0.01)
		## Missão 4: p95 e quadros acima de 50 ms na mesma janela.
		var ordenados := _quadros_ms.duplicate()
		ordenados.sort()
		dados["quadro_p95_ms"] = snappedf(ordenados[int(ordenados.size() * 0.95)], 0.01)
		var lentos := 0
		for ms: float in _quadros_ms:
			if ms > 50.0:
				lentos += 1
		dados["quadros_acima_50ms"] = lentos
	var cm := get_tree().get_first_node_in_group("chunk_manager") as ChunkManager
	var jogador := _jogador()
	if cm != null:
		dados["chunks"] = cm._chunks.size()
		dados["chunks_com_malha"] = cm._chunks_com_malha.size()
	if jogador != null:
		var pj := jogador.global_position
		dados["ginasio"] = PlantaGinasio.tipo_em(floori(pj.x), floori(pj.z))
	if cm != null and jogador != null:
		var coord := Vector2i(
			floori(jogador.global_position.x) >> 4, floori(jogador.global_position.z) >> 4
		)
		if cm._chunks.has(coord):
			var t0 := Time.get_ticks_usec()
			for i: int in range(3):
				cm._remesh_chunk(coord)
			dados["remesh_chunk_ms"] = snappedf((Time.get_ticks_usec() - t0) / 3000.0, 0.1)
	_janela.muriloUltimaMedida = JSON.stringify(dados)


func _limpar_criaturas(_args: Array) -> void:
	## Libera o limite do spawner (MAX_CRIATURAS) pra testar criaturas de
	## outro período sem andar 48 blocos até as atuais sumirem.
	for no: Node in get_tree().get_nodes_in_group("creature"):
		no.queue_free()


func _audio(_args: Array) -> void:
	## Frente 5D: estado do áudio gerado em código — música atual, quantos SFX
	## já tocaram e quantos AudioStreamPlayer estão tocando agora
	## (window.muriloUltimoAudio).
	var dados: Dictionary = {
		"musica_atual": AudioManager._musica_atual,
		"sfx_tocados": AudioManager.sfx_tocados,
		"posicoes": _posicoes_dos_players(),
		"players_ativos": AudioManager.players_ativos(),
	}
	_janela.muriloUltimoAudio = JSON.stringify(dados)


func _posicoes_dos_players() -> Array:
	## Posição de reprodução de cada player tocando: se avança entre duas
	## leituras, o áudio está sendo mixado (não dá pra ouvir pelo navegador automatizado).
	var posicoes: Array = []
	for filho: Node in AudioManager.get_children():
		var player := filho as AudioStreamPlayer
		if player != null and player.playing:
			posicoes.append(snappedf(player.get_playback_position(), 0.01))
	return posicoes


func _animacao(args: Array) -> void:
	## Só pra teste: muriloAnimacao(0) desliga a animação nova do terreno (mede o
	## custo no FPS); muriloAnimacao(1) liga. Sem argumento, liga.
	var cm := get_tree().get_first_node_in_group("chunk_manager") as ChunkManager
	if cm != null:
		cm.definir_animacao(args.is_empty() or float(args[0]) != 0.0)


func _teleportar(args: Array) -> void:
	## Só pra teste: sai de buracos que a automação cavou. Pés em (x, y, z).
	## Ponto fora da área carregada: o jogador cairia no vazio e o jogo o devolve
	## ao spawn. Recusa e diz o motivo em window.muriloUltimoTeleporte ("ok" ou
	## "erro: ...").
	var jogador := _jogador()
	if jogador == null or args.size() < 3:
		_janela.muriloUltimoTeleporte = "erro: sem jogador ou faltam x, y, z"
		return
	var destino := Vector3(float(args[0]), float(args[1]) + 0.95, float(args[2]))
	var cm := get_tree().get_first_node_in_group("chunk_manager") as ChunkManager
	if cm != null and not cm.chunk_carregado(Vector3i(floori(destino.x), 0, floori(destino.z))):
		_janela.muriloUltimoTeleporte = (
			"erro: (%s, %s) fora da área carregada, o jogo voltaria ao spawn" % [args[0], args[2]]
		)
		return
	jogador.global_position = destino
	jogador.velocity = Vector3.ZERO
	_janela.muriloUltimoTeleporte = "ok"


func _acelerar_crescimento(args: Array) -> void:
	## Só pra teste: passa N segundos de crescimento de uma vez (muda vira árvore,
	## trigo amadurece) sem esperar o relógio. window.muriloUltimoCrescimento diz
	## se o sistema existe na cena.
	var crescimento := get_tree().current_scene.get_node_or_null("Crescimento") as Crescimento
	if crescimento != null and args.size() >= 1:
		crescimento.avancar(float(args[0]))
	_janela.muriloUltimoCrescimento = crescimento != null


func _matar(args: Array) -> void:
	## Só pra teste: mata a criatura mais próxima da espécie dada (muriloMatar("lanugo")),
	## pra validar o drop de comida sem depender da mira.
	var alvo_id := str(args[0]) if args.size() >= 1 else ""
	var jogador := _jogador()
	if jogador == null:
		return
	var melhor: Creature = null
	for no: Node in get_tree().get_nodes_in_group("creature"):
		var criatura := no as Creature
		if criatura == null or criatura.especie == null or criatura.especie.especie_id != alvo_id:
			continue
		if (
			melhor == null
			or (
				criatura.global_position.distance_to(jogador.global_position)
				< melhor.global_position.distance_to(jogador.global_position)
			)
		):
			melhor = criatura
	if melhor != null:
		melhor.receber_dano(9999)


func _dar(args: Array) -> void:
	## Só pra teste: põe itens na hotbar (muriloDar("semente", 5)) pra validar
	## sistemas sem repetir a coleta inteira.
	if args.size() >= 2:
		GameState.inventario_hotbar.adicionar(str(args[0]), int(args[1]))


func _dar_cubelin(args: Array) -> void:
	## Só pra teste: entrega um Cubelin (muriloDarCubelin("charmander", 4)).
	if args.size() >= 2:
		GameState.adicionar_cubelin(CreatureInstance.new(str(args[0]), int(args[1])))


func _camera(args: Array) -> void:
	## Só pra teste (Missão 4): câmera livre em (x, y, z) olhando para (ax, ay, az),
	## para capturar as vistas do ginásio. Sem argumentos, volta à câmera do jogador.
	if args.size() < 6:
		if _camera_sonda != null:
			_camera_sonda.queue_free()
			_camera_sonda = null
		var jogador := _jogador()
		if jogador != null:
			(jogador.get_node("CameraPivot/SpringArm3D/Camera3D") as Camera3D).make_current()
		return
	if _camera_sonda == null:
		_camera_sonda = Camera3D.new()
		_camera_sonda.far = 400.0
		get_tree().current_scene.add_child(_camera_sonda)
	_camera_sonda.global_position = Vector3(float(args[0]), float(args[1]), float(args[2]))
	var alvo := Vector3(float(args[3]), float(args[4]), float(args[5]))
	var cima := (
		Vector3.FORWARD if absf(alvo.x - args[0]) + absf(alvo.z - args[2]) < 0.01 else Vector3.UP
	)
	_camera_sonda.look_at(alvo, cima)
	_camera_sonda.make_current()


func _clicar(args: Array) -> void:
	## Só pra teste (Missão 4): aperta o botão visível cujo texto contém args[0]
	## (o mesmo sinal do clique). window.muriloUltimosBotoes lista os visíveis.
	var visiveis: Array[String] = []
	var apertou := ""
	var pilha: Array[Node] = [get_tree().root]
	while not pilha.is_empty():
		var no: Node = pilha.pop_back()
		pilha.append_array(no.get_children())
		var botao := no as Button
		if botao == null or not botao.is_visible_in_tree() or botao.disabled:
			continue
		visiveis.append(botao.text)
		if apertou == "" and args.size() >= 1 and botao.text.contains(str(args[0])):
			apertou = botao.text
			botao.pressed.emit()
	_janela.muriloUltimosBotoes = JSON.stringify({"apertou": apertou, "visiveis": visiveis})


func _vida_de(m: CreatureInstance) -> String:
	return "%d/%d" % [m.vida_atual, m.vida_maxima_efetiva()]


func _concluir_campanha(_args: Array) -> void:
	## Só pra teste: vence todos os ginásios da campanha atual, para validar o
	## desbloqueio da próxima dificuldade sem jogar os 18 ginásios.
	var campanha := GameState.campanha
	if campanha != null and campanha.ativa():
		campanha.ginasios_vencidos = campanha.sequencia.duplicate()
	_janela.muriloUltimaConclusao = campanha != null and campanha.concluida()


func _batalhar(args: Array) -> void:
	## Só pra teste (ADR-060): abre a batalha selvagem com a criatura mais
	## próxima (da espécie args[0], se dada), como o E com a mira nela.
	var alvo_id := str(args[0]) if args.size() >= 1 else ""
	var jogador := _jogador()
	if jogador == null:
		return
	var melhor: Creature = null
	for no: Node in get_tree().get_nodes_in_group("creature"):
		var criatura := no as Creature
		if criatura == null or criatura.especie == null or criatura.especie.eh_animal:
			continue
		if alvo_id != "" and criatura.especie.especie_id != alvo_id:
			continue
		var d := criatura.global_position.distance_to(jogador.global_position)
		if melhor == null or d < melhor.global_position.distance_to(jogador.global_position):
			melhor = criatura
	_janela.muriloUltimaBatalha = melhor.especie.especie_id if melhor != null else ""
	if melhor != null:
		jogador.interagir_com_criatura(melhor)


func _equipe(_args: Array) -> void:
	## Só pra teste (ADR-060): espécie, nível e batalhas selvagens (n/10) da
	## equipe, mais as medalhas (window.muriloUltimaEquipe).
	var lista: Array = []
	for m: CreatureInstance in GameState.equipe_cubelins:
		lista.append({"especie": m.especie_id, "nivel": m.nivel, "batalhas": m.batalhas_selvagens})
	var pacotes := PacotesModelos.instancia(get_tree())
	_janela.muriloUltimaEquipe = (
		JSON
		. stringify(
			{
				"equipe": lista,
				"medalhas": GameState.medalhas,
				"pacotes":
				{
					"carregados": pacotes._carregados.keys(),
					"falhas": pacotes._falhas,
					"fila": pacotes._fila,
					"baixando": pacotes._baixando,
				},
			}
		)
	)


func _spawner_da_cena() -> CreatureSpawner:
	return get_tree().current_scene.get_node_or_null("CreatureSpawner") as CreatureSpawner


## D-003, só teste: muriloSpawnParametros('{"max_criaturas": 12}') aplica os
## parâmetros no spawner da cena; '{"padrao": true}' volta aos do jogo. Os
## atuais vão para window.muriloUltimosParametros.
func _spawn_parametros(args: Array) -> void:
	_janela.muriloUltimosParametros = JSON.stringify(
		aplicar_parametros_spawn(_spawner_da_cena(), args)
	)


static func aplicar_parametros_spawn(spawner: CreatureSpawner, args: Array) -> Dictionary:
	if spawner == null:
		return {}
	var novos: Variant = JSON.parse_string(str(args[0])) if args.size() >= 1 else {}
	if novos is Dictionary:
		if bool((novos as Dictionary).get("padrao", false)):
			spawner.restaurar_padrao()
		else:
			spawner.aplicar_parametros(novos)
	return spawner.parametros()


## D-003, só teste: tenta o spawner real até haver n Cubelins vivos (no máximo
## 20 tentativas por vaga). window.muriloUltimoPreenchimento = {criaturas, tentativas}.
func _preencher(args: Array) -> void:
	var n := int(args[0]) if args.size() >= 1 else 1
	_janela.muriloUltimoPreenchimento = JSON.stringify(preencher_spawn(_spawner_da_cena(), n))


static func preencher_spawn(spawner: CreatureSpawner, n: int) -> Dictionary:
	var tentativas := 0
	if spawner != null:
		while contar_cubelins(spawner.get_tree()) < n and tentativas < 20 * n:
			spawner._tentar_spawnar()
			tentativas += 1
	var vivos := contar_cubelins(spawner.get_tree()) if spawner != null else 0
	return {"criaturas": vivos, "tentativas": tentativas}


static func contar_cubelins(arvore: SceneTree) -> int:
	return arvore.get_nodes_in_group("creature").size() - arvore.get_nodes_in_group("animal").size()


## D-003, só teste: contagem barata (sem raycast nem listas) para amostrar
## durante a medição de quadros. window.muriloUltimaContagem.
func _contar_criaturas(_args: Array) -> void:
	var animais := get_tree().get_nodes_in_group("animal").size()
	_janela.muriloUltimaContagem = JSON.stringify(
		{"criaturas": contar_cubelins(get_tree()), "animais": animais}
	)


## H-004, só teste: onde estão a câmera e os dois corpos da arena de batalha
## (window.muriloUltimaArena), para conferir se algum fica escondido.
func _arena_da_batalha(_args: Array) -> void:
	var arenas := get_tree().root.find_children("*", "Arena3D", true, false)
	if arenas.is_empty():
		_janela.muriloUltimaArena = "{}"
		return
	var arena := arenas[0] as Arena3D
	var camera := arena.get_node("Camera") as Camera3D
	var dados: Dictionary = {
		"no_palco": arena.no_palco,
		"camera": _v3(camera.global_position),
		"espaco_livre": snappedf(arena.espaco_livre(), 0.001),
	}
	for lado: int in [Arena3D.Lado.JOGADOR, Arena3D.Lado.OPONENTE]:
		var corpo := arena.corpo_do_lado(lado)
		if corpo != null:
			dados["corpo_%d" % lado] = _v3(corpo.global_position)
	_janela.muriloUltimaArena = JSON.stringify(dados)


func _v3(v: Vector3) -> Array:
	return [snappedf(v.x, 0.01), snappedf(v.y, 0.01), snappedf(v.z, 0.01)]
