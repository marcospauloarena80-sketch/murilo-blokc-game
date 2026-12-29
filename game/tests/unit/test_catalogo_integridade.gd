extends GutTest
## Integridade do catálogo gerado por tools/pokemon/gerar_catalogo.py (plano W2,
## D4/D5/§4.1): 1025 números oficiais, uma base por número, formas apontando para
## a base, evoluções válidas, nenhuma espécie nova selvagem e as 214 curadas
## intactas campo a campo (snapshot de antes da geração em tests/fixtures).
## Com ~1300 entradas, cada teste junta os problemas numa lista e faz um assert
## só (um assert por campo deixava o arquivo lento demais).

const FIXTURE_CURADAS := "res://tests/fixtures/especies_curadas_214.json"
const FIXTURE_GOLPES := "res://tests/fixtures/golpes_curados_309.json"
const ARQUIVO_FORMAS := "res://data/pokemon/formas.json"
const CATEGORIAS_FORMA: Array[String] = [
	"regional", "mega", "gmax", "batalha", "especial", "genero"
]
const DISPONIBILIDADES: Array[String] = [
	"selvagem", "evolucao", "recompensa", "lider", "lendario", "indisponivel"
]
const HABITATS: Array[String] = [
	"campos_dourados",
	"floresta_cubica",
	"colinas_de_pedra",
	"deserto_de_ambar",
	"picos_gelados",
	"caverna",
]

var _catalogo: Dictionary = {}  ## slug -> entrada (todos os arquivos juntos)
var _duplicados: Array[String] = []


func before_all() -> void:
	for caminho: String in CatalogoPokemon.ARQUIVOS_ESPECIES:
		var dados: Dictionary = _ler(caminho)
		for slug: String in dados:
			if _catalogo.has(slug):
				_duplicados.append(slug)
			_catalogo[slug] = dados[slug]


func _ler(caminho: String) -> Dictionary:
	var dados: Variant = JSON.parse_string(FileAccess.get_file_as_string(caminho))
	return dados if dados is Dictionary else {}


func _eh_base(slug: String) -> bool:
	return String(_catalogo[slug].get("especie_base", "")) == slug


func _sem_erros(erros: Array[String]) -> void:
	assert_eq(erros.size(), 0, "\n".join(erros.slice(0, 20)))


func test_slugs_unicos_entre_os_arquivos() -> void:
	_sem_erros(_duplicados)
	assert_eq(CatalogoPokemon.especies().size(), _catalogo.size())


func test_1025_numeros_oficiais_distintos() -> void:
	var numeros: Dictionary = {}
	for slug: String in _catalogo:
		numeros[int(_catalogo[slug]["num"])] = true
	var erros: Array[String] = []
	for n in range(1, 1026):
		if not numeros.has(n):
			erros.append("falta o número %d" % n)
	_sem_erros(erros)
	assert_eq(numeros.size(), 1025)


func test_uma_base_por_numero() -> void:
	var bases: Dictionary = {}
	var erros: Array[String] = []
	for slug: String in _catalogo:
		if _eh_base(slug):
			var n := int(_catalogo[slug]["num"])
			if bases.has(n):
				erros.append("duas bases no número %d: %s e %s" % [n, bases[n], slug])
			bases[n] = slug
	_sem_erros(erros)
	assert_eq(bases.size(), 1025)


func test_formas_apontam_para_base_existente_do_mesmo_numero() -> void:
	var erros: Array[String] = []
	for slug: String in _catalogo:
		var base := String(_catalogo[slug].get("especie_base", ""))
		if not _catalogo.has(base) or not _eh_base(base):
			erros.append("%s -> base %s inexistente" % [slug, base])
		elif int(_catalogo[base]["num"]) != int(_catalogo[slug]["num"]):
			erros.append("%s -> base %s de outro número" % [slug, base])
	_sem_erros(erros)


func test_indice_de_formas_bate_com_o_catalogo() -> void:
	var formas := _ler(ARQUIVO_FORMAS)
	var erros: Array[String] = []
	var listadas := 0
	for num: String in formas:
		var item: Dictionary = formas[num]
		if not _catalogo.has(String(item["base"])):
			erros.append("formas.json %s: base %s" % [num, item["base"]])
		for forma: Dictionary in item["formas"]:
			listadas += 1
			var slug := String(forma["slug"])
			if not _catalogo.has(slug):
				erros.append("formas.json: %s não existe" % slug)
			elif String(_catalogo[slug]["especie_base"]) != String(item["base"]):
				erros.append("formas.json: %s com base trocada" % slug)
			if not CATEGORIAS_FORMA.has(String(forma["categoria"])):
				erros.append("formas.json: %s categoria %s" % [slug, forma["categoria"]])
	_sem_erros(erros)
	assert_eq(formas.size(), 1025)
	assert_eq(listadas + 1025, _catalogo.size(), "toda entrada é base ou forma listada")


