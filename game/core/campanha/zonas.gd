class_name Zonas
extends RefCounted
## Jornada linear por zonas (ADR-060, ADR-061, data/campanha/mundo.json): o
## jogador nasce na zona do Ginásio Normal (sul, com o vilarejo) e só passa
## para as Colinas de Pedra (norte, Ginásio Pedra) pelo portão do Muro das
## Colinas, que abre quando o líder do Normal é vencido. Desde o ADR-061 a
## jornada segue para o norte: zona N (faixa de z) -> muro com portão que abre
## ao vencer o líder da zona N -> zona N+1, até a 18ª. A ordem das zonas é a
## sequência da campanha sorteada pela semente do mundo, então o mesmo mundo
## tem sempre o mesmo encadeamento. Os muros são gerados pelo WorldGenerator,
## protegidos contra quebra e, enquanto fechados, quem atravessar por cima é
## devolvido à frente do portão (GinasioFisico).

const CAMINHO: String = "res://data/campanha/mundo.json"
const ZONA_INICIAL: int = 1
const ZONA_NORTE: int = 2
const ULTIMA_ZONA: int = 18
## Muro da jornada + caminho (2) + rampa (WorldGenerator.RAMPA_PORTAO = 6).
const FAIXA_MURO_JORNADA: int = 8

## Geometria do mundo (F-016, Proposta A): 3 = zonas de 368 com faixa nova ao
## norte de cada uma; 2 = a de antes (160), usada só para migrar saves e
## comparar terreno nos testes.
const GEOMETRIA_LEGADA: int = 2

static var _dados: Dictionary = {}
static var _geometria_forcada: int = 0
## Semente fixada pelo WorldGenerator enquanto gera um chunk (sem ela, vale a
## semente do jogo, GameState.seed_atual). A flag separada não depende do
## inicializador da static var (que nem sempre roda antes do 1º uso).
static var _tem_semente_fixa: bool = false
static var _semente_fixa: int = 0
static var _semente_da_ordem: int = 0
static var _ordem: Array[String] = []


static func dados() -> Dictionary:
	if _dados.is_empty():
		var texto := FileAccess.get_file_as_string(CAMINHO)
		var lido: Variant = JSON.parse_string(texto)
		_dados = lido if lido is Dictionary else {"divisa": {"z": 44}, "zonas": []}
	return _dados


static func divisa() -> Dictionary:
	return dados()["divisa"]


static func z_divisa() -> int:
	return int(divisa()["z"])


static func jornada() -> Dictionary:
	return dados().get("jornada", {})


# --- geometria do mundo (F-016) --------------------------------------------------


## Geometria em uso: a do mundo.json, ou a forçada por testes e ferramentas.
static func geometria() -> int:
	if _geometria_forcada > 0:
		return _geometria_forcada
	return int(jornada().get("geometria", GEOMETRIA_LEGADA))


## Testes e ferramentas: força a geometria (0 volta à do mundo.json).
static func usar_geometria(versao: int) -> void:
	_geometria_forcada = versao
	## As plantas (e a origem delas) dependem da geometria: esquece as calculadas.
	PlantaGinasio.limpar_caches()


## F-036: os 17 ginásios monumentais valem no mundo real (geometria 3, flag
## "implantado" do mundo.json). Nunca no mundo de teste (MundoTeste, só
## depuração), que mantém o resto do mundo como estava.
static func monumental_implantado() -> bool:
	if geometria() < 3 or MundoTeste.ativo():
		return false
	return bool((jornada().get("monumental", {}) as Dictionary).get("implantado", false))


static func _param_da_geometria(versao: int) -> Dictionary:
	var j := jornada()
	if versao >= 3:
		return {
			"z_divisa_2": int(j.get("z_divisa_2", -256)),
			"profundidade": int(j.get("profundidade", 368)),
			"extensao": int(j.get("extensao_norte", 208)),
		}
	var legado: Dictionary = j.get("legado", {})
	return {
		"z_divisa_2": int(legado.get("z_divisa_2", -48)),
		"profundidade": int(legado.get("profundidade", 160)),
		"extensao": 0,
	}


static func _z_divisa_2() -> int:
	return int(_param_da_geometria(geometria())["z_divisa_2"])


static func _profundidade() -> int:
	return int(_param_da_geometria(geometria())["profundidade"])


## Blocos de terreno novo ao norte de cada zona (0 na geometria antiga).
static func extensao_norte() -> int:
	return int(_param_da_geometria(geometria())["extensao"])


## Extensão da Proposta A usada para migrar saves, qualquer que seja a
## geometria em uso.
static func extensao_para_migracao() -> int:
	return int(_param_da_geometria(3)["extensao"])


