extends GutTest
## ADR-057: NpcDef.modelo troca o corpo de caixas do NPC pela cena pedida; o
## Theo do Ginásio Normal usa o CorpoTheo e continua com a mesma equipe.

const NpcScene := preload("res://entities/npcs/npc.tscn")
const MODELO_THEO: String = "res://entities/characters/corpo_theo.tscn"
## ADR-059: os quatro NPCs de apoio do vilarejo apontam para cenas GLB
## próprias e mantêm laboratório, missões, loja, troca e cura.
const APOIO_VILAREJO: Dictionary = {
	"lina": ["Professora Lina", "corpo_lina"],
	"construtor": ["Construtor", "corpo_construtor"],
	"comerciante": ["Comerciante", "corpo_comerciante"],
	"refugio": ["Refúgio", "corpo_refugio"],
}
## Arquivo de campanha -> id -> [nome, pos, cena, serviço].
const APOIO_GINASIOS: Dictionary = {
	"res://data/campanha/ginasio_normal.json":
	{
		"normal_recepcao": ["Recepcionista Lia", [59, 80], "corpo_lia", ""],
		"normal_enfermeira": ["Enfermeira Dora", [113, 68], "corpo_dora", "cura"],
		"normal_vendedor": ["Vendedor Bento", [5, 68], "corpo_bento", "loja"],
	},
	"res://data/campanha/ginasio_rock.json":
	{
		"rock_recepcao": ["Recepcionista", [5, 7], "corpo_rock_recepcao", ""],
		"rock_enfermeira": ["Enfermeira", [21, 7], "corpo_rock_enfermeira", "cura"],
		"rock_vendedor": ["Vendedor", [3, 4], "corpo_rock_vendedor", "loja"],
	},
}


func _def(modelo: String) -> NpcDef:
	var def := NpcDef.new()
	def.npc_id = "teste"
	def.nome = "Teste"
	def.modelo = modelo
	def.cor_cabelo = Color(0.5, 0.3, 0.1)
	return def


func test_sem_modelo_o_npc_continua_com_o_corpo_de_blocos() -> void:
	var npc := NpcScene.instantiate() as Npc
	add_child_autofree(npc)

	npc.configurar(_def(""))

	assert_is(npc.get_node("Corpo"), CorpoBlocos)


func test_com_modelo_o_corpo_vira_corpo_theo_no_mesmo_lugar_e_pintado() -> void:
	var npc := NpcScene.instantiate() as Npc
	npc.configurar(_def(MODELO_THEO))  # antes do add_child, como o GinasioFisico faz
	add_child_autofree(npc)

	var corpo := npc.get_node("Corpo") as CorpoTheo
	assert_not_null(corpo)
	assert_eq(corpo.position, Vector3(0.0, 0.95, 0.0), "pés no chão do NPC")
	assert_eq(corpo.mat_cabelo.albedo_color, Color(0.5, 0.3, 0.1), "cores do NpcDef")
	var corpos := 0
	for filho: Node in npc.get_children():
		if filho.name.begins_with("Corpo"):
			corpos += 1
	assert_eq(corpos, 1, "um corpo só")


func test_configurar_de_novo_nao_duplica_o_corpo() -> void:
	var npc := NpcScene.instantiate() as Npc
	add_child_autofree(npc)
	npc.configurar(_def(MODELO_THEO))
	var corpo_antes := npc.get_node("Corpo")

	npc.configurar(_def(MODELO_THEO))

	assert_eq(npc.get_node("Corpo"), corpo_antes)
	assert_eq(npc.get_node("Corpo").get_parent(), npc)


func test_placa_de_nome_fica_acima_do_cabelo_do_theo() -> void:
	var npc := NpcScene.instantiate() as Npc
	add_child_autofree(npc)
	npc.configurar(_def(MODELO_THEO))

	var topo := -INF
	for no: Node in npc.get_node("Corpo").find_children("*", "MeshInstance3D"):
		var malha := no as MeshInstance3D
		var caixa := malha.get_aabb()
		for i in 8:
			topo = maxf(topo, npc.to_local(malha.to_global(caixa.get_endpoint(i))).y)
	assert_lt(topo, (npc.get_node("Placa") as Label3D).position.y, "placa acima do cabelo")
	assert_lte(topo, 2.15)


