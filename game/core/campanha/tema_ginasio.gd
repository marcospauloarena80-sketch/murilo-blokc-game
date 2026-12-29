class_name TemaGinasio
extends RefCounted
## Ganchos de tema dos ginásios monumentais (Consolidação 2, F-002). A chave
## opcional "tema" do JSON do ginásio muda o que GinasioMonumental gera a
## partir do traçado do Normal; sem ela nada muda (teste de ouro do Normal,
## tests/unit/test_ginasio_normal_ouro.gd). Chaves do tema:
##   "tipo"        tipo do ginásio ("fire", "grass"...), usado pela cenografia "auto";
##   "materiais"   remapeamento final {"id_antigo": id_novo}, aplicado no fim a tudo
##                 o que o gerador pôs (portões e baús vêm depois, em PlantaGinasio);
##   "emblema"     cores do emblema, dos estandartes e das bandeiras
##                 {"vermelho", "branco", "preto", "aro"} e desenhos opcionais
##                 "estandarte" (3 de largura) e "estandarte_grande" (7), nas
##                 letras de GinasioMonumental.ESTANDARTE (R, B, P, ".");
##   "geradores"   despacho por tipo de ambiente {"torre": "agulha", ...}; um
##                 ambiente também pode trazer "gerador" próprio. Nome sem
##                 registro cai no gerador padrão (e validar() acusa);
##   "preservar"   tipos de ambiente fora do remapeamento (padrão: o Centro
##                 Pokémon, vermelho e branco como no Normal);
##   "cenografia"  caminho de um script com static func cenografia(c, m), ou
##                 "auto" = res://core/campanha/temas/tema_<tipo>.gd se existir;
##                 o mesmo script pode ter static func cor_do_emblema(u, v, raio)
##                 -> id: o desenho do emblema do tipo, que o gerador usa direto
##                 em todo disco (menos nos ambientes de "preservar"), F0a parte 3.
## As cores do emblema são finais: o remapeamento não pode ter como chave um
## id que o emblema usa (validar() recusa), senão o emblema seria recolorido.

const PASTA_CENOGRAFIA: String = "res://core/campanha/temas/tema_%s.gd"
const PADRAO: String = "padrao"
## Ambientes iguais em todos os ginásios (fora do remapeamento).
const PRESERVADOS_PADRAO: Array = ["centro_pokemon"]

## nome -> Callable(a: Dictionary, r: Rect2i, m: Dictionary, elevacao: int)
static var _geradores: Dictionary = {}
## F-005: o kit de torres (KitTorres) entra no primeiro uso do registro.
static var _kit_registrado: bool = false


static func de(c: Dictionary) -> Dictionary:
	var t: Variant = c.get("tema", {})
	return t if t is Dictionary else {}


## Kit de torres, percursos etc. (F-005, F-006) registram aqui os geradores.
static func registrar_gerador(nome: String, gerador: Callable) -> void:
	_geradores[nome] = gerador


static func remover_gerador(nome: String) -> void:
	_geradores.erase(nome)


static func tem_gerador(nome: String) -> bool:
	_garantir_kit()
	return _geradores.has(nome)


static func _garantir_kit() -> void:
	if _kit_registrado:
		return
	_kit_registrado = true
	KitTorres.registrar()


## Gerador do ambiente "a" sob o tema; Callable vazio = gerador padrão.
static func gerador(tema: Dictionary, a: Dictionary) -> Callable:
	if tema.is_empty():
		return Callable()
	_garantir_kit()
	var nome := String(a.get("gerador", ""))
	if nome == "":
		nome = String((tema.get("geradores", {}) as Dictionary).get(String(a["tipo"]), ""))
	if nome == "" or nome == PADRAO or not _geradores.has(nome):
		return Callable()
	return _geradores[nome]


## Troca de cor do emblema: {id padrão: id do tema}; vazio sem tema.
static func cores_do_emblema(tema: Dictionary) -> Dictionary:
	var e: Dictionary = tema.get("emblema", {})
	var cores: Dictionary = {}
	for par: Array in [
		["vermelho", GinasioMonumental.VERMELHO],
		["branco", GinasioMonumental.BRANCO],
		["preto", GinasioMonumental.PRETO],
		["aro", GinasioMonumental.FAIXA],
	]:
		if e.has(par[0]):
			cores[par[1]] = int(e[par[0]])
	return cores


