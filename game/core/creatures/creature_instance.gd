class_name CreatureInstance
extends RefCounted
## Um Pokémon possuído ou encontrado: nível 1..100, experiência, vida, golpes
## (até 4, com PP), condição de status e amizade — distinto de CreatureDef,
## que é o template imutável da espécie. Atributos pela fórmula oficial com
## IV fixo e sem EV (adaptação documentada no ADR-040).

const NIVEL_MAXIMO: int = 100
const IV_PADRAO: int = 15
const MAX_GOLPES: int = 4
const AMIZADE_INICIAL: int = 70
const AMIZADE_EVOLUCAO: int = 160
const AMIZADE_MAXIMA: int = 255
const MAX_HISTORICO: int = 20
const MAX_CAIXAS: int = 8
const STATUS_VALIDOS: Array[String] = [
	"", "queimado", "envenenado", "envenenado_grave", "paralisado", "dormindo", "congelado"
]

var especie_id: String
var nivel: int
var xp: int = 0  ## experiência acumulada dentro do nível atual
var vida_atual: int
var ataques_conhecidos: Array[String] = []
var pp: Dictionary = {}  ## golpe_id -> PP restante
var status: String = ""
var turnos_sono: int = 0
var amizade: int = AMIZADE_INICIAL
## Apelido dado no Laboratório (Ciclo 9, 9D); "" = usa o nome da espécie.
var apelido: String = ""
var favorito: bool = false
## Caixa do armazenamento (0..MAX_CAIXAS-1) quando está no depósito (ADR-043).
var caixa: int = 0
## Evolução por nível cancelada pelo jogador (como segurar uma Pedra Eterna).
var bloquear_evolucao: bool = false
## Registro curto da vida do Pokémon: captura, evoluções, trocas (ADR-043).
var historico: Array[String] = []
## Golpes aprendidos ou trocados na última subida de nível (para o log da batalha).
var golpes_novos: Array[String] = []
## Golpe novo -> golpe que ele substituiu, na mesma subida de nível (para o log).
var golpes_esquecidos: Dictionary = {}


func _init(especie: String, nivel_inicial: int = 1) -> void:
	especie_id = especie
	nivel = clampi(nivel_inicial, 1, NIVEL_MAXIMO)
	vida_atual = vida_maxima_efetiva()
	_aprender_golpes_ate_o_nivel()
	golpes_novos.clear()
	golpes_esquecidos.clear()


static func especie_def_eh_pokemon(especie: String) -> bool:
	var def := CreatureRegistry.get_creature(especie)
	return def != null and def.eh_pokemon()


func especie_def() -> CreatureDef:
	return CreatureRegistry.get_creature(especie_id)


func nome_exibido() -> String:
	if apelido != "":
		return apelido
	return especie_def().nome


func tipos() -> Array[String]:
	return especie_def().tipos


## Fórmula oficial (geração III em diante) com IV fixo e sem EV.
static func calcular_stat(base_stat: int, nivel_stat: int, eh_hp: bool) -> int:
	var parte := int(floor(float(2 * base_stat + IV_PADRAO) * nivel_stat / 100.0))
	if eh_hp:
		return parte + nivel_stat + 10
	return parte + 5


func stat(nome_stat: String) -> int:
	return calcular_stat(especie_def().stat_base(nome_stat), nivel, nome_stat == "hp")


func vida_maxima_efetiva() -> int:
	return stat("hp")


func esta_desmaiado() -> bool:
	return vida_atual <= 0


## Experiência total para chegar ao nível n, pelas curvas oficiais.
static func experiencia_total(crescimento: String, n: int) -> int:
	if n <= 1:
		return 0
	var n3 := float(n * n * n)
	match crescimento:
		"rapido":
			return int(floor(4.0 * n3 / 5.0))
		"medio_lento":
			return maxi(0, int(floor(6.0 * n3 / 5.0 - 15.0 * n * n + 100.0 * n - 140.0)))
		"lento":
			return int(floor(5.0 * n3 / 4.0))
		_:
			return int(n3)


func xp_para_proximo_nivel() -> int:
	var c := especie_def().crescimento
	return maxi(1, experiencia_total(c, nivel + 1) - experiencia_total(c, nivel))


func ganhar_xp(quantidade: int) -> void:
	golpes_novos.clear()
	golpes_esquecidos.clear()
	if nivel >= NIVEL_MAXIMO or quantidade <= 0:
		return
	xp += quantidade
	while nivel < NIVEL_MAXIMO and xp >= xp_para_proximo_nivel():
		xp -= xp_para_proximo_nivel()
		_subir_de_nivel()
	if nivel >= NIVEL_MAXIMO:
		xp = 0


## Experiência por derrotar este Pokémon (fórmula clássica; 1,5x contra treinador).
func xp_ao_ser_derrotado(de_treinador: bool) -> int:
	var valor := float(especie_def().xp_base * nivel) / 7.0
	if de_treinador:
		valor *= 1.5
	return maxi(1, int(floor(valor)))


