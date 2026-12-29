class_name Lendarios
extends RefCounted
## Desafios lendários (docs/15-LENDARIOS.md): cada lendário e mítico oficial
## aparece uma vez no jogo, num mundo (ginásio) de uma dificuldade. Vencer o
## líder desse mundo nessa dificuldade abre a batalha contra o lendário; vencer
## a batalha conquista o lendário (captura garantida). Conquistado, ele luta em
## no máximo LIMITE_USOS batalhas (conta quando entra em campo); esgotado, fica
## na coleção e na Pokédex, mas não entra mais em campo.
##
## Lógica pura: dados de data/campanha/lendarios.json e o registro por save
## (Campanha.lendarios: espécie conquistada -> ficha). Quem liga isto ao jogo é
## DesafioLendario.

const ARQUIVO: String = "res://data/campanha/lendarios.json"
const PREFIXO_ARENA: String = "lendario_"
const LIMITE_USOS: int = 3
const BONUS_NIVEL: int = 5
const NOME_DESAFIO: String = "Desafio Lendário"
const ORIGEM: String = "desafio_lendario"
const DISPONIVEL: String = "disponivel"
const ESGOTADO: String = "esgotado"

static var _dados: Dictionary = {}


static func dados() -> Dictionary:
	if _dados.is_empty():
		var lido: Variant = JSON.parse_string(FileAccess.get_file_as_string(ARQUIVO))
		if lido is Dictionary:
			_dados = lido
		else:
			push_error("Catálogo de lendários ausente ou inválido: %s" % ARQUIVO)
	return _dados


static func entradas() -> Array[Dictionary]:
	var lista: Array[Dictionary] = []
	for item: Variant in dados().get("entradas", []):
		lista.append(item as Dictionary)
	return lista


static func entrada(especie: String) -> Dictionary:
	for item: Dictionary in entradas():
		if String(item["especie"]) == especie:
			return item
	return {}


## Lendários do mundo `tipo` na dificuldade `dificuldade`, na ordem dos dados.
static func do_mundo(tipo: String, dificuldade: String) -> Array[Dictionary]:
	var lista: Array[Dictionary] = []
	for item: Dictionary in entradas():
		if String(item["mundo"]) == tipo and String(item["dificuldade"]) == dificuldade:
			lista.append(item)
	return lista


static func id_da_arena(especie: String) -> String:
	return PREFIXO_ARENA + especie


static func eh_arena(arena_id: String) -> bool:
	return arena_id.begins_with(PREFIXO_ARENA)


## Nível do lendário: o do Pokémon mais forte do líder do mundo (posição e
## dificuldade da campanha) mais BONUS_NIVEL.
static func nivel_do_desafio(campanha: Campanha, especie: String) -> int:
	var pos := maxi(0, campanha.posicao(String(entrada(especie).get("mundo", ""))))
	return clampi(
		Campanha.nivel_ace(pos, campanha.dificuldade) + BONUS_NIVEL,
		1,
		CreatureInstance.NIVEL_MAXIMO
	)


## "" = o desafio pode ser feito agora; senão, o motivo.
static func motivo_bloqueio(campanha: Campanha, especie: String) -> String:
	var item := entrada(especie)
	if item.is_empty():
		return "Lendário fora da campanha."
	var dificuldade := String(item["dificuldade"])
	if campanha.dificuldade != dificuldade:
		return (
			"Este lendário é conquistado na dificuldade %s."
			% Campanha.NOMES_DIFICULDADE.get(dificuldade, dificuldade)
		)
	if campanha.lendarios.has(especie):
		return "Já conquistado."
	var mundo := String(item["mundo"])
	if not campanha.ginasios_vencidos.has(mundo):
		return "Vença antes o líder do Ginásio %s." % TabelaTipos.nome(mundo)
	return ""


static func construir_arena(campanha: Campanha, arena_id: String) -> ArenaDef:
	var especie := arena_id.trim_prefix(PREFIXO_ARENA)
	if not eh_arena(arena_id) or entrada(especie).is_empty():
		return null
	var arena := ArenaDef.new()
	arena.arena_id = arena_id
	arena.guardiao_nome = NOME_DESAFIO
	arena.equipe.append({"especie_id": especie, "nivel": nivel_do_desafio(campanha, especie)})
	arena.da_insignia = false
	return arena


## Lendário ou mítico oficial (qualquer forma): só luta com ficha de conquista.
static func eh_restrito(especie_id: String) -> bool:
	var def := CreatureRegistry.get_creature(especie_id)
	return def != null and def.eh_lendario()


## Formas (Mega, Primal…) contam como a espécie-base.
static func _base(especie_id: String) -> String:
	var def := CreatureRegistry.get_creature(especie_id)
	if def == null or def.especie_base == "":
		return especie_id
	return def.especie_base