## Quanto o conteúdo antigo da zona n foi empurrado ao norte pelas extensões
## das zonas anteriores: extensão x (n - 2) para n >= 3, senão 0.
static func deslocamento_da_zona(n: int) -> int:
	if n < 3:
		return 0
	return extensao_norte() * (n - 2)


## Muro n (n >= 2) na geometria `versao`.
static func z_da_divisa_na_versao(n: int, versao: int) -> int:
	if n <= 1:
		return z_divisa()
	var p := _param_da_geometria(versao)
	return int(p["z_divisa_2"]) - int(p["profundidade"]) * (n - 2)


## Zona do z na geometria `versao` (a mesma conta de zona_de).
static func zona_de_na_versao(z: float, versao: int) -> int:
	if z >= float(z_divisa()):
		return ZONA_INICIAL
	var p := _param_da_geometria(versao)
	var d2 := int(p["z_divisa_2"])
	if z >= float(d2):
		return ZONA_NORTE
	return mini(3 + floori((float(d2) - 1.0 - z) / float(p["profundidade"])), ULTIMA_ZONA)


## Limite norte do mundo na geometria `versao`.
static func z_minimo_na_versao(versao: int) -> int:
	return z_da_divisa_na_versao(ULTIMA_ZONA, versao)


## z da geometria antiga -> z da nova (a mesma zona, empurrado pelo
## deslocamento). Só vale dentro do mundo antigo.
static func z_v2_para_v3(z: int) -> int:
	var zona := zona_de_na_versao(float(z), GEOMETRIA_LEGADA)
	var p := _param_da_geometria(3)
	return z - int(p["extensao"]) * maxi(zona - 2, 0)


## z da geometria nova -> z que ele tinha na antiga; null se for terreno novo
## (a faixa que a Proposta A acrescentou ao norte de cada zona).
static func z_v3_para_v2(z: int) -> Variant:
	var zona := zona_de_na_versao(float(z), 3)
	var p := _param_da_geometria(3)
	var ext := int(p["extensao"])
	if zona < 2:
		return z
	var norte := z_da_divisa_na_versao(zona, 3)
	if z < norte + ext:
		return null
	return z + ext * maxi(zona - 2, 0)


## Linha de amostragem do terreno: o z que a geometria antiga usaria para
## gerar o mesmo bloco. Na faixa preservada é o z antigo (terreno idêntico);
## na faixa nova continua o ruído para além do muro antigo (virtual), na
## mesma zona.
static func z_amostra(z: int) -> int:
	if geometria() < 3 or z >= z_da_divisa_na_versao(2, 3):
		return z
	return z + deslocamento_da_zona(zona_de(0.0, float(z)))


## Intervalo [início, fim) da faixa de terreno novo da zona n (2..18): começa
## no muro norte da zona. Vazio na geometria antiga.
static func faixa_nova(n: int) -> Vector2i:
	var norte := z_da_divisa(n)
	return Vector2i(norte, norte + extensao_norte())


## Primeira linha do terreno preservado da zona n (a costura com a faixa nova).
static func z_costura(n: int) -> int:
	return z_da_divisa(n) + extensao_norte()


## Canto (x, z mínimos) do prédio monumental da zona n (2..18): centrado no
## portão e a `recuo` blocos do muro norte. (-1, -1) se não houver.
static func origem_monumental(n: int) -> Vector2i:
	if geometria() < 3 or n < 2 or n > ULTIMA_ZONA:
		return Vector2i(-1, -1)
	var m: Dictionary = jornada().get("monumental", {})
	return Vector2i(int(m.get("x_origem", 5)), z_da_divisa(n) + int(m.get("recuo", 16)))


## Onde fica hoje o prédio antigo realocado (o Pedra pequeno): na faixa nova da
## zona 2, na mesma coluna. `origem_json` é a do JSON da planta; só a antiga
## (51, 6) é realocada.
static func origem_realocada(tipo: String, origem_json: Vector2i) -> Vector2i:
	if geometria() < 3:
		return origem_json
	var legado: Dictionary = jornada().get("legado", {})
	var r: Dictionary = (legado.get("realocados", {}) as Dictionary).get(tipo, {})
	if r.is_empty():
		return origem_json
	var o: Array = r.get("origem", [])
	if o.size() < 2 or origem_json != Vector2i(int(o[0]), int(o[1])):
		return origem_json
	return Vector2i(
		int(r.get("x", origem_json.x)), z_da_divisa(2) + int(jornada().get("recuo_ginasio", 16))
	)


# --- semente e ordem ----------------------------------------------------------


## O WorldGenerator fixa a semente dele enquanto gera (devolve a anterior para
## ele restaurar): o mundo de uma semente nunca depende da partida aberta.
## -1 = nenhuma.
static func fixar_semente(semente: int) -> int:
	var anterior := _semente_fixa if _tem_semente_fixa else -1
	_tem_semente_fixa = semente >= 0
	_semente_fixa = maxi(semente, 0)
	return anterior


