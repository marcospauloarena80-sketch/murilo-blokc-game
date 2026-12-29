class_name Campanha
extends RefCounted
## Progressão da Aventura (D2, D3, D6, D11, D12): dificuldade, sequência dos 18
## ginásios (Normal sempre primeiro, os outros 17 sorteados uma vez por
## semente e salvos — nunca ressorteados), níveis por posição e dificuldade,
## desbloqueio em ordem e registro de recompensas únicas.

const FACIL: String = "facil"
const MEDIA: String = "media"
const DIFICIL: String = "dificil"
const DIFICULDADES: Array[String] = [FACIL, MEDIA, DIFICIL]
const NOMES_DIFICULDADE: Dictionary = {FACIL: "Fácil", MEDIA: "Média", DIFICIL: "Difícil"}
## Nível do Pokémon mais forte do 1º e do último líder, por dificuldade (D3).
const NIVEL_ACE_INICIAL: Dictionary = {FACIL: 16, MEDIA: 25, DIFICIL: 38}
const NIVEL_ACE_FINAL: Dictionary = {FACIL: 70, MEDIA: 85, DIFICIL: 100}
## Equipe do André (Fase 1, aprovada), do 1º ao 6º membro.
const NIVEIS_ANDRE: Dictionary = {
	FACIL: [5, 7, 10, 12, 14, 16],
	MEDIA: [10, 12, 16, 19, 22, 25],
	DIFICIL: [15, 18, 23, 28, 33, 38],
}
## Intermediários do Normal: níveis aprovados valem para o Fácil; as outras
## dificuldades somam este bônus (adaptação documentada no ADR-041).
const BONUS_NIVEL_INTERMEDIARIO: Dictionary = {FACIL: 0, MEDIA: 4, DIFICIL: 9}
const MOEDAS_LIDER_INICIAL: Dictionary = {FACIL: 500, MEDIA: 1000, DIFICIL: 2000}
## Prêmio especial único do 1º líder (Fase 1): troféu guardado na campanha.
const TROFEU_ANDRE: Dictionary = {
	FACIL: "Amuleto do Treinador",
	MEDIA: "Medalhão da Maestria",
	DIFICIL: "Cristal do Mestre",
}
## Bônus de experiência de cada troféu (Fase 1 §18: "pequeno bônus"); vale o maior.
const BONUS_XP_TROFEU: Dictionary = {
	"Amuleto do Treinador": 1.1,
	"Medalhão da Maestria": 1.15,
	"Cristal do Mestre": 1.2,
}
const FRACAO_REVANCHE: float = 0.1
const POSICAO_ITENS_DOBRADOS: int = 12
const PREFIXO_GINASIO: String = "ginasio_"
const PREFIXO_INTERMEDIARIO: String = "intermediario_"
const PERFIL_IA: Dictionary = {
	FACIL: IaBatalha.FACIL, MEDIA: IaBatalha.MEDIA, DIFICIL: IaBatalha.DIFICIL
}

var dificuldade: String = FACIL
var semente: int = 0
var sequencia: Array[String] = []
var ginasios_vencidos: Array[String] = []
var intermediarios_vencidos: Array[String] = []
## Ids das recompensas únicas já entregues (nunca entregues duas vezes).
var recompensas_recebidas: Array[String] = []
var trofeus: Array[String] = []
## Quantidade comprada de cada produto com limite na loja (ADR-043).
var compras: Dictionary = {}
## Lendários conquistados neste save (Lendarios): espécie -> ficha de usos.
var lendarios: Dictionary = {}
## Doces por linha evolutiva e registro (Doces): {"saldo": {linha: n}, "registro": []}.
var doces: Dictionary = {}


func iniciar(nova_dificuldade: String, nova_semente: int) -> void:
	dificuldade = nova_dificuldade if DIFICULDADES.has(nova_dificuldade) else FACIL
	semente = nova_semente
	sequencia = gerar_sequencia(nova_semente)
	ginasios_vencidos.clear()
	intermediarios_vencidos.clear()
	recompensas_recebidas.clear()
	trofeus.clear()
	compras.clear()
	lendarios.clear()