func test_theo_do_ginasio_normal_pede_o_modelo_e_mantem_a_equipe() -> void:
	var planta: Dictionary = JSON.parse_string(
		FileAccess.get_file_as_string("res://data/campanha/ginasio_normal.json")
	)
	var theo: Dictionary = {}
	for npc: Dictionary in planta["npcs"]:
		if String(npc["id"]) == "normal_theo":
			theo = npc
	assert_eq(String(theo.get("modelo", "")), MODELO_THEO)
	assert_eq(String(theo["nome"]), "Theo")
	assert_eq([int(theo["pos"][0]), int(theo["pos"][1])], [14, 91])
	assert_eq(String(theo["arena"]), "intermediario_theo")

	var ginasios: Dictionary = JSON.parse_string(
		FileAccess.get_file_as_string("res://data/campanha/ginasios.json")
	)
	var equipe: Array = []
	var moedas: int = 0
	for treinador: Dictionary in ginasios["normal"]["intermediarios"]:
		if String(treinador["id"]) == "theo":
			for membro: Array in treinador["equipe"]:
				equipe.append([String(membro[0]), int(membro[1])])
			moedas = int(treinador["moedas"])
	assert_eq(equipe, [["sentret", 3], ["hoothoot", 4]], "Sentret 3 e Hoothoot 4")
	assert_eq(moedas, 100, "recompensa intacta")


## ADR-058: Marina, Rafael, Helena e André apontam para as cenas GLB e mantêm
## id, nome, posição, arena e equipe de ginasios.json.
func test_json_dos_quatro_treinadores_tem_modelo_glb_e_equipes_intactas() -> void:
	var dados: Dictionary = JSON.parse_string(
		FileAccess.get_file_as_string("res://data/campanha/ginasio_normal.json")
	)
	var esperado: Dictionary = {
		"normal_marina": ["Marina", [12, 113], "intermediario_marina", "corpo_marina"],
		"normal_rafael": ["Rafael", [62, 102], "intermediario_rafael_normal", "corpo_rafael"],
		"normal_helena": ["Helena", [91, 121], "intermediario_helena", "corpo_helena"],
		"normal_andre": ["Líder André", [91, 177], "ginasio_normal", "corpo_andre"],
	}
	var vistos := 0
	for npc: Dictionary in dados["npcs"]:
		if not esperado.has(npc["id"]):
			continue
		vistos += 1
		var e: Array = esperado[npc["id"]]
		assert_eq(String(npc["nome"]), e[0])
		assert_eq([int(npc["pos"][0]), int(npc["pos"][1])], e[1], String(npc["id"]) + " posição")
		assert_eq(String(npc["arena"]), e[2])
		assert_eq(String(npc["modelo"]), "res://entities/characters/%s.tscn" % e[3])
		assert_true(
			ResourceLoader.exists(String(npc["modelo"])), String(npc["id"]) + " cena existe"
		)
	assert_eq(vistos, 4)
	var ginasios: Dictionary = JSON.parse_string(
		FileAccess.get_file_as_string("res://data/campanha/ginasios.json")
	)
	var equipes: Dictionary = {}
	for t: Dictionary in ginasios["normal"]["intermediarios"]:
		equipes[String(t["id"])] = t
	assert_eq(equipes["marina"]["equipe"], [["meowth", 5.0], ["eevee", 6.0], ["furret", 7.0]])
	assert_eq(int(equipes["marina"]["moedas"]), 200)
	assert_eq(
		equipes["rafael_normal"]["equipe"], [["porygon", 8.0], ["lickitung", 9.0], ["tauros", 10.0]]
	)
	assert_eq(
		equipes["helena"]["equipe"], [["porygon2", 10.0], ["kangaskhan", 11.0], ["snorlax", 12.0]]
	)
	assert_eq(ginasios["normal"]["lider"], "André")
	assert_eq(
		ginasios["normal"]["equipe"],
		["sentret", "eevee", "porygon2", "ursaring", "kangaskhan", "snorlax"]
	)


