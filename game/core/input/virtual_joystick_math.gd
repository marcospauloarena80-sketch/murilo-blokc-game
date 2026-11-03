class_name VirtualJoystickMath
extends RefCounted
## Matemática pura do joystick virtual de movimento (F12, ADR-025). Sem Node,
## testável direto — a Control só desenha e chama isso.


static func direcao_normalizada(offset: Vector2, raio_maximo: float) -> Vector2:
	if raio_maximo <= 0.0:
		return Vector2.ZERO
	var limitado := offset
	if limitado.length() > raio_maximo:
		limitado = limitado.normalized() * raio_maximo
	return limitado / raio_maximo


## Zona morta (ADR-051): até `zona_morta` (fração do raio) não anda; acima, a
## intensidade cresce de 0 a 1 até a borda, sem salto.
static func com_zona_morta(direcao: Vector2, zona_morta: float) -> Vector2:
	var forca := direcao.length()
	if forca <= zona_morta or zona_morta >= 1.0:
		return Vector2.ZERO
	return direcao / forca * ((forca - zona_morta) / (1.0 - zona_morta))


## D-pad: 8 setores de 45 graus, sempre com intensidade 1 (diagonal normalizada).
static func para_dpad(direcao: Vector2) -> Vector2:
	if direcao == Vector2.ZERO:
		return Vector2.ZERO
	var setor := roundi(direcao.angle() / (PI / 4.0))
	var saida := Vector2.from_angle(setor * PI / 4.0)
	return Vector2(snappedf(saida.x, 0.0001), snappedf(saida.y, 0.0001))


static func forcas_dos_eixos(direcao: Vector2) -> Dictionary:
	return {
		"mover_direita": max(0.0, direcao.x),
		"mover_esquerda": max(0.0, -direcao.x),
		"mover_tras": max(0.0, direcao.y),
		"mover_frente": max(0.0, -direcao.y),
	}
