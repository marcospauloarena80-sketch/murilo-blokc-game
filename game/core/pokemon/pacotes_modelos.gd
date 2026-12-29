class_name PacotesModelos
extends Node
## Pacotes de modelos Pokémon por geração (D3): pokemon_g<N>.pck ficam fora do pck principal
## e chegam sob demanda. Web: HTTPRequest baixa <pasta do index.html>/pokemon_g<N>.pck para
## user://pacotes/ e ProjectSettings.load_resource_pack monta o pacote em res://. Desktop: procura
## o .pck ao lado do executável (ou em Contents/Resources no macOS). Ao carregar, emite
## EventBus.pacote_modelos_carregado(geracao) e os CorpoPokemon em caixa trocam pelo modelo.
## Não é autoload: instancia() cria o nó sob a raiz na primeira vez que alguém pede.
##
## C-004 (K-15): o build grava pacotes.json (sha256 e tamanho de cada .pck, tools/build_web.sh).
## O cache de user://pacotes/ só é reaproveitado se tamanho e sha256 baterem com ele; senão
## baixa de novo, e um download com hash diferente (pacote velho de cache HTTP) é rejeitado.
## Falha não é permanente: TENTATIVAS tentativas com espera crescente; esgotadas, um novo
## carregar() depois de ESPERA_NOVA_RODADA_MS recomeça. Sem pacotes.json (build antigo) baixa
## sempre, sem reaproveitar cache que não dá para conferir.
## C-005: pre_carregar_zona() põe na frente da fila as gerações das espécies da zona.

const PREFIXO: String = "pokemon_g"
const DIR_CACHE: String = "user://pacotes/"
const MANIFESTO: String = "pacotes.json"
const NOME_NO: String = "PacotesModelos"
const GERACOES: int = 9
const TENTATIVAS: int = 3
const ESPERA_NOVA_RODADA_MS: int = 30000

static var _instancia: PacotesModelos

var dir_cache: String = DIR_CACHE  ## testes trocam
var espera_base: float = 2.0  ## segundos; a n-ésima nova tentativa espera n × isto
var _carregados: Dictionary = {}  ## geracao -> true
var _falhas: Dictionary = {}  ## geracao -> motivo (rodada de tentativas esgotada)
var _fila: Array[int] = []
var _baixando: int = 0
var _http: HTTPRequest
var _http_manifesto: HTTPRequest
var _tentativas: Dictionary = {}  ## geracao -> falhas na rodada atual
var _nova_rodada_em: Dictionary = {}  ## geracao -> Time.get_ticks_msec() liberado
var _esperando: Dictionary = {}  ## geracao -> true (timer da nova tentativa correndo)
## pokemon_g<N>.pck -> {sha256, tamanho}; null = ainda não lido; {} = sem manifesto.
var _manifesto: Variant = null
var _zona_pre_carregada: String = ""


## Nó único sob a raiz da árvore (criado na primeira chamada).
static func instancia(arvore: SceneTree) -> PacotesModelos:
	if is_instance_valid(_instancia):
		return _instancia
	_instancia = PacotesModelos.new()
	_instancia.name = NOME_NO
	## Baixa também com o jogo pausado (batalha, Pokédex, Laboratório abertos).
	_instancia.process_mode = Node.PROCESS_MODE_ALWAYS
	arvore.root.add_child.call_deferred(_instancia)
	return _instancia


## Atalho: pede o pacote da geração (no editor tudo já está em res://, então não faz nada).
static func pedir(arvore: SceneTree, geracao: int, prioritario: bool = false) -> void:
	if geracao <= 0 or arvore == null or OS.has_feature("editor"):
		return
	instancia(arvore).carregar(geracao, prioritario)


## C-005: pede em segundo plano, na frente da fila, os pacotes das espécies da zona do ginásio
## `tipo` (ver geracoes_da_zona). Barato para chamar sempre (a cada spawn): repetir a mesma zona
## não faz nada e devolve []; no editor também não (tudo já está em res://).
static func pre_carregar_zona(arvore: SceneTree, tipo: String) -> Array[int]:
	if arvore == null or tipo == "" or OS.has_feature("editor"):
		return []
	var nos := instancia(arvore)
	if nos._zona_pre_carregada == tipo:
		return []
	nos._zona_pre_carregada = tipo
	var geracoes := geracoes_da_zona(tipo)
	## Do fim para o começo: cada uma entra na frente, então a menor geração fica primeiro.
	for i in range(geracoes.size() - 1, -1, -1):
		nos.carregar(geracoes[i], true)
	print("PacotesModelos: pré-carga da zona %s -> g%s" % [tipo, geracoes])
	return geracoes