func test_npc_com_modelo_glb_recebe_corpo_gltf_no_lugar_e_pintado_sem_erro() -> void:
	var npc := NpcScene.instantiate() as Npc
	npc.configurar(_def("res://entities/characters/corpo_marina.tscn"))
	add_child_autofree(npc)

	var corpo := npc.get_node("Corpo") as CorpoGltf
	assert_not_null(corpo)
	assert_eq(corpo.position, Vector3(0.0, 0.95, 0.0))
	assert_eq(corpo.animacao_atual(), "idle")
	var topo := -INF
	for malha: MeshInstance3D in corpo.find_children("*", "MeshInstance3D", true, false):
		topo = maxf(topo, (malha.global_transform * malha.get_aabb()).end.y)
	assert_lt(topo, Npc.ALTURA_PLACA, "placa de nome acima do boné")


func test_npcs_de_apoio_do_vilarejo_pedem_cena_glb_e_mantem_os_servicos() -> void:
	for id: String in APOIO_VILAREJO:
		var def := NpcRegistry.get_npc(id)
		assert_eq(def.nome, APOIO_VILAREJO[id][0], id)
		assert_eq(def.modelo, "res://entities/characters/%s.tscn" % APOIO_VILAREJO[id][1], id)
		assert_true(ResourceLoader.exists(def.modelo), id + ": cena existe")
	assert_true(NpcRegistry.get_npc("lina").abre_laboratorio, "Lina abre o laboratório")
	assert_eq(NpcRegistry.get_npc("lina").oferece_quest_id, "quest_01_boas_vindas")
	assert_eq(NpcRegistry.get_npc("construtor").oferece_quest_id, "quest_07_abrigo")
	assert_true(NpcRegistry.get_npc("comerciante").abre_loja, "Comerciante abre a loja")
	assert_eq(NpcRegistry.get_npc("comerciante").troca_pede_item, "pedra")
	assert_true(NpcRegistry.get_npc("refugio").cura_ao_interagir, "Refúgio cura")


func test_json_dos_ginasios_da_cena_glb_aos_npcs_de_apoio_sem_mudar_servicos() -> void:
	for arquivo: String in APOIO_GINASIOS:
		var dados: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(arquivo))
		var esperados: Dictionary = APOIO_GINASIOS[arquivo]
		var vistos := 0
		for npc: Dictionary in dados["npcs"]:
			if not esperados.has(npc["id"]):
				continue
			vistos += 1
			var e: Array = esperados[npc["id"]]
			assert_eq(String(npc["nome"]), e[0], String(npc["id"]))
			assert_eq(
				[int(npc["pos"][0]), int(npc["pos"][1])], e[1], String(npc["id"]) + " posição"
			)
			assert_eq(String(npc["modelo"]), "res://entities/characters/%s.tscn" % e[2])
			assert_true(
				ResourceLoader.exists(String(npc["modelo"])), String(npc["id"]) + " cena existe"
			)
			if e[3] != "":
				assert_true(bool(npc[e[3]]), "%s: %s" % [String(npc["id"]), String(e[3])])
		assert_eq(vistos, 3, arquivo)


func test_abrir_o_dialogo_toca_a_saudacao_e_troca_a_expressao_e_fechar_volta_ao_normal() -> void:
	var npc := NpcScene.instantiate() as Npc
	npc.configurar(_def("res://entities/characters/corpo_lina.tscn"))
	add_child_autofree(npc)
	var outro := NpcScene.instantiate() as Npc
	outro.configurar(_def("res://entities/characters/corpo_lina.tscn"))
	add_child_autofree(outro)
	var corpo := npc.get_node("Corpo") as CorpoGltf

	EventBus.dialogue_started.emit(npc)

	assert_eq(corpo.animacao_atual(), "greet", "saudação")
	assert_eq(corpo.expressao, "explicando", "segunda expressão da lista")
	assert_eq(
		(outro.get_node("Corpo") as CorpoGltf).animacao_atual(), "idle", "só o NPC do diálogo"
	)

	EventBus.dialogue_ended.emit()

	assert_eq(corpo.expressao, "normal", "fechar volta ao repouso")


func test_npc_de_caixas_ignora_a_saudacao_sem_erro() -> void:
	var npc := NpcScene.instantiate() as Npc
	add_child_autofree(npc)
	npc.configurar(_def(""))

	EventBus.dialogue_started.emit(npc)
	EventBus.dialogue_ended.emit()

	assert_is(npc.get_node("Corpo"), CorpoBlocos)
