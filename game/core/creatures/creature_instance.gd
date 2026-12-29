# gdlint: disable=max-public-methods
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
## Regra da missão Universo Pokémon (ADR-060): só evolui depois de 10 batalhas
## selvagens válidas (vitória ou captura) com este Pokémon em campo.
const BATALHAS_NECESSARIAS: int = 10
const TREINO_TETO_STAT: int = 252
const TREINO_TETO_TOTAL: int = 510
const STATS: Array[String] = ["hp", "atk", "def", "spa", "spd", "spe"]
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
## Batalhas selvagens válidas em que participou (0..BATALHAS_NECESSARIAS).
var batalhas_selvagens: int = 0
## Poké Bola em que foi capturado ("" = inicial/presente). Bola Luxo dobra a amizade.
var bola_captura: String = ""
## Registro curto da vida do Pokémon: captura, evoluções, trocas (ADR-043).
var historico: Array[String] = []
## Golpes aprendidos ou trocados na última subida de nível (para o log da batalha).
var golpes_novos: Array[String] = []
## Golpe novo -> golpe que ele substituiu, na mesma subida de nível (para o log).
var golpes_esquecidos: Dictionary = {}
## Estilo Pokémon GO (frente MOTOR, 08/nov/2026): os 2 golpes levados para a
## batalha, do learnset real da espécie (AttackDef.categoria_go). "" = nenhum
## (o rápido cai no Struggle; o super fica indisponível).
var golpe_rapido: String = ""
var golpe_super: String = ""
## Item segurado (id do ItemDef com efeito_segurado; ver ItensSegurados).
var item_segurado: String = ""
## Natureza (Naturezas.TABELA; "" = neutra). Só a Menta muda.
var natureza: String = ""
## Pontos de treino por atributo (vitaminas, penas, mochis): somam
## floor(pontos / 4) ao atributo como o EV oficial. Teto por atributo e total.
var treino: Dictionary = {}


func _init(especie: String, nivel_inicial: int = 1) -> void:
	especie_id = especie
	nivel = clampi(nivel_inicial, 1, NIVEL_MAXIMO)
	vida_atual = vida_maxima_efetiva()
	_aprender_golpes_ate_o_nivel()
	atualizar_golpes_equipados()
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


## Fórmula oficial (geração III em diante) com IV fixo; `pontos_treino` faz o
## papel do EV (floor(pontos / 4)) e `mult_natureza` o da natureza.
static func calcular_stat(
	base_stat: int, nivel_stat: int, eh_hp: bool, pontos_treino: int = 0, mult_natureza: float = 1.0
) -> int:
	var parte := int(
		floor(float(2 * base_stat + IV_PADRAO + pontos_treino / 4) * nivel_stat / 100.0)
	)
	if eh_hp:
		return parte + nivel_stat + 10
	return int(floor((parte + 5) * mult_natureza))


func stat(nome_stat: String) -> int:
	return calcular_stat(
		especie_def().stat_base(nome_stat),
		nivel,
		nome_stat == "hp",
		treino_de(nome_stat),
		Naturezas.multiplicador(natureza, nome_stat)
	)


func treino_de(nome_stat: String) -> int:
	return int(treino.get(nome_stat, 0))


func treino_total() -> int:
	var total := 0
	for nome_stat: String in treino:
		total += int(treino[nome_stat])
	return total


## Soma (ou tira) pontos de treino respeitando o teto do atributo e o total;
## devolve quantos pontos entraram de fato (negativo quando tirou).
func somar_treino(nome_stat: String, pontos: int, teto_stat: int = TREINO_TETO_STAT) -> int:
	if not STATS.has(nome_stat) or pontos == 0:
		return 0
	var atual := treino_de(nome_stat)
	var novo := atual + pontos
	if pontos > 0:
		var livre_total := TREINO_TETO_TOTAL - treino_total()
		novo = mini(novo, mini(teto_stat, TREINO_TETO_STAT))
		novo = mini(novo, atual + maxi(0, livre_total))
		novo = maxi(novo, atual)
	else:
		novo = maxi(0, novo)
	var vida_antes := vida_maxima_efetiva()
	if novo == 0:
		treino.erase(nome_stat)
	else:
		treino[nome_stat] = novo
	if nome_stat == "hp" and not esta_desmaiado():
		vida_atual = clampi(
			vida_atual + vida_maxima_efetiva() - vida_antes, 1, vida_maxima_efetiva()
		)
	return novo - atual


