class_name IndicePokedex
extends RefCounted
## Índice da Pokédex visual (W17, plano §4.5/§10.4): uma entrada por número (a forma-base
## representa o número; formas regionais/Mega/Gigantamax ficam como abas no detalhe), estado
## por número, filtros, contadores e miniaturas das folhas-atlas por geração. Só leitura do
## catálogo e das listas do GameState; quem não foi visto continua oculto (tipo, forma e nome
## só filtram e buscam entre os vistos).
##
## Estados por número (qualquer forma conta):
##   nao_descoberto = nenhuma forma vista; encontrado = vista e ainda não capturada;
##   capturado = alguma forma capturada (inclui evoluída). "descoberto" = encontrado ou capturado.
## Disponibilidade: "disponivel" = alguma forma nasce solta numa zona já aberta
## (CreatureRegistry.ids_selvagens(), recalculado em recalcular()); o resto é "indisponivel".

const MINIATURA_LADO: int = 64
const MINIATURA_COLUNAS: int = 16  ## igual a tools/pokemon/gerar_miniaturas.gd
const MINIATURAS: String = "res://assets/pokedex/miniaturas_g%d.png"
## C-007: uma célula por forma (id que não é a base do número), achada pelo slug no índice.
const MINIATURAS_FORMAS: String = "res://assets/pokedex/miniaturas_formas.png"
const INDICE_FORMAS: String = "res://assets/pokedex/miniaturas_formas.json"
const GERACOES: int = 9
const ESTADOS: Array[String] = [
	"todos", "nao_descoberto", "descoberto", "encontrado", "capturado", "disponivel", "indisponivel"
]
const ROTULOS_ESTADO: Dictionary = {
	"todos": "Todos",
	"nao_descoberto": "Não descobertos",
	"descoberto": "Descobertos",
	"encontrado": "Encontrados (falta capturar)",
	"capturado": "Capturados",
	"disponivel": "Disponíveis para captura",
	"indisponivel": "Indisponíveis agora",
}
const FORMAS: Array[String] = ["todas", "com_formas", "regional", "mega", "gmax"]
const ROTULOS_FORMA: Dictionary = {
	"todas": "Todas as formas",
	"com_formas": "Com outras formas",
	"regional": "Formas regionais",
	"mega": "Mega",
	"gmax": "Gigantamax",
}
const REGIOES: Array[String] = ["alola", "galar", "hisui", "paldea"]

static var _por_numero: Dictionary = {}  ## num -> Array[String] (base primeiro)
static var _por_geracao: Dictionary = {}  ## geração -> Array[int]
static var _disponiveis: Dictionary = {}  ## num -> true
static var _folhas: Dictionary = {}  ## geração -> Texture2D (ou null quando falta)
static var _indice_formas: Variant = null  ## {"celulas": {slug: célula}}; null = não lido
## Conjuntos das listas do GameState (Array.has é linear); refeitos quando a lista muda de
## instância (reinício/carga) ou de tamanho (as listas só crescem).
static var _cache: Dictionary = {}  ## "vistas"|"capturadas" -> {ref, tam, conjunto}


static func _garantir() -> void:
	if not _por_numero.is_empty():
		return
	var especies := CatalogoPokemon.especies()
	for id: String in especies:
		var def: CreatureDef = especies[id]
		if not _por_numero.has(def.numero_dex):
			_por_numero[def.numero_dex] = [] as Array[String]
		(_por_numero[def.numero_dex] as Array[String]).append(id)
	for num: int in _por_numero:
		var ids: Array[String] = _por_numero[num]
		ids.sort_custom(_antes)
		var geracao := (especies[ids[0]] as CreatureDef).geracao
		if not _por_geracao.has(geracao):
			_por_geracao[geracao] = [] as Array[int]
		(_por_geracao[geracao] as Array[int]).append(num)
	for geracao: int in _por_geracao:
		(_por_geracao[geracao] as Array[int]).sort()


## Forma-base (especie_base == id) primeiro; depois as formas pela ordem do id.
static func _antes(a: String, b: String) -> bool:
	var base_a := CreatureRegistry.get_creature(a).especie_base == a
	var base_b := CreatureRegistry.get_creature(b).especie_base == b
	if base_a != base_b:
		return base_a
	return a < b


static func numeros() -> Array[int]:
	_garantir()
	var lista: Array[int] = []
	lista.assign(_por_numero.keys())
	lista.sort()
	return lista


