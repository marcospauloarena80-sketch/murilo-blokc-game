class_name PlataformaMovel
extends AnimatableBody3D
## Plataforma móvel do Percurso de Desafios (ADR-054): balsa que vai e volta
## entre "de" e "ate" (centros do tampo, no mundo) num ciclo de "periodo"
## segundos, com aceleração suave nas pontas. Quem fica em cima é levado junto
## (AnimatableBody3D sincronizado com a física); no toque basta ficar parado.

const ESPESSURA: float = 0.5
const COR_TAMPO := Color(0.85, 0.16, 0.17)
const COR_BORDA := Color(0.95, 0.93, 0.88)

var de: Vector3 = Vector3.ZERO
var ate: Vector3 = Vector3.ZERO
var periodo: float = 8.0
var tamanho: Vector2 = Vector2(3, 3)
var _tempo: float = 0.0


## Posição do centro do tampo no instante t: ida e volta com cosseno (para
## devagar nas pontas, onde se sobe e desce).
static func posicao_em(a: Vector3, b: Vector3, ciclo: float, t: float) -> Vector3:
	var f := 0.5 - 0.5 * cos(TAU * t / maxf(ciclo, 0.1))
	return a.lerp(b, f)


func _ready() -> void:
	sync_to_physics = true
	var forma := BoxShape3D.new()
	forma.size = Vector3(tamanho.x, ESPESSURA, tamanho.y)
	var colisao := CollisionShape3D.new()
	colisao.shape = forma
	colisao.position.y = -ESPESSURA / 2.0
	add_child(colisao)
	add_child(_caixa(Vector3(tamanho.x, ESPESSURA, tamanho.y), COR_BORDA, -ESPESSURA / 2.0))
	add_child(_caixa(Vector3(tamanho.x - 0.4, 0.04, tamanho.y - 0.4), COR_TAMPO, 0.02))
	global_position = de


func _physics_process(delta: float) -> void:
	_tempo += delta
	global_position = posicao_em(de, ate, periodo, _tempo)


func _caixa(lados: Vector3, cor: Color, y: float) -> MeshInstance3D:
	var malha := BoxMesh.new()
	malha.size = lados
	var material := StandardMaterial3D.new()
	material.albedo_color = cor
	material.roughness = 0.8
	malha.material = material
	var no := MeshInstance3D.new()
	no.mesh = malha
	no.position.y = y
	return no
