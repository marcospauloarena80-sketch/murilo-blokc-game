extends GutTest
## Ginásio Normal monumental (Missão 4, ADR-045; expansão, ADR-053): os
## ambientes das referências existem com o tamanho e o pé-direito pedidos, na
## sequência hall -> recepção -> corredor -> percurso -> vestiário -> Portal,
## o Centro Pokémon à esquerda e a Loja à direita de quem entra, cada NPC no
## seu ambiente, o mobiliário das referências, o percurso sobre piscinas onde
## a queda seria alta, o Portal com a grade erguida e a arena monumental atrás
## (ADR-055), e o número de luzes reais (tochas) dentro do orçamento da Web.

const AMBIENTES_OBRIGATORIOS: Array[String] = [
	"praca",
	"embasamento",
	"patio",
	"torre",
	"hall",
	"recepcao",
	"loja",
	"centro_pokemon",
	"corredor",
	"percurso",
	"vestiario",
	"portal",
	"arena_monumental",
	"reserva",
	"passagem",
]
const AMBIENTE_DO_NPC: Dictionary = {
	"normal_recepcao": "recepcao",
	"normal_enfermeira": "centro_pokemon",
	"normal_vendedor": "loja",
	"normal_theo": "corredor",
	"normal_marina": "percurso",
	"normal_rafael": "percurso",
	"normal_helena": "vestiario",
	"normal_andre": "arena_monumental",
}
## Interior mínimo (largura e profundidade, sem as paredes) e faixa de
## pé-direito pedidos na missão de expansão.
const PEDIDO: Dictionary = {
	"hall": [48, 40, 20, 24],
	"recepcao": [42, 34, 14, 18],
	"centro_pokemon": [34, 30, 12, 15],
	"loja": [34, 30, 12, 15],
	"percurso": [64, 48, 14, 20],
	"vestiario": [38, 30, 12, 15],
	"portal": [28, 24, 16, 20],
	## ADR-055: o fundo livre atrás do Portal (26 de interior) define o tamanho.
	"arena_monumental": [48, 26, 26, 30],
}
## Cada tocha vira OmniLight3D e, no renderizador Compatibility, um passe a
## mais por malha iluminada: 17 tochas derrubavam a Web para ~50 fps.
const MAX_TOCHAS: int = 11
## Queda de até 3 blocos não machuca (Player).
const QUEDA_SEGURA: int = 3

var _c: Dictionary
var _mapa: Dictionary = {}
var _elevacao: int


func before_all() -> void:
	_c = PlantaGinasio.config("normal")
	_elevacao = int(_c.get("elevacao", 0))
	for bloco: Dictionary in PlantaGinasio.blocos("normal"):
		_mapa[bloco["pos"]] = bloco["id"]


func _id(x: int, y: int, z: int) -> int:
	return int(_mapa.get(Vector3i(x, y, z), 0))


## id na altura y relativa ao piso do prédio.
func _no_piso(x: int, y: int, z: int) -> int:
	return _id(x, y + _elevacao, z)


func _ambientes(tipo: String) -> Array[Dictionary]:
	var lista: Array[Dictionary] = []
	for a: Dictionary in _c["ambientes"]:
		if a["tipo"] == tipo:
			lista.append(a)
	return lista


func _rects_do_tipo(tipo: String) -> Array[Rect2i]:
	var rects: Array[Rect2i] = []
	for a: Dictionary in _ambientes(tipo):
		rects.append(GinasioMonumental.ret(a))
	return rects


func _conta(ids: Array, r: Rect2i = Rect2i(0, 0, 999, 999)) -> int:
	var n := 0
	for p: Vector3i in _mapa:
		if ids.has(_mapa[p]) and r.has_point(Vector2i(p.x, p.z)):
			n += 1
	return n


func test_todos_os_ambientes_existem() -> void:
	for tipo: String in AMBIENTES_OBRIGATORIOS:
		assert_false(_rects_do_tipo(tipo).is_empty(), "ambiente %s" % tipo)
	assert_eq(_rects_do_tipo("torre").size(), 4, "quatro torres")
	assert_eq(_rects_do_tipo("patio").size(), 2, "pátio-jardim dos dois lados do hall")
	assert_eq(_rects_do_tipo("arena_monumental").size(), 1, "arena monumental atrás do Portal")


