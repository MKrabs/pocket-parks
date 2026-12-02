class_name ParkTree
extends RefCounted
# The park tree (docs/design/game.md → The park tree, 2026-11-30). Pure logic, saved with the park: chapters of nodes in
# a graph. A node needs its parents (any or all), quests, ✦ and money, and nodes in other chapters ("after"); claiming
# it spends those and pays its gets. ✦ (park points) come from level-ups and mission nodes. update() reads the map.

const MAX_THEMES := 2
const MAX_PINS := 3  # nodes followed under the park name
const CH1_BUILDS := ["park_gate", "park_path", "park_cart", "park_tree"]  # what ch. 1 asks for: a beginner's bar
# cap(key) before any node raises it.
const BASE := {"building_level": 1, "sheds": 1, "specialties": 0, "plots": 0, "variants": 0, "visit": 0}
const TITLES := {"start": "A fresh start", "park": "Your park"}  # theme chapters: Goals.DIRECTIONS[t][0]
# Quest kinds noted as they happen (note()), not read off the map. caught and got_away are the bools below.
const FACTS := ["mood_day", "strolls", "guests_day", "fines", "caught", "got_away", "sent", "visited", "hired", "book"]

# Chapter -> node id -> the node, short form: missing keys get their defaults in nodes(), kind is "do" when it has
# quests ("a node that has quests and a price is round"), else "buy". Quest kinds: see met() and FACTS; "goal" i =
# Goals.done(i) (needs the sim). Gets: points/money/xp n, build/animal ids, cap key n, chapter id, theme_pick.
const DATA := {
	"start": {
		"start_gate": {"quests": [{"text": "Repair the gate", "kind": "goal", "i": 0}],
			"gets": [{"type": "money", "n": 100}], "icon": "hammer", "badge": "gate"},
		"start_path": {"parents": ["start_gate"], "quests": [{"text": "Connect the gate to the path", "kind": "goal", "i": 1}],
			"gets": [{"type": "money", "n": 100}], "icon": "path", "badge": "coin"},
		"start_snack": {"parents": ["start_path"], "quests": [{"text": "Build a snack cart", "kind": "goal", "i": 2}],
			"gets": [{"type": "money", "n": 150}], "icon": "hammer", "badge": "coin"},
		"start_open": {"parents": ["start_snack"], "quests": [{"text": "Open the gate", "kind": "goal", "i": 3}],
			"gets": [{"type": "points", "n": 1}], "icon": "gate", "badge": "point"},
		"start_tree": {"parents": ["start_open"], "quests": [{"text": "Plant a tree beside a path", "kind": "goal", "i": 4}],
			"gets": [{"type": "build", "ids": ["fountain"]}], "icon": "tree", "badge": "fountain"},
		"start_book": {"parents": ["start_tree"], "quests": [{"text": "Open the park tree", "kind": "book"}],
			"gets": [{"type": "points", "n": 1}, {"type": "chapter", "id": "park"}, {"type": "cap", "key": "visit", "n": 1}],
			"icon": "ribbon", "badge": "point"},
	},
	"park": {
		# Builders
		"park_lv2": {"points": 1, "gets": [{"type": "cap", "key": "building_level", "n": 2}], "icon": "level_up", "badge": "building"},
		"park_shed2": {"parents": ["park_lv2"], "points": 1, "money": 300, "gets": [{"type": "cap", "key": "sheds", "n": 2}],
			"icon": "shed", "badge": "plus"},
		"park_spec": {"parents": ["park_shed2"], "points": 1, "gets": [{"type": "cap", "key": "specialties", "n": 1}],
			"icon": "specialty", "badge": ""},
		"park_lv3": {"parents": ["park_spec"], "points": 2, "gets": [{"type": "cap", "key": "building_level", "n": 3}],
			"icon": "level_up", "badge": "building"},
		"park_shed3": {"parents": ["park_lv3"], "points": 2, "money": 800, "gets": [{"type": "cap", "key": "sheds", "n": 3}],
			"icon": "shed", "badge": "plus"},
		"park_spec2": {"parents": ["park_shed3"], "points": 2, "gets": [{"type": "cap", "key": "specialties", "n": 2}],
			"icon": "specialty", "badge": "plus"},
		"park_shed4": {"parents": ["park_spec2"], "points": 2, "gets": [{"type": "cap", "key": "sheds", "n": 4}],
			"icon": "shed", "badge": "plus"},
		# Land (plots still cost money when placed)
		"park_plot1": {"points": 1, "gets": [{"type": "cap", "key": "plots", "n": 1}], "icon": "plot", "badge": "plus"},
		"park_plot2": {"parents": ["park_plot1"], "points": 1, "gets": [{"type": "cap", "key": "plots", "n": 2}], "icon": "plot", "badge": "plus"},
		"park_plot3": {"parents": ["park_plot2"], "points": 2, "gets": [{"type": "cap", "key": "plots", "n": 3}], "icon": "plot", "badge": "plus"},
		"park_plot4": {"parents": ["park_plot3"], "points": 2, "gets": [{"type": "cap", "key": "plots", "n": 4}], "icon": "plot", "badge": "plus"},
		"park_plot5": {"parents": ["park_plot4"], "points": 2, "gets": [{"type": "cap", "key": "plots", "n": 5}], "icon": "plot", "badge": "plus"},
		# Bigger stands
		"park_var1": {"points": 1, "gets": [{"type": "cap", "key": "variants", "n": 1}], "icon": "building", "badge": "up"},
		"park_var2": {"parents": ["park_var1", "park_lv3"], "all": true, "points": 2,
			"gets": [{"type": "cap", "key": "variants", "n": 2}], "icon": "building", "badge": "up"},
		# Guests (missions)
		"park_types": {"quests": [{"text": "6 different building types", "kind": "types", "n": 6, "roles": ["attraction", "shop", "decor"]}],
			"gets": [{"type": "points", "n": 1}], "icon": "hammer", "badge": "point"},
		"park_mood": {"parents": ["park_types"], "quests": [{"text": "A day with an average guest mood of 70", "kind": "mood_day", "n": 70}],
			"gets": [{"type": "points", "n": 1}], "icon": "heart", "badge": "point"},
		"park_strolls": {"parents": ["park_mood"], "quests": [{"text": "10 lovely strolls in a day", "kind": "strolls", "n": 10}],
			"gets": [{"type": "points", "n": 1}], "icon": "footprints", "badge": "point"},
		"park_guests": {"parents": ["park_strolls"], "quests": [{"text": "200 guests in a day", "kind": "guests_day", "n": 200}],
			"gets": [{"type": "points", "n": 1}], "icon": "heart", "badge": "point"},
		# Order (missions)
		"park_guard": {"quests": [{"text": "Hire a guard", "kind": "hired", "n": 1}],
			"gets": [{"type": "money", "n": 200}], "icon": "shield", "badge": "coin"},
		"park_catch": {"parents": ["park_guard"], "quests": [{"text": "Catch a bad actor", "kind": "caught"}],
			"gets": [{"type": "points", "n": 1}], "icon": "shield", "badge": "point"},
		"park_fines": {"parents": ["park_catch"], "quests": [{"text": "$500 in fines", "kind": "fines", "n": 500}],
			"gets": [{"type": "points", "n": 1}], "icon": "shield", "badge": "point"},
		# Neighbours (missions)
		"park_visit": {"quests": [{"text": "Visit a park", "kind": "visited", "n": 1}],
			"gets": [{"type": "money", "n": 100}], "icon": "footprints", "badge": "coin"},
		"park_send": {"parents": ["park_visit"], "quests": [{"text": "Send 5 guests", "kind": "sent", "n": 5}],
			"gets": [{"type": "points", "n": 1}], "icon": "footprints", "badge": "point"},
		"park_away": {"parents": ["park_send"], "quests": [{"text": "A thief you sent gets away", "kind": "got_away"}],
			"gets": [{"type": "points", "n": 1}], "icon": "footprints", "badge": "point"},
		# The old gate's five conditions
		"park_theme": {"parents": ["park_mood", "park_catch", "park_away"], "all": true, "points": 1,
			"quests": [{"text": "3 different buildings at level 2", "kind": "leveled", "n": 3, "lv": 2}],
			"gets": [{"type": "theme_pick"}], "icon": "ribbon", "badge": "plus"},
	},
	"zoo": {
		"zoo_gate": {"points": 1, "gets": [{"type": "build", "ids": ["zoo_gate", "path", "builder_shed"]}], "icon": "gate", "badge": ""},
		"zoo_habitat": {"parents": ["zoo_gate"], "points": 1,
			"gets": [{"type": "build", "ids": ["habitat"]}, {"type": "animal", "ids": ["capybara", "klipspringer"]}], "icon": "paw", "badge": "building"},
		"zoo_wall": {"parents": ["zoo_habitat"], "points": 2, "after": ["park_spec"],
			"gets": [{"type": "build", "ids": ["habitat_wall"]}, {"type": "animal", "ids": ["takin"]}], "icon": "paw", "badge": "building"},
		"zoo_glass": {"parents": ["zoo_habitat"], "points": 2,
			"gets": [{"type": "build", "ids": ["habitat_glass"]}, {"type": "animal", "ids": ["otter", "platypus"]}], "icon": "paw", "badge": "building"},
		"zoo_net": {"parents": ["zoo_habitat"], "points": 3,
			"gets": [{"type": "build", "ids": ["habitat_net"]}, {"type": "animal", "ids": ["puffin", "hornbill", "shoebill"]}], "icon": "paw", "badge": "building"},
		"zoo_garden": {"parents": ["zoo_gate"], "points": 1, "gets": [{"type": "build", "ids": ["tree", "fountain", "pond"]}], "icon": "tree", "badge": ""},
		"zoo_snacks": {"parents": ["zoo_gate"], "points": 1, "gets": [{"type": "build", "ids": ["snack_stand"]}], "icon": "building", "badge": ""},
		"zoo_diners": {"parents": ["zoo_snacks"], "points": 2, "gets": [{"type": "build", "ids": ["hotdog_stand", "burger_diner"]}], "icon": "building", "badge": "plus"},
		"zoo_panda": {"parents": ["zoo_wall", "zoo_garden"], "all": true, "points": 3, "money": 2000,
			"quests": [{"text": "A wall habitat at comfort 80", "kind": "comfort", "n": 80, "fence": "wall"}],
			"gets": [{"type": "animal", "ids": ["red_panda"]}], "icon": "paw", "badge": ""},
		# Missions: roots of the chapter (and their chains), so they're open (and free) the moment the theme is picked.
		"zoo_species": {"quests": [{"text": "3 animal species", "kind": "species", "n": 3}],
			"gets": [{"type": "points", "n": 1}], "icon": "paw", "badge": "point"},
		"zoo_species5": {"parents": ["zoo_species"], "quests": [{"text": "5 animal species", "kind": "species", "n": 5}],
			"gets": [{"type": "points", "n": 1}], "icon": "paw", "badge": "point"},
		"zoo_green": {"parents": ["zoo_species"], "quests": [{"text": "8 trees, fountains or ponds", "kind": "count", "n": 8,
			"ids": ["tree", "fountain", "pond"]}], "gets": [{"type": "points", "n": 1}], "icon": "tree", "badge": "point"},
		"zoo_comfort": {"quests": [{"text": "A habitat at comfort 80", "kind": "comfort", "n": 80}],
			"gets": [{"type": "points", "n": 1}], "icon": "heart", "badge": "point"},
		"zoo_habitats": {"parents": ["zoo_comfort"], "quests": [{"text": "4 habitats", "kind": "count", "n": 4, "ids": ZOO_HABITATS}],
			"gets": [{"type": "points", "n": 1}], "icon": "paw", "badge": "point"},
		"zoo_habitat_lv2": {"parents": ["zoo_habitats"], "quests": [{"text": "A habitat at level 2", "kind": "level", "lv": 2,
			"ids": ZOO_HABITATS}], "gets": [{"type": "points", "n": 1}], "icon": "level_up", "badge": "point"},
	},
	# The other themes follow the zoo's shape: gate (1) → first attraction (1) → a 2 ✦ node that needs specialties →
	# the signature (3 ✦ + $2,000 + an old tier-2 check, needs all of it and the decor node (1)) = 8 ✦ to the far end;
	# the old tier checklists became their 6 ✦ of missions.
	"festival": {
		"festival_arch": {"points": 1, "gets": [{"type": "build", "ids": ["fest_arch", "fest_boardwalk", "fest_shed"]}], "icon": "gate", "badge": ""},
		"festival_band": {"parents": ["festival_arch"], "points": 1, "gets": [{"type": "build", "ids": ["fest_band"]}], "icon": "building", "badge": ""},
		"festival_lawn": {"parents": ["festival_band"], "points": 2, "after": ["park_spec"],
			"gets": [{"type": "build", "ids": ["fest_lawn"]}], "icon": "tree", "badge": "building"},
		"festival_lights": {"parents": ["festival_arch"], "points": 1, "gets": [{"type": "build", "ids": ["fest_lantern", "fest_lights"]}], "icon": "tree", "badge": ""},
		"festival_stage": {"parents": ["festival_lawn", "festival_lights"], "all": true, "points": 3, "money": 2000,
			"quests": [{"text": "A bandstand at level 2", "kind": "level", "lv": 2, "ids": ["fest_band"]}],
			"gets": [{"type": "build", "ids": ["fest_stage"]}], "icon": "building", "badge": ""},
		"festival_stalls": {"parents": ["festival_arch"], "points": 1, "gets": [{"type": "build", "ids": ["fest_truck", "fest_lemon", "fest_floss"]}],
			"icon": "building", "badge": ""},
		"festival_grill": {"parents": ["festival_stalls"], "points": 2, "gets": [{"type": "build", "ids": ["fest_grill"]}], "icon": "building", "badge": "plus"},
		"festival_trucks": {"parents": ["festival_stalls"], "points": 2, "gets": [{"type": "build", "ids": ["fest_taco", "fest_hall"]}], "icon": "building", "badge": "up"},
		"festival_drinks": {"parents": ["festival_stalls"], "points": 2, "gets": [{"type": "build", "ids": ["fest_juice", "fest_tea"]}], "icon": "building", "badge": "up"},
		"festival_sweets": {"parents": ["festival_stalls"], "points": 2, "gets": [{"type": "build", "ids": ["fest_waffle", "fest_cake"]}], "icon": "building", "badge": "up"},
		"festival_m_stalls": {"quests": [{"text": "3 different stalls", "kind": "types", "n": 3, "ids": ["fest_truck", "fest_lemon", "fest_floss"]}],
			"gets": [{"type": "points", "n": 1}], "icon": "hammer", "badge": "point"},
		"festival_m_menu": {"parents": ["festival_m_stalls"], "quests": [{"text": "6 different food stands", "kind": "types", "n": 6, "ids": FEST_FOOD}],
			"gets": [{"type": "points", "n": 1}], "icon": "hammer", "badge": "point"},
		"festival_m_tent": {"parents": ["festival_m_menu"], "quests": [{"text": "A food hall, tea tent or cake pavilion at level 2", "kind": "level",
			"lv": 2, "ids": ["fest_hall", "fest_tea", "fest_cake"]}], "gets": [{"type": "points", "n": 1}], "icon": "level_up", "badge": "point"},
		"festival_m_glow": {"quests": [{"text": "6 lanterns or string lights", "kind": "count", "n": 6, "ids": ["fest_lantern", "fest_lights"]}],
			"gets": [{"type": "points", "n": 1}], "icon": "tree", "badge": "point"},
		"festival_m_bands": {"parents": ["festival_m_glow"], "quests": [{"text": "2 bandstands", "kind": "count", "n": 2, "ids": ["fest_band"]}],
			"gets": [{"type": "points", "n": 1}], "icon": "heart", "badge": "point"},
		"festival_m_all": {"parents": ["festival_m_bands"], "quests": [{"text": "4 different festival attractions", "kind": "types", "n": 4,
			"ids": ["fest_band", "fest_lawn", "fest_grill", "fest_stage"]}], "gets": [{"type": "points", "n": 1}], "icon": "heart", "badge": "point"},
	},
	"cinema": {
		"cinema_booth": {"points": 1, "gets": [{"type": "build", "ids": ["cin_booth", "cin_carpet", "cin_shed"]}], "icon": "gate", "badge": ""},
		"cinema_room": {"parents": ["cinema_booth"], "points": 1, "gets": [{"type": "build", "ids": ["cin_room"]}], "icon": "building", "badge": ""},
		"cinema_lobby": {"parents": ["cinema_room"], "points": 2, "after": ["park_spec"],
			"gets": [{"type": "build", "ids": ["cin_candy", "cin_cafe"]}], "icon": "building", "badge": "up"},
		"cinema_decor": {"parents": ["cinema_booth"], "points": 1, "gets": [{"type": "build", "ids": ["cin_poster", "cin_palm"]}], "icon": "tree", "badge": ""},
		"cinema_big": {"parents": ["cinema_lobby", "cinema_decor"], "all": true, "points": 3, "money": 2000,
			"quests": [{"text": "A popcorn stand at level 2", "kind": "level", "lv": 2, "ids": ["cin_popcorn"]}],
			"gets": [{"type": "build", "ids": ["cin_big"]}], "icon": "building", "badge": ""},
		"cinema_popcorn": {"parents": ["cinema_booth"], "points": 1, "gets": [{"type": "build", "ids": ["cin_popcorn"]}], "icon": "building", "badge": ""},
		"cinema_m_rooms": {"quests": [{"text": "2 screen rooms", "kind": "count", "n": 2, "ids": ["cin_room"]}],
			"gets": [{"type": "points", "n": 1}], "icon": "hammer", "badge": "point"},
		"cinema_m_rooms4": {"parents": ["cinema_m_rooms"], "quests": [{"text": "4 screen rooms", "kind": "count", "n": 4, "ids": ["cin_room"]}],
			"gets": [{"type": "points", "n": 1}], "icon": "hammer", "badge": "point"},
		"cinema_m_premiere": {"parents": ["cinema_m_rooms4"], "quests": [{"text": "A screen room at level 2", "kind": "level", "lv": 2, "ids": ["cin_room"]}],
			"gets": [{"type": "points", "n": 1}], "icon": "level_up", "badge": "point"},
		"cinema_m_posters": {"quests": [{"text": "4 posters or palms", "kind": "count", "n": 4, "ids": ["cin_poster", "cin_palm"]}],
			"gets": [{"type": "points", "n": 1}], "icon": "tree", "badge": "point"},
		"cinema_m_posters12": {"parents": ["cinema_m_posters"], "quests": [{"text": "12 posters or palms", "kind": "count", "n": 12, "ids": ["cin_poster", "cin_palm"]}],
			"gets": [{"type": "points", "n": 1}], "icon": "tree", "badge": "point"},
		"cinema_m_snacks": {"quests": [{"text": "3 different cinema snacks", "kind": "types", "n": 3, "ids": ["cin_popcorn", "cin_candy", "cin_cafe"]}],
			"gets": [{"type": "points", "n": 1}], "icon": "heart", "badge": "point"},
	},
	"amusement": {
		"amusement_arch": {"points": 1, "gets": [{"type": "build", "ids": ["amu_arch", "amu_path", "amu_shed"]}], "icon": "gate", "badge": ""},
		"amusement_teacups": {"parents": ["amusement_arch"], "points": 1, "gets": [{"type": "build", "ids": ["amu_teacups"]}], "icon": "building", "badge": ""},
		"amusement_wheel": {"parents": ["amusement_teacups"], "points": 2, "after": ["park_spec"],
			"gets": [{"type": "build", "ids": ["amu_wheel"]}], "icon": "building", "badge": ""},
		"amusement_decor": {"parents": ["amusement_arch"], "points": 1, "gets": [{"type": "build", "ids": ["amu_balloons", "amu_bunting"]}], "icon": "tree", "badge": ""},
		"amusement_coaster": {"parents": ["amusement_wheel", "amusement_decor"], "all": true, "points": 3, "money": 2000,
			"quests": [{"text": "A Ferris wheel at level 2", "kind": "level", "lv": 2, "ids": ["amu_wheel"]}],
			"gets": [{"type": "build", "ids": ["amu_coaster"]}], "icon": "building", "badge": ""},
		"amusement_churro": {"parents": ["amusement_arch"], "points": 1, "gets": [{"type": "build", "ids": ["amu_churro"]}], "icon": "building", "badge": ""},
		"amusement_sweets": {"parents": ["amusement_churro"], "points": 2, "gets": [{"type": "build", "ids": ["amu_sweets", "amu_parlour"]}], "icon": "building", "badge": "up"},
		"amusement_m_cups": {"quests": [{"text": "2 teacup rides", "kind": "count", "n": 2, "ids": ["amu_teacups"]}],
			"gets": [{"type": "points", "n": 1}], "icon": "hammer", "badge": "point"},
		"amusement_m_cups2": {"parents": ["amusement_m_cups"], "quests": [{"text": "A teacup ride at level 2", "kind": "level", "lv": 2, "ids": ["amu_teacups"]}],
			"gets": [{"type": "points", "n": 1}], "icon": "level_up", "badge": "point"},
		"amusement_m_rides": {"parents": ["amusement_m_cups2"], "quests": [{"text": "3 different rides", "kind": "types", "n": 3,
			"ids": ["amu_teacups", "amu_wheel", "amu_coaster"]}], "gets": [{"type": "points", "n": 1}], "icon": "heart", "badge": "point"},
		"amusement_m_balloons": {"quests": [{"text": "6 balloons or bunting", "kind": "count", "n": 6, "ids": ["amu_balloons", "amu_bunting"]}],
			"gets": [{"type": "points", "n": 1}], "icon": "tree", "badge": "point"},
		"amusement_m_balloons15": {"parents": ["amusement_m_balloons"], "quests": [{"text": "15 balloons or bunting", "kind": "count", "n": 15,
			"ids": ["amu_balloons", "amu_bunting"]}], "gets": [{"type": "points", "n": 1}], "icon": "tree", "badge": "point"},
		"amusement_m_churro": {"quests": [{"text": "A churro cart at level 2", "kind": "level", "lv": 2, "ids": ["amu_churro"]}],
			"gets": [{"type": "points", "n": 1}], "icon": "level_up", "badge": "point"},
	},
	"conference": {
		"conference_desk": {"points": 1, "gets": [{"type": "build", "ids": ["conf_desk", "conf_carpet", "conf_shed"]}], "icon": "gate", "badge": ""},
		"conference_booth": {"parents": ["conference_desk"], "points": 1, "gets": [{"type": "build", "ids": ["conf_booth"]}], "icon": "building", "badge": ""},
		"conference_expo": {"parents": ["conference_booth"], "points": 2, "after": ["park_spec"],
			"gets": [{"type": "build", "ids": ["conf_expo", "conf_pavilion"]}], "icon": "building", "badge": "up"},
		"conference_decor": {"parents": ["conference_desk"], "points": 1, "gets": [{"type": "build", "ids": ["conf_plant", "conf_banner"]}], "icon": "tree", "badge": ""},
		"conference_stage": {"parents": ["conference_expo", "conference_decor"], "all": true, "points": 3, "money": 2000,
			"quests": [{"text": "A coffee bar at level 2", "kind": "level", "lv": 2, "ids": ["conf_coffee"]}],
			"gets": [{"type": "build", "ids": ["conf_stage"]}], "icon": "building", "badge": ""},
		"conference_coffee": {"parents": ["conference_desk"], "points": 1, "gets": [{"type": "build", "ids": ["conf_coffee"]}], "icon": "building", "badge": ""},
		"conference_m_booths": {"quests": [{"text": "3 booths", "kind": "count", "n": 3, "ids": ["conf_booth"]}],
			"gets": [{"type": "points", "n": 1}], "icon": "hammer", "badge": "point"},
		"conference_m_stands": {"parents": ["conference_m_booths"], "quests": [{"text": "A booth, an expo stand and a pavilion", "kind": "types", "n": 3,
			"ids": ["conf_booth", "conf_expo", "conf_pavilion"]}], "gets": [{"type": "points", "n": 1}], "icon": "hammer", "badge": "point"},
		"conference_m_pavilion": {"parents": ["conference_m_stands"], "quests": [{"text": "A pavilion at level 2", "kind": "level", "lv": 2,
			"ids": ["conf_pavilion"]}], "gets": [{"type": "points", "n": 1}], "icon": "level_up", "badge": "point"},
		"conference_m_plants": {"quests": [{"text": "4 plants or banners", "kind": "count", "n": 4, "ids": ["conf_plant", "conf_banner"]}],
			"gets": [{"type": "points", "n": 1}], "icon": "tree", "badge": "point"},
		"conference_m_plants12": {"parents": ["conference_m_plants"], "quests": [{"text": "12 plants or banners", "kind": "count", "n": 12,
			"ids": ["conf_plant", "conf_banner"]}], "gets": [{"type": "points", "n": 1}], "icon": "tree", "badge": "point"},
		"conference_m_coffee": {"quests": [{"text": "3 coffee bars", "kind": "count", "n": 3, "ids": ["conf_coffee"]}],
			"gets": [{"type": "points", "n": 1}], "icon": "heart", "badge": "point"},
	},
}
const ZOO_HABITATS := ["habitat", "habitat_wall", "habitat_glass", "habitat_net"]
const FEST_FOOD := ["fest_truck", "fest_lemon", "fest_floss", "fest_taco", "fest_hall", "fest_juice", "fest_tea", "fest_waffle", "fest_cake"]
const NAMES := {
	"start_gate": "Repair the gate", "start_path": "Connect the path", "start_snack": "A snack cart", "start_open": "Open the gate",
	"start_tree": "A tree by the path", "start_book": "Open the park tree",
	"park_lv2": "Building level 2", "park_shed2": "2nd builder shed", "park_spec": "Specialties", "park_lv3": "Building level 3",
	"park_shed3": "3rd builder shed", "park_spec2": "2nd specialty", "park_shed4": "4th builder shed",
	"park_plot1": "Land plot 1", "park_plot2": "Land plot 2", "park_plot3": "Land plot 3", "park_plot4": "Land plot 4",
	"park_plot5": "Land plot 5", "park_var1": "Bigger stands (2×1)", "park_var2": "Big stands (2×2)",
	"park_types": "Variety", "park_mood": "A happy day", "park_strolls": "Lovely strolls", "park_guests": "A busy day",
	"park_guard": "Hire a guard", "park_catch": "Caught!", "park_fines": "Fines", "park_visit": "Pay a visit",
	"park_send": "Send guests", "park_away": "Got away", "park_theme": "Choose a theme",
	"zoo_gate": "Zoo Gate", "zoo_habitat": "Wood-fence Habitat", "zoo_wall": "Wall Habitat", "zoo_glass": "Glass Habitat",
	"zoo_net": "Aviary", "zoo_garden": "Trees, Fountain & Pond", "zoo_snacks": "Snack Cart", "zoo_diners": "Hot Dogs & Burgers",
	"zoo_panda": "Red Panda", "zoo_species": "Three species", "zoo_comfort": "A comfy habitat",
	"zoo_species5": "Five species", "zoo_green": "A green zoo", "zoo_habitats": "Four habitats", "zoo_habitat_lv2": "A finer habitat",
	"festival_arch": "Festival Arch", "festival_band": "Bandstand", "festival_lawn": "Picnic Lawn",
	"festival_lights": "Lanterns & Lights", "festival_stage": "Stage", "festival_stalls": "Food Truck & Stalls",
	"festival_grill": "Big Grill", "festival_trucks": "Taco Truck & Food Hall", "festival_drinks": "Juice Bar & Tea Tent",
	"festival_sweets": "Waffles & Cake", "festival_m_stalls": "Three stalls", "festival_m_menu": "A full menu",
	"festival_m_tent": "A grand tent", "festival_m_glow": "A warm glow", "festival_m_bands": "Two bands", "festival_m_all": "The whole festival",
	"cinema_booth": "Ticket Booth", "cinema_room": "Screen Room", "cinema_lobby": "Candy Bar & Lobby Café",
	"cinema_decor": "Posters & Palms", "cinema_big": "Big Screen", "cinema_popcorn": "Popcorn Stand",
	"cinema_m_rooms": "Two screens", "cinema_m_rooms4": "Four screens", "cinema_m_premiere": "Premiere",
	"cinema_m_posters": "Now showing", "cinema_m_posters12": "Walk of posters", "cinema_m_snacks": "Snack time",
	"amusement_arch": "Ticket Arch", "amusement_teacups": "Teacups", "amusement_wheel": "Ferris Wheel",
	"amusement_decor": "Balloons & Bunting", "amusement_coaster": "Coaster", "amusement_churro": "Churro Cart",
	"amusement_sweets": "Sweet Stall & Parlour", "amusement_m_cups": "Two teacups", "amusement_m_cups2": "Spin faster",
	"amusement_m_rides": "Three rides", "amusement_m_balloons": "Balloons up", "amusement_m_balloons15": "A sky of balloons",
	"amusement_m_churro": "Churros!",
	"conference_desk": "Registration Desk", "conference_booth": "Booth", "conference_expo": "Expo Stand & Pavilion",
	"conference_decor": "Plants & Banners", "conference_stage": "Main Stage", "conference_coffee": "Coffee Bar",
	"conference_m_booths": "Three booths", "conference_m_stands": "Every stand", "conference_m_pavilion": "A grand pavilion",
	"conference_m_plants": "Green office", "conference_m_plants12": "A green hall", "conference_m_coffee": "Coffee for all",
}
static var _nodes: Dictionary = {}