func zerar_treino() -> bool:
	if treino.is_empty():
		return false
	var vida_perdida := vida_maxima_efetiva() - vida_atual
	treino.clear()
	if not esta_desmaiado():
		vida_atual = maxi(1, vida_maxima_efetiva() - vida_perdida)
	return true


## --- Golpes do estilo GO ------------------------------------------------------


## Golpes que este Pokémon pode levar para a batalha: o learnset da espécie e
## das pré-evoluções até o nível atual, mais os que já conhece. Nunca inventa
## golpe: tudo vem do catálogo.
func golpes_disponiveis() -> Array[String]:
	var lista: Array[String] = []
	var def := especie_def()
	var vistos: Array[String] = []
	while def != null and not vistos.has(def.especie_id):
		vistos.append(def.especie_id)
		for par: Array in def.golpes_por_nivel:
			if int(par[0]) <= nivel:
				_juntar_golpe(lista, String(par[1]))
		def = CreatureRegistry.get_creature(def.pre_evolucao) if def.pre_evolucao != "" else null
	for golpe_id: String in ataques_conhecidos:
		_juntar_golpe(lista, golpe_id)
	return lista


static func _juntar_golpe(lista: Array[String], golpe_id: String) -> void:
	if golpe_id != "" and not lista.has(golpe_id) and AttackRegistry.get_ataque(golpe_id) != null:
		lista.append(golpe_id)


## Candidatos a ataque rápido (categoria_go "rapido"), do melhor para o pior.
func golpes_rapidos_possiveis() -> Array[String]:
	return _ordenar_por_valor(_filtrar_go(AttackDef.GO_RAPIDO))


## Candidatos a super ataque (categoria_go "super"), do melhor para o pior:
## maior dano efetivo pela fórmula do jogo (DanoEstimado: CalculoDano contra
## alvo neutro de mesmo nível); empate = menor energia, depois menor recarga,
## depois o id. Status vale 0 e fica por último (Consolidação 2, B-003).
func golpes_super_possiveis() -> Array[String]:
	var lista := _filtrar_go(AttackDef.GO_SUPER)
	var dano: Dictionary = {}
	for golpe_id: String in lista:
		dano[golpe_id] = DanoEstimado.contra_alvo_neutro(self, golpe_id)
	lista.sort_custom(
		func(a: String, b: String) -> bool:
			if dano[a] != dano[b]:
				return float(dano[a]) > float(dano[b])
			var ga := AttackRegistry.get_ataque(a)
			var gb := AttackRegistry.get_ataque(b)
			if ga.energia != gb.energia:
				return ga.energia < gb.energia
			if ga.recarga != gb.recarga:
				return ga.recarga < gb.recarga
			return a < b
	)
	return lista


func _filtrar_go(categoria_go: String) -> Array[String]:
	var lista: Array[String] = []
	for golpe_id: String in golpes_disponiveis():
		if AttackRegistry.get_ataque(golpe_id).categoria_go == categoria_go:
			lista.append(golpe_id)
	return lista


## "Melhor" rápido = maior poder com STAB (x1,5 do mesmo tipo); status vale 0.
## Empates: rápido que gera mais energia / super que custa menos, depois o id.
func valor_do_golpe(golpe_id: String) -> float:
	var def := AttackRegistry.get_ataque(golpe_id)
	if def == null or not def.eh_dano():
		return 0.0
	var poder := float(maxi(def.poder, nivel if def.efeito.contains("dano_nivel") else 0))
	if def.efeito.contains("multiplos_golpes"):
		poder *= 3.0
	elif def.efeito.contains("dois_golpes"):
		poder *= 2.0
	return poder * (1.5 if tipos().has(def.tipo) else 1.0)


func _ordenar_por_valor(lista: Array[String]) -> Array[String]:
	var ordenada := lista.duplicate()
	ordenada.sort_custom(
		func(a: String, b: String) -> bool:
			var va := valor_do_golpe(a)
			var vb := valor_do_golpe(b)
			if va != vb:
				return va > vb
			var ea := AttackRegistry.get_ataque(a)
			var eb := AttackRegistry.get_ataque(b)
			if ea.energia != eb.energia:
				return ea.energia > eb.energia if ea.eh_rapido() else ea.energia < eb.energia
			return a < b
	)
	return ordenada


