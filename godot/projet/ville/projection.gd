extends RefCounted

# Emprises XZ en mètres, communes à la fabrication et aux shaders.
const ILES := {
	"place": Rect2(-28, -24, 50, 54),
	"phare": Rect2(-24, -60, 32, 36)
}

static func pente(soleil: DirectionalLight3D) -> Vector2:
	var axe := soleil.global_basis.z
	assert(axe.y > 0.001)
	return Vector2(axe.x, axe.z) / axe.y
