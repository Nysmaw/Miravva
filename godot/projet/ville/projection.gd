extends RefCounted

# Emprises XZ en mètres, communes à la fabrication et aux shaders.
const ILES := {
	"sud": Rect2(-11, 23, 38, 35),
	"marche": Rect2(16, 5, 50, 42),
	"place": Rect2(-28, -24, 50, 54),
	"phare": Rect2(-24, -60, 32, 36),
	"academie": Rect2(14, -52, 60, 60)
}

static func pente(soleil: DirectionalLight3D) -> Vector2:
	var axe := soleil.global_basis.z
	assert(axe.y > 0.001)
	return Vector2(axe.x, axe.z) / axe.y
