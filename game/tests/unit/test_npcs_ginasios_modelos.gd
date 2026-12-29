extends GutTest
## G-001 (Consolidação 2): NPCs dos 17 ginásios monumentais
## (data/campanha/monumentais/) usam os modelos aprovados (GLB/cena própria),
## nunca a caixa (CorpoBlocos). Única exceção permitida: o líder (marcador
## indefinido pelo dono, C7); o líder do Pedra já tem modelo próprio.

const PASTA: String = "res://data/campanha/monumentais/ginasio_%s.json"
const TIPOS: Array[String] = [
	"rock",
	"water",
	"electric",
	"fire",
	"grass",
	"flying",
	"ice",
	"bug",
	"ground",
	"psychic",
	"ghost",
	"dragon",
	"dark",
	"fairy",
	"fighting",
	"poison",
	"steel",
]


func _ler(tipo: String) -> Dictionary:
	var dados: Variant = JSON.parse_string(FileAccess.get_file_as_string(PASTA % tipo))
	return dados if dados is Dictionary else {}


func _e_lider(tipo: String, cfg: Dictionary) -> bool:
	return String(cfg.get("arena", "")) == "ginasio_" + tipo


func _sala_de(c: Dictionary, pos: Array) -> String:
	var melhor := ""
	var area := 1 << 30
	for a: Dictionary in c["ambientes"]:
		if not SalasNormal.SALAS.has(String(a["tipo"])):
			continue
		var r := GinasioMonumental.ret(a)
		if r.has_point(Vector2i(int(pos[0]), int(pos[1]))) and r.get_area() < area:
			melhor = String(a["tipo"])
			area = r.get_area()
	return melhor


func test_todo_npc_fora_o_lider_tem_modelo_valido(p: Variant = use_parameters(TIPOS)) -> void:
	var tipo := String(p)
	var c := _ler(tipo)
	var npcs := GinasioFisico.npcs_da_planta(c, tipo)
	assert_gte(npcs.size(), 7, tipo + ": 3 de apoio + 2 treinadores + líder + laboratório")
	for cfg: Dictionary in npcs:
		if _e_lider(tipo, cfg):
			continue
		var modelo := String(cfg.get("modelo", ""))
		var rotulo := "%s %s" % [tipo, cfg["id"]]
		assert_ne(modelo, "", rotulo + ": sem caixa fora do líder")
		if modelo == "":
			continue
		assert_true(ResourceLoader.exists(modelo), rotulo + ": arquivo existe")
		var cena := load(modelo) as PackedScene
		assert_not_null(cena, rotulo + ": carrega")
		if cena == null:
			continue
		var corpo := cena.instantiate()
		assert_true(corpo is Node3D, rotulo + ": é Node3D")
		assert_false(corpo is CorpoBlocos, rotulo + ": não é a caixa")
		corpo.free()


func test_lider_so_tem_modelo_aprovado_ou_fica_na_caixa(p: Variant = use_parameters(TIPOS)) -> void:
	var tipo := String(p)
	var c := _ler(tipo)
	var lideres := 0
	for cfg: Dictionary in c["npcs"]:
		if not _e_lider(tipo, cfg):
			continue
		lideres += 1
		var modelo := String(cfg.get("modelo", ""))
		if tipo == "rock":
			assert_eq(modelo, "res://entities/characters/corpo_rock_lider.tscn")
		else:
			assert_eq(modelo, "", tipo + ": líder segue na caixa (C7: marcador do dono)")
	assert_eq(lideres, 1, tipo)


func test_npc_recebe_o_corpo_do_modelo_e_cabe_na_sala(p: Variant = use_parameters(TIPOS)) -> void:
	var tipo := String(p)
	var c := _ler(tipo)
	for cfg: Dictionary in GinasioFisico.npcs_da_planta(c, tipo):
		if _e_lider(tipo, cfg):
			continue
		var rotulo := "%s %s" % [tipo, cfg["id"]]
		var npc := load("res://entities/npcs/npc.tscn").instantiate() as Npc
		add_child_autofree(npc)
		npc.configurar(GinasioFisico.def_do_npc(tipo, cfg))
		var corpo := npc.get_node("Corpo")
		assert_false(corpo is CorpoBlocos, rotulo + ": corpo trocado")
		assert_eq(corpo.scene_file_path, String(cfg["modelo"]), rotulo)
		assert_ne(_sala_de(c, cfg["pos"]), "", rotulo + ": dentro de uma sala")