var points := 0  # ✦ to spend
var level := 1  # highest park level noted (note_level): each one above 1 gave 1 ✦
var cash := 0  # the park's money as of the last update(map, sim) or claim
var opened: Array[String] = ["start"]  # chapters, in the order they opened
var dropped: Array[String] = []  # themes given up: their buildings are frozen
var claimed: Array[String] = []
var paid: Dictionary = {}  # node id -> true: its ✦/money/XP were paid once, never again (dropping can't be farmed)
var quests: Dictionary = {}  # "node id/quest index" -> true: map quests seen met (they stay met)
var facts: Dictionary = {}  # FACTS kind -> best value noted
var caught := false  # a bad actor caught in your own park
var got_away := false  # a thief we sent got away: set only once the player closed the notice about it
var pins: Array[String] = []  # followed under the park name (PinBar); ch. 1's next node pins itself
var got_away_pending := ""  # the park a thief we sent got away from, until GotAwayNotice has told us ("" = none)
# Node id -> {origin: true} of the buildings already there when it opened (update): its build quests count only the rest.
var before: Dictionary = {}

## Every node: id -> {chapter, kind, name, parents, all, quests, points, money, after, gets, icon, badge}.
static func nodes() -> Dictionary:
	if _nodes.is_empty():
		for ch: String in DATA:
			for id: String in DATA[ch]:
				_add(ch, id, DATA[ch][id])
		for t: String in Goals.DIRECTIONS:  # Branch out: 3 of the theme's attractions open the second-theme picker
			var ids: Array = Buildings.themes()[t].keys().filter(func(b: String) -> bool: return Buildings.get_def(b)["role"] == "attraction")
			# Same depth everywhere: gate -> first attraction -> 2-✦ main-line node -> Branch out (4 ✦ in).
			var after: String = {"zoo": "zoo_wall", "festival": "festival_lawn", "cinema": "cinema_lobby",
				"amusement": "amusement_wheel", "conference": "conference_expo"}[t]
			# A theme with fewer than 3 kinds of attraction (cinema: 2) counts any 3 of them, repeats allowed.
			var q: Dictionary = {"text": "3 different attractions", "kind": "types", "n": 3, "ids": ids} if ids.size() >= 3 \
				else {"text": "3 attractions", "kind": "count", "n": 3, "ids": ids}
			_add(t, t + "_branch", {"parents": [after], "icon": "hammer", "badge": "ribbon", "quests": [q], "gets": [{"type": "theme_pick"}]})
	return _nodes