static func semente() -> int:
	return _semente_fixa if _tem_semente_fixa else GameState.seed_atual


## Tipos na ordem das zonas do mundo (1ª = Normal, 2ª = Pedra, o resto pela
## semente): a mesma conta da sequência da campanha (Campanha.gerar_sequencia).
static func ordem_do_mundo() -> Array[String]:
	var s := semente()
	if _ordem.is_empty() or s != _semente_da_ordem:
		_ordem = Campanha.gerar_sequencia(s)
		_semente_da_ordem = s
	return _ordem


static func tipo_da_zona(zona: int) -> String:
	var ordem := ordem_do_mundo()
	if zona < 1 or zona > ordem.size():
		return ""
	return ordem[zona - 1]


static func zona_do_tipo(tipo: String) -> int:
	return ordem_do_mundo().find(tipo) + 1


# --- geometria ----------------------------------------------------------------


## z do muro entre a zona n e a n+1 (n = 1..17); n = 18 é o muro do fim da
## jornada, sem portão.
static func z_da_divisa(n: int) -> int:
	if n <= 1:
		return z_divisa()
	return _z_divisa_2() - _profundidade() * (n - 2)


## Limite norte do mundo (o muro do fim da jornada).
static func z_minimo() -> int:
	return z_da_divisa(ULTIMA_ZONA)


## 1 = sul (vilarejo e Normal), 2 = Colinas e Pedra, 3..18 = jornada ao norte.
static func zona_de(_x: float, z: float) -> int:
	if z >= float(z_divisa()):
		return ZONA_INICIAL
	var d2 := z_da_divisa(2)
	if z >= float(d2):
		return ZONA_NORTE
	var p := _profundidade()
	return mini(3 + floori((float(d2) - 1.0 - z) / float(p)), ULTIMA_ZONA)


## Muro n (1..18) na linha z, ou 0.
static func divisa_na_linha(z: int) -> int:
	if z == z_divisa():
		return 1
	var d2 := z_da_divisa(2)
	var p := _profundidade()
	if z > d2 or z < z_minimo() or posmod(d2 - z, p) != 0:
		return 0
	return 2 + (d2 - z) / p


## Dados do muro n no mesmo formato de divisa(): o 1 é o Muro das Colinas.
static func divisa_n(n: int) -> Dictionary:
	if n <= 1:
		return divisa()
	var j := jornada()
	var atual := tipo_da_zona(n)
	var proxima := tipo_da_zona(n + 1)
	var placa := "Fim da jornada: aqui terminam as 18 zonas."
	if proxima != "":
		placa = (
			"%s — o portão abre quando você vencer o Ginásio %s."
			% [ambiente_do_tipo(proxima), TabelaTipos.nome(atual)]
		)
	return {
		"z": z_da_divisa(n),
		"portao_x": divisa()["portao_x"],
		"altura": divisa()["altura"],
		"bloco_muro": int(j.get("bloco_muro", 31)),
		"bloco_portao": int(j.get("bloco_portao", 30)),
		"zona_norte": proxima,
		"abre_ao_vencer": atual,
		"tem_portao": proxima != "",
		"placa": placa,
	}


## O portão do muro n abre quando o líder da zona n foi vencido (no Criativo,
## sempre). O muro do fim da jornada não abre.
static func divisa_aberta(n: int = 1) -> bool:
	if n >= ULTIMA_ZONA:
		return false
	if ModoCriativo.ativo():
		return true
	var tipo := String(divisa()["abre_ao_vencer"]) if n <= 1 else tipo_da_zona(n)
	return GameState.campanha.ginasios_vencidos.has(tipo)


## Maior zona onde o jogador pode estar agora: a primeira cujo muro de
## entrada ainda está fechado, menos um.
static func zona_maxima_aberta() -> int:
	for n in range(1, ULTIMA_ZONA):
		if not divisa_aberta(n):
			return n
	return ULTIMA_ZONA


static func no_portao(x: int) -> bool:
	var faixa: Array = divisa()["portao_x"]
	return x >= int(faixa[0]) and x <= int(faixa[1])


## Células do portão do muro n (todas fechadas na geração; GinasioFisico abre).
static func celulas_portao(nivel_piso: int, n: int = 1) -> Array[Vector3i]:
	var celulas: Array[Vector3i] = []
	if n >= ULTIMA_ZONA:
		return celulas
	var faixa: Array = divisa()["portao_x"]
	var z := z_da_divisa(n)
	for x in range(int(faixa[0]), int(faixa[1]) + 1):
		for y in range(nivel_piso + 1, nivel_piso + 1 + int(divisa()["altura"])):
			celulas.append(Vector3i(x, y, z))
	return celulas