func test_ambientes_com_tamanho_e_pe_direito_pedidos() -> void:
	for tipo: String in PEDIDO:
		var pedido: Array = PEDIDO[tipo]
		var a: Dictionary = _ambientes(tipo)[0]
		var interior := GinasioMonumental.ret(a).grow(-1)
		assert_gte(interior.size.x, int(pedido[0]), "%s: largura" % tipo)
		assert_gte(interior.size.y, int(pedido[1]), "%s: profundidade" % tipo)
		var altura := int(a["altura"])
		assert_between(altura, int(pedido[2]), int(pedido[3]), "%s: pé-direito" % tipo)
		## Do piso ao forro a parede sobe inteira (longe das portas) e o forro fecha.
		var z := interior.position.y + 1
		var x := interior.position.x - 1
		for y in range(0, altura + 2):
			assert_ne(_no_piso(x, y, z), 0, "%s: parede em y %d" % [tipo, y])
		## O forro fecha (ou, na arena, o lanternim de vidro logo acima dele).
		var centro := interior.get_center()
		var fecha := false
		for y in range(altura + 1, altura + 6):
			fecha = fecha or _no_piso(centro.x, y, centro.y) != 0
		assert_true(fecha, "%s: forro" % tipo)


func test_corredor_largo_e_complexo_maior_que_o_antigo() -> void:
	var corredor := GinasioMonumental.ret(_ambientes("corredor")[0]).grow(-1)
	assert_gte(mini(corredor.size.x, corredor.size.y), 8, "corredor de 8 ou mais")
	assert_between(int(_ambientes("corredor")[0]["altura"]), 12, 18, "pé-direito do corredor")
	var tam := PlantaGinasio.tamanho("normal")
	assert_gte(tam.x * tam.y, 170 * 125, "área do complexo")
	assert_gt(tam.x * tam.y, 81 * 43 * 6, "mais de seis vezes o ginásio antigo (81x43)")


func test_sequencia_dos_ambientes_da_entrada_ao_portal() -> void:
	var hall := _rects_do_tipo("hall")[0]
	var recepcao := _rects_do_tipo("recepcao")[0]
	var corredor := _rects_do_tipo("corredor")[0]
	var percurso := _rects_do_tipo("percurso")[0]
	var vestiario := _rects_do_tipo("vestiario")[0]
	var portal := _rects_do_tipo("portal")[0]
	var porta: Array = _c["porta"]
	assert_eq(hall.position.y, _rects_do_tipo("embasamento")[0].position.y + 1, "hall na frente")
	assert_between(int(porta[0]), hall.position.x, hall.end.x - 1, "porta no hall")
	assert_eq(recepcao.position.y, hall.end.y - 1, "recepção ao fundo do hall")
	assert_eq(corredor.position.y, recepcao.end.y - 1, "corredor atrás da recepção")
	assert_eq(percurso.position.y, corredor.end.y - 1, "percurso depois do corredor")
	assert_eq(vestiario.position.x, percurso.end.x - 1, "vestiário ao lado do percurso")
	assert_eq(portal.position.y, vestiario.end.y - 1, "Portal depois do vestiário")


## Quem entra olha para +z: a esquerda é +x. Centro à esquerda, Loja à direita.
func test_centro_a_esquerda_e_loja_a_direita_de_quem_entra() -> void:
	var porta: Array = _c["porta"]
	var eixo := (int(porta[0]) + int(porta[1])) / 2.0
	var recepcao := _rects_do_tipo("recepcao")[0]
	var centro := _rects_do_tipo("centro_pokemon")[0]
	var loja := _rects_do_tipo("loja")[0]
	assert_gt(float(centro.get_center().x), eixo, "Centro Pokémon à esquerda (+x)")
	assert_lt(float(loja.get_center().x), eixo, "Loja à direita (-x)")
	assert_eq(centro.position.x, recepcao.end.x - 1, "Centro encosta na recepção")
	assert_eq(loja.end.x - 1, recepcao.position.x, "Loja encosta na recepção")


func test_cada_npc_fica_no_seu_ambiente() -> void:
	var achados := 0
	for cfg: Dictionary in _c["npcs"]:
		var id: String = cfg["id"]
		var pos: Array = cfg["pos"]
		var dentro := false
		for r: Rect2i in _rects_do_tipo(AMBIENTE_DO_NPC.get(id, "")):
			dentro = dentro or r.grow(-1).has_point(Vector2i(int(pos[0]), int(pos[1])))
		assert_true(dentro, "%s em %s" % [id, AMBIENTE_DO_NPC.get(id, "?")])
		achados += 1
	assert_eq(achados, AMBIENTE_DO_NPC.size(), "todos os NPCs conferidos")