static func _add(ch: String, id: String, d: Dictionary) -> void:
	var n := {"chapter": ch, "name": NAMES.get(id, "Branch out" if id.ends_with("_branch") else id), "parents": [], "all": false, "quests": [], "points": 0, "money": 0, "after": [],
		"gets": [], "icon": "", "badge": ""}
	n.merge(d, true)
	n["kind"] = "do" if not n["quests"].is_empty() else "buy"
	_nodes[id] = n

static func node(id: String) -> Dictionary:
	return nodes().get(id, {})

static func theme(ch: String) -> bool:
	return Goals.DIRECTIONS.has(ch)

## Chapters in the order they opened (the tabs, bottom-up).
func chapters() -> Array:
	return opened.duplicate()

## Ch. 1: every node claimed. Others: a far end claimed (a node with parents and no children; picker nodes don't count).
func finished(ch: String) -> bool:
	var ids := nodes().keys().filter(func(id: String) -> bool: return node(id)["chapter"] == ch)
	if ch == "start":
		return ids.all(func(id: String) -> bool: return id in claimed)
	return ids.any(func(id: String) -> bool:
		var d := node(id)
		return id in claimed and not d["parents"].is_empty() and not _gives(d, "theme_pick") \
			and not ids.any(func(c: String) -> bool: return id in node(c)["parents"]))

