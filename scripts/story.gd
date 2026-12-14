extends RefCounted
## Naskah cerita. Tambah atau ubah adegan di sini.
## Panjang video = jumlah semua "duration" (dalam detik).
##
## Jenis adegan:
##   "orbit": kamera mengitari satu titik
##   "dolly": kamera bergerak lurus dari "from" ke "to"
## Opsional: "char_rot" = [derajat_awal, derajat_akhir] untuk memutar karakter.


static func scenes() -> Array[Dictionary]:
	var list: Array[Dictionary] = []

	list.append({
		"title": "Pembukaan",
		"duration": 5.0,
		"type": "orbit",
		"angle_from": 0.0,
		"angle_to": 60.0,
		"radius": 14.0,
		"height": 5.0,
		"look": Vector3(0.0, 1.5, 0.0),
	})

	list.append({
		"title": "Mendekat",
		"duration": 5.0,
		"type": "dolly",
		"from": Vector3(6.0, 2.5, 6.0),
		"to": Vector3(2.2, 1.5, 2.2),
		"look_from": Vector3(0.0, 1.2, 0.0),
		"look_to": Vector3(0.0, 1.6, 0.0),
	})

	list.append({
		"title": "Penutup",
		"duration": 5.0,
		"type": "dolly",
		"from": Vector3(0.0, 0.8, 4.5),
		"to": Vector3(0.0, 2.5, 8.0),
		"look_from": Vector3(0.0, 1.4, 0.0),
		"look_to": Vector3(0.0, 1.8, 0.0),
		"char_rot": [0.0, 360.0],
	})

	return list
