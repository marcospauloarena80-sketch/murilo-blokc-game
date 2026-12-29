extends GutTest
## NPCS-ACABAMENTO (08/nov): todo NPC que o mundo instancia (os 11 nós Npc de
## main.tscn e os NPCs dos ginásios físicos) usa o GLB novo do pipeline
## Blockbench (só o Theo segue no voxel aprovado), e o corpo reage às situações:
## confiante ao desafiar, surpreso ao perder, feliz ao vencer ou ao concluir a
## missão que deu.

const NpcScene := preload("res://entities/npcs/npc.tscn")
const MainScene := preload("res://scenes/main.tscn")
const PASTA_GLB: String = "res://assets/models/personagens/"
const GINASIOS: Array[String] = [
	"res://data/campanha/ginasio_normal.json", "res://data/campanha/ginasio_rock.json"
]
## Voxel aprovado (ADR-057), fora do pipeline GLB.
const CORPOS_VOXEL: Dictionary = {"normal_theo": "res://entities/characters/corpo_theo.tscn"}
const ANIMACOES: Array[String] = ["idle", "walk", "greet", "confident", "surprised"]


func after_each() -> void:
	GameState.quest_atual_id = ""
	GameState.quests_concluidas = []


## id -> NpcDef, como o mundo monta: main.tscn pelo registro e os ginásios
## pelo JSON (mesmos campos que GinasioFisico._criar_npc lê).
func _npcs_do_mundo() -> Dictionary:
	var defs: Dictionary = {}
	var estado := MainScene.get_state()
	for i in estado.get_node_count():
		for p in estado.get_node_property_count(i):
			if estado.get_node_property_name(i, p) == "npc_id_inicial":
				var id := String(estado.get_node_property_value(i, p))
				defs[id] = NpcRegistry.get_npc(id)
	for arquivo: String in GINASIOS:
		var dados: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(arquivo))
		for cfg: Dictionary in dados["npcs"]:
			var def := NpcDef.new()
			def.npc_id = String(cfg["id"])
			def.nome = String(cfg["nome"])
			def.abre_arena = String(cfg.get("arena", ""))
			def.modelo = String(cfg.get("modelo", ""))
			defs[def.npc_id] = def
	return defs


func _npc(def: NpcDef) -> Npc:
	var npc := NpcScene.instantiate() as Npc
	npc.configurar(def)
	add_child_autofree(npc)
	return npc


func _def_teste(modelo: String, arena: String = "") -> NpcDef:
	var def := NpcDef.new()
	def.npc_id = "teste_reacao"
	def.nome = "Teste"
	def.modelo = modelo
	def.abre_arena = arena
	return def


func test_o_mundo_tem_os_25_npcs_e_nenhum_fica_com_corpo_de_caixas() -> void:
	var defs := _npcs_do_mundo()

	assert_eq(defs.size(), 25, "11 de main.tscn + 8 do Normal + 6 do Pedra")
	for id: String in defs:
		var npc := _npc(defs[id])
		assert_false(npc.get_node("Corpo") is CorpoBlocos, "%s não usa mais caixas" % id)


func test_cada_npc_instancia_o_glb_novo_com_as_cinco_animacoes() -> void:
	var defs := _npcs_do_mundo()
	var com_glb := 0
	for id: String in defs:
		var npc := _npc(defs[id])
		var corpo := npc.get_node("Corpo")
		if CORPOS_VOXEL.has(id):
			assert_eq(corpo.scene_file_path, CORPOS_VOXEL[id], id)
			continue
		var gltf := corpo as CorpoGltf
		assert_not_null(gltf, "%s usa CorpoGltf" % id)
		if gltf == null:
			continue
		com_glb += 1
		assert_true(gltf.modelo.begins_with(PASTA_GLB), "%s: GLB do pipeline" % id)
		var modelo := gltf.get_node_or_null("Modelo")
		assert_not_null(modelo, "%s: nó Modelo instanciado" % id)
		if modelo != null:
			assert_eq(modelo.scene_file_path, gltf.modelo, "%s: é o GLB novo" % id)
		for anim: String in ANIMACOES:
			assert_true(gltf.animacoes().has(anim), "%s: %s" % [id, anim])
		assert_eq(gltf.animacao_atual(), "idle", "%s: começa no idle" % id)
		assert_eq(gltf.expressoes.size(), 6, "%s: seis expressões" % id)
		assert_eq(npc.get_node("Placa").get("text"), defs[id].nome, "%s: nome preservado" % id)
	assert_eq(com_glb, 24, "todos menos o Theo")