func test_cura_e_loja_continuam_com_dora_e_bento() -> void:
	for cfg: Dictionary in _c["npcs"]:
		assert_eq(
			bool(cfg.get("cura", false)), cfg["id"] == "normal_enfermeira", "%s cura" % cfg["id"]
		)
		assert_eq(
			bool(cfg.get("loja", false)), cfg["id"] == "normal_vendedor", "%s loja" % cfg["id"]
		)
	## ADR-054: a tela da loja do Bento se chama "Loja do Ginásio".
	var fisico := GinasioFisico.new()
	add_child_autofree(fisico)
	for cfg: Dictionary in _c["npcs"]:
		if cfg["id"] == "normal_vendedor":
			fisico._criar_npc("normal", cfg)
	var bento := fisico.get_node_or_null("normal_vendedor") as Npc
	assert_not_null(bento, "Bento criado")
	if bento != null:
		assert_eq(bento.def.nome_da_loja, "Loja do Ginásio", "título da loja do Bento")


func test_emblema_na_fachada_e_no_piso_da_recepcao() -> void:
	var hall := _rects_do_tipo("hall")[0]
	var meio := hall.get_center().x
	var cores := {}
	for y in range(_elevacao + 8, GinasioMonumental.ALTURA_MAXIMA + 1):
		cores[_id(meio, y, hall.position.y)] = true
	assert_true(cores.has(GinasioMonumental.VERMELHO), "fachada tem vermelho")
	assert_true(cores.has(GinasioMonumental.BRANCO), "fachada tem branco")
	assert_true(cores.has(GinasioMonumental.PRETO), "fachada tem preto")
	assert_true(cores.has(GinasioMonumental.FAIXA), "aro aceso em volta do emblema")
	var r := _rects_do_tipo("recepcao")[0].grow(-1)
	var balcao := int(_ambientes("recepcao")[0]["balcao"])
	var ez := (r.position.y + balcao) / 2
	assert_eq(_no_piso(meio, 0, ez), GinasioMonumental.BRANCO, "botão no centro do emblema")
	assert_eq(_no_piso(meio, 0, ez + 3), GinasioMonumental.VERMELHO, "metade vermelha")


func test_mobiliario_das_referencias() -> void:
	var loja := _rects_do_tipo("loja")[0]
	assert_gte(_conta([GinasioMonumental.PRATELEIRA_BOLAS], loja), 20, "loja: Poké Bolas")
	assert_gte(_conta([GinasioMonumental.CABIDE], loja), 9, "loja: roupas")
	assert_gte(_conta([GinasioMonumental.CRISTAL, GinasioMonumental.AMBAR], loja), 4, "vitrines")
	var centro := _rects_do_tipo("centro_pokemon")[0]
	## ADR-054: máquina 2x2x2 mais a estação de cura de 5 atrás da Dora, com a
	## cruz no meio dela (e a da marquise).
	assert_eq(_conta([GinasioMonumental.MAQUINA_CURA], centro), 8 + 5, "máquinas de cura")
	assert_eq(_conta([GinasioMonumental.CRUZ], centro), 2, "cruz na marquise e na estação")
	assert_gte(_conta([GinasioMonumental.MAQUINA_VENDA], centro), 4, "máquinas de venda")
	var vestiario := _rects_do_tipo("vestiario")[0]
	assert_gte(_conta([GinasioMonumental.ARMARIO_EMBLEMA], vestiario), 80, "armários")
	assert_gte(_conta([GinasioMonumental.ESPELHO], vestiario), 20, "espelhos")
	assert_gte(_conta([GinasioMonumental.PIA], vestiario), 10, "pias")
	assert_gte(_conta([GinasioMonumental.TOALHA], vestiario), 8, "toalhas")
	var percurso := _rects_do_tipo("percurso")[0]
	assert_gte(_conta([GinasioMonumental.SETA], percurso), 20, "setas nas largadas")
	assert_gte(_conta([GinasioMonumental.AGUA], percurso), 500, "piscinas")


## Toda plataforma alta (queda de mais de 3) tem piscina ou guarda-corpo em
## volta: quem escorrega da beirada cai na água.
func test_queda_das_plataformas_altas_cai_na_agua() -> void:
	var a: Dictionary = _ambientes("percurso")[0]
	var plataformas: Array[Rect2i] = []
	for p: Array in a["plataformas"]:
		plataformas.append(Rect2i(p[0], p[1], int(p[2]) - int(p[0]) + 1, int(p[3]) - int(p[1]) + 1))
	var secas: Array[String] = []
	for i in range(plataformas.size()):
		var h := int(a["plataformas"][i][4])
		if h <= QUEDA_SEGURA:
			continue
		var r := plataformas[i]
		for x in range(r.position.x - 1, r.end.x + 1):
			for z in range(r.position.y - 1, r.end.y + 1):
				if r.has_point(Vector2i(x, z)):
					continue
				var beirada := Vector2i(
					clampi(x, r.position.x, r.end.x - 1), clampi(z, r.position.y, r.end.y - 1)
				)
				if BlockRegistry.e_solido(_no_piso(beirada.x, h + 1, beirada.y)):
					continue  ## guarda-corpo (ou lanterna do canto)
				var noutra := false
				for outra: Rect2i in plataformas:
					noutra = noutra or outra.has_point(Vector2i(x, z))
				if not noutra and _no_piso(x, 0, z) != GinasioMonumental.AGUA:
					secas.append("%d,%d (h %d)" % [x, z, h])
	assert_eq(secas, [] as Array[String], "beiradas altas sobre piso seco")


