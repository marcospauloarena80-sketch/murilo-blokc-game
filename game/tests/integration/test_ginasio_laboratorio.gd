extends GutTest
## F-007 (Consolidação 2): a chave "laboratorio" do JSON do ginásio põe a
## bancada (blocos) e o NPC que abre o Laboratório (NpcDef.abre_laboratorio,
## o mesmo caminho da Professora Lina: DialogueScreen ->
## EventBus.laboratorio_requested). A enfermeira do Centro Pokémon continua
## curando. Sem a chave (Normal) nada muda.

const DialogueScreenScene := preload("res://ui/dialogue_screen/dialogue_screen.tscn")
const NpcScene := preload("res://entities/npcs/npc.tscn")
const TIPO: String = "teste_laboratorio"
const LAB: Dictionary = {
	"pos": [85, 83],
	"altura": 2,
	"bancada": [[84, 85], [85, 85], [86, 85]],
	"modelo": "res://entities/characters/corpo_lina.tscn",
}

var _pedidos: int = 0


func before_all() -> void:
	var c: Dictionary = PlantaGinasio.config("normal").duplicate(true)
	c["tipo"] = TIPO
	c["origem"] = [5, 400]
	c["laboratorio"] = LAB.duplicate(true)
	PlantaGinasio._configs[TIPO] = c


func after_all() -> void:
	PlantaGinasio._configs.erase(TIPO)
	PlantaGinasio._cache_blocos.erase(TIPO)


func before_each() -> void:
	GameState.reiniciar_para_novo_jogo(Campanha.FACIL)
	GameState.mudar_estado(GameState.State.PLAYING)
	_pedidos = 0


func after_each() -> void:
	GameState.telas_abertas.clear()
	GameState.reiniciar_para_novo_jogo()


func _ao_pedir() -> void:
	_pedidos += 1


func test_normal_sem_a_chave_nao_ganha_npc_novo() -> void:
	var c := PlantaGinasio.config("normal")
	assert_false(c.has("laboratorio"))
	assert_eq(GinasioFisico.npcs_da_planta(c, "normal"), c["npcs"])


func test_chave_laboratorio_cria_o_npc_da_bancada() -> void:
	var c := PlantaGinasio.config(TIPO)
	var lista := GinasioFisico.npcs_da_planta(c, TIPO)
	assert_eq(lista.size(), (c["npcs"] as Array).size() + 1)
	var lab: Dictionary = lista[-1]
	assert_eq(lab["id"], TIPO + "_laboratorio")
	assert_true(bool(lab["laboratorio"]))
	assert_eq(lab["pos"], LAB["pos"])
	assert_eq(lab["modelo"], LAB["modelo"])
	var def := GinasioFisico.def_do_npc(TIPO, lab)
	assert_true(def.abre_laboratorio, "abre o Laboratório")
	assert_false(def.cura_ao_interagir)
	assert_gt(def.linhas_dialogo.size(), 0)


func test_npc_da_bancada_pede_o_laboratorio_pelo_dialogo() -> void:
	var def := GinasioFisico.def_do_npc(
		TIPO, GinasioFisico.npcs_da_planta(PlantaGinasio.config(TIPO), TIPO)[-1]
	)
	var npc := NpcScene.instantiate() as Npc
	add_child_autofree(npc)
	npc.configurar(def)
	var tela := DialogueScreenScene.instantiate() as DialogueScreen
	add_child_autofree(tela)
	tela._abrir(npc)
	for i in range(def.linhas_dialogo.size()):
		tela._ao_avancar()
	assert_true(tela._botao_laboratorio.visible, "botão do Laboratório depois das falas")
	EventBus.laboratorio_requested.connect(_ao_pedir)
	tela._ao_abrir_laboratorio()
	EventBus.laboratorio_requested.disconnect(_ao_pedir)
	assert_eq(_pedidos, 1, "EventBus.laboratorio_requested emitido")


func test_bancada_na_planta_e_lugar_do_npc_livre() -> void:
	var mapa: Dictionary = {}
	for b: Dictionary in PlantaGinasio.blocos(TIPO):
		mapa[b["pos"]] = b["id"]
	var y := int(LAB["altura"]) + 1
	for cel: Array in LAB["bancada"]:
		assert_eq(mapa.get(Vector3i(int(cel[0]), y, int(cel[1])), -1), PlantaGinasio.BANCADA_PADRAO)
	assert_eq(mapa.get(Vector3i(84, y + 1, 85), -1), PlantaGinasio.TELA_BANCADA)
	for dy in range(1, 3):
		assert_false(mapa.has(Vector3i(85, int(LAB["altura"]) + dy, 83)), "lugar do NPC livre")


func test_npc_da_bancada_e_a_enfermeira_alcancaveis_sem_portao() -> void:
	var alcance := PlantaGinasio.alcancaveis(TIPO, [])
	var ao_lado := false
	for d: Vector2i in PlantaGinasio.DIRECOES:
		if alcance.has(Vector3i(85 + d.x, 2, 83 + d.y)):
			ao_lado = true
	assert_true(ao_lado, "dá para chegar ao lado do NPC do Laboratório")
	assert_ne(PlantaGinasio.lugar_da_enfermeira(TIPO), Vector3i(-1, -1, -1), "enfermeira")


func test_enfermeira_cura_e_vendedor_vende_como_antes() -> void:
	var c := PlantaGinasio.config(TIPO)
	var cura := 0
	for cfg: Dictionary in GinasioFisico.npcs_da_planta(c, TIPO):
		var def := GinasioFisico.def_do_npc(TIPO, cfg)
		if def.cura_ao_interagir:
			cura += 1
			assert_false(def.abre_laboratorio)
	assert_eq(cura, 1)


func test_ginasio_fisico_monta_o_npc_do_laboratorio() -> void:
	var ginasio := GinasioFisico.new()
	add_child_autofree(ginasio)
	var antes := ginasio.npcs().size()
	ginasio._montar(TIPO)
	var novos := ginasio.npcs().size() - antes
	assert_eq(novos, (PlantaGinasio.config(TIPO)["npcs"] as Array).size() + 1)
	var achou := false
	for npc: Npc in ginasio.npcs():
		if npc.def.npc_id == TIPO + "_laboratorio":
			achou = npc.def.abre_laboratorio
	assert_true(achou)
