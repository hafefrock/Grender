extends RefCounted
## Gerakan melambai: lengan kanan terangkat, lengan bawah bergoyang.
## Sumbu skeleton model ini: depan = +X, atas = +Y, samping = Z.

const FORWARD := Vector3(1.0, 0.0, 0.0)


static func pose(ctx: Dictionary) -> Dictionary:
	var wv: float = ctx["wave"]
	var t: float = ctx["time"]

	return {
		"bones": {
			"rarm": Quaternion(FORWARD, -2.4 * wv),
			"rfore": Quaternion(FORWARD, wv * 0.7 * sin(t * 9.0)),
		},
	}
