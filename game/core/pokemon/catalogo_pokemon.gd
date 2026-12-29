class_name CatalogoPokemon
extends RefCounted
## Carrega os dados oficiais de espécies e golpes (JSON em data/pokemon/) e
## monta os CreatureDef/AttackDef usados por CreatureRegistry e
## AttackRegistry (ADR-040). Carrega uma vez, na primeira consulta.

const ARQUIVO_GOLPES: String = "res://data/pokemon/golpes.json"
## Um arquivo por geração, gerados por tools/pokemon/gerar_catalogo.py (plano W2, D5).
const ARQUIVOS_ESPECIES: Array[String] = [
	"res://data/pokemon/especies_g1.json",
	"res://data/pokemon/especies_g2.json",
	"res://data/pokemon/especies_g3.json",
	"res://data/pokemon/especies_g4.json",
	"res://data/pokemon/especies_g5.json",
	"res://data/pokemon/especies_g6.json",
	"res://data/pokemon/especies_g7.json",
	"res://data/pokemon/especies_g8.json",
	"res://data/pokemon/especies_g9.json",
]

static var _especies: Dictionary = {}
static var _golpes: Dictionary = {}
static var _carregado: bool = false


static func garantir_carregado() -> void:
	if _carregado:
		return
	_carregado = true
	_carregar_golpes()
	for caminho: String in ARQUIVOS_ESPECIES:
		_carregar_especies(caminho)


static func especies() -> Dictionary:
	garantir_carregado()
	return _especies


static func golpes() -> Dictionary:
	garantir_carregado()
	return _golpes


static func _ler_json(caminho: String) -> Dictionary:
	if not FileAccess.file_exists(caminho):
		push_error("Catálogo Pokémon ausente: %s" % caminho)
		return {}
	var dados: Variant = JSON.parse_string(FileAccess.get_file_as_string(caminho))
	if not dados is Dictionary:
		push_error("Catálogo Pokémon inválido: %s" % caminho)
		return {}
	return dados


static func _carregar_golpes() -> void:
	var dados := _ler_json(ARQUIVO_GOLPES)
	for id: String in dados:
		var g: Dictionary = dados[id]
		var def := AttackDef.new()
		def.ataque_id = id
		def.nome = String(g.get("nome", id))
		def.tipo = String(g.get("tipo", "normal"))
		def.categoria = String(g.get("categoria", "fisico"))
		def.poder = int(g.get("poder", 0))
		def.precisao = int(g.get("precisao", 100))
		def.prioridade = int(g.get("prioridade", 0))
		def.pp = int(g.get("pp", 10))
		def.efeito = String(g.get("efeito", ""))
		def.chance = int(g.get("chance", 0))
		def.aplicar_go(g)  ## campos do estilo GO (AttackDef.regra_go)
		_golpes[id] = def


static func _carregar_especies(caminho: String) -> void:
	var dados := _ler_json(caminho)
	for id: String in dados:
		_especies[id] = montar_especie(id, dados[id])


static func montar_especie(id: String, e: Dictionary) -> CreatureDef:
	var def := CreatureDef.new()
	def.especie_id = id
	def.nome = String(e.get("nome", id))
	def.numero_dex = int(e.get("num", 0))
	def.descricao = String(e.get("descricao", ""))
	for tipo: Variant in e.get("tipos", ["normal"]):
		def.tipos.append(String(tipo))
	def.base = {}
	var base: Dictionary = e.get("base", {})
	for chave: String in ["hp", "atk", "def", "spa", "spd", "spe"]:
		def.base[chave] = int(base.get(chave, 50))
	def.taxa_captura = int(e.get("captura", 45))
	def.xp_base = int(e.get("xp_base", 64))
	def.crescimento = String(e.get("crescimento", "medio_rapido"))
	def.raridade = String(e.get("raridade", "comum"))
	for evolucao: Variant in e.get("evolucoes", []):
		def.evolucoes.append(evolucao as Dictionary)
	for par: Variant in e.get("golpes", []):
		var lista: Array = par
		def.golpes_por_nivel.append([int(lista[0]), String(lista[1])])
	def.golpes_por_nivel.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	for bioma: Variant in e.get("habitat", []):
		def.habitat.append(String(bioma))
	def.periodo_spawn = String(e.get("periodo", "dia"))
	def.pode_ser_selvagem = bool(e.get("selvagem", false))
	def.forma = String(e.get("forma", ""))
	def.tamanho = clampf(float(e.get("tamanho", 1.0)), 0.5, 2.0)
	def.cor = Color.html(String(e.get("cor", "#ffffff")))
	def.cor_secundaria = TabelaTipos.cor(def.tipos[0])
	def.formato = String(e.get("formato", "cubo"))
	_montar_universo(def, e)
	## Comportamento no mundo, derivado dos atributos oficiais.
	def.vida_maxima = maxi(4, int(def.base["hp"] / 5))
	def.velocidade = 1.5 + float(def.base["spe"]) / 60.0
	def.eh_agressivo = bool(e.get("agressivo", false))
	def.dano_contato = 1 + int(def.base["atk"] / 50)
	return def


## Campos do universo Pokémon (plano §4.1): identidade, forma, linha evolutiva,
## Cobblemon, distribuição e montaria. Só leitura; ninguém depende deles ainda.
static func _montar_universo(def: CreatureDef, e: Dictionary) -> void:
	def.geracao = int(e.get("geracao", 0))
	def.especie_base = String(e.get("especie_base", def.especie_id))
	def.forma_nome = String(e.get("forma_nome", ""))
	def.categoria = String(e.get("categoria", ""))
	for habilidade: Variant in e.get("habilidades", []):
		def.habilidades.append(String(habilidade))
	def.altura = float(e.get("altura", 0.0))
	def.peso = float(e.get("peso", 0.0))
	def.cobblemon_id = String(e.get("cobblemon_id", ""))
	def.cobblemon_implementado = bool(e.get("cobblemon_implementado", false))
	def.modelo = String(e.get("modelo", ""))
	def.modelo_origem = String(e.get("modelo_origem", "caixa"))
	def.estagio = int(e.get("estagio", 1))
	def.pre_evolucao = String(e.get("pre_evolucao", ""))
	for ginasio: Variant in e.get("ginasios", []):
		def.ginasios.append(String(ginasio))
	def.disponibilidade = String(e.get("disponibilidade", "indisponivel"))
	def.montaria = e.get("montaria", {})
	def.selvagem_candidato = bool(e.get("selvagem_candidato", false))
	def.status_implementacao = String(e.get("status_implementacao", "A"))
	for variante: Variant in e.get("variantes_visuais", []):
		def.variantes_visuais.append(variante as Dictionary)