func state_of(id: String) -> String:
	var d := node(id)
	if d.is_empty() or not d["chapter"] in opened:
		return "hidden"
	if id in claimed:
		return "claimed"
	var ps: Array = d["parents"]
	var have := ps.filter(func(p: String) -> bool: return p in claimed).size()
	if ps.is_empty() or have == ps.size() or (have > 0 and not d["all"]):
		var n := needs_done(id)
		return "claimable" if n.x == n.y else "open"
	if ps.any(func(p: String) -> bool: return not state_of(p) in ["hidden", "locked"]):
		return "locked"
	return "hidden"

## (done, total) over the node's quests, its ✦ and money, and its "after" nodes; parents don't count.
func needs_done(id: String) -> Vector2i:
	var d := node(id)
	var n := Vector2i.ZERO
	for i in d["quests"].size():
		n += Vector2i(1 if _quest(id, i) else 0, 1)
	if d["points"] > 0:
		n += Vector2i(1 if points >= d["points"] else 0, 1)
	if d["money"] > 0:
		n += Vector2i(1 if cash >= d["money"] else 0, 1)
	for a: String in d["after"]:
		n += Vector2i(1 if a in claimed else 0, 1)
	return n

## (✦ held toward it, ✦ it costs): the ✦ need's own progress, (0, 0) when it costs none.
func points_need(id: String) -> Vector2i:
	var p: int = node(id).get("points", 0)
	return Vector2i(clampi(points, 0, p), p)

