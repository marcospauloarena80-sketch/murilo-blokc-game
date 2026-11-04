class_name CraftService
extends RefCounted
## Verifica e executa receitas sobre um InventoryModel. Puro, testável.
## Ver docs/02-ARQUITETURA.md §4.5.
##
## As versões *_em aceitam um segundo inventário opcional (Ciclo 6): os
## ingredientes são somados nos dois, consumidos do principal primeiro e o
## resultado entra no principal (a sobra vai pro extra). O GameState usa
## mochila como principal e hotbar como extra.


func pode_craftar(
	inventario: InventoryModel,
	receita: RecipeDef,
	tem_bancada: bool,
	tem_fornalha: bool = false,
	receita_desbloqueada: bool = true
) -> bool:
	return pode_craftar_em(
		inventario, null, receita, tem_bancada, tem_fornalha, receita_desbloqueada
	)


func craftar(
	inventario: InventoryModel,
	receita: RecipeDef,
	tem_bancada: bool,
	tem_fornalha: bool = false,
	receita_desbloqueada: bool = true
) -> bool:
	return craftar_em(inventario, null, receita, tem_bancada, tem_fornalha, receita_desbloqueada)


func pode_craftar_em(
	principal: InventoryModel,
	extra: InventoryModel,
	receita: RecipeDef,
	tem_bancada: bool,
	tem_fornalha: bool = false,
	receita_desbloqueada: bool = true
) -> bool:
	if not receita_desbloqueada:
		return false
	if receita.exige_bancada and not tem_bancada:
		return false
	if receita.exige_fornalha and not tem_fornalha:
		return false
	for item_id: String in receita.ingredientes:
		var necessario: int = int(receita.ingredientes[item_id])
		if _contar_em(principal, extra, item_id) < necessario:
			return false
	return true


func craftar_em(
	principal: InventoryModel,
	extra: InventoryModel,
	receita: RecipeDef,
	tem_bancada: bool,
	tem_fornalha: bool = false,
	receita_desbloqueada: bool = true,
	resultado_no_extra: bool = false
) -> bool:
	## resultado_no_extra (auditoria QA-007): o resultado entra primeiro no
	## extra e a sobra no principal; o consumo não muda.
	if not pode_craftar_em(
		principal, extra, receita, tem_bancada, tem_fornalha, receita_desbloqueada
	):
		return false
	for item_id: String in receita.ingredientes:
		var necessario: int = int(receita.ingredientes[item_id])
		var do_principal: int = mini(necessario, principal.contar(item_id))
		if do_principal > 0:
			principal.remover(item_id, do_principal)
		if necessario > do_principal:
			extra.remover(item_id, necessario - do_principal)
	var destino: InventoryModel = principal
	var reserva: InventoryModel = extra
	if resultado_no_extra and extra != null:
		destino = extra
		reserva = principal
	var sobra: int = destino.adicionar(receita.resultado_id, receita.resultado_quantidade)
	if sobra > 0 and reserva != null:
		reserva.adicionar(receita.resultado_id, sobra)
	return true


## Auditoria QA-006: o que falta (bancada, fornalha, ingredientes) em texto
## curto para a tela; "" quando nada falta. Gates de missão/insígnia ficam no
## GameState (ver InventoryScreen.motivo_bloqueio).
static func motivo_em(
	principal: InventoryModel,
	extra: InventoryModel,
	receita: RecipeDef,
	tem_bancada: bool,
	tem_fornalha: bool = false
) -> String:
	var partes: PackedStringArray = []
	var estacoes: PackedStringArray = []
	if receita.exige_bancada and not tem_bancada:
		estacoes.append("bancada")
	if receita.exige_fornalha and not tem_fornalha:
		estacoes.append("fornalha")
	if not estacoes.is_empty():
		partes.append("Precisa de %s na mochila" % " e ".join(estacoes))
	var faltas: PackedStringArray = []
	for item_id: String in receita.ingredientes:
		var falta: int = int(receita.ingredientes[item_id]) - _contar_em(principal, extra, item_id)
		if falta > 0:
			var def := ItemRegistry.get_item(item_id)
			faltas.append("%s ×%d" % [def.nome if def != null else item_id, falta])
	if not faltas.is_empty():
		partes.append("Falta: %s" % ", ".join(faltas))
	return " · ".join(partes)


static func _contar_em(principal: InventoryModel, extra: InventoryModel, item_id: String) -> int:
	var total: int = principal.contar(item_id)
	if extra != null:
		total += extra.contar(item_id)
	return total
