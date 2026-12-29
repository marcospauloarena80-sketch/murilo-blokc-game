extends GutTest
## C-003 (Consolidação 2): todo .glb citado no catálogo (modelos.json e especies_g*.json) está
## no pacote principal (index.pck: preset "Web" não o exclui) ou no export_files do preset
## "Pokemon G<N>" do pacote dele — lendo o export_presets.cfg REAL. Antes, 185 modelos próprios
## ficavam fora de todo pacote e o teste antigo só olhava a pasta (ver C_INFRA.md).

const PRESETS: String = "res://export_presets.cfg"


func test_todo_glb_do_catalogo_esta_no_principal_ou_num_pacote_do_preset_real() -> void:
	var presets := ConfigFile.new()
	assert_eq(presets.load(PRESETS), OK, "export_presets.cfg lido")
	var problemas := _problemas(presets, _glbs_do_catalogo())
	assert_eq(problemas.size(), 0, "GLB fora do pacote: %s" % [problemas.slice(0, 20)])


func test_catalogo_cita_os_glb_proprios_e_frigibax() -> void:
	var glbs := _glbs_do_catalogo()
	assert_gt(glbs.size(), 1100, "1174 GLB distintos no catálogo")
	assert_eq(
		String(glbs.get(ModelosPokemon.caminho("frigibax"), "")),
		"principal",
		"frigibax vai no index.pck"
	)


## O verificador acusa os casos antigos: preset G<N> sem o arquivo (Web sem excluir g*/) e um
## principal excluído do index.pck; o principal certo passa.
func test_verificador_acusa_preset_desatualizado() -> void:
	var presets := ConfigFile.new()
	presets.set_value("preset.0", "name", "Web")
	presets.set_value(
		"preset.0", "exclude_filter", "tools/*, assets/models/pokemon/principal/0996_*"
	)
	presets.set_value("preset.1", "name", "Pokemon G1")
	presets.set_value("preset.1", "export_files", PackedStringArray())
	var glbs := {
		ModelosPokemon.caminho("raichu_alola"): "g1",
		ModelosPokemon.caminho("frigibax"): "principal",
		ModelosPokemon.caminho("bulbasaur"): "principal",
	}
	var problemas := _problemas(presets, glbs)
	assert_eq(problemas.size(), 2, str(problemas))
	assert_false(str(problemas).contains("bulbasaur"), str(problemas))


## {res:// do glb: pacote} de modelos.json + especies_g*.json (campo "modelo").
func _glbs_do_catalogo() -> Dictionary:
	var r: Dictionary = {}
	var modelos := ModelosPokemon.modelos()
	for slug: String in modelos:
		var d: Dictionary = modelos[slug]
		r[String(d["glb"])] = String(d["pacote"])
	for g in range(1, 10):
		var texto := FileAccess.get_file_as_string("res://data/pokemon/especies_g%d.json" % g)
		var dados: Dictionary = JSON.parse_string(texto)
		for slug: String in dados:
			var glb := String((dados[slug] as Dictionary).get("modelo", ""))
			if glb != "" and not r.has(glb):
				r[glb] = "?" + slug  ## citado na espécie mas sem entrada em modelos.json
	return r


func _problemas(presets: ConfigFile, glbs: Dictionary) -> Array[String]:
	var web := ""
	var por_pacote: Dictionary = {}  ## "g<N>" -> {res:// -> true}
	for secao: String in presets.get_sections():
		var nome := String(presets.get_value(secao, "name", ""))
		if nome == "Web":
			web = secao
		elif nome.begins_with("Pokemon G"):
			var conjunto: Dictionary = {}
			for arq: String in presets.get_value(secao, "export_files", PackedStringArray()):
				conjunto[arq] = true
			por_pacote["g" + nome.substr(9)] = conjunto
	var filtros: Array[String] = []
	for f: String in String(presets.get_value(web, "exclude_filter", "")).split(","):
		if f.strip_edges() != "":
			filtros.append(f.strip_edges())
	var r: Array[String] = []
	for glb: String in glbs:
		var pacote := String(glbs[glb])
		var no_principal := not _excluido(glb.trim_prefix("res://"), filtros)
		var nos_pacotes: Array[String] = []
		for p: String in por_pacote:
			if (por_pacote[p] as Dictionary).has(glb):
				nos_pacotes.append(p)
		if not FileAccess.file_exists(glb):
			r.append("%s não existe" % glb)
		elif pacote == "principal" and not (no_principal and nos_pacotes.is_empty()):
			r.append("%s deveria estar só no index.pck" % glb)
		elif pacote != "principal" and (no_principal or nos_pacotes != [pacote]):
			r.append("%s deveria estar só em %s (está em %s)" % [glb, pacote, nos_pacotes])
	return r


## Mesmo critério do export do Godot (matchn: '*' casa '/').
func _excluido(caminho: String, filtros: Array[String]) -> bool:
	for f: String in filtros:
		if caminho.matchn(f):
			return true
	return false