func _quest(id: String, i: int) -> bool:
	var q: Dictionary = node(id)["quests"][i]
	if not q["kind"] in FACTS:
		return quests.has(id + "/" + str(i))
	match q["kind"]:
		"caught": return caught
		"got_away": return got_away
	return facts.get(q["kind"], 0) >= q.get("n", 1)

## Claim a claimable node: spend its ✦ and money (from `sim` if given), pay its gets (✦/money/XP only the first time).
func claim(id: String, sim: ParkSim = null) -> bool:
	if state_of(id) != "claimable":
		return false
	var d := node(id)
	points -= d["points"]
	cash -= d["money"]
	if sim:
		sim.money -= d["money"]
	claimed.append(id)
	before.erase(id)
	pins.erase(id)
	auto_pin()
	if id == DATA["start"].keys()[-1] and not "park_theme" in pins:  # ch. 1 done: the theme's needs stay in view
		if pins.size() >= MAX_PINS:
			pins.remove_at(0)  # the oldest pin
		pins.push_front("park_theme")
	for g: Dictionary in d["gets"]:
		match g["type"]:
			"points", "money", "xp":
				if paid.has(id):
					continue
				if g["type"] == "points":
					points += g["n"]
				elif g["type"] == "money":
					cash += g["n"]
					if sim:
						sim.money += g["n"]
				elif sim:
					sim.xp += g["n"]
			"chapter":
				if not g["id"] in opened:
					opened.append(g["id"])
	paid[id] = true
	if sim:
		update(sim._map, sim)  # the nodes it opened note what's already built, before anything new goes up
	return true

