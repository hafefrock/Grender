extends RefCounted
## Gerakan berjalan: kaki dan lengan mengayun, lutut menekuk ke belakang,
## badan sedikit memutar dan naik-turun.
## Sumbu skeleton model ini: depan = +X, atas = +Y, samping = Z.
##
## Setiap gerakan mengembalikan {"bones": {kunci_tulang: Quaternion}, "hips": Vector3}.
## ctx berisi: walk (0..1), wave (0..1), phase (radian langkah), time (detik).

const SIDE := Vector3(0.0, 0.0, 1.0)
const UP := Vector3(0.0, 1.0, 0.0)


static func pose(ctx: Dictionary) -> Dictionary:
	var w: float = ctx["walk"]
	var phase: float = ctx["phase"]
	var swing := sin(phase)
	# Lengan kanan berhenti mengayun saat sedang melambai.
	var right_arm_w: float = w * (1.0 - float(ctx["wave"]))

	return {
		"bones": {
			"lupleg": Quaternion(SIDE, 0.5 * w * swing),
			"rupleg": Quaternion(SIDE, -0.5 * w * swing),
			"lleg": Quaternion(SIDE, -w * (0.1 + 0.9 * maxf(0.0, cos(phase)))),
			"rleg": Quaternion(SIDE, -w * (0.1 + 0.9 * maxf(0.0, cos(phase + PI)))),
			"larm": Quaternion(SIDE, -0.4 * w * swing),
			"lfore": Quaternion(SIDE, 0.3 * w),
			"rarm": Quaternion(SIDE, 0.4 * right_arm_w * swing),
			"rfore": Quaternion(SIDE, 0.3 * right_arm_w),
			"spine": Quaternion(UP, 0.1 * w * swing),
		},
		"hips": Vector3(0.0, 0.012 * w * cos(2.0 * phase), 0.0),
	}
