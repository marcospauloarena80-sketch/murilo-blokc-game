extends GutTest
## D-009 (Consolidação 2, R2.8): a matriz de montarias por espécie e forma
## (docs/qa/consolidacao2/matriz_montarias.csv, 1º revisor, e
## matriz_montarias_revisao.csv, 2º revisor) aplicada ao catálogo pelo gerador.
## Só o consenso dos dois revisores vale. As perguntas em aberto para o dono
## (D-008_REVISAO.md, "Decisões do dono") ficam CONGELADAS: o catálogo tem de
## manter o valor que tinha antes (coluna montaria_atual_catalogo).

const CSV_PRIMEIRO := "docs/qa/consolidacao2/matriz_montarias.csv"
const CSV_SEGUNDO := "docs/qa/consolidacao2/matriz_montarias_revisao.csv"
const MODOS: Array[String] = ["terra", "ar", "agua"]
## Animações de locomoção que sustentam cada modo (R2.8: sem animação, sem modo).
const ANIMACOES := {
	"terra": ["ground_walk", "ground_run"],
	"ar": ["air_fly", "air_glide"],
	"agua": ["water_swim", "surfacewater_swim", "watersurface_swim"],
}
## Congelados (aguardando dono): especie_id -> pergunta de D-008_REVISAO.md.
const CONGELADOS := {
	"gyarados": "1",
	"latias": "2",
	"latios": "2",
	"lugia": "3",
	"zapdos_galar": "4",
	"claydol": "5",
	"bronzong": "5",
	"garchomp": "6",
	"tauros_paldea_aqua": "6",
	"exeggutor": "7",
	"duraludon": "7",
	"machoke": "7",
	"mr_mime": "7",
	"kangaskhan": "7",
	"slaking": "7",
	"lickilicky": "7",
	"goodra": "7",
	"golurk": "7",
	"alakazam": "7",
	"honchkrow": "8",
	"staraptor": "8",
	"altaria": "8",
	"fearow": "8",
	"kilowattrel": "8",
	"volcarona": "8",
	"pidgeotto": "8",
	"noctowl": "8/9",
	"unfezant": "8/9",
	"talonflame": "8/9",
	"mandibuzz": "8/9",
	"bombirdier": "8/9",
	"flamigo": "8/9",
	"iron_moth": "8",
	"feraligatr": "9",
	"swanna": "9",
	"eelektross": "9",
	"kyurem": "9",
	"avalugg": "9",
	"dhelmise": "9",
	"moltres_galar": "10",
	"giratina_origin": "10",
	"cresselia": "10",
	"tornadus_therian": "10",
	"reshiram": "10",
	"zekrom": "10",
	"yveltal": "10",
	"lunala": "10",
	"necrozma_dawn_wings": "10",
	"iron_jugulis": "10",
	"roaring_moon": "10",
	## Divergências dos revisores sem pergunta formal: também sem consenso.
	"nidoqueen": "divergencia",
	"dewgong": "divergencia",
	"crobat": "divergencia",
	"dusknoir": "divergencia",
}

var _catalogo: Dictionary = {}  ## slug -> entrada
var _primeiro: Dictionary = {}  ## especie_id -> linha (Dictionary)
var _segundo: Dictionary = {}  ## especie -> linha


func before_all() -> void:
	for caminho: String in CatalogoPokemon.ARQUIVOS_ESPECIES:
		var lido: Variant = JSON.parse_string(FileAccess.get_file_as_string(caminho))
		if lido is Dictionary:
			var dados: Dictionary = lido
			_catalogo.merge(dados)
	for linha: Dictionary in _ler_csv(CSV_PRIMEIRO):
		_primeiro[String(linha["especie_id"])] = linha
	for linha: Dictionary in _ler_csv(CSV_SEGUNDO):
		_segundo[String(linha["especie"])] = linha