func _subir_de_nivel() -> void:
	var vida_perdida := vida_maxima_efetiva() - vida_atual
	nivel += 1
	## Como nos jogos: sobe a vida máxima, mas não cura — e desmaiado continua desmaiado.
	if not esta_desmaiado():
		vida_atual = maxi(1, vida_maxima_efetiva() - vida_perdida)
	amizade = mini(AMIZADE_MAXIMA, amizade + 2)
	_aprender_golpes_do_nivel(nivel)
	var destino := evolucao_por_nivel("noite" if GameState.eh_noite() else "dia")
	if destino != "" and not bloquear_evolucao:
		evoluir_para(destino)


## Evolução que a subida de nível dispara agora ("" = nenhuma).
func evolucao_por_nivel(periodo: String = "") -> String:
	for evolucao: Dictionary in especie_def().evolucoes:
		var metodo := String(evolucao.get("metodo", ""))
		var valor: Variant = evolucao.get("valor", 0)
		var para := String(evolucao.get("para", ""))
		if CreatureRegistry.get_creature(para) == null:
			continue
		match metodo:
			"nivel", "especial":
				if (valor is int or valor is float) and int(valor) > 0 and nivel >= int(valor):
					return para
			"amizade":
				if amizade >= AMIZADE_EVOLUCAO and (String(valor) in ["", periodo, "0"]):
					return para
	return ""


## Pedra ou item evolutivo usado fora de batalha. Devolve a espécie nova ou "".
func evolucao_por_item(item_id: String) -> String:
	for evolucao: Dictionary in especie_def().evolucoes:
		if String(evolucao.get("metodo", "")) != "pedra":
			continue
		if String(evolucao.get("valor", "")) == item_id:
			var para := String(evolucao.get("para", ""))
			if CreatureRegistry.get_creature(para) != null:
				return para
	return ""


## Troca simulada (sem multiplayer): evolui as espécies que evoluem por troca,
## exigindo o item segurado quando a espécie pede um.
func evolucao_por_troca(item_segurado: String = "") -> String:
	for evolucao: Dictionary in especie_def().evolucoes:
		if String(evolucao.get("metodo", "")) != "troca":
			continue
		var item_pedido := String(evolucao.get("valor", ""))
		if item_pedido in ["", "0"] or item_pedido == item_segurado:
			var para := String(evolucao.get("para", ""))
			if CreatureRegistry.get_creature(para) != null:
				return para
	return ""


func evoluir_para(destino: String) -> void:
	if CreatureRegistry.get_creature(destino) == null:
		return
	registrar(
		(
			"Evoluiu de %s para %s no Nv.%d"
			% [especie_def().nome, CreatureRegistry.get_creature(destino).nome, nivel]
		)
	)
	var vida_perdida := vida_maxima_efetiva() - vida_atual
	especie_id = destino
	if not esta_desmaiado():
		vida_atual = maxi(1, vida_maxima_efetiva() - vida_perdida)
	_aprender_golpes_do_nivel(nivel)
	CadernoRegistro.registrar_evoluida(destino)


func registrar(evento: String) -> void:
	historico.append(evento)
	if historico.size() > MAX_HISTORICO:
		historico = historico.slice(historico.size() - MAX_HISTORICO)


func _aprender_golpes_ate_o_nivel() -> void:
	for par: Array in especie_def().golpes_por_nivel:
		if int(par[0]) <= nivel:
			_aprender(String(par[1]), false)


func _aprender_golpes_do_nivel(n: int) -> void:
	for par: Array in especie_def().golpes_por_nivel:
		if int(par[0]) == n:
			_aprender(String(par[1]))


## Aprende um golpe sem tela de escolha (adaptação do ADR-040). Com 4 golpes,
## quem já nasce com nível esquece o mais antigo (fica com os 4 mais recentes,
## como os selvagens dos jogos). Auditoria QA-012: ao subir de nível ou evoluir,
## o novo entra no lugar do mais fraco, no mesmo índice — os melhores ficam e
## os outros botões da batalha não mudam de lugar.
func _aprender(golpe_id: String, no_lugar_do_mais_fraco: bool = true) -> void:
	if ataques_conhecidos.has(golpe_id) or AttackRegistry.get_ataque(golpe_id) == null:
		return
	if ataques_conhecidos.size() < MAX_GOLPES:
		ataques_conhecidos.append(golpe_id)
	elif no_lugar_do_mais_fraco:
		var indice := _indice_do_mais_fraco()
		golpes_esquecidos[golpe_id] = ataques_conhecidos[indice]
		pp.erase(ataques_conhecidos[indice])
		ataques_conhecidos[indice] = golpe_id
	else:
		pp.erase(ataques_conhecidos[0])
		ataques_conhecidos.remove_at(0)
		ataques_conhecidos.append(golpe_id)
	pp[golpe_id] = AttackRegistry.get_ataque(golpe_id).pp
	golpes_novos.append(golpe_id)