## Theme picks earned (claimed picker nodes) and not yet used.
func picks() -> int:
	var n := claimed.filter(func(id: String) -> bool: return _gives(node(id), "theme_pick")).size()
	return mini(n, MAX_THEMES) - themes().size()

func themes() -> Array:
	return opened.filter(theme)

## Open theme `t`'s chapter (from the picker). It starts fresh, even if it was dropped before.
func pick_theme(t: String) -> bool:
	if not theme(t) or t in opened or picks() <= 0:
		return false
	opened.append(t)
	dropped.erase(t)
	return true

## Give up theme `t`: every ✦ spent in it comes back, its progress resets, its tab goes, its buildings freeze.
func drop_theme(t: String) -> void:
	if not theme(t) or not t in opened:
		return
	for id: String in claimed.duplicate():
		if node(id)["chapter"] == t:
			points += node(id)["points"]
			claimed.erase(id)
	for k: String in quests.keys():
		if node(k.get_slice("/", 0))["chapter"] == t:
			quests.erase(k)
	for id: String in before.keys():
		if node(id)["chapter"] == t:
			before.erase(id)
	opened.erase(t)
	pins.assign(pins.filter(func(id: String) -> bool: return node(id)["chapter"] != t))
	if not t in dropped:
		dropped.append(t)