func test_cada_glb_tem_expressao_para_os_humores_que_usa() -> void:
	var defs := _npcs_do_mundo()
	for id: String in defs:
		var corpo := _npc(defs[id]).get_node("Corpo") as CorpoGltf
		if corpo == null:
			continue
		var humores: Array[String] = ["saudacao", "surpreso", "feliz"]
		if defs[id].abre_arena != "":
			humores.append("confiante")  ## só quem desafia precisa da cara confiante
		for humor: String in humores:
			assert_ne(corpo.expressao_do_humor(humor), "", "%s: %s" % [id, humor])


func test_desafiar_poe_pose_confiante_e_a_cara_fica_ate_a_batalha() -> void:
	var npc := _npc(_def_teste("res://entities/characters/corpo_rock_lider.tscn", "ginasio_rock"))
	var corpo := npc.get_node("Corpo") as CorpoGltf
	EventBus.dialogue_started.emit(npc)

	EventBus.arena_challenge_started.emit("ginasio_rock")
	EventBus.dialogue_ended.emit()

	assert_eq(corpo.animacao_atual(), "confident")
	assert_eq(corpo.expressao, "confiante", "fechar o diálogo do desafio não apaga a cara")


func test_desafio_de_outra_arena_nao_mexe_no_npc() -> void:
	var npc := _npc(_def_teste("res://entities/characters/corpo_rock_lider.tscn", "ginasio_rock"))
	var corpo := npc.get_node("Corpo") as CorpoGltf

	EventBus.arena_challenge_started.emit("treinador_tico")

	assert_eq(corpo.animacao_atual(), "idle")
	assert_eq(corpo.expressao, "normal")


func test_perder_a_batalha_deixa_o_npc_surpreso() -> void:
	var npc := _npc(_def_teste("res://entities/characters/corpo_treinador_tico.tscn", "x_tico"))
	var corpo := npc.get_node("Corpo") as CorpoGltf
	EventBus.arena_challenge_started.emit("x_tico")

	EventBus.treinador_vencido.emit("x_tico")
	EventBus.battle_ended.emit()

	assert_eq(corpo.animacao_atual(), "surprised")
	assert_eq(corpo.expressao, "surpreso")


func test_guardiao_vencido_pela_insignia_tambem_fica_surpreso() -> void:
	var npc := _npc(_def_teste("res://entities/characters/corpo_guardiao_gota.tscn", "x_gota"))
	var corpo := npc.get_node("Corpo") as CorpoGltf
	EventBus.arena_challenge_started.emit("x_gota")

	EventBus.insignia_conquistada.emit("x_gota")
	EventBus.battle_ended.emit()

	assert_eq(corpo.animacao_atual(), "surprised")
	assert_eq(corpo.expressao, "surpresa")


func test_vencer_a_batalha_deixa_o_npc_feliz_e_depois_volta_ao_normal() -> void:
	var npc := _npc(_def_teste("res://entities/characters/corpo_treinador_bia.tscn", "x_bia"))
	var corpo := npc.get_node("Corpo") as CorpoGltf
	EventBus.arena_challenge_started.emit("x_bia")

	EventBus.battle_ended.emit()  ## sem vitória do jogador e sem jogador por perto

	assert_eq(corpo.animacao_atual(), "greet")
	assert_eq(corpo.expressao, "feliz")
	await wait_seconds(Npc.DURACAO_REACAO_SEG + 0.3)
	assert_eq(corpo.expressao, "normal", "reação passageira")


func test_batalha_selvagem_nao_mexe_nos_npcs() -> void:
	var npc := _npc(_def_teste("res://entities/characters/corpo_treinador_bia.tscn", "x_bia"))
	var corpo := npc.get_node("Corpo") as CorpoGltf

	EventBus.battle_ended.emit()

	assert_eq(corpo.animacao_atual(), "idle")
	assert_eq(corpo.expressao, "normal")


func test_concluir_a_missao_do_npc_deixa_ele_feliz() -> void:
	var def := NpcRegistry.get_npc("construtor")
	var npc := _npc(def)
	var outro := _npc(NpcRegistry.get_npc("comerciante"))
	var corpo := npc.get_node("Corpo") as CorpoGltf

	EventBus.quest_completed.emit("quest_07_abrigo")  ## npc_id = construtor

	assert_eq(corpo.animacao_atual(), "greet")
	assert_eq(corpo.expressao, "animado")
	assert_eq((outro.get_node("Corpo") as CorpoGltf).animacao_atual(), "idle", "só quem deu")