## Os muros inteiros (inclusive o subsolo da linha) não se quebram: sem túnel.
static func protegido(pos: Vector3i) -> bool:
	return pos.y > 0 and divisa_na_linha(pos.z) > 0


## Faixa de terreno mexida por um muro (muro e caminho aplainado; nos muros
## da jornada, também a rampa de RAMPA_PORTAO blocos dos dois lados).
static func terreno_da_divisa(x: int, z: int) -> bool:
	if absi(z - z_divisa()) <= 2:
		return true
	if _no_terreno_do_portal(x, z):
		return true
	if z > z_da_divisa(2) + FAIXA_MURO_JORNADA:
		return false
	for dz in range(-FAIXA_MURO_JORNADA, FAIXA_MURO_JORNADA + 1):
		if divisa_na_linha(z + dz) >= 2:
			return true
	return false


## F-036: a guarita do portal (e a rampa em volta, PortalZona.RAMPA) também é
## terreno mexido por um muro. Só com os monumentais implantados.
static func _no_terreno_do_portal(x: int, z: int) -> bool:
	if not monumental_implantado():
		return false
	var x0 := PortalZona.x_no_muro() - PortalZona.RAMPA
	if x < x0 or x >= x0 + PortalZona.LARGURA + 2 * PortalZona.RAMPA:
		return false
	for n in range(1, PortalZona.ULTIMO_MURO + 1):
		if PortalZona.area_no_muro(n).grow(PortalZona.RAMPA).has_point(Vector2i(x, z)):
			return true
	return false


## Onde quem tentou passar antes da hora volta: na frente do portão n, ao sul.
static func ponto_de_retorno(nivel_piso: int, n: int = 1) -> Vector3:
	var faixa: Array = divisa()["portao_x"]
	var x := (float(faixa[0]) + float(faixa[1]) + 1.0) / 2.0
	return Vector3(x, float(nivel_piso + 1), float(z_da_divisa(n)) + 2.5)


# --- ginásios e temas da jornada -----------------------------------------------


## Canto (x, z mínimos) do prédio do ginásio de uma zona 2..18 (monumental,
## F-036) ou 3..18 (molde antigo): no fundo
## (norte) da zona, "recuo_ginasio" blocos ao sul do muro seguinte, com a
## porta na linha dos portões. Zona 1-2 ou tipo fora da ordem: (0, 0).
static func origem_ginasio(tipo: String) -> Vector2i:
	var zona := zona_do_tipo(tipo)
	if monumental_implantado() and zona >= ZONA_NORTE:
		return origem_monumental(zona)  ## F-036: o monumental, na faixa nova
	if zona < 3:
		return Vector2i.ZERO
	var j := jornada()
	return Vector2i(
		int(j.get("x_ginasio", 43)), z_da_divisa(zona) + int(j.get("recuo_ginasio", 16))
	)


static func _zona_dados(tipo: String) -> Dictionary:
	for z: Dictionary in dados().get("zonas", []):
		if String(z.get("tipo", "")) == tipo:
			return z
	return {}


static func tema(tipo: String) -> Dictionary:
	return _zona_dados(tipo).get("tema", {})


static func ambiente_do_tipo(tipo: String) -> String:
	return String(_zona_dados(tipo).get("ambiente", TabelaTipos.nome(tipo)))


## Tema da zona da posição (vazio nas zonas 1 e 2, que seguem os anéis).
static func tema_em(x: int, z: int) -> Dictionary:
	var zona := zona_de(float(x), float(z))
	if zona < 3:
		return {}
	return tema(tipo_da_zona(zona))


## Faixa de nível dos selvagens da zona 3..18: um pouco abaixo do ace do
## líder que abriu a zona (Campanha.nivel_ace da posição anterior), na
## dificuldade da campanha.
static func faixa_de_nivel(zona: int, dificuldade: String = "") -> Vector2i:
	var dif := dificuldade if dificuldade != "" else GameState.campanha.dificuldade
	var base := Campanha.nivel_ace(maxi(0, zona - 2), dif)
	return Vector2i(maxi(2, base - 6), maxi(3, base - 1))


## Tipos na ordem da jornada (a sequência da campanha).
static func ordem() -> Array[String]:
	return GameState.campanha.sequencia


## Zona do ginásio `tipo` aberta (selvagens de data/pokemon/distribuicao.json):
## é a 1ª da sequência ou o ginásio anterior da sequência já deu a insígnia.
## Sem campanha, só a zona do 1º ginásio.
static func zona_liberada(tipo: String) -> bool:
	if ModoCriativo.ativo():
		return true
	var sequencia := ordem()
	var pos := sequencia.find(tipo)
	if pos < 0:
		return tipo == CatalogoGinasios.PRIMEIRO
	return pos == 0 or GameState.tem_insignia(Campanha.PREFIXO_GINASIO + sequencia[pos - 1])
