class_name MigracaoSave
extends RefCounted
## Passos da cadeia de migração do save (ADR-006). Puros: recebem o
## dicionário lido e devolvem uma cópia migrada; o original nunca é alterado.

const LISTAS_DE_POKEMON: Array[String] = ["equipe_cubelins", "deposito_cubelins"]
const LISTAS_DE_ESPECIES: Array[String] = ["especies_vistas", "especies_capturadas"]
const INVENTARIOS: Array[String] = ["hotbar", "mochila"]


## v1 (Cubelins, Cubos de Captura) -> v2 (Pokémon, Poké Bolas), ADR-040.
## Cada Cubelin vira o Pokémon correspondente no mesmo nível, com apelido.
## A vida antiga não tem equivalente na fórmula nova: quem estava de pé volta
## com a vida cheia, quem estava desmaiado continua desmaiado. A experiência
## parcial do nível é zerada (a curva mudou); golpes vêm do nível atual.
static func v1_para_v2(dados: Dictionary) -> Dictionary:
	var novo := dados.duplicate(true)
	for chave: String in LISTAS_DE_POKEMON:
		if novo.get(chave) is Array:
			var lista: Array = []
			for item: Variant in novo[chave]:
				if item is Dictionary:
					lista.append(_pokemon_v2(item))
			novo[chave] = lista
	for chave: String in LISTAS_DE_ESPECIES:
		if novo.get(chave) is Array:
			var ids: Array = []
			for id: Variant in novo[chave]:
				var mapeado := MigracaoCubelin.especie(String(id))
				if not ids.has(mapeado):
					ids.append(mapeado)
			novo[chave] = ids
	for chave: String in INVENTARIOS:
		if novo.get(chave) is Array:
			novo[chave] = _inventario_v2(novo[chave])
	if novo.get("baus") is Dictionary:
		var baus: Dictionary = novo["baus"]
		for posicao: Variant in baus:
			if baus[posicao] is Array:
				baus[posicao] = _inventario_v2(baus[posicao])
	novo["schema_version"] = 2
	return novo


static func _pokemon_v2(antigo: Dictionary) -> Dictionary:
	var novo: Dictionary = {
		"especie_id": MigracaoCubelin.especie(String(antigo.get("especie_id", ""))),
		"nivel": antigo.get("nivel", 1),
		"xp": 0,
	}
	if float(antigo.get("vida_atual", 1)) <= 0.0:
		novo["vida_atual"] = 0
	if antigo.has("apelido"):
		novo["apelido"] = antigo["apelido"]
	return novo


static func _inventario_v2(slots: Array) -> Array:
	var resultado: Array = []
	for slot: Variant in slots:
		if slot is Dictionary and (slot as Dictionary).has("item_id"):
			var copia: Dictionary = (slot as Dictionary).duplicate()
			copia["item_id"] = MigracaoCubelin.item(String(copia["item_id"]))
			resultado.append(copia)
		else:
			resultado.append(slot)
	return resultado
