class_name Visuals extends Object
## Utilitários visuais em tempo de execução: constrói as texturas minimalistas
## dos elementos do jogo (coração e moeda) a partir de formas geométricas.

const HEART_COLOR: Color = Color(0.85, 0.10, 0.16, 1.0)
const COIN_COLOR: Color = Color(0.98, 0.75, 0.20, 1.0)
const COIN_RING_COLOR: Color = Color(0.80, 0.55, 0.12, 1.0)
const TRIANGLE_COLOR: Color = Color(0.98, 0.75, 0.20, 1.0)


## Coração minimalista: duas "bumpas" superiores + ponta inferior.
static func build_heart_texture() -> Texture2D:
	var size: int = 16
	var img: Image = Image.create(size, size, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var top: float = 2.5
	var apex: float = 11.5
	var radius: float = 3.0
	for y in size:
		for x in size:
			var px: float = float(x) + 0.5 - 7.5
			var py: float = float(y) + 0.5 - 7.5
			var inside: bool = false
			var dl: float = _dist_sq(px, py, -2.5, 2.5)
			var dr: float = _dist_sq(px, py, 2.5, 2.5)
			if dl <= radius * radius or dr <= radius * radius:
				inside = true
			elif py >= top:
				var t: float = clampf((py - top) / (apex - top), 0.0, 1.0)
				var half_w: float = 2.5 * (1.0 - t)
				if px >= -half_w - 0.6 and px <= half_w + 0.6:
					inside = true
			if inside:
				img.set_pixel(x, y, HEART_COLOR)
	return ImageTexture.create_from_image(img)


## Moeda minimalista: disco dourado com anel mais escuro.
static func build_coin_texture() -> Texture2D:
	var size: int = 16
	var img: Image = Image.create(size, size, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in size:
		for x in size:
			var dx: float = float(x) + 0.5 - 7.5
			var dy: float = float(y) + 0.5 - 7.5
			var r: float = sqrt(dx * dx + dy * dy)
			var color: Color = Color(0, 0, 0, 0)
			if r <= 7.0:
				color = COIN_COLOR
			elif r <= 6.0:
				color = COIN_RING_COLOR
			img.set_pixel(x, y, color)
	return ImageTexture.create_from_image(img)


static func _dist_sq(px: float, py: float, cx: float, cy: float) -> float:
	var dx: float = px - cx
	var dy: float = py - cy
	return dx * dx + dy * dy


## Triângulo dourado (artefato mágico), minimalista.
static func build_triangle_texture() -> Texture2D:
	var size: int = 16
	var img: Image = Image.create(size, size, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var ax: float = 8.0
	var ay: float = 2.0
	var bx: float = 2.0
	var by: float = 13.0
	var cx: float = 14.0
	var cy: float = 13.0
	for y in size:
		for x in size:
			var px: float = float(x) + 0.5
			var py: float = float(y) + 0.5
			var cross1: float = (bx - ax) * (py - ay) - (by - ay) * (px - ax)
			var cross2: float = (cx - bx) * (py - by) - (cy - by) * (px - bx)
			var cross3: float = (ax - cx) * (py - cy) - (ay - cy) * (px - cx)
			if cross1 <= 0.0 and cross2 <= 0.0 and cross3 <= 0.0:
				img.set_pixel(x, y, TRIANGLE_COLOR)
	return ImageTexture.create_from_image(img)
