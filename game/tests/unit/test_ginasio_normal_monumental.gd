extends GutTest
## Ginásio Normal monumental (Missão 4, ADR-045): os 11 ambientes da referência
## existem na planta, cada NPC fica no seu ambiente, o emblema aparece na
## fachada e no piso da arena, o percurso nunca prende o jogador e o número de
## luzes reais (tochas) fica dentro do orçamento da Web.

const AMBIENTES_OBRIGATORIOS: Array[String] = [
	"praca",
	"fachada_monumental",
	"jardim_lateral",
	"terraco",
	"telhado",
	"torre",
	"salao",
	"percurso",
	"arena_monumental",
	"vestiario",
	"centro_pokemon",
	"loja",
]
const AMBIENTE_DO_NPC: Dictionary = {
	"normal_recepcao": "salao",
	"normal_enfermeira": "centro_pokemon",
	"normal_vendedor": "loja",
	"normal_theo": "jardim_interno",
	"normal_marina": "galeria",
	"normal_rafael": "percurso",
	"normal_helena": "vestiario",
	"normal_andre": "arena_monumental",
}
## Cada tocha vira OmniLight3D e, no renderizador Compatibility, um passe a
## mais por malha iluminada: 17 tochas derrubavam a Web para ~50 fps.
const MAX_TOCHAS: int = 11

var _c: Dictionary
var _mapa: Dictionary = {}


func before_all() -> void:
	_c = PlantaGinasio.config("normal")
	for bloco: Dictionary in PlantaGinasio.blocos("normal"):
		_mapa[bloco["pos"]] = bloco["id"]


func _id(x: int, y: int, z: int) -> int:
	return int(_mapa.get(Vector3i(x, y, z), 0))


func _rects_do_tipo(tipo: String) -> Array[Rect2i]:
	var rects: Array[Rect2i] = []
	for a: Dictionary in _c["ambientes"]:
		if a["tipo"] == tipo:
			var x: Array = a["x"]
			var z: Array = a["z"]
			rects.append(Rect2i(x[0], z[0], int(x[1]) - int(x[0]) + 1, int(z[1]) - int(z[0]) + 1))
	return rects


func test_todos_os_ambientes_da_referencia_existem() -> void:
	for tipo: String in AMBIENTES_OBRIGATORIOS:
		assert_false(_rects_do_tipo(tipo).is_empty(), "ambiente %s" % tipo)
	assert_eq(_rects_do_tipo("torre").size(), 4, "quatro torres")


func test_cada_npc_fica_no_seu_ambiente() -> void:
	var achados := 0
	for cfg: Dictionary in _c["npcs"]:
		var id: String = cfg["id"]
		var pos: Array = cfg["pos"]
		var dentro := false
		for r: Rect2i in _rects_do_tipo(AMBIENTE_DO_NPC.get(id, "")):
			dentro = dentro or r.has_point(Vector2i(int(pos[0]), int(pos[1])))
		assert_true(dentro, "%s em %s" % [id, AMBIENTE_DO_NPC.get(id, "?")])
		achados += 1
	assert_eq(achados, AMBIENTE_DO_NPC.size(), "todos os NPCs conferidos")


func test_emblema_na_fachada_e_no_piso_da_arena() -> void:
	var cores := {}
	for p: Vector3i in _mapa:
		if p.z >= 2 and p.z <= 6 and p.x == 40 and p.y >= 7 and p.y <= 21:
			cores[_mapa[p]] = true
	assert_true(cores.has(GinasioMonumental.VERMELHO), "fachada tem vermelho")
	assert_true(cores.has(GinasioMonumental.BRANCO), "fachada tem branco")
	assert_true(cores.has(GinasioMonumental.PRETO), "fachada tem preto")
	assert_eq(_id(40, 2, 24), GinasioMonumental.BRANCO, "botão no centro da arena")
	var piso := [_id(40, 2, 20), _id(40, 2, 28)]
	assert_has(piso, GinasioMonumental.VERMELHO, "metade vermelha no piso")


func test_degraus_do_percurso_sobem_no_maximo_um_bloco() -> void:
	for a: Dictionary in _c["ambientes"]:
		if a["tipo"] != "percurso":
			continue
		var degraus: Array = a["degraus"]
		for i in range(1, degraus.size()):
			var dz := absi(int(degraus[i][0]) - int(degraus[i - 1][0]))
			var dh := absi(int(degraus[i][1]) - int(degraus[i - 1][1]))
			assert_eq(dz, 1, "fileiras vizinhas")
			assert_lte(dh, 1, "diferença de altura entre fileiras")


func test_luzes_reais_dentro_do_orcamento() -> void:
	var tochas := 0
	var lanternas := 0
	for p: Vector3i in _mapa:
		if _mapa[p] == GinasioMonumental.TOCHA:
			tochas += 1
		elif _mapa[p] == GinasioMonumental.LANTERNA:
			lanternas += 1
	assert_lte(tochas, MAX_TOCHAS, "tochas criam OmniLight3D")
	assert_gt(lanternas, 20, "o resto da iluminação é bloco emissivo")


func test_planta_cabe_no_mundo_e_respeita_a_altura() -> void:
	var tam := PlantaGinasio.tamanho("normal")
	var fora: Array[Vector3i] = []
	for p: Vector3i in _mapa:
		if (
			p.x < 0
			or p.x >= tam.x
			or p.z < 0
			or p.z >= tam.y
			or p.y < 0
			or p.y > GinasioMonumental.ALTURA_MAXIMA
		):
			fora.append(p)
	assert_eq(fora, [] as Array[Vector3i], "blocos fora do terreno do ginásio")


## Quem atende atrás de balcão (Lia, Dora, Bento) precisa aparecer na mira de
## quem chega pela frente: o raio do olho até a cabeça não pode bater em bloco.
func test_atendentes_visiveis_por_cima_do_balcao() -> void:
	var frente := {
		"normal_recepcao": Vector2i(0, -4),
		"normal_enfermeira": Vector2i(-4, 0),
		"normal_vendedor": Vector2i(4, 0),
	}
	for cfg: Dictionary in _c["npcs"]:
		if not frente.has(cfg["id"]):
			continue
		var pos: Array = cfg["pos"]
		var d: Vector2i = frente[cfg["id"]]
		var y := float(cfg.get("altura", 0))
		var olho := Vector3(int(pos[0]) + d.x + 0.5, y + 2.6, int(pos[1]) + d.y + 0.5)
		var cabeca := Vector3(int(pos[0]) + 0.5, y + 2.5, int(pos[1]) + 0.5)
		var bloqueio := Vector3i(-1, -1, -1)
		for k in range(1, 40):
			var q := olho.lerp(cabeca, k / 40.0)
			var c := Vector3i(floori(q.x), floori(q.y), floori(q.z))
			if _id(c.x, c.y, c.z) != 0 and BlockRegistry.e_solido(_id(c.x, c.y, c.z)):
				bloqueio = c
				break
		assert_eq(bloqueio, Vector3i(-1, -1, -1), "%s escondido atrás de bloco" % cfg["id"])