## Gerações (1..9, sem repetir, em ordem) dos pacotes com modelos das espécies que nascem na
## zona do ginásio `tipo` (data/pokemon/distribuicao.json; inclui as comuns a todas as zonas).
## Espécies do pacote principal não entram (já estão no index.pck).
static func geracoes_da_zona(tipo: String) -> Array[int]:
	var vistas: Dictionary = {}
	var especies: Dictionary = CreatureRegistry.distribuicao().get("especies", {})
	for id: String in especies:
		var dados: Dictionary = especies[id]
		if String(dados.get("ginasio", "")) != tipo and not bool(dados.get("comum_global", false)):
			continue
		var g := ModelosPokemon.geracao_do_pacote(ModelosPokemon.pacote(id))
		if g > 0:
			vistas[g] = true
	var lista: Array[int] = []
	lista.assign(vistas.keys())
	lista.sort()
	return lista


## {arquivo: {sha256, tamanho}} do texto de pacotes.json ({} se inválido).
static func ler_manifesto(texto: String) -> Dictionary:
	var dados: Variant = JSON.parse_string(texto) if texto != "" else null
	if typeof(dados) != TYPE_DICTIONARY:
		return {}
	var pacotes: Variant = (dados as Dictionary).get("pacotes", {})
	return pacotes if typeof(pacotes) == TYPE_DICTIONARY else {}


## true quando o arquivo existe e tem o tamanho e o sha256 esperados.
static func arquivo_confere(caminho: String, esperado: Dictionary) -> bool:
	if esperado.is_empty() or not FileAccess.file_exists(caminho):
		return false
	var f := FileAccess.open(caminho, FileAccess.READ)
	if f == null or f.get_length() != int(esperado.get("tamanho", -1)):
		return false
	f.close()
	return FileAccess.get_sha256(caminho) == String(esperado.get("sha256", ""))


## true quando os bytes têm o tamanho e o sha256 esperados.
static func bytes_conferem(dados: PackedByteArray, esperado: Dictionary) -> bool:
	if dados.size() != int(esperado.get("tamanho", -1)):
		return false
	var ctx := HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update(dados)
	return ctx.finish().hex_encode() == String(esperado.get("sha256", ""))


func _ready() -> void:
	_http = HTTPRequest.new()
	_http.name = "HTTP"
	_http.use_threads = false
	## Bloco de 1 MB: com 64 KB (padrão) um pacote de 6 MB leva ~90 quadros só para ler o corpo.
	_http.download_chunk_size = 1 << 20
	add_child(_http)
	_http.request_completed.connect(_ao_concluir)
	if OS.has_feature("web") and _manifesto == null:
		_http_manifesto = HTTPRequest.new()
		_http_manifesto.name = "HTTPManifesto"
		add_child(_http_manifesto)
		_http_manifesto.request_completed.connect(_ao_ler_manifesto)
		## ?t= fura o cache HTTP: o manifesto velho é justamente o que não pode valer.
		var url := _url_base() + MANIFESTO + "?t=%d" % Time.get_unix_time_from_system()
		if _http_manifesto.request(url) != OK:
			definir_manifesto({})
	_proximo()


func carregado(geracao: int) -> bool:
	return _carregados.has(geracao)


func falha(geracao: int) -> String:
	return String(_falhas.get(geracao, ""))


func tentativas(geracao: int) -> int:
	return int(_tentativas.get(geracao, 0))


## Põe na fila todas as gerações (download em segundo plano ao entrar no mundo).
func baixar_todos() -> void:
	for g in range(1, GERACOES + 1):
		carregar(g)


## prioritario: entra (ou passa) para a frente da fila (pré-carga da zona).
func carregar(geracao: int, prioritario: bool = false) -> void:
	if _falhas.has(geracao):
		if Time.get_ticks_msec() < int(_nova_rodada_em.get(geracao, 0)):
			return
		_falhas.erase(geracao)  ## nova rodada de tentativas
	if _carregados.has(geracao) or _baixando == geracao or _esperando.has(geracao):
		return
	if _fila.has(geracao):
		if prioritario:
			_fila.erase(geracao)
			_fila.push_front(geracao)
		return
	if not OS.has_feature("web"):
		_carregar_local(geracao)
		return
	if prioritario:
		_fila.push_front(geracao)
	else:
		_fila.append(geracao)
	if is_inside_tree():
		_proximo()


## Manifesto do build ({} = sem manifesto: baixa sempre, sem reaproveitar cache).
func definir_manifesto(pacotes: Dictionary) -> void:
	_manifesto = pacotes
	_proximo()


## Monta um .pck já no disco e avisa quem espera. replace_files = false: o --export-pack também
## leva project.binary, autoloads e uid_cache, e eles não devem sobrescrever os do pck principal.
func montar(caminho: String, geracao: int) -> bool:
	if not ProjectSettings.load_resource_pack(caminho, false):
		if caminho.begins_with(dir_cache):
			DirAccess.remove_absolute(caminho)  ## a próxima tentativa baixa de novo
		_falhou(geracao, "load_resource_pack falhou: " + caminho)
		return false
	_carregados[geracao] = true
	_tentativas.erase(geracao)
	print("PacotesModelos: g%d carregado de %s" % [geracao, caminho])
	EventBus.pacote_modelos_carregado.emit(geracao)
	return true