static func numeros_da_geracao(geracao: int) -> Array[int]:
	_garantir()
	var lista: Array[int] = []
	lista.assign(_por_geracao.get(geracao, []))
	return lista


## Ids do número: a forma-base primeiro, depois as outras formas.
static func ids_do_numero(num: int) -> Array[String]:
	_garantir()
	var lista: Array[String] = []
	lista.assign(_por_numero.get(num, []))
	return lista


static func id_base(num: int) -> String:
	var ids := ids_do_numero(num)
	return ids[0] if not ids.is_empty() else ""


static func def_base(num: int) -> CreatureDef:
	return CreatureRegistry.get_creature(id_base(num))


## Id que o cartão mostra: a base se foi vista; senão a primeira forma vista; senão a base.
static func id_exibido(num: int) -> String:
	for id: String in ids_do_numero(num):
		if id_visto(id):
			return id
	return id_base(num)


static func _conjunto(chave: String, lista: Array[String]) -> Dictionary:
	var c: Dictionary = _cache.get(chave, {})
	if c.is_empty() or not is_same(c["ref"], lista) or int(c["tam"]) != lista.size():
		var conjunto: Dictionary = {}
		for id: String in lista:
			conjunto[id] = true
		c = {"ref": lista, "tam": lista.size(), "conjunto": conjunto}
		_cache[chave] = c
	return c["conjunto"]


static func id_visto(id: String) -> bool:
	return _conjunto("vistas", GameState.especies_vistas).has(id)


static func visto(num: int) -> bool:
	var vistas := _conjunto("vistas", GameState.especies_vistas)
	for id: String in ids_do_numero(num):
		if vistas.has(id):
			return true
	return false


static func capturado(num: int) -> bool:
	var capturadas := _conjunto("capturadas", GameState.especies_capturadas)
	for id: String in ids_do_numero(num):
		if capturadas.has(id):
			return true
	return false


## "nao_descoberto" | "encontrado" | "capturado".
static func estado(num: int) -> String:
	if capturado(num):
		return "capturado"
	return "encontrado" if visto(num) else "nao_descoberto"


## Refaz o conjunto de números com captura possível agora (zonas abertas). Chamar ao abrir.
static func recalcular() -> void:
	_disponiveis = {}
	for id: String in CreatureRegistry.ids_selvagens():
		var def := CreatureRegistry.get_creature(id)
		if def != null:
			_disponiveis[def.numero_dex] = true


static func disponivel(num: int) -> bool:
	return _disponiveis.has(num)


static func passa_no_estado(num: int, filtro: String) -> bool:
	match filtro:
		"nao_descoberto":
			return not visto(num)
		"descoberto":
			return visto(num)
		"encontrado":
			return estado(num) == "encontrado"
		"capturado":
			return capturado(num)
		"disponivel":
			return disponivel(num)
		"indisponivel":
			return not disponivel(num)
	return true


## Tipo de quem não foi visto não é revelado: só passa número já visto.
static func passa_no_tipo(num: int, tipo: String) -> bool:
	if tipo == "" or tipo == "todos":
		return true
	if not visto(num):
		return false
	for id: String in ids_do_numero(num):
		if id_visto(id) and CreatureRegistry.get_creature(id).tipos.has(tipo):
			return true
	return false


## Forma também só revela entre os vistos.
static func passa_na_forma(num: int, filtro: String) -> bool:
	if filtro == "" or filtro == "todas":
		return true
	if not visto(num):
		return false
	var ids := ids_do_numero(num)
	if filtro == "com_formas":
		return ids.size() > 1
	for id: String in ids:
		var forma := CreatureRegistry.get_creature(id).forma
		var nome_forma := CreatureRegistry.get_creature(id).forma_nome.to_lower()
		match filtro:
			"mega", "gmax":
				if forma.begins_with(filtro) or (filtro == "mega" and forma == "primal"):
					return true
			"regional":
				for regiao: String in REGIOES:
					if forma.begins_with(regiao) or nome_forma.contains(regiao):
						return true
	return false


## Busca por nome (de alguma forma vista) ou número, só entre os vistos.
static func passa_na_busca(num: int, texto: String) -> bool:
	var busca := texto.strip_edges().to_lower()
	if busca == "":
		return true
	if not visto(num):
		return false
	if str(num) == busca.lstrip("#0"):
		return true
	for id: String in ids_do_numero(num):
		if id_visto(id) and CreatureRegistry.get_creature(id).nome.to_lower().contains(busca):
			return true
	return false