## An old save's theme (from before the tree) becomes its first theme, with its 1-✦ buy nodes (the old tier 1) owned.
## Counted as ✦ spent, so dropping it later refunds them like any other theme.
func adopt(t: String) -> void:
	if not theme(t) or not themes().is_empty() or t in dropped:
		return
	opened.append(t)
	for id: String in nodes():  # DATA order: a parent comes before its children
		var d := node(id)
		if d["chapter"] == t and d["kind"] == "buy" and d["points"] == 1 and d["money"] == 0 and d["after"].is_empty():
			points += 1
			claim(id)

## The build bar: the neutral park pack, then what the claimed nodes build (a dropped theme's are no longer claimed).
## A `beginner` (ch. 1 not done) gets only CH1_BUILDS and the `owned` ids of the neutral pack.
func bar_ids(beginner := false, owned: Array = []) -> Array:
	var out: Array = Buildings.themes()["park"].keys().filter(func(b: String) -> bool:
		return not beginner or b in CH1_BUILDS or b in owned)
	for id: String in claimed:
		for g: Dictionary in node(id)["gets"]:
			if g["type"] == "build":
				for b: String in g["ids"]:
					if not b in out:
						out.append(b)
	return out

## The first unclaimed node (DATA order) that gets cap `key` to at least `n`, or builds `id`. "" = none.
func unlocker(key: String, n := 0, id := "") -> String:
	for nid: String in nodes():
		if not nid in claimed and node(nid)["gets"].any(func(g: Dictionary) -> bool:
				return (g["type"] == "cap" and g["key"] == key and g["n"] >= n) or (g["type"] == "build" and id in g["ids"])):
			return nid
	return ""

func _init() -> void:
	auto_pin()

## Follow `id` under the park name: false when it's claimed, already pinned or the pins are full.
func pin(id: String) -> bool:
	if node(id).is_empty() or id in claimed or id in pins or pins.size() >= MAX_PINS:
		return false
	pins.append(id)
	return true

## The pins still to work on (a node claimed some other way drops out).
func pinned() -> Array[String]:
	return pins.filter(func(id: String) -> bool: return not id in claimed)

func unpin(id: String) -> void:
	pins.erase(id)

## A fresh start pins its next unclaimed node itself, in turn, first in the list (pushing the oldest pin out if full).
func auto_pin() -> void:
	for id: String in DATA["start"]:
		if not id in claimed:
			if not id in pins:
				pins.push_front(id)
				pins.resize(mini(pins.size(), MAX_PINS))
			return

## A capability's value (building_level, sheds, specialties, plots, variants, visit) from the claimed nodes.
func cap(key: String) -> int:
	var v: int = BASE.get(key, 0)
	for id: String in claimed:
		for g: Dictionary in node(id)["gets"]:
			if g["type"] == "cap" and g["key"] == key:
				v = maxi(v, g["n"])
	return v

## A claimed node gets `type` (build, animal) with `id` among its ids.
func gives(type: String, id: String) -> bool:
	return claimed.any(func(n: String) -> bool:
		return node(n)["gets"].any(func(g: Dictionary) -> bool: return g["type"] == type and id in g["ids"]))

## Park level `lv` reached: 1 ✦ for each level above 1 not noted before.
func note_level(lv: int) -> void:
	if lv > level:
		points += lv - level
		level = lv

## A quest fact happened: keeps the best value (pass a day's count, or a running total).
func note(kind: String, v: float) -> void:
	facts[kind] = maxf(facts.get(kind, 0.0), v)

## A running-total fact grew by `n` (hires, fines, visits, sends).
func add(kind: String, n: float) -> void:
	facts[kind] = facts.get(kind, 0.0) + n

## A park day ended with this average guest mood.
func note_day(mood: float) -> void:
	note("mood_day", mood)

## A thief we sent got away from `host`'s park: the notice is owed (once; never again after it was seen).
func escaped(host: String) -> void:
	if not got_away:
		got_away_pending = host

## The player closed the notice: now it counts.
func seen_escape() -> void:
	if got_away_pending != "":
		got_away = true
		got_away_pending = ""