static func conquistar(registro: Dictionary, especie: String, campanha: Campanha) -> Dictionary:
	var item := entrada(especie)
	var ficha := {
		"especie": especie,
		"especie_atual": especie,
		"jogador": "aventura-%d" % campanha.semente,
		"dificuldade": String(item.get("dificuldade", campanha.dificuldade)),
		"mundo": String(item.get("mundo", "")),
		"origem": ORIGEM,
		"utilizacoes": 0,
		"restantes": LIMITE_USOS,
		"situacao": DISPONIVEL,
	}
	registro[especie] = ficha
	return ficha


## Fichas que valem para o Pokémon em campo (pela espécie atual, já evoluída).
static func fichas_de(registro: Dictionary, especie_id: String) -> Array[Dictionary]:
	var base := _base(especie_id)
	var lista: Array[Dictionary] = []
	for chave: Variant in registro:
		var ficha: Dictionary = registro[chave]
		if String(ficha["especie_atual"]) == base:
			lista.append(ficha)
	return lista


static func _ficha_com_usos(registro: Dictionary, especie_id: String) -> Dictionary:
	for ficha: Dictionary in fichas_de(registro, especie_id):
		if int(ficha["restantes"]) > 0:
			return ficha
	return {}


static func pode_entrar_em_campo(registro: Dictionary, especie_id: String) -> bool:
	if not eh_restrito(especie_id):
		return true
	return not _ficha_com_usos(registro, especie_id).is_empty()


static func motivo_fora_de_campo(registro: Dictionary, especie_id: String) -> String:
	var nome := CreatureRegistry.get_creature(especie_id).nome
	if fichas_de(registro, especie_id).is_empty():
		return "%s não tem registro de conquista e não pode entrar em campo." % nome
	return (
		"%s já lutou as %d batalhas de lendário: fica na coleção, mas não entra mais em campo."
		% [nome, LIMITE_USOS]
	)


## Conta uma batalha (entrou em campo). Devolve a ficha atualizada ({} se nada
## foi contado: não é lendário ou já estava esgotado).
static func registrar_uso(registro: Dictionary, especie_id: String) -> Dictionary:
	if not eh_restrito(especie_id):
		return {}
	var ficha := _ficha_com_usos(registro, especie_id)
	if ficha.is_empty():
		return {}
	_definir_usos(ficha, int(ficha["utilizacoes"]) + 1)
	return ficha


static func _definir_usos(ficha: Dictionary, usos: int) -> void:
	ficha["utilizacoes"] = clampi(usos, 0, LIMITE_USOS)
	ficha["restantes"] = LIMITE_USOS - int(ficha["utilizacoes"])
	ficha["situacao"] = ESGOTADO if int(ficha["restantes"]) == 0 else DISPONIVEL


## O lendário evoluiu: a ficha (e os usos) seguem com ele.
static func transferir_evolucao(registro: Dictionary, de: String, para: String) -> void:
	for ficha: Dictionary in fichas_de(registro, de):
		ficha["especie_atual"] = _base(para)
		return


## Registro lido do save: só espécies dos dados; usos limitados a 0..LIMITE_USOS
## e "restantes"/"situacao" sempre recalculados (editar o save não dá usos).
static func carregar_registro(valor: Variant) -> Dictionary:
	var registro: Dictionary = {}
	if not valor is Dictionary:
		return registro
	for chave: Variant in valor:
		var especie := String(chave)
		if entrada(especie).is_empty() or not valor[chave] is Dictionary:
			continue
		var salvo: Dictionary = valor[chave]
		var item := entrada(especie)
		var ficha := {
			"especie": especie,
			"especie_atual": String(salvo.get("especie_atual", especie)),
			"jogador": String(salvo.get("jogador", "")),
			"dificuldade": String(item["dificuldade"]),
			"mundo": String(item["mundo"]),
			"origem": String(salvo.get("origem", ORIGEM)),
		}
		_definir_usos(ficha, int(salvo.get("utilizacoes", LIMITE_USOS)))
		registro[especie] = ficha
	return registro


## Linha da Pokédex: onde se conquista e, se já conquistado, quantas batalhas restam.
static func texto_pokedex(campanha: Campanha, especie_id: String) -> String:
	var especie := _base(especie_id)
	var item := entrada(especie)
	if item.is_empty():
		return ""
	var dificuldade := String(item["dificuldade"])
	var texto := (
		"conquistável no mundo %s (dificuldade %s)"
		% [
			TabelaTipos.nome(String(item["mundo"])),
			Campanha.NOMES_DIFICULDADE.get(dificuldade, dificuldade)
		]
	)
	if campanha.lendarios.has(especie):
		texto += " · " + texto_usos(campanha.lendarios[especie])
	return texto


static func texto_usos(ficha: Dictionary) -> String:
	if String(ficha["situacao"]) == ESGOTADO:
		return "esgotado (%d/%d batalhas usadas)" % [LIMITE_USOS, LIMITE_USOS]
	return "%d/%d batalhas restantes" % [int(ficha["restantes"]), LIMITE_USOS]