func ativa() -> bool:
	return not sequencia.is_empty()


## Normal primeiro; os demais em 3 faixas de força crescente, embaralhados
## dentro da faixa pela semente. Depois, evita dois ginásios seguidos cujos
## tipos têm uma fraqueza em comum, para o jogador variar a equipe.
static func gerar_sequencia(nova_semente: int) -> Array[String]:
	var rng := RandomNumberGenerator.new()
	rng.seed = nova_semente
	## Jornada linear (ADR-060): o 2º ginásio é o Pedra, o outro prédio
	## construído, atrás do Muro das Colinas (Zonas); o resto é sorteado.
	var segundo := String(Zonas.dados().get("segundo_ginasio", ""))
	var outros: Array[String] = []
	for tipo: String in CatalogoGinasios.tipos():
		if tipo != CatalogoGinasios.PRIMEIRO and tipo != segundo:
			outros.append(tipo)
	outros.sort_custom(
		func(a: String, b: String) -> bool:
			return CatalogoGinasios.forca(a) < CatalogoGinasios.forca(b)
	)
	var resultado: Array[String] = [CatalogoGinasios.PRIMEIRO]
	if CatalogoGinasios.tipos().has(segundo):
		resultado.append(segundo)
	var faixas: Array = [outros.slice(0, 5), outros.slice(5, 11), outros.slice(11)]
	for faixa: Array in faixas:
		var embaralhada: Array[String] = []
		embaralhada.assign(faixa)
		for i in range(embaralhada.size() - 1, 0, -1):
			var j := rng.randi_range(0, i)
			var troca := embaralhada[i]
			embaralhada[i] = embaralhada[j]
			embaralhada[j] = troca
		_separar_fraquezas_comuns(embaralhada)
		resultado.append_array(embaralhada)
	return resultado


static func _separar_fraquezas_comuns(faixa: Array[String]) -> void:
	for i in range(1, faixa.size()):
		if not _fraqueza_comum(faixa[i - 1], faixa[i]):
			continue
		for j in range(i + 1, faixa.size()):
			if not _fraqueza_comum(faixa[i - 1], faixa[j]):
				var troca := faixa[i]
				faixa[i] = faixa[j]
				faixa[j] = troca
				break


static func _fraqueza_comum(tipo_a: String, tipo_b: String) -> bool:
	for atacante: String in TabelaTipos.TIPOS:
		if (
			TabelaTipos.contra(atacante, tipo_a) > 1.0
			and TabelaTipos.contra(atacante, tipo_b) > 1.0
		):
			return true
	return false


func posicao(tipo: String) -> int:
	return sequencia.find(tipo)


static func nivel_ace(pos: int, dif: String) -> int:
	var inicio := float(NIVEL_ACE_INICIAL.get(dif, 16))
	var fim := float(NIVEL_ACE_FINAL.get(dif, 70))
	return roundi(inicio + (fim - inicio) * clampf(pos / 17.0, 0.0, 1.0))


## Níveis dos 6 membros do líder na posição `pos`.
static func niveis_equipe(pos: int, dif: String) -> Array[int]:
	var niveis: Array[int] = []
	if pos == 0:
		niveis.assign(NIVEIS_ANDRE.get(dif, NIVEIS_ANDRE[FACIL]))
		return niveis
	var ace := nivel_ace(pos, dif)
	var passo := maxi(1, roundi(ace * 0.04))
	for i in range(6):
		niveis.append(clampi(ace - (5 - i) * passo, 1, CreatureInstance.NIVEL_MAXIMO))
	return niveis


func intermediarios_pendentes(tipo: String) -> Array[String]:
	var pendentes: Array[String] = []
	for treinador: Dictionary in CatalogoGinasios.intermediarios(tipo):
		var id := String(treinador["id"])
		if not intermediarios_vencidos.has(id):
			pendentes.append(id)
	return pendentes


