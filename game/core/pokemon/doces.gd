class_name Doces
extends RefCounted
## Doces por linha evolutiva (Consolidação 2, Bloco E, decisão C3). Um saldo por
## linha (chave = espécie-base da cadeia de pré-evoluções), guardado em
## Campanha.doces. Ganha-se capturando e soltando do depósito; gasta-se para
## subir nível (funil do Doce Raro) ou somar batalhas ao contador de evolução
## (funil das poções). Doce nenhum evolui o Pokémon: quem aceita é o jogador.

const POR_CAPTURA: int = 3
const POR_BATALHA: int = 5  ## doces que valem +1 batalha selvagem no contador
const LIMITE: int = 999
const REGISTRO_MAX: int = 30
const ITEM_NIVEL: String = "doce_raro"  ## o funil de nível é o do Doce Raro
## Nível de destino até o qual vale cada custo de +1 nível; acima: CUSTO_ACIMA.
const FAIXAS_CUSTO: Array[Array] = [[10, 2], [20, 4], [30, 6]]
const CUSTO_ACIMA: int = 8


## Chamado uma vez pelo GameState ao iniciar: 3 doces por captura.
static func ligar() -> void:
	if not EventBus.creature_captured.is_connected(_ao_capturar):
		EventBus.creature_captured.connect(_ao_capturar)


static func _ao_capturar(especie_id: String) -> void:
	var def := CreatureRegistry.get_creature(especie_id)
	if def == null:
		return
	var ganho := adicionar(linha(especie_id), POR_CAPTURA)
	registrar("Captura de %s: +%s de %s" % [def.nome, quantidade(ganho), nome_da_linha(especie_id)])


## Espécie-base da cadeia evolutiva (formas contam como a espécie da raiz).
static func linha(especie_id: String) -> String:
	var def := CreatureRegistry.get_creature(especie_id)
	var vistos: Array[String] = []
	while def != null and def.pre_evolucao != "" and not vistos.has(def.especie_id):
		vistos.append(def.especie_id)
		var anterior := CreatureRegistry.get_creature(def.pre_evolucao)
		if anterior == null:
			break
		def = anterior
	if def == null:
		return especie_id
	return def.especie_base if def.especie_base != "" else def.especie_id


## "1 Doce" / "3 Doces" (PT-BR: singular com 1).
static func quantidade(n: int) -> String:
	return "%d %s" % [n, "Doce" if n == 1 else "Doces"]


static func nome_da_linha(especie_id: String) -> String:
	var def := CreatureRegistry.get_creature(linha(especie_id))
	return def.nome if def != null else linha(especie_id)


## --- Saldo --------------------------------------------------------------------


static func saldo(chave: String) -> int:
	return int(_saldos().get(chave, 0))


## Soma até o limite; devolve quantos entraram.
static func adicionar(chave: String, quantidade: int) -> int:
	if quantidade <= 0:
		return 0
	var antes := saldo(chave)
	var depois := mini(LIMITE, antes + quantidade)
	_saldos()[chave] = depois
	return depois - antes


static func gastar(chave: String, quantidade: int) -> bool:
	if quantidade <= 0 or saldo(chave) < quantidade:
		return false
	_saldos()[chave] = saldo(chave) - quantidade
	return true


## Registro curto dos últimos ganhos e gastos (o mais novo por último).
static func registro() -> Array[String]:
	return _lista()


static func registrar(texto: String) -> void:
	var lista: Array = _dados()["registro"]
	lista.append(texto)
	while lista.size() > REGISTRO_MAX:
		lista.remove_at(0)


## --- Usos ---------------------------------------------------------------------


## Doces que custa subir 1 nível a partir de `nivel` (conta o nível de destino).
static func custo_nivel(nivel: int) -> int:
	for faixa: Array in FAIXAS_CUSTO:
		if nivel + 1 <= int(faixa[0]):
			return int(faixa[1])
	return CUSTO_ACIMA


## Por que +1 nível não pode ser comprado agora ("" = pode). Nunca gasta.
static func motivo_recusa_nivel(instancia: CreatureInstance) -> String:
	if instancia.nivel >= CreatureInstance.NIVEL_MAXIMO:
		return "%s já está no nível máximo." % instancia.nome_exibido()
	if instancia.esta_desmaiado():
		return "%s está desmaiado: use um Reviver." % instancia.nome_exibido()
	var custo := custo_nivel(instancia.nivel)
	if saldo(linha(instancia.especie_id)) < custo:
		return (
			"Faltam doces: +1 nível custa %d e você tem %d."
			% [custo, saldo(linha(instancia.especie_id))]
		)
	return ""