func test_alvos_de_evolucao_existem_e_nunca_sao_selvagens() -> void:
	var erros: Array[String] = []
	for slug: String in _catalogo:
		for evolucao: Dictionary in _catalogo[slug]["evolucoes"]:
			var para := String(evolucao["para"])
			if not _catalogo.has(para):
				erros.append("%s -> %s inexistente" % [slug, para])
			elif bool(_catalogo[para]["selvagem"]):
				erros.append("%s -> %s é selvagem" % [slug, para])
	_sem_erros(erros)


func test_nenhuma_especie_nova_e_selvagem() -> void:
	var curadas := _ler(FIXTURE_CURADAS)
	var erros: Array[String] = []
	for slug: String in _catalogo:
		if not curadas.has(slug) and bool(_catalogo[slug]["selvagem"]):
			erros.append("%s é nova e selvagem" % slug)
	_sem_erros(erros)


func test_214_curadas_intactas_campo_a_campo() -> void:
	var curadas := _ler(FIXTURE_CURADAS)
	assert_eq(curadas.size(), 214)
	var erros: Array[String] = []
	for slug: String in curadas:
		if not _catalogo.has(slug):
			erros.append("curada sumiu: %s" % slug)
			continue
		var original: Dictionary = curadas[slug]
		for campo: String in original:
			var atual := JSON.stringify(_catalogo[slug].get(campo), "", true)
			if atual != JSON.stringify(original[campo], "", true):
				erros.append("%s.%s mudou" % [slug, campo])
	_sem_erros(erros)


func test_golpes_curados_intactos_e_learnsets_validos() -> void:
	var golpes_curados := _ler(FIXTURE_GOLPES)
	assert_eq(golpes_curados.size(), 309)
	var erros: Array[String] = []
	for id: String in golpes_curados:
		var atual: AttackDef = AttackRegistry.get_ataque(id)
		var g: Dictionary = golpes_curados[id]
		if atual == null:
			erros.append("golpe curado sumiu: %s" % id)
		elif (
			atual.efeito != String(g["efeito"])
			or atual.poder != int(g["poder"])
			or atual.nome != String(g["nome"])
			or atual.pp != int(g["pp"])
		):
			erros.append("golpe curado mudou: %s" % id)
	for slug: String in _catalogo:
		for par: Array in _catalogo[slug]["golpes"]:
			if AttackRegistry.get_ataque(String(par[1])) == null:
				erros.append("%s: golpe %s inexistente" % [slug, par[1]])
	_sem_erros(erros)


func test_campos_novos_tem_valores_validos() -> void:
	var erros: Array[String] = []
	for slug: String in _catalogo:
		var e: Dictionary = _catalogo[slug]
		if int(e["geracao"]) < 1 or int(e["geracao"]) > 9:
			erros.append("%s: geração" % slug)
		if int(e["estagio"]) < 1 or int(e["estagio"]) > 3:
			erros.append("%s: estágio" % slug)
		if not DISPONIBILIDADES.has(String(e["disponibilidade"])):
			erros.append("%s: disponibilidade" % slug)
		if not ["A", "B", "C"].has(String(e["status_implementacao"])):
			erros.append("%s: status" % slug)
		if not ["cobblemon", "proprio", "cobblemon_base", "caixa"].has(String(e["modelo_origem"])):
			erros.append("%s: modelo_origem" % slug)
		if String(e["categoria"]) == "" or String(e["descricao"]) == "":
			erros.append("%s: categoria/descrição vazia" % slug)
		if not ["dia", "noite"].has(String(e["periodo"])):
			erros.append("%s: período" % slug)
		for habitat: Variant in e["habitat"]:
			if not HABITATS.has(String(habitat)):
				erros.append("%s: habitat %s" % [slug, habitat])
		if e.has("montaria") and not ["terra", "ar", "agua"].has(String(e["montaria"]["tipo"])):
			erros.append("%s: montaria" % slug)
		var pre := String(e["pre_evolucao"])
		if pre != "" and not _catalogo.has(pre):
			erros.append("%s: pré-evolução %s" % [slug, pre])
	_sem_erros(erros)


func test_selvagem_candidato_so_primeiro_estagio_fora_dos_lendarios() -> void:
	var candidatos := 0
	var erros: Array[String] = []
	for slug: String in _catalogo:
		var e: Dictionary = _catalogo[slug]
		if bool(e["selvagem_candidato"]):
			candidatos += 1
			if int(e["estagio"]) != 1 or ["lendaria", "mitica"].has(String(e["raridade"])):
				erros.append(slug)
	_sem_erros(erros)
	assert_gt(candidatos, 0)