## "" = pode desafiar o líder; senão, o motivo do bloqueio.
func motivo_bloqueio(tipo: String) -> String:
	var pos := posicao(tipo)
	if pos < 0:
		return "Ginásio fora da campanha."
	if _anterior_pendente(tipo, pos):
		return "Vença antes o ginásio %s." % TabelaTipos.nome(sequencia[pos - 1])
	var nomes: Array[String] = []
	for treinador: Dictionary in CatalogoGinasios.intermediarios(tipo):
		if not intermediarios_vencidos.has(String(treinador["id"])):
			nomes.append(String(treinador.get("nome", treinador["id"])))
	if nomes.size() == 1:
		return "Vença antes os treinadores do ginásio. Falta: %s." % nomes[0]
	if nomes.size() > 1:
		return (
			"Vença antes os treinadores do ginásio. Faltam: %s e %s."
			% [", ".join(nomes.slice(0, -1)), nomes[-1]]
		)
	return ""


## O ginásio anterior da ordem ainda não foi vencido. O kit do mundo de teste
## (MundoTeste.libera_ordem, só em depuração) libera o tipo testado.
func _anterior_pendente(tipo: String, pos: int) -> bool:
	if pos <= 0 or ginasios_vencidos.has(sequencia[pos - 1]):
		return false
	return not MundoTeste.libera_ordem(tipo)


func disponivel(tipo: String) -> bool:
	return motivo_bloqueio(tipo) == ""


## Intermediários do ginásio são enfrentados em ordem.
func intermediario_disponivel(id: String) -> bool:
	return motivo_intermediario(id) == ""


## "" = pode desafiar o treinador; senão, o motivo do bloqueio.
func motivo_intermediario(id: String) -> String:
	var tipo := CatalogoGinasios.tipo_do_intermediario(id)
	if tipo == "":
		return "Treinador fora da campanha."
	var pos := posicao(tipo)
	if pos < 0:
		return "Ginásio fora da campanha."
	if _anterior_pendente(tipo, pos):
		return "Vença antes o ginásio %s." % TabelaTipos.nome(sequencia[pos - 1])
	var ids: Array[String] = []
	for treinador: Dictionary in CatalogoGinasios.intermediarios(tipo):
		ids.append(String(treinador["id"]))
	var i := ids.find(id)
	if i > 0 and not intermediarios_vencidos.has(ids[i - 1]):
		return "Vença antes o treinador anterior deste ginásio."
	return ""


static func eh_arena_de_campanha(arena_id: String) -> bool:
	return arena_id.begins_with(PREFIXO_GINASIO) or arena_id.begins_with(PREFIXO_INTERMEDIARIO)


func construir_arena(arena_id: String) -> ArenaDef:
	if arena_id.begins_with(PREFIXO_GINASIO):
		return _arena_do_lider(arena_id.trim_prefix(PREFIXO_GINASIO))
	if arena_id.begins_with(PREFIXO_INTERMEDIARIO):
		return _arena_do_intermediario(arena_id.trim_prefix(PREFIXO_INTERMEDIARIO))
	return null


func _arena_do_lider(tipo: String) -> ArenaDef:
	var pos := posicao(tipo)
	if pos < 0:
		return null
	var arena := ArenaDef.new()
	arena.arena_id = PREFIXO_GINASIO + tipo
	arena.guardiao_nome = CatalogoGinasios.nome_do_lider(tipo)
	var niveis := niveis_equipe(pos, dificuldade)
	var membros := CatalogoGinasios.equipe(tipo)
	for i in range(membros.size()):
		arena.equipe.append({"especie_id": membros[i], "nivel": niveis[mini(i, 5)]})
	arena.da_insignia = true
	return arena


