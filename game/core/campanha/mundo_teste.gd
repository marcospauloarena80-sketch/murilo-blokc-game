class_name MundoTeste
extends RefCounted
## Mundo de teste isolado dos ginásios (Consolidação 2, F-010). Só age com a
## opção de depuração, e só em build de depuração ou no editor:
##   Web:         index.html?mundo_teste=<tipo>[&kit=1][&libera=1]
##   executável:  godot ... -- --mundo-teste=<tipo> [--kit] [--libera]
## O monumental do tipo (data/campanha/monumentais/ginasio_<tipo>.json) ocupa
## o lugar e o terreno aplainado do Ginásio Normal (mesma planta 119 x 182,
## frente para o vilarejo, sem espelho). O ginásio da jornada desse tipo
## continua na zona dele. Sem a opção nada disto age: os ginásios reais, o
## mundo.json e o save não mudam (o JSON do Normal só é lido, pela origem).
## No pátio de reserva dos fundos entram o portal temático (PortalZona, F-008)
## e o mostruário dos blocos novos (F-004). Com "kit": as seis coroas nas seis
## torres (F-005) e as mecânicas M1, M2 e M4 (F-006) montadas no percurso.
## F0a parte 3 (pedidos dos pilotos): o terreno em volta do prédio (a margem)
## fica plano e de grama no nível do piso ("terreno_plano"), sem a rampa até o
## relevo natural; com "kit", a ordem da campanha do tipo testado fica livre
## (libera_ordem: o líder e os treinadores dele podem ser desafiados sem vencer
## os ginásios anteriores, e o save não ganha vitória nenhuma). "libera" faz só
## isso, sem o kit: o ginásio gerado é exatamente o de "?mundo_teste=<tipo>".

const LUGAR: String = "normal"
const PASTA: String = "res://data/campanha/monumentais/ginasio_%s.json"
## Pátio de reserva livre (x 2..65, z 148..179 da planta).
const PORTAL := Rect2i(6, 160, PortalZona.LARGURA, PortalZona.PROFUNDIDADE)
const MOSTRUARIO := Rect2i(26, 150, 37, 27)
const PRIMEIRO_NOVO: int = 85
const ULTIMO_NOVO: int = 113
## M1 no percurso do kit: água, magma e cascata de lava devolvem à largada.
const PERIGO_KIT: Array[int] = [16, 72, 103]
const LARGADA_KIT: Array[int] = [8, 144]
## M2: elevador ao lado da ilha do percurso (do piso a 7 de altura).
const ELEVADOR_KIT: Dictionary = {
	"de": [17, 110], "ate": [17, 110], "altura": 1, "altura_ate": 7, "periodo": 10.0
}
const TELHADOS_KIT: Array = [
	[89, 90, 91, 92, 93, 94],
	[95, 96, 97, 98, 99, 100],
]

static var _lido: bool = false
static var _tipo: String = ""
static var _kit: bool = false
static var _libera: bool = false


static func tipo() -> String:
	_ler()
	return _tipo


static func ativo() -> bool:
	return tipo() != ""


static func kit() -> bool:
	_ler()
	return _kit


## Só destrava a ordem da campanha do tipo testado (não monta o kit).
static func libera() -> bool:
	_ler()
	return _libera and _tipo != ""


## Testes e ferramentas: liga ("" desliga) sem ler a linha de comando.
static func definir(t: String, com_kit: bool = false, com_libera: bool = false) -> void:
	_lido = true
	_tipo = t if valido(t) else ""
	_kit = com_kit and _tipo != ""
	_libera = com_libera and _tipo != ""
	## Esquece plantas e blocos já calculados (os caches de PlantaGinasio).
	PlantaGinasio.limpar_caches()


## Tipo com monumental gerado; o Normal nunca (referência protegida).
## Kit do mundo de teste: a ordem da campanha não bloqueia o tipo testado
## (Campanha.motivo_bloqueio / motivo_intermediario). Nunca no mundo real.
static func libera_ordem(t: String) -> bool:
	return (kit() or libera()) and t != "" and t == tipo()


static func valido(t: String) -> bool:
	return t != "" and t != LUGAR and FileAccess.file_exists(PASTA % t)


static func _ler() -> void:
	if _lido:
		return
	_lido = true
	if not OS.is_debug_build():
		return
	var t := ""
	var k := false
	var l := false
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--mundo-teste="):
			t = arg.trim_prefix("--mundo-teste=")
		elif arg == "--kit":
			k = true
		elif arg == "--libera":
			l = true
	if t == "" and OS.has_feature("web"):
		t = String(JavaScriptBridge.eval(_js_param("mundo_teste"), true))
		k = String(JavaScriptBridge.eval(_js_param("kit"), true)) == "1"
		l = String(JavaScriptBridge.eval(_js_param("libera"), true)) == "1"
	if valido(t):
		_tipo = t
		_kit = k
		_libera = l


static func _js_param(nome: String) -> String:
	return "new URLSearchParams(window.location.search).get('%s') || ''" % nome