func _ler_csv(relativo: String) -> Array[Dictionary]:
	var caminho: String = ProjectSettings.globalize_path("res://").path_join("../").path_join(
		relativo
	)
	var linhas: Array[Dictionary] = []
	var arq := FileAccess.open(caminho, FileAccess.READ)
	if arq == null:
		return linhas
	var cab: PackedStringArray = arq.get_csv_line()
	while not arq.eof_reached():
		var campos: PackedStringArray = arq.get_csv_line()
		if campos.size() < cab.size():
			continue
		var linha: Dictionary = {}
		for i: int in cab.size():
			linha[cab[i]] = campos[i]
		linhas.append(linha)
	return linhas


## "terra|ar; assentos=1; velocidade=47" -> ["terra", "ar"]; vazio -> [].
func _modos_csv(texto: String) -> Array[String]:
	var saida: Array[String] = []
	var parte: String = texto.split(";")[0].strip_edges()
	for m: String in parte.split("|", false):
		if MODOS.has(m):
			saida.append(m)
	saida.sort()  ## a ordem em `tipos` não importa; compara como conjunto
	return saida


func _modos_catalogo(slug: String) -> Array[String]:
	var saida: Array[String] = []
	var e: Dictionary = _catalogo.get(slug, {})
	if e.has("montaria"):
		var mont: Dictionary = e["montaria"]
		for m: Variant in mont.get("tipos", []):
			saida.append(String(m))
	saida.sort()
	return saida


func _consenso(slug: String) -> bool:
	var seg: Dictionary = _segundo[slug]
	return seg["concorda"] == "sim" and not CONGELADOS.has(slug)


## Modos que o consenso manda ter: parte do valor de antes e aplica a decisão.
func _esperado(slug: String) -> Array[String]:
	var atual: Array[String] = _modos_csv(String(_primeiro[slug]["montaria_atual_catalogo"]))
	var decisao: String = String(_segundo[slug]["decisao_proposta"])
	if decisao.begins_with("NAO_MONTAVEL"):
		return []
	if decisao.begins_with("REMOVER_MODO"):
		var rem: Array[String] = _modos_csv(decisao.trim_prefix("REMOVER_MODO"))
		var saida: Array[String] = []
		for m: String in atual:
			if not rem.has(m):
				saida.append(m)
		return saida
	return atual  ## MANTER


func _animacoes(slug: String) -> PackedStringArray:
	var bruto: String = String(_primeiro[slug]["animacoes_glb"]).split("|")[0]
	return bruto.strip_edges().split(" ", false)


func _tem_animacao(slug: String, modo: String) -> bool:
	var anims: PackedStringArray = _animacoes(slug)
	for a: String in ANIMACOES[modo]:
		if anims.has(a):
			return true
	return false


func test_csvs_carregados() -> void:
	assert_eq(_primeiro.size(), 340, "1º revisor: 340 linhas")
	assert_eq(_segundo.size(), 340, "2º revisor: 340 linhas")
	for slug: String in _primeiro:
		assert_true(_segundo.has(slug), "2º revisor cobre %s" % slug)
		if not _segundo.has(slug):
			return


func test_a_consenso_habilita_ou_nao_habilita() -> void:
	var erros: Array[String] = []
	var verificados: int = 0
	for slug: String in _segundo:
		if not _consenso(slug):
			continue
		verificados += 1
		var esp: Array[String] = _esperado(slug)
		var real: Array[String] = _modos_catalogo(slug)
		if real != esp:
			erros.append("%s: esperado %s, catálogo %s" % [slug, esp, real])
	assert_gt(verificados, 250, "o consenso cobre a maior parte da matriz")
	assert_eq(erros, [] as Array[String], "catálogo igual ao consenso")


func test_b_congelados_mantem_o_valor_de_antes() -> void:
	var erros: Array[String] = []
	for slug: String in CONGELADOS:
		if not _primeiro.has(slug):
			erros.append("%s: ausente do CSV" % slug)
			continue
		var antes: Array[String] = _modos_csv(String(_primeiro[slug]["montaria_atual_catalogo"]))
		var real: Array[String] = _modos_catalogo(slug)
		if real != antes:
			erros.append(
				"%s (pergunta %s): antes %s, agora %s" % [slug, CONGELADOS[slug], antes, real]
			)
	assert_eq(erros, [] as Array[String], "perguntas do dono não foram decididas pelo gerador")