func _arena_do_intermediario(id: String) -> ArenaDef:
	var treinador := CatalogoGinasios.intermediario(id)
	if treinador.is_empty():
		return null
	var arena := ArenaDef.new()
	arena.arena_id = PREFIXO_INTERMEDIARIO + id
	arena.guardiao_nome = String(treinador["nome"])
	## Níveis aprovados (Normal) somam o bônus da dificuldade; "nivel_relativo"
	## (ginásios de posição sorteada) conta a partir do membro mais fraco do
	## líder, que já segue a posição e a dificuldade (ADR-044).
	var base := int(BONUS_NIVEL_INTERMEDIARIO.get(dificuldade, 0))
	if bool(treinador.get("nivel_relativo", false)):
		var tipo := CatalogoGinasios.tipo_do_intermediario(id)
		base = niveis_equipe(maxi(0, posicao(tipo)), dificuldade).min()
	for par: Variant in treinador["equipe"]:
		var membro: Array = par
		arena.equipe.append(
			{"especie_id": String(membro[0]), "nivel": clampi(int(membro[1]) + base, 1, 100)}
		)
	arena.da_insignia = false
	return arena


func bonus_xp() -> float:
	var bonus := 1.0
	for trofeu: String in trofeus:
		bonus = maxf(bonus, float(BONUS_XP_TROFEU.get(trofeu, 1.0)))
	return bonus


func perfil_ia() -> String:
	return String(PERFIL_IA.get(dificuldade, IaBatalha.MEDIA))


## Registra a vitória e devolve o prêmio: {"moedas": int, "itens": {id: qtd},
## "trofeu": String, "unica": bool}. A recompensa completa sai uma vez só;
## revanches pagam uma fração das moedas (e só se `revanche_paga`).
func registrar_vitoria(arena_id: String, revanche_paga: bool) -> Dictionary:
	var premio: Dictionary = {"moedas": 0, "itens": {}, "trofeu": "", "unica": false}
	var cheio := _premio_completo(arena_id)
	if arena_id.begins_with(PREFIXO_GINASIO):
		var tipo := arena_id.trim_prefix(PREFIXO_GINASIO)
		if not ginasios_vencidos.has(tipo):
			ginasios_vencidos.append(tipo)
	elif arena_id.begins_with(PREFIXO_INTERMEDIARIO):
		var id := arena_id.trim_prefix(PREFIXO_INTERMEDIARIO)
		if not intermediarios_vencidos.has(id):
			intermediarios_vencidos.append(id)
	if not recompensas_recebidas.has(arena_id):
		recompensas_recebidas.append(arena_id)
		premio = cheio
		premio["unica"] = true
		if String(cheio["trofeu"]) != "" and not trofeus.has(cheio["trofeu"]):
			trofeus.append(String(cheio["trofeu"]))
	elif revanche_paga:
		premio["moedas"] = int(int(cheio["moedas"]) * FRACAO_REVANCHE)
	return premio


func _premio_completo(arena_id: String) -> Dictionary:
	var premio: Dictionary = {"moedas": 0, "itens": {}, "trofeu": "", "unica": false}
	if arena_id.begins_with(PREFIXO_GINASIO):
		var tipo := arena_id.trim_prefix(PREFIXO_GINASIO)
		var pos := maxi(0, posicao(tipo))
		var base := int(MOEDAS_LIDER_INICIAL.get(dificuldade, 500))
		premio["moedas"] = roundi(base * (1.0 + 0.25 * pos))
		if tipo == CatalogoGinasios.PRIMEIRO:
			premio["trofeu"] = String(TROFEU_ANDRE.get(dificuldade, ""))
		## Mega Poção de Evolução do líder (D8): dobra da posição 12 em diante.
		var quantidade := 2 if pos >= POSICAO_ITENS_DOBRADOS else 1
		for item_id: String in CatalogoGinasios.itens_do_lider(tipo):
			premio["itens"][item_id] = int(premio["itens"].get(item_id, 0)) + quantidade
	elif arena_id.begins_with(PREFIXO_INTERMEDIARIO):
		var treinador := CatalogoGinasios.intermediario(arena_id.trim_prefix(PREFIXO_INTERMEDIARIO))
		premio["moedas"] = int(treinador.get("moedas", 0))
		## JSON lê números como float; quantidade de item é inteira.
		var itens: Dictionary = treinador.get("itens", {})
		for item_id: String in itens:
			premio["itens"][item_id] = int(itens[item_id])
	return premio