## filtros: {estado, tipo, forma, busca} (chaves ausentes = sem filtro).
static func filtrar(nums: Array[int], filtros: Dictionary) -> Array[int]:
	var saida: Array[int] = []
	for num: int in nums:
		if (
			passa_no_estado(num, String(filtros.get("estado", "todos")))
			and passa_no_tipo(num, String(filtros.get("tipo", "")))
			and passa_na_forma(num, String(filtros.get("forma", "todas")))
			and passa_na_busca(num, String(filtros.get("busca", "")))
		):
			saida.append(num)
	return saida


## {vistos, capturados, total} dos números da lista.
static func contagem(nums: Array[int]) -> Dictionary:
	var vistos := 0
	var capturados := 0
	for num: int in nums:
		if visto(num):
			vistos += 1
			if capturado(num):
				capturados += 1
	return {"vistos": vistos, "capturados": capturados, "total": nums.size()}


## Tipos de ginásio na ordem da jornada (campanha; sem ela, a ordem padrão da distribuição).
static func zonas() -> Array[String]:
	var ordem: Array[String] = []
	ordem.assign(Zonas.ordem())
	if ordem.is_empty():
		ordem.assign(CreatureRegistry.distribuicao().get("ordem_padrao", []))
	return ordem


## Números que nascem soltos na zona do ginásio `tipo` (data/pokemon/distribuicao.json).
static func numeros_da_zona(tipo: String) -> Array[int]:
	var vistos: Dictionary = {}
	var especies: Dictionary = CreatureRegistry.distribuicao().get("especies", {})
	for id: String in especies:
		if String((especies[id] as Dictionary).get("ginasio", "")) == tipo:
			var def := CreatureRegistry.get_creature(id)
			if def != null:
				vistos[def.numero_dex] = true
	var lista: Array[int] = []
	lista.assign(vistos.keys())
	lista.sort()
	return lista


## Recorte da folha da geração para o número (null sem folha gerada).
static func miniatura(num: int) -> AtlasTexture:
	var def := def_base(num)
	if def == null:
		return null
	var folha := _folha(def.geracao)
	if folha == null:
		return null
	return _recorte(folha, numeros_da_geracao(def.geracao).find(num))


## Folha da geração (0 = folha das formas).
static func _folha(geracao: int) -> Texture2D:
	if not _folhas.has(geracao):
		var caminho := MINIATURAS % geracao if geracao > 0 else MINIATURAS_FORMAS
		_folhas[geracao] = load(caminho) as Texture2D if ResourceLoader.exists(caminho) else null
	return _folhas[geracao]


## Ids das formas (todos os ids do número menos a base), em ordem de número e id; é a ordem das
## células de miniaturas_formas.png (tools/pokemon/gerar_miniaturas.gd).
static func ids_formas() -> Array[String]:
	var lista: Array[String] = []
	for num: int in numeros():
		var ids := ids_do_numero(num)
		for i in range(1, ids.size()):
			lista.append(ids[i])
	return lista


## {slug: célula} de miniaturas_formas.json ({} sem índice).
static func celulas_formas() -> Dictionary:
	if _indice_formas == null:
		var texto := FileAccess.get_file_as_string(INDICE_FORMAS)
		var dados: Variant = JSON.parse_string(texto) if texto != "" else null
		_indice_formas = dados if typeof(dados) == TYPE_DICTIONARY else {}
	return (_indice_formas as Dictionary).get("celulas", {})


## Só para testes: troca o índice das formas ({} = reler do arquivo).
static func definir_indice_formas_para_teste(indice: Dictionary) -> void:
	_indice_formas = null if indice.is_empty() else indice


## Miniatura do id (espécie ou forma): a célula própria da forma em miniaturas_formas.png; sem
## ela (base, ou forma ainda sem célula), a célula do número na folha da geração.
static func miniatura_id(id: String) -> AtlasTexture:
	var def := CreatureRegistry.get_creature(id)
	if def == null:
		return null
	var celulas := celulas_formas()
	if celulas.has(id):
		var folha := _folha(0)
		if folha != null:
			return _recorte(folha, int(celulas[id]))
	return miniatura(def.numero_dex)


static func _recorte(folha: Texture2D, celula: int) -> AtlasTexture:
	var recorte := AtlasTexture.new()
	recorte.atlas = folha
	recorte.region = Rect2(
		(celula % MINIATURA_COLUNAS) * MINIATURA_LADO,
		(celula / MINIATURA_COLUNAS) * MINIATURA_LADO,
		MINIATURA_LADO,
		MINIATURA_LADO
	)
	return recorte