func _carregar_local(geracao: int) -> void:
	var nome := "%s%d.pck" % [PREFIXO, geracao]
	var dir_exe := OS.get_executable_path().get_base_dir()
	for pasta: String in [dir_exe, dir_exe.path_join("../Resources"), OS.get_user_data_dir()]:
		var arq := pasta.path_join(nome)
		if FileAccess.file_exists(arq):
			montar(arq, geracao)
			return
	_falhas[geracao] = "pacote não encontrado ao lado do executável"
	_nova_rodada_em[geracao] = Time.get_ticks_msec() + ESPERA_NOVA_RODADA_MS


func _ao_ler_manifesto(
	resultado: int, codigo: int, _cab: PackedStringArray, corpo: PackedByteArray
) -> void:
	var pacotes := {}
	if resultado == HTTPRequest.RESULT_SUCCESS and codigo == 200:
		pacotes = ler_manifesto(corpo.get_string_from_utf8())
	if pacotes.is_empty():
		push_warning(
			"PacotesModelos: sem %s (HTTP %d): cache não é reaproveitado" % [MANIFESTO, codigo]
		)
	definir_manifesto(pacotes)


func _esperado(geracao: int) -> Dictionary:
	if typeof(_manifesto) != TYPE_DICTIONARY:
		return {}
	return (_manifesto as Dictionary).get("%s%d.pck" % [PREFIXO, geracao], {})


func _proximo() -> void:
	## Espera o manifesto: sem ele não dá para saber se o cache serve.
	if _baixando != 0 or _fila.is_empty() or _http == null or _manifesto == null:
		return
	var g: int = _fila.pop_front()
	var esperado := _esperado(g)
	if arquivo_confere(_arquivo_cache(g), esperado):
		montar(_arquivo_cache(g), g)
		_proximo()
		return
	_baixando = g
	DirAccess.make_dir_recursive_absolute(dir_cache)
	## Sem download_file: no Web o HTTPRequest não grava o arquivo (spike W3); o corpo vem em memória.
	_http.download_file = ""
	## O sha256 na URL separa versões no cache HTTP do navegador/CDN.
	var versao := String(esperado.get("sha256", "")).left(12)
	var url := _url_base() + "%s%d.pck" % [PREFIXO, g] + ("?v=" + versao if versao != "" else "")
	var erro := _http.request(url)
	if erro != OK:
		_baixando = 0
		_falhou(g, "request %s erro %d" % [url, erro])
		_proximo()


func _ao_concluir(
	resultado: int, codigo: int, _cab: PackedStringArray, corpo: PackedByteArray
) -> void:
	var g := _baixando
	_baixando = 0
	receber(g, resultado, codigo, corpo)
	_proximo()


## Trata o corpo baixado da geração (separado de _ao_concluir para os testes).
func receber(geracao: int, resultado: int, codigo: int, corpo: PackedByteArray) -> void:
	var esperado := _esperado(geracao)
	if resultado != HTTPRequest.RESULT_SUCCESS or codigo != 200:
		_falhou(geracao, "download g%d: resultado %d, HTTP %d" % [geracao, resultado, codigo])
	elif not esperado.is_empty() and not bytes_conferem(corpo, esperado):
		_falhou(geracao, "g%d com hash/tamanho diferente do pacotes.json: rejeitado" % geracao)
	elif _gravar(_arquivo_cache(geracao), corpo):
		montar(_arquivo_cache(geracao), geracao)
	else:
		_falhou(geracao, "não gravou o cache de g%d" % geracao)


## Agenda nova tentativa com espera crescente; esgotadas, guarda a falha até a próxima rodada.
func _falhou(geracao: int, motivo: String) -> void:
	push_warning("PacotesModelos: " + motivo)
	var n := tentativas(geracao) + 1
	if n >= TENTATIVAS:
		_tentativas.erase(geracao)
		_falhas[geracao] = motivo
		_nova_rodada_em[geracao] = Time.get_ticks_msec() + ESPERA_NOVA_RODADA_MS
		return
	_tentativas[geracao] = n
	_esperando[geracao] = true
	if not is_inside_tree():
		return
	await get_tree().create_timer(espera_base * n, true, false, true).timeout
	_esperando.erase(geracao)
	if not _carregados.has(geracao) and not _fila.has(geracao) and _baixando != geracao:
		_fila.push_front(geracao)
		_proximo()


func _gravar(caminho: String, dados: PackedByteArray) -> bool:
	var f := FileAccess.open(caminho, FileAccess.WRITE)
	if f == null:
		push_warning("PacotesModelos: não gravou %s (%d)" % [caminho, FileAccess.get_open_error()])
		return false
	f.store_buffer(dados)
	f.close()
	return true


func _arquivo_cache(geracao: int) -> String:
	return dir_cache + "%s%d.pck" % [PREFIXO, geracao]


## Pasta do index.html no Web ("" fora do Web: URL relativa não serve, mas lá não baixa).
func _url_base() -> String:
	if not OS.has_feature("web"):
		return ""
	var href := String(
		JavaScriptBridge.eval("window.location.href.split('?')[0].split('#')[0]", true)
	)
	return href.substr(0, href.rfind("/") + 1)