## Mantém os golpes equipados se ainda valem (existem e são da categoria certa);
## preenche o que estiver vazio com o melhor disponível. Status nunca ocupa a
## vaga do super (Consolidação 2, B-004, decisão C2): o super é o ofensivo de
## maior dano da faixa de super; sem ele, o melhor golpe de dano que não é o
## rápido equipado (paga a energia da faixa dele); sem nenhum, a vaga fica
## vazia ("" = botão desabilitado com "aprende no Nv. X").
## `forcar` = escolhe de novo os dois melhores (save antigo).
func atualizar_golpes_equipados(forcar: bool = false) -> void:
	var rapidos := golpes_rapidos_possiveis()
	if forcar or not rapidos.has(golpe_rapido):
		golpe_rapido = rapidos[0] if not rapidos.is_empty() else ""
	var supers := golpes_super_ofensivos()
	var atual := AttackRegistry.get_ataque(golpe_super)
	if not supers.is_empty():
		var manter := atual != null and atual.eh_dano() and supers.has(golpe_super)
		if forcar or not manter:
			golpe_super = supers[0]
		return
	## Queda (C2): só há golpes de dano da faixa de rápido. O mais forte vira o
	## super e o segundo o rápido; o super nunca bate mais fraco que o rápido.
	var ordem := _ofensivos_por_dano()
	var manter_reserva := (
		not forcar
		and atual != null
		and atual.eh_dano()
		and golpe_super != golpe_rapido
		and ordem.has(golpe_super)
		and (
			golpe_rapido == ""
			or (
				DanoEstimado.contra_alvo_neutro(self, golpe_super)
				>= DanoEstimado.contra_alvo_neutro(self, golpe_rapido)
			)
		)
	)
	if manter_reserva:
		return
	if ordem.size() >= 2:
		golpe_super = ordem[0]
		golpe_rapido = ordem[1]
	else:
		golpe_super = ""


## Golpes de dano disponíveis, do maior para o menor dano efetivo. Empate: o
## rápido de hoje fica depois (continua rápido); depois, o id.
func _ofensivos_por_dano() -> Array[String]:
	var lista: Array[String] = []
	var dano: Dictionary = {}
	for golpe_id: String in golpes_disponiveis():
		var def := AttackRegistry.get_ataque(golpe_id)
		if def.eh_dano() and not def.eh_super():
			lista.append(golpe_id)
			dano[golpe_id] = DanoEstimado.de_golpe(self, def)
	var rapido_hoje := golpe_rapido
	lista.sort_custom(
		func(a: String, b: String) -> bool:
			if absf(float(dano[a]) - float(dano[b])) > 0.0001:
				return float(dano[a]) > float(dano[b])
			if (a == rapido_hoje) != (b == rapido_hoje):
				return b == rapido_hoje
			return a < b
	)
	return lista


## Candidatos a super que causam dano (a lista de golpes_super_possiveis sem os
## de status), do maior para o menor dano efetivo.
func golpes_super_ofensivos() -> Array[String]:
	var lista: Array[String] = []
	for golpe_id: String in golpes_super_possiveis():
		if AttackRegistry.get_ataque(golpe_id).eh_dano():
			lista.append(golpe_id)
	return lista


## Menor nível acima do atual em que a espécie (ou uma pré-evolução) aprende um
## golpe de dano que não é o rápido equipado; 0 = nunca aprende.
func nivel_do_proximo_golpe_ofensivo() -> int:
	var melhor := 0
	var def := especie_def()
	var vistos: Array[String] = []
	while def != null and not vistos.has(def.especie_id):
		vistos.append(def.especie_id)
		for par: Array in def.golpes_por_nivel:
			var alvo := AttackRegistry.get_ataque(String(par[1]))
			var nv := int(par[0])
			if alvo == null or not alvo.eh_dano() or String(par[1]) == golpe_rapido:
				continue
			if nv > nivel and (melhor == 0 or nv < melhor):
				melhor = nv
		def = CreatureRegistry.get_creature(def.pre_evolucao) if def.pre_evolucao != "" else null
	return melhor


## Equipa um golpe do learnset no espaço da categoria dele. false = inválido.
func equipar_golpe(golpe_id: String) -> bool:
	var def := AttackRegistry.get_ataque(golpe_id)
	if def == null or not golpes_disponiveis().has(golpe_id):
		return false
	if def.eh_rapido():
		golpe_rapido = golpe_id
	else:
		golpe_super = golpe_id
	return true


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
	var ganho_amizade := 4 if bola_captura == "bola_luxo" else 2
	if item_segurado == "sino_calmante":
		ganho_amizade *= 2
	amizade = mini(AMIZADE_MAXIMA, amizade + ganho_amizade)
	_aprender_golpes_do_nivel(nivel)
	atualizar_golpes_equipados()


## Já cumpriu as 10 batalhas selvagens que liberam qualquer evolução.
func evolucao_liberada() -> bool:
	return batalhas_selvagens >= BATALHAS_NECESSARIAS