func concluida() -> bool:
	return ativa() and ginasios_vencidos.size() >= sequencia.size()


func serializar() -> Dictionary:
	return {
		"dificuldade": dificuldade,
		"semente": semente,
		"sequencia": sequencia.duplicate(),
		"ginasios_vencidos": ginasios_vencidos.duplicate(),
		"intermediarios_vencidos": intermediarios_vencidos.duplicate(),
		"recompensas_recebidas": recompensas_recebidas.duplicate(),
		"trofeus": trofeus.duplicate(),
		"compras": compras.duplicate(),
		"lendarios": lendarios.duplicate(true),
		"doces": doces.duplicate(true),
	}


## Save de antes das 18 zonas físicas (ADR-061): a campanha tinha semente
## própria, e a ordem das zonas no mapa sai da semente do mundo. Se os ginásios
## já vencidos são exatamente os primeiros da ordem do mundo, troca para ela
## (nada vencido se perde); senão mantém a sequência salva. Devolve se trocou.
func alinhar_ao_mundo(semente_mundo: int) -> bool:
	if semente == semente_mundo or sequencia.is_empty():
		return false
	var nova := gerar_sequencia(semente_mundo)
	for tipo: String in ginasios_vencidos:
		if nova.find(tipo) < 0 or nova.find(tipo) >= ginasios_vencidos.size():
			return false
	semente = semente_mundo
	sequencia = nova
	return true


## A sequência salva é sempre a usada (D11): só é gerada de novo se o save
## não tiver uma válida (os mesmos 18 tipos, Normal primeiro).
static func carregar_serializado(dados: Dictionary) -> Campanha:
	var campanha := Campanha.new()
	var dif := String(dados.get("dificuldade", FACIL))
	campanha.dificuldade = dif if DIFICULDADES.has(dif) else FACIL
	campanha.semente = int(dados.get("semente", 0))
	campanha.sequencia = _strings(dados.get("sequencia", []))
	if not _sequencia_valida(campanha.sequencia):
		campanha.sequencia = gerar_sequencia(campanha.semente)
	campanha.ginasios_vencidos = _strings(dados.get("ginasios_vencidos", []))
	campanha.intermediarios_vencidos = _strings(dados.get("intermediarios_vencidos", []))
	campanha.recompensas_recebidas = _strings(dados.get("recompensas_recebidas", []))
	campanha.trofeus = _strings(dados.get("trofeus", []))
	var compras_salvas: Variant = dados.get("compras", {})
	if compras_salvas is Dictionary:
		for item_id: Variant in compras_salvas:
			campanha.compras[String(item_id)] = maxi(0, int(compras_salvas[item_id]))
	## Save antigo sem a chave: nenhum lendário conquistado.
	campanha.lendarios = Lendarios.carregar_registro(dados.get("lendarios", {}))
	campanha.doces = Doces.carregar(dados.get("doces", {}))  ## save antigo: sem doces
	return campanha


static func _sequencia_valida(lista: Array[String]) -> bool:
	if lista.is_empty() or lista[0] != CatalogoGinasios.PRIMEIRO:
		return false
	var esperados := CatalogoGinasios.tipos()
	if lista.size() != esperados.size():
		return false
	for tipo: String in esperados:
		if not lista.has(tipo):
			return false
	return true


static func _strings(valor: Variant) -> Array[String]:
	var lista: Array[String] = []
	if valor is Array:
		for item: Variant in valor:
			lista.append(String(item))
	return lista
