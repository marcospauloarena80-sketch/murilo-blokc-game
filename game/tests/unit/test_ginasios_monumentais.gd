extends GutTest
## F-009 (Consolidação 2): os 17 ginásios monumentais gerados por
## tools/campanha/gerar_ginasios_monumentais.py (traçado do Normal + tema) em
## data/campanha/monumentais/. Não entram no mundo (R2.3): aqui são montados
## trocando a configuração do tipo só durante o teste. Dados de todos os 17;
## geometria e percurso dos dois pilotos (Fogo e Planta) e do Pedra (modelos
## próprios da jornada).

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
const GEOMETRIA: Array[String] = ["fire", "grass", "rock"]
const MODELOS_APROVADOS: Array[String] = [
	"res://entities/characters/corpo_lia.tscn",
	"res://entities/characters/corpo_dora.tscn",
	"res://entities/characters/corpo_bento.tscn",
	"res://entities/characters/corpo_lina.tscn",
	"res://entities/characters/corpo_rock_recepcao.tscn",
	"res://entities/characters/corpo_rock_enfermeira.tscn",
	"res://entities/characters/corpo_rock_vendedor.tscn",
	"res://entities/characters/corpo_rock_mineira.tscn",
	"res://entities/characters/corpo_rock_alpinista.tscn",
	"res://entities/characters/corpo_rock_lider.tscn",
]
const MAX_TOCHAS: int = 11

var _originais: Dictionary = {}


func _ler(tipo: String) -> Dictionary:
	var dados: Variant = JSON.parse_string(FileAccess.get_file_as_string(PASTA % tipo))
	return dados if dados is Dictionary else {}


func _limpar_caches(tipo: String) -> void:
	PlantaGinasio._cache_blocos.erase(tipo)
	PlantaGinasio._lugar_da_enfermeira.erase(tipo)
	for chave: String in PlantaGinasio._cache_por_chunk.keys():
		if chave.begins_with(tipo + "@"):
			PlantaGinasio._cache_por_chunk.erase(chave)


## Monta o monumental no lugar do ginásio do tipo (só neste teste).
func _usar_monumental(tipo: String) -> Dictionary:
	if not _originais.has(tipo):
		_originais[tipo] = PlantaGinasio.config(tipo)
	var c := _ler(tipo)
	c["origem"] = [5, 400]
	PlantaGinasio._configs[tipo] = c
	_limpar_caches(tipo)
	return c


func after_all() -> void:
	for tipo: String in _originais:
		PlantaGinasio._configs[tipo] = _originais[tipo]
		_limpar_caches(tipo)


func _ambiente_de(c: Dictionary, pos: Array) -> String:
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


func test_existem_os_17_e_nenhum_normal() -> void:
	for tipo: String in TIPOS:
		assert_true(FileAccess.file_exists(PASTA % tipo), tipo)
		assert_eq(String(_ler(tipo).get("tipo", "")), tipo)
	assert_false(FileAccess.file_exists(PASTA % "normal"), "o Normal não é gerado")


func test_tema_valido_e_inerte_ate_o_agente_do_tipo() -> void:
	for tipo: String in TIPOS:
		var tema := TemaGinasio.de(_ler(tipo))
		assert_eq(String(tema.get("tipo", "")), tipo)
		assert_eq(TemaGinasio.validar(tema), PackedStringArray(), tipo)


func test_npcs_com_modelos_aprovados_no_seu_ambiente() -> void:
	var lugar := {
		"cura": "centro_pokemon",
		"loja": "loja",
	}
	for tipo: String in TIPOS:
		var c := _ler(tipo)
		var npcs := GinasioFisico.npcs_da_planta(c, tipo)
		var com_cura := 0
		var com_lab := 0
		for cfg: Dictionary in npcs:
			var modelo := String(cfg.get("modelo", ""))
			var arena := String(cfg.get("arena", ""))
			if arena == "":
				assert_has(MODELOS_APROVADOS, modelo, "%s %s" % [tipo, cfg["id"]])
			var amb := _ambiente_de(c, cfg["pos"])
			if bool(cfg.get("cura", false)):
				com_cura += 1
				assert_eq(amb, lugar["cura"], "enfermeira no Centro Pokémon (%s)" % tipo)
			if bool(cfg.get("loja", false)):
				assert_eq(amb, lugar["loja"], "vendedor na Loja (%s)" % tipo)
			if bool(cfg.get("laboratorio", false)):
				com_lab += 1
				assert_eq(amb, "centro_pokemon", "bancada no Centro Pokémon (%s)" % tipo)
			if arena == "ginasio_" + tipo:
				assert_eq(amb, "arena_monumental", "líder na arena (%s)" % tipo)
		assert_eq(com_cura, 1, tipo)
		assert_eq(com_lab, 1, tipo)


func test_portoes_abrem_com_os_treinadores_do_proprio_ginasio() -> void:
	for tipo: String in TIPOS:
		var c := _ler(tipo)
		var arenas: Array = []
		for cfg: Dictionary in c["npcs"]:
			if cfg.has("arena"):
				arenas.append(cfg["arena"])
		for portao: Dictionary in c["portoes"]:
			assert_has(arenas, portao["abre"], tipo)
			assert_true(String(portao["abre"]).contains(tipo), tipo)


func _perto(alcance: Dictionary, pos: Array, altura: int) -> bool:
	for dx in range(-2, 3):
		for dz in range(-2, 3):
			for dy in range(-1, 2):
				if alcance.has(Vector3i(int(pos[0]) + dx, altura + dy, int(pos[1]) + dz)):
					return true
	return false


func test_percurso_dos_pilotos_e_do_pedra() -> void:
	for tipo: String in GEOMETRIA:
		var c := _usar_monumental(tipo)
		var tochas := 0
		for b: Dictionary in PlantaGinasio.blocos(tipo):
			if int(b["id"]) == GinasioMonumental.TOCHA:
				tochas += 1
		assert_lte(tochas, MAX_TOCHAS, "orçamento de luz (%s)" % tipo)
		var abertos: Array = []
		for portao: Dictionary in PlantaGinasio.portoes(tipo):
			abertos.append(portao["abre"])
		var todos := PlantaGinasio.alcancaveis(tipo, abertos)
		var fechado := PlantaGinasio.alcancaveis(tipo, [])
		for cfg: Dictionary in GinasioFisico.npcs_da_planta(c, tipo):
			var altura := int(cfg.get("altura", 0))
			assert_true(_perto(todos, cfg["pos"], altura), "%s alcançável" % cfg["id"])
			if String(cfg.get("arena", "")) == "ginasio_" + tipo:
				assert_false(_perto(fechado, cfg["pos"], altura), "líder atrás dos portões")
			if bool(cfg.get("cura", false)) or bool(cfg.get("laboratorio", false)):
				assert_true(_perto(fechado, cfg["pos"], altura), "%s sem portão" % cfg["id"])
		assert_ne(PlantaGinasio.lugar_da_enfermeira(tipo), Vector3i(-1, -1, -1))