func batalhas_restantes() -> int:
	return maxi(0, BATALHAS_NECESSARIAS - batalhas_selvagens)


## Soma batalhas ao contador (batalha válida ou poção); devolve quantas entraram.
func somar_batalhas_selvagens(quantidade: int) -> int:
	var antes := batalhas_selvagens
	batalhas_selvagens = clampi(batalhas_selvagens + quantidade, 0, BATALHAS_NECESSARIAS)
	return batalhas_selvagens - antes


## Tem alguma evolução na espécie (qualquer método, destino existente).
func tem_evolucao() -> bool:
	for evolucao: Dictionary in especie_def().evolucoes:
		if CreatureRegistry.get_creature(String(evolucao.get("para", ""))) != null:
			return true
	return false


## Evolução que já dá para OFERECER ao jogador ("" = nenhuma): contador de
## 10 batalhas completo, nível/amizade cumprido, sem "Impedir evolução" nem
## Pedra Eterna. Nunca evolui sozinho: quem aceita é o jogador (ContadorEvolucao).
func evolucao_pendente() -> String:
	if bloquear_evolucao or item_segurado == "pedra_eterna":
		return ""
	return evolucao_por_nivel("noite" if GameState.eh_noite() else "dia")


## Evolução que o nível/amizade permite agora ("" = nenhuma).
func evolucao_por_nivel(periodo: String = "") -> String:
	if not evolucao_liberada():
		return ""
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
	if not evolucao_liberada():
		return ""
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
func evolucao_por_troca(item_da_troca: String = "") -> String:
	if not evolucao_liberada():
		return ""
	for evolucao: Dictionary in especie_def().evolucoes:
		if String(evolucao.get("metodo", "")) != "troca":
			continue
		var item_pedido := String(evolucao.get("valor", ""))
		if item_pedido in ["", "0"] or item_pedido == item_da_troca:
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
	atualizar_golpes_equipados()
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
	if batalhas_selvagens > 0:
		dados["batalhas_selvagens"] = batalhas_selvagens
	if bola_captura != "":
		dados["bola_captura"] = bola_captura
	if not historico.is_empty():
		dados["historico"] = historico.duplicate()
	dados["golpe_rapido"] = golpe_rapido
	dados["golpe_super"] = golpe_super
	if item_segurado != "":
		dados["item_segurado"] = item_segurado
	if natureza != "":
		dados["natureza"] = natureza
	if not treino.is_empty():
		dados["treino"] = treino.duplicate()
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
	instancia.bola_captura = String(dados.get("bola_captura", ""))
	## Saves de antes da regra das 10 batalhas começam do zero (ADR-060).
	instancia.batalhas_selvagens = clampi(
		int(dados.get("batalhas_selvagens", 0)), 0, BATALHAS_NECESSARIAS
	)
	instancia.caixa = clampi(int(dados.get("caixa", 0)), 0, MAX_CAIXAS - 1)
	var historico_salvo: Variant = dados.get("historico", [])
	if historico_salvo is Array:
		for evento: Variant in historico_salvo:
			instancia.registrar(String(evento))
	_carregar_extras_go(instancia, dados)
	instancia.golpes_novos.clear()
	instancia.golpes_esquecidos.clear()
	return instancia


## Campos da consolidação (08/nov/2026): treino, natureza, item segurado e os 2
## golpes GO. Save antigo (sem golpe_rapido/golpe_super) escolhe os melhores do
## learnset no nível; golpe salvo inválido também é trocado pelo melhor.
static func _carregar_extras_go(instancia: CreatureInstance, dados: Dictionary) -> void:
	var treino_salvo: Variant = dados.get("treino", {})
	if treino_salvo is Dictionary:
		for nome_stat: Variant in treino_salvo:
			instancia.somar_treino(String(nome_stat), int(treino_salvo[nome_stat]))
	var natureza_salva := String(dados.get("natureza", ""))
	instancia.natureza = natureza_salva if Naturezas.existe(natureza_salva) else ""
	var vida_salva := int(dados.get("vida_atual", instancia.vida_atual))
	instancia.vida_atual = clampi(vida_salva, 0, instancia.vida_maxima_efetiva())
	var item := String(dados.get("item_segurado", ""))
	instancia.item_segurado = item if ItemRegistry.get_item(item) != null else ""
	var tem_go := dados.has("golpe_rapido") or dados.has("golpe_super")
	instancia.golpe_rapido = String(dados.get("golpe_rapido", ""))
	instancia.golpe_super = String(dados.get("golpe_super", ""))
	instancia.atualizar_golpes_equipados(not tem_go)