## Desenho do estandarte: o do tema, se houver, senão o pedido.
static func desenho_estandarte(tema: Dictionary, desenho: Array[String]) -> Array[String]:
	var e: Dictionary = tema.get("emblema", {})
	var chave := (
		"estandarte_grande" if desenho == GinasioMonumental.ESTANDARTE_GRANDE else "estandarte"
	)
	if not e.has(chave):
		return desenho
	var proprio: Array[String] = []
	for linha: Variant in e[chave]:
		proprio.append(String(linha))
	return proprio


## Ambientes fora do remapeamento e do desenho do emblema do tipo.
static func ambientes_preservados(tema: Dictionary) -> Array:
	if tema.is_empty():
		return []
	return tema.get("preservar", PRESERVADOS_PADRAO)


## Desenho do emblema do tipo: cor_do_emblema(u, v, raio) do script de
## cenografia; Callable vazio se o tema não tem.
static func desenho_do_emblema(tema: Dictionary) -> Callable:
	var caminho := caminho_cenografia(tema)
	if caminho == "" or not ResourceLoader.exists(caminho):
		return Callable()
	var script := load(caminho) as Script
	if script == null:
		return Callable()
	for metodo: Dictionary in script.get_script_method_list():
		if String(metodo["name"]) == "cor_do_emblema":
			return Callable(script, "cor_do_emblema")
	return Callable()


static func caminho_cenografia(tema: Dictionary) -> String:
	var caminho := String(tema.get("cenografia", ""))
	if caminho == "auto":
		return PASTA_CENOGRAFIA % String(tema.get("tipo", ""))
	return caminho


## Palco de cenografia por tipo: peças próprias do tema por cima do traçado.
static func cenografia(tema: Dictionary, c: Dictionary, m: Dictionary) -> void:
	var caminho := caminho_cenografia(tema)
	if caminho == "" or not ResourceLoader.exists(caminho):
		return
	var script := load(caminho) as Script
	if script == null:
		return
	for metodo: Dictionary in script.get_script_method_list():
		if String(metodo["name"]) == "cenografia":
			script.call("cenografia", c, m)
			return


## Remapeamento final de materiais (no lugar). Os ambientes de "preservar"
## (padrão: o Centro Pokémon, igual em todos os ginásios, F-007) ficam como
## o traçado do Normal, do piso do prédio para cima.
static func remapear(tema: Dictionary, m: Dictionary, c: Dictionary = {}) -> void:
	var tabela: Dictionary = {}
	var materiais: Dictionary = tema.get("materiais", {})
	for chave: Variant in materiais:
		tabela[int(String(chave))] = int(materiais[chave])
	if tabela.is_empty():
		return
	var preservados: Array[Rect2i] = []
	var tipos: Array = ambientes_preservados(tema)
	for a: Dictionary in c.get("ambientes", []):
		if tipos.has(String(a["tipo"])):
			preservados.append(GinasioMonumental.ret(a))
	var elevacao := int(c.get("elevacao", 0))
	for pos: Vector3i in m:
		var id: int = m[pos]
		if not tabela.has(id):
			continue
		if pos.y >= elevacao and _em_algum(preservados, Vector2i(pos.x, pos.z)):
			continue
		m[pos] = tabela[id]


static func _em_algum(rets: Array[Rect2i], p: Vector2i) -> bool:
	for r: Rect2i in rets:
		if r.has_point(p):
			return true
	return false


## Erros do tema (vazio = válido): gerador sem registro e remapeamento de um
## id usado pelo emblema.
static func validar(tema: Dictionary) -> PackedStringArray:
	_garantir_kit()
	var erros := PackedStringArray()
	var geradores: Dictionary = tema.get("geradores", {})
	for tipo: Variant in geradores:
		var nome := String(geradores[tipo])
		if nome != PADRAO and not _geradores.has(nome):
			erros.append("gerador sem registro: %s -> %s" % [tipo, nome])
	var usados_no_emblema: Dictionary = {}
	var cores := cores_do_emblema(tema)
	for padrao: int in [
		GinasioMonumental.VERMELHO,
		GinasioMonumental.BRANCO,
		GinasioMonumental.PRETO,
		GinasioMonumental.FAIXA,
	]:
		usados_no_emblema[int(cores.get(padrao, padrao))] = true
	for chave: Variant in tema.get("materiais", {}):
		if usados_no_emblema.has(int(String(chave))):
			erros.append("remapeamento recolore o emblema: %s" % chave)
	return erros