func _indice_do_mais_fraco() -> int:
	var escolhido := 0
	for i in range(1, ataques_conhecidos.size()):
		if _peso_do_golpe(ataques_conhecidos[i]) < _peso_do_golpe(ataques_conhecidos[escolhido]):
			escolhido = i
	return escolhido


## (poder-base, nível em que a espécie aprende): status vale poder 0 e, no
## empate, o aprendido mais cedo tem peso menor e sai primeiro.
func _peso_do_golpe(golpe_id: String) -> Vector2i:
	var def := AttackRegistry.get_ataque(golpe_id)
	var poder := def.poder if def != null and def.eh_dano() else 0
	for par: Array in especie_def().golpes_por_nivel:
		if String(par[1]) == golpe_id:
			return Vector2i(poder, int(par[0]))
	return Vector2i(poder, 0)


func pp_de(golpe_id: String) -> int:
	return int(pp.get(golpe_id, 0))


func gastar_pp(golpe_id: String) -> void:
	pp[golpe_id] = maxi(0, pp_de(golpe_id) - 1)


func tem_pp() -> bool:
	for golpe_id: String in ataques_conhecidos:
		if pp_de(golpe_id) > 0:
			return true
	return false


func curar_tudo() -> void:
	vida_atual = vida_maxima_efetiva()
	status = ""
	turnos_sono = 0
	for golpe_id: String in ataques_conhecidos:
		var def := AttackRegistry.get_ataque(golpe_id)
		if def != null:
			pp[golpe_id] = def.pp


func serializar() -> Dictionary:
	var dados: Dictionary = {
		"especie_id": especie_id,
		"nivel": nivel,
		"xp": xp,
		"vida_atual": vida_atual,
		"golpes": ataques_conhecidos.duplicate(),
		"pp": pp.duplicate(),
		"status": status,
		"amizade": amizade,
	}
	if apelido != "":
		dados["apelido"] = apelido
	if favorito:
		dados["favorito"] = true
	if caixa != 0:
		dados["caixa"] = caixa
	if bloquear_evolucao:
		dados["bloquear_evolucao"] = true
	if not historico.is_empty():
		dados["historico"] = historico.duplicate()
	return dados


## null quando a espécie não existe mais (save corrompido ou de outra versão).
static func carregar_serializado(dados: Dictionary) -> CreatureInstance:
	var especie := String(dados.get("especie_id", ""))
	if not especie_def_eh_pokemon(especie):
		push_warning("Espécie desconhecida no save, ignorada: %s" % especie)
		return null
	var instancia := CreatureInstance.new(especie, int(dados.get("nivel", 1)))
	instancia.xp = maxi(0, int(dados.get("xp", 0)))
	instancia.vida_atual = clampi(
		int(dados.get("vida_atual", instancia.vida_atual)), 0, instancia.vida_maxima_efetiva()
	)
	## Golpes salvos que ainda existem; nenhum válido = mantém os do nível.
	var golpes_validos: Array[String] = []
	var golpes: Variant = dados.get("golpes", null)
	if golpes is Array:
		for golpe: Variant in golpes:
			var id := String(golpe)
			if AttackRegistry.get_ataque(id) != null and not golpes_validos.has(id):
				golpes_validos.append(id)
	if not golpes_validos.is_empty():
		instancia.ataques_conhecidos.clear()
		instancia.pp.clear()
		for id: String in golpes_validos.slice(0, MAX_GOLPES):
			instancia.ataques_conhecidos.append(id)
			instancia.pp[id] = AttackRegistry.get_ataque(id).pp
	var pp_salvo: Variant = dados.get("pp", {})
	if pp_salvo is Dictionary:
		for golpe_id: String in instancia.ataques_conhecidos:
			if (pp_salvo as Dictionary).has(golpe_id):
				instancia.pp[golpe_id] = clampi(
					int(pp_salvo[golpe_id]), 0, AttackRegistry.get_ataque(golpe_id).pp
				)
	var status_salvo := String(dados.get("status", ""))
	instancia.status = status_salvo if STATUS_VALIDOS.has(status_salvo) else ""
	instancia.amizade = clampi(int(dados.get("amizade", AMIZADE_INICIAL)), 0, AMIZADE_MAXIMA)
	instancia.apelido = String(dados.get("apelido", ""))
	instancia.favorito = bool(dados.get("favorito", false))
	instancia.bloquear_evolucao = bool(dados.get("bloquear_evolucao", false))
	instancia.caixa = clampi(int(dados.get("caixa", 0)), 0, MAX_CAIXAS - 1)
	var historico_salvo: Variant = dados.get("historico", [])
	if historico_salvo is Array:
		for evento: Variant in historico_salvo:
			instancia.registrar(String(evento))
	instancia.golpes_novos.clear()
	instancia.golpes_esquecidos.clear()
	return instancia