func test_portal_monumental_com_a_grade_erguida() -> void:
	var p: Dictionary = _ambientes("portal")[0]["portal"]
	var px: Array = p["x"]
	var pz: Array = p["z"]
	var vao: Array = p["vao"]
	var largura := int(px[1]) - int(px[0]) + 1
	var fundo := int(pz[1]) - int(pz[0]) + 1
	assert_between(largura, 16, 20, "largura do Portal")
	assert_between(int(p["topo"]), 14, 18, "altura do Portal")
	assert_between(fundo, 4, 6, "profundidade do Portal")
	assert_gte(int(vao[1]) - int(vao[0]) + 1, 9, "vão largo")
	assert_gte(int(p["altura_vao"]), 10, "vão alto")
	## ADR-055: a grade fica recolhida nas 3 linhas de cima do vão (barras de
	## cerca a cada 2, sem buraco de 2 de altura entre elas) e a passagem embaixo
	## fica livre em toda a largura.
	assert_eq(String(p.get("grade", "")), "erguida", "grade erguida na planta")
	var zg := (int(pz[0]) + int(pz[1])) / 2
	var hv := int(p["altura_vao"])
	var buracos := 0
	var obstaculos := 0
	for x in range(int(vao[0]), int(vao[1]) + 1):
		for y in range(1, hv - 2):
			if BlockRegistry.e_solido(_no_piso(x, y, zg)):
				obstaculos += 1
		for y in range(hv - 2, hv):
			var livre := not BlockRegistry.e_solido(_no_piso(x, y, zg))
			if livre and not BlockRegistry.e_solido(_no_piso(x, y + 1, zg)):
				buracos += 1
		if (x - int(vao[0])) % 2 == 0:
			assert_eq(_no_piso(x, hv, zg), GinasioMonumental.CERCA, "barra da grade em x %d" % x)
	assert_eq(obstaculos, 0, "passagem livre embaixo da grade")
	assert_eq(buracos, 0, "grade recolhida sem buraco")
	## Atrás da grade, o túnel atravessa a parede até a arena.
	var meio := (int(vao[0]) + int(vao[1])) / 2
	var parede := GinasioMonumental.ret(_ambientes("portal")[0]).end.y - 1
	assert_false(BlockRegistry.e_solido(_no_piso(meio, 2, parede)), "túnel aberto na parede")


## ADR-055: a arena ocupa o fundo atrás do Portal; o terraço a oeste dela
## continua reserva (piso pronto, nada construído em cima).
func test_arena_atras_do_portal_e_reserva_no_terraco() -> void:
	var portal := _rects_do_tipo("portal")[0]
	var arena := _rects_do_tipo("arena_monumental")[0]
	var atras := Vector2i(portal.get_center().x, portal.end.y + 8)
	assert_true(arena.has_point(atras), "arena atrás do Portal")
	assert_ne(_no_piso(atras.x, 0, atras.y), 0, "piso do campo")
	assert_eq(_no_piso(atras.x, 1, atras.y), 0, "campo livre")
	var terraco := Vector2i(arena.position.x - 20, arena.get_center().y)
	assert_true(_rects_do_tipo("reserva")[0].has_point(terraco), "terraço na reserva")
	assert_ne(_no_piso(terraco.x, 0, terraco.y), 0, "piso do terraço")
	assert_eq(_no_piso(terraco.x, 1, terraco.y), 0, "terraço sem construção")


func test_luzes_reais_dentro_do_orcamento() -> void:
	var tochas := _conta([GinasioMonumental.TOCHA])
	assert_lte(tochas, MAX_TOCHAS, "tochas criam OmniLight3D")
	assert_gt(_conta([GinasioMonumental.LANTERNA]), 100, "o resto da iluminação é bloco emissivo")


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
		## E há balcão entre os dois.
		var balcao := false
		for k in range(1, 4):
			var b := Vector2i(int(pos[0]), int(pos[1])) + d * k / 4
			balcao = balcao or _no_piso(b.x, 1, b.y) != 0
		assert_true(balcao, "%s atende atrás de balcão" % cfg["id"])
