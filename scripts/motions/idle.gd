extends RefCounted
## Gerakan diam: bernapas pelan dan menoleh ke kiri-kanan.
## Sumbu skeleton model ini: depan = +X, atas = +Y, samping = Z.

const SIDE := Vector3(0.0, 0.0, 1.0)
const UP := Vector3(0.0, 1.0, 0.0)


static func pose(ctx: Dictionary) -> Dictionary:
	var t: float = ctx["time"]
	var idle_w: float = 1.0 - float(ctx["walk"])  # menoleh hanya saat diam

	return {
		"bones": {
			"spine": Quaternion(SIDE, 0.02 * sin(t * 1.8)),
			"head": Quaternion(UP, 0.35 * idle_w * sin(t * 0.7)),
		},
	}
