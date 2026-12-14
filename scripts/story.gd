extends RefCounted
## Naskah cerita. Tambah atau ubah adegan di sini.
## Panjang video = jumlah semua "duration" (dalam detik).
##
## Karakter berjalan lurus ke arah +Z (di sepanjang jalan setapak), mulai dari START_Z.
## Semua posisi kamera RELATIF terhadap posisi karakter, jadi kamera ikut bergerak.
##
## Jenis adegan:
##   "orbit": kamera mengitari karakter (angle dalam derajat, radius, height, look)
##   "dolly": kamera bergerak lurus dari "from" ke "to" (look_from -> look_to)
## Opsional per adegan:
##   "walk": kecepatan jalan karakter (m/s), 0 = berhenti
##   "wave": true = karakter melambai

const START_Z := -8.0


static func scenes() -> Array[Dictionary]:
	var list: Array[Dictionary] = []

	# Karakter berjalan; kamera mengitari dari belakang ke depan.
	list.append({
		"title": "Pembukaan",
		"duration": 5.0,
		"type": "orbit",
		"angle_from": 235.0,
		"angle_to": 110.0,
		"radius": 6.0,
		"height": 2.2,
		"look": Vector3(0.0, 1.1, 0.0),
		"walk": 1.4,
	})

	# Kamera mengikuti dari belakang saat karakter terus berjalan.
	list.append({
		"title": "Mengikuti",
		"duration": 5.0,
		"type": "dolly",
		"from": Vector3(1.6, 1.5, -4.0),
		"to": Vector3(0.8, 1.4, -2.6),
		"look_from": Vector3(0.0, 1.2, 0.5),
		"look_to": Vector3(0.0, 1.3, 1.0),
		"walk": 1.4,
	})

	# Karakter berhenti dan melambai ke arah kamera.
	list.append({
		"title": "Menyapa",
		"duration": 5.0,
		"type": "dolly",
		"from": Vector3(0.0, 1.1, 4.2),
		"to": Vector3(0.5, 1.5, 2.6),
		"look_from": Vector3(0.0, 1.3, 0.0),
		"look_to": Vector3(0.0, 1.5, 0.0),
		"walk": 0.0,
		"wave": true,
	})

	return list
