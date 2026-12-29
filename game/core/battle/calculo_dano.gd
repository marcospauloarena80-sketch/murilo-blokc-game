class_name CalculoDano
extends RefCounted
## Fórmula oficial de dano (geração V em diante), sem o arredondamento por etapa
## (ADR-040). Separada do BattleService (limite de linhas do gdlint) na
## consolidação de 08/nov/2026; BattleService.calcular_dano continua sendo a
## porta de entrada. Inclui os multiplicadores dos itens segurados.


static func calcular(
	atacante: CreatureInstance,
	alvo: CreatureInstance,
	golpe: AttackDef,
	mult_ataque: float,
	mult_defesa: float,
	clima_atual: String,
	critico: bool,
	aleatorio: float,
	mult_extra: float
) -> int:
	if not golpe.eh_dano():
		return 0
	var tipo_mult := BattleService.multiplicador_tipo(golpe, alvo)
	if tipo_mult == 0.0:
		return 0
	if golpe.efeito.contains("dano_nivel"):
		return atacante.nivel
	var fisico := golpe.categoria == "fisico"
	var com_item := golpe.ataque_id != ""  ## autoataque da confusão ignora itens
	var ataque := float(atacante.stat("atk" if fisico else "spa")) * mult_ataque
	var defesa := float(alvo.stat("def" if fisico else "spd")) * mult_defesa
	if com_item:
		ataque *= ItensSegurados.mult_stat_ataque(atacante, golpe)
		defesa *= ItensSegurados.mult_stat_defesa(alvo, golpe)
	var base := floorf(floorf(2.0 * atacante.nivel / 5.0 + 2.0) * golpe.poder * ataque / defesa)
	var dano := floorf(base / 50.0) + 2.0
	if ItensSegurados.ignora_clima(atacante) or ItensSegurados.ignora_clima(alvo):
		clima_atual = ""
	if clima_atual == "sol":
		dano *= 1.5 if golpe.tipo == "fire" else (0.5 if golpe.tipo == "water" else 1.0)
	elif clima_atual == "chuva":
		dano *= 1.5 if golpe.tipo == "water" else (0.5 if golpe.tipo == "fire" else 1.0)
	if critico:
		dano *= BattleService.CRITICO
	dano *= aleatorio
	if atacante.tipos().has(golpe.tipo):
		dano *= BattleService.STAB
	dano *= tipo_mult
	if fisico and atacante.status == "queimado":
		dano *= 0.5
	if com_item:
		dano *= ItensSegurados.mult_poder(atacante, golpe, tipo_mult) * mult_extra
	return maxi(1, int(floorf(dano)))