## Note the map quests met now by the open nodes (`sim` for ch. 1's goals and the money). A node noted for the first
## time remembers what's already built (`before`), so only what's built after counts. Cheap enough per second.
func update(map: ParkMap, sim: ParkSim = null) -> void:
	if sim:
		cash = sim.money
	for id: String in nodes():
		var d := node(id)
		if not d["chapter"] in opened or id in claimed \
				or d["quests"].all(func(q: Dictionary) -> bool: return q["kind"] in FACTS) or not state_of(id) in ["open", "claimable"]:
			continue
		if not before.has(id):
			before[id] = {}
			for o: Vector2i in map.buildings:
				before[id][o] = true
		for i in d["quests"].size():
			var q: Dictionary = d["quests"][i]
			if not q["kind"] in FACTS and not quests.has(id + "/" + str(i)) and _met(q, map, sim, before[id]):
				quests[id + "/" + str(i)] = true

static func _met(q: Dictionary, map: ParkMap, sim: ParkSim, old: Dictionary) -> bool:
	if q["kind"] == "goal":
		return sim != null and Goals.new().done(q["i"], map, sim, old)
	return met(q, map, old)

## Map quest `c` is met: types (n different of ids, or of roles), count (n buildings of ids), level (one of ids at
## level lv), leveled (n different ids at level lv), species (n species in habitats), comfort (a habitat at comfort n,
## of fence if given). The build kinds skip buildings at origins in `old`.
static func met(c: Dictionary, map: ParkMap, old := {}) -> bool:
	match c["kind"]:
		"types": return _ids(map, 1, old).filter(func(id: String) -> bool:
			return id in c["ids"] if c.has("ids") else Buildings.get_def(id)["role"] in c["roles"]).size() >= c["n"]
		"count": return map.buildings.keys().filter(func(o: Vector2i) -> bool:
				return not old.has(o) and map.buildings[o] in c["ids"]).size() >= c["n"]
		"level": return _ids(map, c["lv"], old).any(func(id: String) -> bool: return id in c["ids"])
		"leveled": return _ids(map, c["lv"], old).size() >= c["n"]
		"species":
			var seen := {}
			for h: Dictionary in map.habitats.values():
				if h.get("animal", "") != "" and h.get("count", 0) > 0:
					seen[h["animal"]] = true
			return seen.size() >= c["n"]
		"comfort":
			return map.habitats.values().any(func(h: Dictionary) -> bool:
				return h.get("animal", "") != "" and h.get("count", 0) > 0 and h.get("fence", "") == c.get("fence", h.get("fence", "")) \
					and Animals.comfort(h["animal"], h) >= c["n"])
	return false

## Distinct building ids in the map at level `lv` or higher, not at origins in `old`.
static func _ids(map: ParkMap, lv: int, old := {}) -> Array:
	var out := {}
	for o: Vector2i in map.buildings:
		if map.levels.get(o, 1) >= lv and not old.has(o):
			out[map.buildings[o]] = true
	return out.keys()

static func _gives(d: Dictionary, type: String) -> bool:
	return d["gets"].any(func(g: Dictionary) -> bool: return g["type"] == type)

## Building `id` belongs to a dropped theme and no claimed node of an open chapter builds it: it keeps working, but no
## new ones and no upgrades.
func frozen(id: String) -> bool:
	var builds := func(n: String) -> bool:
		return node(n)["gets"].any(func(g: Dictionary) -> bool: return g["type"] == "build" and id in g["ids"])
	return nodes().keys().any(func(n: String) -> bool: return node(n)["chapter"] in dropped and builds.call(n)) \
		and not claimed.any(builds)

func state() -> Dictionary:
	return {"points": points, "level": level, "chapters": opened.duplicate(), "dropped": dropped.duplicate(),
		"claimed": claimed.duplicate(), "paid": paid.keys(), "quests": quests.keys(), "facts": facts.duplicate(),
		"caught": caught, "got_away": got_away, "got_away_pending": got_away_pending, "pins": pinned(),
		"before": before.keys().reduce(func(a: Dictionary, id: String) -> Dictionary:
			a[id] = before[id].keys()
			return a, {})}

## A tree from state(); unknown chapters and nodes are dropped, so an older or newer save still loads.
static func of(d: Dictionary) -> ParkTree:
	var p := ParkTree.new()
	p.points = int(d.get("points", 0))
	p.level = maxi(1, int(d.get("level", 1)))
	var chs: Variant = d.get("chapters", ["start"])
	p.opened.clear()
	for c: Variant in chs if chs is Array else []:
		if c is String and (c in ["start", "park"] or theme(c)) and not c in p.opened and (not theme(c) or p.themes().size() < MAX_THEMES):
			p.opened.append(c)
	if not "start" in p.opened:
		p.opened.push_front("start")
	for t: Variant in d.get("dropped", []):
		if t is String and theme(t) and not t in p.opened:
			p.dropped.append(t)
	for id: Variant in d.get("claimed", []):
		if id is String and not node(id).is_empty() and node(id)["chapter"] in p.opened and not id in p.claimed:
			p.claimed.append(id)
	for id: Variant in d.get("paid", []):
		if id is String and not node(id).is_empty():
			p.paid[id] = true
	for k: Variant in d.get("quests", []):
		if k is String and not node(k.get_slice("/", 0)).is_empty():
			p.quests[k] = true
	var f: Variant = d.get("facts", {})
	for k: Variant in f if f is Dictionary else {}:
		if k in FACTS:
			p.facts[k] = float(f[k])
	p.caught = d.get("caught", false) == true
	p.got_away = d.get("got_away", false) == true
	p.got_away_pending = str(d.get("got_away_pending", ""))
	var b: Variant = d.get("before", {})  # older saves have none: their open nodes note what's there on the next update
	for id: Variant in b if b is Dictionary else {}:
		if id is String and not node(id).is_empty() and b[id] is Array:
			p.before[id] = {}
			for o: Variant in b[id]:
				if o is Vector2i:
					p.before[id][o] = true
	p.pins.clear()
	for id: Variant in d.get("pins", []):
		if id is String:
			p.pin(id)
	p.auto_pin()
	return p