## +1 nível pelo funil do Doce Raro (UsoItem.usar): mesma experiência, golpes e
## aviso de evolução. O doce só é gasto se o uso valeu. {"ok", "texto"}.
static func subir_nivel(instancia: CreatureInstance) -> Dictionary:
	var motivo := motivo_recusa_nivel(instancia)
	if motivo != "":
		return {"ok": false, "texto": motivo}
	var chave := linha(instancia.especie_id)
	var custo := custo_nivel(instancia.nivel)
	var resultado := UsoItem.usar(ItemRegistry.get_item(ITEM_NIVEL), instancia)
	if not bool(resultado["ok"]):
		return resultado
	gastar(chave, custo)
	registrar(
		"Nível de %s: -%d Doces de %s" % [instancia.nome_exibido(), custo, nome_da_linha(chave)]
	)
	instancia.registrar("Usou %d Doces de %s (+1 nível)" % [custo, nome_da_linha(chave)])
	ContadorEvolucao.oferecer(instancia)  ## oferece; quem aceita é o jogador
	return resultado


## Por que 5 doces não somam 1 batalha agora ("" = pode); mesmas recusas das
## poções de evolução (Evolucao.motivo_recusa_pocao). Nunca gasta.
static func motivo_recusa_contador(instancia: CreatureInstance) -> String:
	if not instancia.tem_evolucao():
		return "%s não evolui." % instancia.especie_def().nome
	if instancia.bloquear_evolucao:
		return "A evolução de %s está impedida." % instancia.nome_exibido()
	if instancia.evolucao_liberada():
		return (
			"%s já completou as %d batalhas."
			% [instancia.nome_exibido(), CreatureInstance.BATALHAS_NECESSARIAS]
		)
	var chave := linha(instancia.especie_id)
	if saldo(chave) < POR_BATALHA:
		return "Faltam doces: +1 batalha custa %d e você tem %d." % [POR_BATALHA, saldo(chave)]
	return ""


## +1 batalha selvagem no contador pelo mesmo caminho da poção
## (somar_batalhas_selvagens). Não evolui nem substitui nível, pedra ou troca:
## com o requisito natural cumprido só OFERECE a evolução. "" = usou.
static func somar_batalha(instancia: CreatureInstance) -> String:
	var motivo := motivo_recusa_contador(instancia)
	if motivo != "":
		return motivo
	var chave := linha(instancia.especie_id)
	gastar(chave, POR_BATALHA)
	instancia.somar_batalhas_selvagens(1)
	instancia.registrar(
		(
			"Usou %d Doces de %s (+1, %d/%d)"
			% [
				POR_BATALHA,
				nome_da_linha(chave),
				instancia.batalhas_selvagens,
				CreatureInstance.BATALHAS_NECESSARIAS
			]
		)
	)
	registrar(
		(
			"Contador de %s: -%d Doces de %s"
			% [instancia.nome_exibido(), POR_BATALHA, nome_da_linha(chave)]
		)
	)
	ContadorEvolucao.oferecer(instancia)  ## o jogador aceita ou adia
	EventBus.team_changed.emit()
	return ""


## --- Persistência (Campanha.doces) ---------------------------------------------


## Leitura tolerante: save sem a chave, tipos errados ou valores fora da faixa
## viram saldo zero / registro vazio, nunca erro.
static func carregar(valor: Variant) -> Dictionary:
	var resultado := {"saldo": {}, "registro": []}
	if not valor is Dictionary:
		return resultado
	var saldos: Variant = (valor as Dictionary).get("saldo", {})
	if saldos is Dictionary:
		for chave: Variant in saldos:
			var quantidade: Variant = saldos[chave]
			if quantidade is int or quantidade is float:
				var n := clampi(int(quantidade), 0, LIMITE)
				if n > 0:
					resultado["saldo"][String(chave)] = n
	var textos: Variant = (valor as Dictionary).get("registro", [])
	if textos is Array:
		for texto: Variant in textos:
			resultado["registro"].append(String(texto))
		while resultado["registro"].size() > REGISTRO_MAX:
			resultado["registro"].remove_at(0)
	return resultado


static func _dados() -> Dictionary:
	var campanha := GameState.campanha
	if not campanha.doces.has("saldo") or not campanha.doces.has("registro"):
		campanha.doces = carregar(campanha.doces)
	return campanha.doces


static func _saldos() -> Dictionary:
	return _dados()["saldo"]


static func _lista() -> Array[String]:
	## Array tipado só na saída; a campanha guarda Array simples (JSON).
	var fonte: Array = _dados()["registro"]
	var copia: Array[String] = []
	for texto: Variant in fonte:
		copia.append(String(texto))
	return copia
