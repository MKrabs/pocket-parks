class_name ParkTheme
# Neutral park pack (docs/design/game.md → First start): what a new park starts in before it picks a direction.
# Plain park look, no theme flavour, no habitats.

static func catalog() -> Dictionary:
	var B := Buildings
	return {
		"park_gate": {"name": "Park Gate", "role": "entrance", "footprint": Vector2i(1, 1), "cost": 100,
			"parts": B.arch(Palette.STONE, Palette.MOSS)},
		"park_path": {"name": "Path", "role": "path", "footprint": Vector2i(1, 1), "cost": 5,
			"parts": [B.part(Vector2.ZERO, Vector2(0.46, 0.46), 3, Palette.SAND)]},
		"park_tree": {"name": "Tree", "role": "decor", "appeal": 2, "footprint": Vector2i(1, 1), "cost": 20,
			"specialty": "landscaper", "mode": "faster", "parts": B.tree(Vector2.ZERO)},
		"park_bench": {"name": "Bench", "role": "decor", "appeal": 3, "footprint": Vector2i(1, 1), "cost": 30,
			"specialty": "carpenter", "mode": "faster",
			"parts": [
				B.part(Vector2(0, -0.3), Vector2(0.06, 0.06), 6, Palette.STONE),  # legs
				B.part(Vector2(0, 0.3), Vector2(0.06, 0.06), 6, Palette.STONE),
				B.part(Vector2.ZERO, Vector2(0.14, 0.4), 3, Palette.WOOD, 6),  # seat
				B.part(Vector2(-0.14, 0), Vector2(0.04, 0.4), 8, Palette.WOOD, 9),  # backrest
			]},
		"park_pond": {"name": "Pond", "role": "attraction", "appeal": 5, "capacity": 6, "footprint": Vector2i(2, 2), "cost": 80,
			"specialty": "water", "mode": "faster",
			"parts": [
				B.part(Vector2.ZERO, Vector2(0.92, 0.92), 6, Palette.STONE),
				B.shaped("water", Vector2(0.72, 0.72), 0, Palette.WATER, 6),
			]},
		"park_cart": {"name": "Snack Cart", "role": "shop", "price": 5, "capacity": 2, "footprint": Vector2i(1, 1), "cost": 60,
			"specialty": "carpenter", "mode": "faster", "variants": ["park_cart", "park_kiosk", "park_cafe"],
			"parts": [
				B.part(Vector2(0.28, 0), Vector2(0.06, 0.28), 6, Palette.STONE),  # wheels
				B.part(Vector2(-0.28, 0), Vector2(0.06, 0.28), 6, Palette.STONE),
				B.part(Vector2.ZERO, Vector2(0.3, 0.34), 12, Palette.WOOD, 3),
				B.part(Vector2.ZERO, Vector2(0.03, 0.03), 8, Palette.STONE, 15),  # parasol pole
				B.part(Vector2.ZERO, Vector2(0.36, 0.36), 3, Palette.BUTTER, 23),
			]},
		"park_kiosk": {"name": "Kiosk", "role": "shop", "price": 8, "capacity": 4, "footprint": Vector2i(2, 1), "cost": 110,
			"specialty": "carpenter", "mode": "faster",
			"parts": [
				B.part(Vector2.ZERO, Vector2(0.8, 0.32), 16, Palette.WOOD),
				B.part(Vector2(0, 0.34), Vector2(0.6, 0.05), 3, Palette.STONE, 9),  # counter
				B.part(Vector2.ZERO, Vector2(0.9, 0.42), 5, Palette.MOSS, 16),  # roof
			]},
		"park_cafe": {"name": "Park Café", "role": "shop", "price": 12, "capacity": 7, "footprint": Vector2i(2, 2), "cost": 190,
			"specialty": "carpenter", "mode": "faster",
			"parts": [
				B.part(Vector2(0, -0.32), Vector2(0.82, 0.5), 15, Palette.CLOUD),
				B.part(Vector2(0.83, -0.32), Vector2(0.03, 0.34), 6, Palette.SKY, 5),  # windows
				B.part(Vector2(0, 0.19), Vector2(0.6, 0.03), 6, Palette.SKY, 5),
				B.part(Vector2(0, -0.32), Vector2(0.9, 0.58), 4, Palette.MOSS, 15),  # roof
				B.part(Vector2(-0.4, 0.5), Vector2(0.15, 0.15), 6, Palette.WOOD),  # terrace tables
				B.part(Vector2(-0.4, 0.5), Vector2(0.03, 0.03), 12, Palette.STONE, 6),
				B.part(Vector2(-0.4, 0.5), Vector2(0.27, 0.27), 3, Palette.BUTTER, 18),
				B.part(Vector2(0.4, 0.5), Vector2(0.15, 0.15), 6, Palette.WOOD),
				B.part(Vector2(0.4, 0.5), Vector2(0.03, 0.03), 12, Palette.STONE, 6),
				B.part(Vector2(0.4, 0.5), Vector2(0.27, 0.27), 3, Palette.BUTTER, 18),
			]},
		"park_shed": {"name": "Builder Shed", "role": "staff", "footprint": Vector2i(1, 1), "cost": 80,
			"specialty": "carpenter", "mode": "faster", "parts": B.shed(Palette.MOSS)},
	}