func test_b_toda_linha_sem_consenso_esta_congelada() -> void:
	var faltam: Array[String] = []
	for slug: String in _segundo:
		var seg: Dictionary = _segundo[slug]
		var aberta: bool = (
			seg["concorda"] != "sim"
			or seg["decisao_proposta"].begins_with("PENDENTE")
			or seg["decisao_proposta"].begins_with("ADICIONAR_MODO")
		)
		if aberta and not CONGELADOS.has(slug):
			faltam.append(slug)
	assert_eq(faltam, [] as Array[String], "divergência, pendente ou novo modo sempre congelado")


func test_c_formas_so_herdam_com_o_mesmo_corpo() -> void:
	var erros: Array[String] = []
	var formas: int = 0
	for slug: String in _segundo:
		var linha: Dictionary = _primeiro[slug]
		if linha["forma"] == "base" or CONGELADOS.has(slug):
			continue
		formas += 1
		var base: String = String(_catalogo[slug].get("especie_base", ""))
		var modos: Array[String] = _modos_catalogo(slug)
		if modos.is_empty():
			continue
		## Forma que monta: a própria linha da matriz tem de habilitar (nunca herança
		## automática da base). Com o MESMO corpo (mesmo GLB) da base, não pode ter
		## modo que a base não tem; com corpo próprio vale só a animação do próprio
		## GLB (test_d).
		if not _consenso(slug) or _esperado(slug).is_empty():
			erros.append("%s monta sem a própria linha habilitar" % slug)
		if not _primeiro.has(base) or CONGELADOS.has(base):
			continue
		var glb_forma: String = String(linha["animacoes_glb"]).get_slice("|", 1).strip_edges()
		var glb_base: String = (
			String(_primeiro[base]["animacoes_glb"]).get_slice("|", 1).strip_edges()
		)
		if glb_forma == glb_base:
			var da_base: Array[String] = _modos_catalogo(base)
			for m: String in modos:
				if not da_base.has(m):
					erros.append("%s tem %s, que o mesmo corpo de %s não tem" % [slug, m, base])
	assert_gt(formas, 10, "há formas na matriz")
	assert_eq(erros, [] as Array[String], "formas só montam com o mesmo corpo")
	## Mega, Gigantamax e formas de batalha nunca montam (fato do jogo).
	for slug: String in _segundo:
		if _primeiro[slug]["forma"] in ["mega", "gmax"] and not CONGELADOS.has(slug):
			assert_true(
				_modos_catalogo(slug).is_empty(), "%s é forma de batalha: sem montaria" % slug
			)


func test_d_modo_exige_animacao_no_modelo() -> void:
	var erros: Array[String] = []
	for slug: String in _segundo:
		if CONGELADOS.has(slug):
			continue
		for modo: String in _modos_catalogo(slug):
			if not _tem_animacao(slug, modo):
				erros.append("%s: modo %s sem animação (%s)" % [slug, modo, _animacoes(slug)])
	assert_eq(erros, [] as Array[String], "todo modo habilitado tem animação")


func test_catalogo_nao_inventa_montaria_fora_da_matriz() -> void:
	var fora: Array[String] = []
	for slug: String in _catalogo:
		if not _modos_catalogo(slug).is_empty() and not _primeiro.has(slug):
			fora.append(slug)
	assert_eq(fora, [] as Array[String], "toda montaria do catálogo tem linha na matriz")


func test_montaria_restante_tem_tipo_consistente() -> void:
	var erros: Array[String] = []
	for slug: String in _catalogo:
		var e: Dictionary = _catalogo[slug]
		if not e.has("montaria"):
			continue
		var mont: Dictionary = e["montaria"]
		var tipos: Array = mont.get("tipos", [])
		if tipos.is_empty() or String(mont.get("tipo", "")) != String(tipos[0]):
			erros.append(slug)
	assert_eq(erros, [] as Array[String], "tipo é o primeiro de tipos e tipos não fica vazio")