## Planta do lugar do Normal no mundo de teste; vazio fora dele.
static func config(lugar: String) -> Dictionary:
	if lugar != LUGAR or not ativo():
		return {}
	var dados: Variant = JSON.parse_string(FileAccess.get_file_as_string(PASTA % _tipo))
	var normal: Variant = JSON.parse_string(
		FileAccess.get_file_as_string(PlantaGinasio.PASTA % LUGAR)
	)
	if not dados is Dictionary or not normal is Dictionary:
		return {}
	var c: Dictionary = dados
	c["tipo"] = LUGAR
	c["origem"] = (normal as Dictionary)["origem"]
	c["margem_terreno"] = (normal as Dictionary).get("margem_terreno", 0)
	c["espelhar_z"] = false
	c["mundo_teste"] = _tipo
	c["terreno_plano"] = true
	if not c.get("tema", {}) is Dictionary or (c.get("tema", {}) as Dictionary).is_empty():
		c["tema"] = {"tipo": _tipo}
	extras(c)
	if _kit:
		montar_kit(c)
	return c


## Portal temático e mostruário no pátio de reserva (geradores do tema).
static func extras(c: Dictionary) -> void:
	PortalZona.registrar()
	TemaGinasio.registrar_gerador("mostruario_blocos", mostruario)
	var ambientes: Array = c["ambientes"]
	ambientes.append(_ambiente("portal_zona", PORTAL))
	ambientes.append(_ambiente("mostruario_blocos", MOSTRUARIO))


static func _ambiente(gerador: String, r: Rect2i) -> Dictionary:
	return {
		"tipo": gerador,
		"gerador": gerador,
		"x": [r.position.x, r.end.x - 1],
		"z": [r.position.y, r.end.y - 1],
	}


## Kit: uma coroa por torre, M1 e M2 no percurso, M4 no 4º portão (o baú do
## percurso é a chave).
static func montar_kit(c: Dictionary) -> void:
	var i := 0
	var percurso := Rect2i()
	for a: Dictionary in c["ambientes"]:
		if String(a["tipo"]).begins_with("torre") and i < KitTorres.GERADORES.size():
			a["gerador"] = KitTorres.GERADORES[i]
			i += 1
		elif a["tipo"] == "percurso":
			a[GinasioFisico.CHAVE_RETORNO] = {
				"perigo": PERIGO_KIT, "largada": LARGADA_KIT, "altura": 0
			}
			## O tema pode ter tirado os móveis do percurso (M3 da Planta).
			if not a.has("moveis"):
				a["moveis"] = []
			(a["moveis"] as Array).append(ELEVADOR_KIT.duplicate(true))
			percurso = GinasioMonumental.ret(a)
	var chave := ""
	for bau: Dictionary in c.get("baus", []):
		var p: Array = bau["pos"]
		if percurso.has_point(Vector2i(int(p[0]), int(p[1]))):
			chave = String(bau["id"])
	var portoes: Array = c.get("portoes", [])
	if chave != "" and portoes.size() >= 4:
		portoes[3]["abre"] = GinasioFisico.PREFIXO_CHAVE + chave


## Mostruário dos blocos do kit (F-004): duas fileiras de pedestais com cada
## bloco novo, dois telhados piramidais (preto e verde) e um paredão com as três
## cascatas. Coordenadas do prédio (y 0 = piso).
static func mostruario(_a: Dictionary, r: Rect2i, m: Dictionary, _elevacao: int) -> void:
	var x0 := r.position.x
	var z0 := r.position.y
	var n := ULTIMO_NOVO - PRIMEIRO_NOVO + 1
	for k in range(n):
		var id := PRIMEIRO_NOVO + k
		var x := x0 + 1 + 2 * (k % 15)
		var z := z0 + 2 + 6 * (k / 15)
		m[Vector3i(x, 1, z)] = GinasioMonumental.ESCURA
		m[Vector3i(x, 2, z)] = id
		if not BlockRegistry.e_cruz(id):
			m[Vector3i(x, 3, z)] = id
	for t in range(TELHADOS_KIT.size()):
		var telhado := Rect2i(x0 + 1 + 8 * t, z0 + 14, 7, 7)
		var ids: Array = TELHADOS_KIT[t]
		var local: Dictionary = {}
		var topo := ArquiteturaNormal.telhado_piramide(local, telhado, 2)
		for p: Vector3i in local:
			m[p] = _cor_do_telhado(int(local[p]), ids)
		for x in range(telhado.position.x, telhado.end.x):
			for z in range(telhado.position.y, telhado.end.y):
				m[Vector3i(x, 1, z)] = GinasioMonumental.TIJOLO
		m[Vector3i(telhado.position.x + 3, topo, telhado.position.y + 3)] = (
			GinasioMonumental.LANTERNA
		)
	for c in range(3):
		var x := x0 + 20 + 4 * c
		for dx in range(3):
			for y in range(1, 7):
				m[Vector3i(x + dx, y, z0 + 20)] = GinasioMonumental.ESCURA
				m[Vector3i(x + dx, y, z0 + 19)] = 103 + c
				m[Vector3i(x + dx, y, z0 + 21)] = 103 + c
			m[Vector3i(x + dx, 7, z0 + 20)] = GinasioMonumental.CLARA


static func _cor_do_telhado(id: int, ids: Array) -> int:
	var vermelhos: Array[int] = [
		GinasioMonumental.TELHA,
		GinasioMonumental.TELHA_LAJE,
		GinasioMonumental.TELHA_ESCADA_N,
		GinasioMonumental.TELHA_ESCADA_L,
		GinasioMonumental.TELHA_ESCADA_S,
		GinasioMonumental.TELHA_ESCADA_O,
	]
	var i := vermelhos.find(id)
	return int(ids[i]) if i >= 0 else id
