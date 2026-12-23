## Catálogo dos dados do jogo, por ID estável. Lista explícita (preload) para funcionar no APK.
## A ordem dos dicionários é a ordem de exibição (hotbar, loja, caixa de envio).
class_name GameData
extends RefCounted

const CROPS := {
	"turnip": preload("res://data/crops/turnip.tres"),
	"potato": preload("res://data/crops/potato.tres"),
	"carrot": preload("res://data/crops/carrot.tres"),
	"strawberry": preload("res://data/crops/strawberry.tres"),
	"tomato": preload("res://data/crops/tomato.tres"),
	"corn": preload("res://data/crops/corn.tres"),
	"watermelon": preload("res://data/crops/watermelon.tres"),
	"pumpkin": preload("res://data/crops/pumpkin.tres"),
	"sweet_potato": preload("res://data/crops/sweet_potato.tres"),
	"kale": preload("res://data/crops/kale.tres"),
	"spinach": preload("res://data/crops/spinach.tres"),
	# C1: flores para as abelhas (também se vendem e se dão de presente).
	"daisy": preload("res://data/crops/daisy.tres"),
	"sunflower": preload("res://data/crops/sunflower.tres"),
	"carnation": preload("res://data/crops/carnation.tres"),
	# Lavoura nova (24/11): mais opções por estação, trepadeiras, culturas entre estações e a geada.
	"lettuce": preload("res://data/crops/lettuce.tres"),
	"green_bean": preload("res://data/crops/green_bean.tres"),
	"chili": preload("res://data/crops/chili.tres"),
	"passion_fruit": preload("res://data/crops/passion_fruit.tres"),
	"pineapple": preload("res://data/crops/pineapple.tres"),
	"okra": preload("res://data/crops/okra.tres"),
	"peanut": preload("res://data/crops/peanut.tres"),
	"cassava": preload("res://data/crops/cassava.tres"),
	"garlic": preload("res://data/crops/garlic.tres"),
	"broccoli": preload("res://data/crops/broccoli.tres"),
	"cauliflower": preload("res://data/crops/cauliflower.tres"),
	"winter_strawberry": preload("res://data/crops/winter_strawberry.tres"),
}
const ITEMS := {
	"hoe": preload("res://data/items/hoe.tres"),
	"watering_can": preload("res://data/items/watering_can.tres"),
	"turnip_seed": preload("res://data/items/turnip_seed.tres"),
	"potato_seed": preload("res://data/items/potato_seed.tres"),
	"carrot_seed": preload("res://data/items/carrot_seed.tres"),
	"strawberry_seed": preload("res://data/items/strawberry_seed.tres"),
	"tomato_seed": preload("res://data/items/tomato_seed.tres"),
	"corn_seed": preload("res://data/items/corn_seed.tres"),
	"watermelon_seed": preload("res://data/items/watermelon_seed.tres"),
	"pumpkin_seed": preload("res://data/items/pumpkin_seed.tres"),
	"sweet_potato_seed": preload("res://data/items/sweet_potato_seed.tres"),
	"kale_seed": preload("res://data/items/kale_seed.tres"),
	"spinach_seed": preload("res://data/items/spinach_seed.tres"),
	"daisy_seed": preload("res://data/items/daisy_seed.tres"),
	"sunflower_seed": preload("res://data/items/sunflower_seed.tres"),
	"carnation_seed": preload("res://data/items/carnation_seed.tres"),
	"lettuce_seed": preload("res://data/items/lettuce_seed.tres"),
	"green_bean_seed": preload("res://data/items/green_bean_seed.tres"),
	"chili_seed": preload("res://data/items/chili_seed.tres"),
	"passion_fruit_seed": preload("res://data/items/passion_fruit_seed.tres"),
	"pineapple_seed": preload("res://data/items/pineapple_seed.tres"),
	"okra_seed": preload("res://data/items/okra_seed.tres"),
	"peanut_seed": preload("res://data/items/peanut_seed.tres"),
	"cassava_seed": preload("res://data/items/cassava_seed.tres"),
	"garlic_seed": preload("res://data/items/garlic_seed.tres"),
	"broccoli_seed": preload("res://data/items/broccoli_seed.tres"),
	"cauliflower_seed": preload("res://data/items/cauliflower_seed.tres"),
	"winter_strawberry_seed": preload("res://data/items/winter_strawberry_seed.tres"),
	"mulch": preload("res://data/items/mulch.tres"),
	"feed": preload("res://data/items/feed.tres"),
	"turnip": preload("res://data/items/turnip.tres"),
	"potato": preload("res://data/items/potato.tres"),
	"carrot": preload("res://data/items/carrot.tres"),
	"strawberry": preload("res://data/items/strawberry.tres"),
	"tomato": preload("res://data/items/tomato.tres"),
	"corn": preload("res://data/items/corn.tres"),
	"watermelon": preload("res://data/items/watermelon.tres"),
	"pumpkin": preload("res://data/items/pumpkin.tres"),
	"sweet_potato": preload("res://data/items/sweet_potato.tres"),
	"kale": preload("res://data/items/kale.tres"),
	"spinach": preload("res://data/items/spinach.tres"),
	"lettuce": preload("res://data/items/lettuce.tres"),
	"green_bean": preload("res://data/items/green_bean.tres"),
	"chili": preload("res://data/items/chili.tres"),
	"passion_fruit": preload("res://data/items/passion_fruit.tres"),
	"pineapple": preload("res://data/items/pineapple.tres"),
	"okra": preload("res://data/items/okra.tres"),
	"peanut": preload("res://data/items/peanut.tres"),
	"cassava": preload("res://data/items/cassava.tres"),
	"garlic": preload("res://data/items/garlic.tres"),
	"broccoli": preload("res://data/items/broccoli.tres"),
	"cauliflower": preload("res://data/items/cauliflower.tres"),
	"winter_strawberry": preload("res://data/items/winter_strawberry.tres"),
	"egg": preload("res://data/items/egg.tres"),
	"egg_large": preload("res://data/items/egg_large.tres"),
	"milk": preload("res://data/items/milk.tres"),
	"milk_large": preload("res://data/items/milk_large.tres"),
	"herbal_tea": preload("res://data/items/herbal_tea.tres"),
	# Histórias de morador (21/12): o chá da Helena na lua cheia.
	"cha_do_luar": preload("res://data/items/cha_do_luar.tres"),
	"fishing_rod": preload("res://data/items/fishing_rod.tres"),
	"lambari": preload("res://data/items/lambari.tres"),
	"tilapia": preload("res://data/items/tilapia.tres"),
	"carpa": preload("res://data/items/carpa.tres"),
	"traira": preload("res://data/items/traira.tres"),
	"bagre": preload("res://data/items/bagre.tres"),
	"tucunare": preload("res://data/items/tucunare.tres"),
	"tucunare_velho": preload("res://data/items/tucunare_velho.tres"),
	"blackberry": preload("res://data/items/blackberry.tres"),
	"dandelion": preload("res://data/items/dandelion.tres"),
	"pitanga": preload("res://data/items/pitanga.tres"),
	"guava": preload("res://data/items/guava.tres"),
	"mushroom": preload("res://data/items/mushroom.tres"),
	"pinhao": preload("res://data/items/pinhao.tres"),
	"lemon_balm": preload("res://data/items/lemon_balm.tres"),
	"pickaxe": preload("res://data/items/pickaxe.tres"),
	"stone": preload("res://data/items/stone.tres"),
	"copper_ore": preload("res://data/items/copper_ore.tres"),
	"iron_ore": preload("res://data/items/iron_ore.tres"),
	"quartz": preload("res://data/items/quartz.tres"),
	"quartz_pendant": preload("res://data/items/quartz_pendant.tres"),
	# Pratos do fogão (Fase 7, Pacote R).
	"sopa_de_nabo": preload("res://data/items/sopa_de_nabo.tres"),
	"omelete": preload("res://data/items/omelete.tres"),
	"pure_de_batata": preload("res://data/items/pure_de_batata.tres"),
	"salada": preload("res://data/items/salada.tres"),
	"pamonha": preload("res://data/items/pamonha.tres"),
	"doce_de_abobora": preload("res://data/items/doce_de_abobora.tres"),
	"peixe_assado": preload("res://data/items/peixe_assado.tres"),
	"pinhao_cozido": preload("res://data/items/pinhao_cozido.tres"),
	# Pacote T: pratos novos, machado, madeira e fibra, e o que sai da bancada.
	"suco_de_pitanga": preload("res://data/items/suco_de_pitanga.tres"),
	"torta_de_morango": preload("res://data/items/torta_de_morango.tres"),
	"caldo_de_peixe": preload("res://data/items/caldo_de_peixe.tres"),
	"refogado_de_couve": preload("res://data/items/refogado_de_couve.tres"),
	"doce_de_goiaba": preload("res://data/items/doce_de_goiaba.tres"),
	"bolo_de_milho": preload("res://data/items/bolo_de_milho.tres"),
	"sopa_de_cogumelo": preload("res://data/items/sopa_de_cogumelo.tres"),
	"moqueca": preload("res://data/items/moqueca.tres"),
	# Lavoura nova: pratos.
	"salada_verde": preload("res://data/items/salada_verde.tres"),
	"feijao_tropeiro": preload("res://data/items/feijao_tropeiro.tres"),
	"quiabo_refogado": preload("res://data/items/quiabo_refogado.tres"),
	"mousse_de_maracuja": preload("res://data/items/mousse_de_maracuja.tres"),
	"brocolis_gratinado": preload("res://data/items/brocolis_gratinado.tres"),
	"pe_de_moleque": preload("res://data/items/pe_de_moleque.tres"),
	"pirao_de_peixe": preload("res://data/items/pirao_de_peixe.tres"),
	"axe": preload("res://data/items/axe.tres"),
	"wood": preload("res://data/items/wood.tres"),
	"fiber": preload("res://data/items/fiber.tres"),
	# Pacote Abrigos (19/12): feno do capim cortado com a foice da Joana.
	"hay": preload("res://data/items/hay.tres"),
	"sickle": preload("res://data/items/sickle.tres"),
	"fertilizer": preload("res://data/items/fertilizer.tres"),
	"sprinkler": preload("res://data/items/sprinkler.tres"),
	# Máquinas de produtos e o que elas fazem.
	"cheese_press": preload("res://data/items/cheese_press.tres"),
	"mayo_machine": preload("res://data/items/mayo_machine.tres"),
	"jelly_pot": preload("res://data/items/jelly_pot.tres"),
	"pickle_barrel": preload("res://data/items/pickle_barrel.tres"),
	"queijo": preload("res://data/items/queijo.tres"),
	"maionese": preload("res://data/items/maionese.tres"),
	"geleia": preload("res://data/items/geleia.tres"),
	"conserva": preload("res://data/items/conserva.tres"),
	# Lavoura nova: máquinas (espremedor, casa de farinha, pilão) e produtos novos.
	"juicer": preload("res://data/items/juicer.tres"),
	"flour_oven": preload("res://data/items/flour_oven.tres"),
	"mortar": preload("res://data/items/mortar.tres"),
	"molho_de_pimenta": preload("res://data/items/molho_de_pimenta.tres"),
	"suco_de_abacaxi": preload("res://data/items/suco_de_abacaxi.tres"),
	"suco_de_maracuja": preload("res://data/items/suco_de_maracuja.tres"),
	"farinha_de_mandioca": preload("res://data/items/farinha_de_mandioca.tres"),
	"pacoca": preload("res://data/items/pacoca.tres"),
	"tempero_pronto": preload("res://data/items/tempero_pronto.tres"),
	# C1: flores, colmeia, méis e hidromel.
	"daisy": preload("res://data/items/daisy.tres"),
	"sunflower": preload("res://data/items/sunflower.tres"),
	"carnation": preload("res://data/items/carnation.tres"),
	"beehive": preload("res://data/items/beehive.tres"),
	"mel_silvestre": preload("res://data/items/mel_silvestre.tres"),
	"mel_margarida": preload("res://data/items/mel_margarida.tres"),
	"mel_girassol": preload("res://data/items/mel_girassol.tres"),
	"mel_cravo": preload("res://data/items/mel_cravo.tres"),
	"hidromel": preload("res://data/items/hidromel.tres"),
	# C3: produtos do porco e da ovelha e o tear.
	"trufa": preload("res://data/items/trufa.tres"),
	"trufa_negra": preload("res://data/items/trufa_negra.tres"),
	"la": preload("res://data/items/la.tres"),
	"la_fina": preload("res://data/items/la_fina.tres"),
	"tecido": preload("res://data/items/tecido.tres"),
	"loom": preload("res://data/items/loom.tres"),
	# C4: iscas novas (rancho do Zeca).
	"isca_rara": preload("res://data/items/isca_rara.tres"),
	"isca_riacho": preload("res://data/items/isca_riacho.tres"),
	"piaba": preload("res://data/items/piaba.tres"),
	"cascudo": preload("res://data/items/cascudo.tres"),
	"mandi": preload("res://data/items/mandi.tres"),
	"jundia": preload("res://data/items/jundia.tres"),
	"dourado": preload("res://data/items/dourado.tres"),
	"pacu": preload("res://data/items/pacu.tres"),
	"piau": preload("res://data/items/piau.tres"),
	"truta": preload("res://data/items/truta.tres"),
	# História 3: o Empório passa a vender café coado e doce de leite (presentes do Rafa e do Elias).
	"cafe_coado": preload("res://data/items/cafe_coado.tres"),
	"doce_de_leite": preload("res://data/items/doce_de_leite.tres"),
	"maca": preload("res://data/items/maca.tres"),
	"acucar": preload("res://data/items/acucar.tres"),
	"erva_do_amor": preload("res://data/items/erva_do_amor.tres"),
	"maca_do_amor": preload("res://data/items/maca_do_amor.tres"),
	"curimbata": preload("res://data/items/curimbata.tres"),
	"bagre_cego": preload("res://data/items/bagre_cego.tres"),
	"enguia_luminosa": preload("res://data/items/enguia_luminosa.tres"),
	"peixe_eco": preload("res://data/items/peixe_eco.tres"),
	# Lendários do Pacote Águas (21/12): o Dourado-Rei (Marina) e a Carpa de Pedra (Joana).
	"dourado_rei": preload("res://data/items/dourado_rei.tres"),
	"carpa_de_pedra": preload("res://data/items/carpa_de_pedra.tres"),
	"bota_velha": preload("res://data/items/bota_velha.tres"),
	"garrafa_com_bilhete": preload("res://data/items/garrafa_com_bilhete.tres"),
	"moeda_antiga_1965": preload("res://data/items/moeda_antiga_1965.tres"),
	"isca_minhoca": preload("res://data/items/isca_minhoca.tres"),
	"isca_cupim": preload("res://data/items/isca_cupim.tres"),
	"scarecrow": preload("res://data/items/scarecrow.tres"),
	# Codex (21/12): o espantalho da Aurora, do galpão do Tião (8 corações). Protege igual ao comum.
	"scarecrow_aurora": preload("res://data/items/scarecrow_aurora.tres"),
	"fence": preload("res://data/items/fence.tres"),
	"bait": preload("res://data/items/bait.tres"),
	"copper_ring": preload("res://data/items/copper_ring.tres"),
	"quartz_amulet": preload("res://data/items/quartz_amulet.tres"),
	"chair": preload("res://data/items/chair.tres"),
	"small_table": preload("res://data/items/small_table.tres"),
	"flower_pot": preload("res://data/items/flower_pot.tres"),
	"wooden_chest": preload("res://data/items/wooden_chest.tres"),
	# Pacote U: mina (minérios, gemas, Pedra Luminosa), processamento e máquinas.
	"glow_stone": preload("res://data/items/glow_stone.tres"),
	"gold_ore": preload("res://data/items/gold_ore.tres"),
	"geode": preload("res://data/items/geode.tres"),
	"amethyst": preload("res://data/items/amethyst.tres"),
	"emerald": preload("res://data/items/emerald.tres"),
	"ruby": preload("res://data/items/ruby.tres"),
	"diamond": preload("res://data/items/diamond.tres"),
	"copper_crushed": preload("res://data/items/copper_crushed.tres"),
	"iron_crushed": preload("res://data/items/iron_crushed.tres"),
	"gold_crushed": preload("res://data/items/gold_crushed.tres"),
	"copper_concentrate": preload("res://data/items/copper_concentrate.tres"),
	"iron_concentrate": preload("res://data/items/iron_concentrate.tres"),
	"gold_concentrate": preload("res://data/items/gold_concentrate.tres"),
	"copper_ingot": preload("res://data/items/copper_ingot.tres"),
	"iron_ingot": preload("res://data/items/iron_ingot.tres"),
	"gold_ingot": preload("res://data/items/gold_ingot.tres"),
	"generator": preload("res://data/items/generator.tres"),
	"drill": preload("res://data/items/drill.tres"),
	"conveyor": preload("res://data/items/conveyor.tres"),
	"crusher": preload("res://data/items/crusher.tres"),
	"washer": preload("res://data/items/washer.tres"),
	"smelter": preload("res://data/items/smelter.tres"),
	# Pacote V: o Golem de pedra (guardado na mochila; posto na fazenda vira um ajudante).
	"golem": preload("res://data/items/golem.tres"),
	# Árvores: bolota (planta uma árvore; cai das grandes).
	"acorn": preload("res://data/items/acorn.tres"),
}
## Calendário (Pacote I): 4 estações de 28 dias, como em Harvest Moon.
const SEASONS: Array[String] = ["spring", "summer", "autumn", "winter"]
const SEASON_NAMES := {"spring": "Primavera", "summer": "Verão", "autumn": "Outono", "winter": "Inverno"}
const DAYS_PER_SEASON := 28
## Clima do dia: "sol", "nublado", "chuva", "tempestade", "neve". Chuva, tempestade e neve regam a lavoura.
const WEATHER_NAMES := {"sol": "Sol", "nublado": "Nublado", "chuva": "Chuva", "tempestade": "Tempestade", "neve": "Neve", "geada": "Geada"}
const WET_WEATHER: Array[String] = ["chuva", "tempestade", "neve"]
## Chance de cada clima por estação (o resto é sol).
const WEATHER_ODDS := {
	"spring": {"chuva": 0.30, "nublado": 0.15},
	"summer": {"chuva": 0.12, "tempestade": 0.08, "nublado": 0.10},
	"autumn": {"chuva": 0.22, "tempestade": 0.05, "nublado": 0.20},
	"winter": {"neve": 0.25, "geada": 0.18, "nublado": 0.20},
}

## Animais à venda no Empório (Pacote G). Ficam no pasto da fazenda.
const ANIMALS := {
	"chicken": preload("res://data/animals/chicken.tres"),
	"cow": preload("res://data/animals/cow.tres"),
	# C3: porco (trufa, fora do inverno) e ovelha (lã a cada 3 dias).
	"pig": preload("res://data/animals/pig.tres"),
	"sheep": preload("res://data/animals/sheep.tres"),
}
## Quantos animais cabem em cada abrigo (sem a melhoria), e o carinho máximo (corações).
const PASTURE_CAPACITY := 4
const MAX_AFFECTION := 5
## Melhorias do Empório (Pacote H). Cada uma leva o alvo ao nível dela e precisa do nível anterior.
## A ordem é a de exibição.
## Melhorias do Empório. Fase 7, Pacote O (ofícios): além das moedas, pedem minérios da Pedreira
## ("materials": item -> quantidade), que saem da mochila na compra.
const UPGRADES := {
	"hoe_2": {"target": "hoe", "level": 2, "price": 500, "name": "Enxada de ferro", "info": "ara 3 células em linha",
		"materials": {"iron_ore": 3}},
	"hoe_3": {"target": "hoe", "level": 3, "price": 1500, "name": "Enxada de ouro", "info": "ara 5 células em linha",
		"materials": {"iron_ore": 5, "quartz": 2}},
	"watering_can_2": {"target": "watering_can", "level": 2, "price": 400, "name": "Regador grande", "info": "rega 3 células em linha",
		"materials": {"copper_ore": 5}},
	"watering_can_3": {"target": "watering_can", "level": 3, "price": 1200, "name": "Regador de ouro", "info": "rega 5 células em linha",
		"materials": {"iron_ore": 5, "quartz": 2}},
	"field_2": {"target": "field", "level": 2, "price": 1200, "name": "Lavoura ampliada", "info": "campo novo abaixo do pasto",
		"materials": {"stone": 20}},
	# Pacote Abrigos (19/12): a ampliação vale para os dois abrigos (galinheiro e curral).
	"pasture_2": {"target": "pasture", "level": 2, "price": 800, "name": "Abrigos maiores", "info": "cabem 8 bichos em cada abrigo",
		"materials": {"stone": 15}},
	"pasture_3": {"target": "pasture", "level": 3, "price": 2500, "name": "Abrigos grandes", "info": "cabem 12 bichos em cada abrigo",
		"materials": {"stone": 30, "copper_ore": 10}},
	# Pacote Abrigos: o curral da Aurora em ruína; reformado, dá para ter vaca, ovelha e porco. Até a
	# Dita chegar (História 3), a Dona Cida contrata a obra.
	"barn_2": {"target": "barn", "level": 2, "price": 1500, "name": "Reforma do curral", "info": "abrigo para vaca, ovelha e porco",
		"materials": {"wood": 40, "stone": 20}},
	# Fase 7, Pacote R: ampliações da casa (o Tião faz a obra; compra-se no Empório).
	"house_2": {"target": "house", "level": 2, "price": 2500, "name": "Cozinha", "info": "fogão a lenha para cozinhar",
		"materials": {"stone": 30, "copper_ore": 10}},
	"house_3": {"target": "house", "level": 3, "price": 6000, "name": "Quarto ampliado", "info": "energia máxima +30",
		"materials": {"iron_ore": 10, "quartz": 3}},
	# Mochila (pedido do desenvolvedor): mais espaços, costurada pela Dona Cida (só moedas).
	"backpack_2": {"target": "backpack", "level": 2, "price": 800, "name": "Mochila média", "info": "18 espaços"},
	"backpack_3": {"target": "backpack", "level": 3, "price": 2500, "name": "Mochila grande", "info": "24 espaços"},
	"backpack_4": {"target": "backpack", "level": 4, "price": 6000, "name": "Mochila de couro", "info": "30 espaços"},
	# Pacote U: picaretas melhores cavam a mina mais rápido (um golpe a menos por nível). Só com a picareta.
	"pickaxe_2": {"target": "pickaxe", "level": 2, "price": 1000, "name": "Picareta de ferro", "info": "um golpe a menos em cada rocha",
		"materials": {"iron_ingot": 5}},
	"pickaxe_3": {"target": "pickaxe", "level": 3, "price": 3000, "name": "Picareta de ouro", "info": "dois golpes a menos em cada rocha",
		"materials": {"gold_ingot": 5, "iron_ingot": 5}},
	# C4: varas do Seu Zeca (rancho). Cada nível alarga a zona verde e segura melhor o peixe; do
	# nível 2 em diante a isca funciona (ROD_LEVELS).
	"fishing_rod_2": {"target": "fishing_rod", "level": 2, "price": 600, "name": "Vara de bambu", "info": "zona verde maior e usa isca",
		"materials": {"copper_ore": 3}},
	"fishing_rod_3": {"target": "fishing_rod", "level": 3, "price": 1500, "name": "Vara de fibra", "info": "zona bem maior; o peixe escapa devagar",
		"materials": {"iron_ore": 5}},
	"fishing_rod_4": {"target": "fishing_rod", "level": 4, "price": 4000, "name": "Vara do mestre", "info": "a vara mais mansa do vale",
		"materials": {"iron_ore": 5, "quartz": 2}},
	# D2: estábulo (a leste do pasto). O cavalo vem quando você usa o estábulo pela primeira vez.
	"stable_2": {"target": "stable", "level": 2, "price": 4000, "name": "Estábulo", "info": "ganha um cavalo para andar rápido",
		"materials": {"stone": 40, "iron_ore": 5}},
	# C2: estufa (o Tião ergue na hora, no canto sudeste da fazenda). Nível 1 = só o terreno.
	"greenhouse_2": {"target": "greenhouse", "level": 2, "price": 7000, "name": "Estufa", "info": "planta qualquer semente o ano todo",
		"materials": {"stone": 60, "iron_ore": 10, "quartz": 4}},
}
## Mochila limitada: cada tipo de item ocupa um espaço (a pilha não tem limite); ferramentas não
## ocupam. Cresce com as compras no Empório. O baú de casa guarda o que não cabe (sem limite).
const BACKPACK_SLOTS := {1: 12, 2: 18, 3: 24, 4: 30}
const FULL_BACKPACK := "Mochila cheia! Venda, guarde no baú de casa ou compre uma mochila maior."
const HOUSE_CHEST_CELL := Vector2i(8, 2)
## Casa (Pacote R): fogão no nível 2; estante e +30 de energia máxima no nível 3.
const HOUSE_STOVE_CELL := Vector2i(5, 2)
const HOUSE_SHELF_CELLS: Array[Vector2i] = [Vector2i(2, 2), Vector2i(3, 2)]
const HOUSE_ENERGY_BONUS := 30
## Receitas do fogão: prato -> ingredientes, energia ao comer e efeitos ("buffs", valem até dormir;
## ver BUFFS). O prato vende (preço no .tres) e pode virar presente. Cozinhar não gasta energia.
## Pacote T: só se cozinha o que já aprendeu (ver RECIPE_SOURCES).
const RECIPES := {
	"sopa_de_nabo": {"ingredients": {"turnip": 2}, "energy": 20, "buffs": []},
	"omelete": {"ingredients": {"egg": 2}, "energy": 25, "buffs": ["tool"]},
	"salada": {"ingredients": {"carrot": 1, "tomato": 1}, "energy": 30, "buffs": ["speed"]},
	"pure_de_batata": {"ingredients": {"potato": 2, "milk": 1}, "energy": 35, "buffs": ["max_energy"]},
	"pamonha": {"ingredients": {"corn": 2, "milk": 1}, "energy": 40, "buffs": ["max_energy", "tool"]},
	"doce_de_abobora": {"ingredients": {"pumpkin": 1, "milk": 1}, "energy": 45, "buffs": ["affinity"]},
	"peixe_assado": {"ingredients": {"tilapia": 1}, "energy": 30, "buffs": ["luck"]},
	"pinhao_cozido": {"ingredients": {"pinhao": 3}, "energy": 30, "buffs": ["cure"]},
	"cha_do_luar": {"ingredients": {"lemon_balm": 2}, "energy": 20, "buffs": ["max_energy"]},
	"suco_de_pitanga": {"ingredients": {"pitanga": 2}, "energy": 15, "buffs": ["speed"]},
	"torta_de_morango": {"ingredients": {"strawberry": 2, "egg": 1, "milk": 1}, "energy": 40, "buffs": ["charisma"]},
	"caldo_de_peixe": {"ingredients": {"lambari": 2, "potato": 1}, "energy": 35, "buffs": ["luck"]},
	"refogado_de_couve": {"ingredients": {"kale": 2, "spinach": 1}, "energy": 30, "buffs": ["tool"]},
	"doce_de_goiaba": {"ingredients": {"guava": 2, "milk": 1}, "energy": 30, "buffs": ["affinity"]},
	"bolo_de_milho": {"ingredients": {"corn": 2, "egg": 1, "milk": 1}, "energy": 45, "buffs": ["max_energy", "speed"]},
	"sopa_de_cogumelo": {"ingredients": {"mushroom": 2, "milk": 1}, "energy": 30, "buffs": ["cure"]},
	"moqueca": {"ingredients": {"traira": 1, "tomato": 1, "milk": 1}, "energy": 60, "buffs": ["luck", "charisma"]},
	# Lavoura nova.
	"salada_verde": {"ingredients": {"lettuce": 2, "tomato": 1}, "energy": 30, "buffs": ["speed"]},
	"feijao_tropeiro": {"ingredients": {"green_bean": 2, "farinha_de_mandioca": 1, "egg": 1}, "energy": 60, "buffs": ["max_energy", "tool"]},
	"quiabo_refogado": {"ingredients": {"okra": 3, "chili": 1}, "energy": 35, "buffs": ["luck"]},
	"mousse_de_maracuja": {"ingredients": {"passion_fruit": 2, "milk": 1}, "energy": 35, "buffs": ["charisma"]},
	"brocolis_gratinado": {"ingredients": {"broccoli": 1, "queijo": 1}, "energy": 45, "buffs": ["affinity"]},
	"pe_de_moleque": {"ingredients": {"peanut": 3, "mel_silvestre": 1}, "energy": 40, "buffs": ["speed", "max_energy"]},
	"pirao_de_peixe": {"ingredients": {"tilapia": 2, "farinha_de_mandioca": 1}, "energy": 50, "buffs": ["luck", "cure"]},
}
## Efeitos das comidas (Pacote T). Valem até o fim do dia (dormir ou desmaiar); comer de novo o
## mesmo efeito não soma. "cure" age na hora (cura a gripe) e não fica na lista.
const BUFFS := {
	"speed": {"name": "Pé ligeiro", "info": "anda 25% mais rápido"},
	"tool": {"name": "Braço forte", "info": "ferramentas gastam metade da energia"},
	"luck": {"name": "Sortudo", "info": "mais sorte na pesca, na Pedreira, no mato e na lenha"},
	"max_energy": {"name": "Disposição", "info": "+30 de energia máxima hoje"},
	"cure": {"name": "Saúde", "info": "cura a gripe"},
	"affinity": {"name": "Simpatia", "info": "amizade sobe 50% mais rápido"},
	"charisma": {"name": "Lábia", "info": "10% de desconto no Empório"},
}
const BUFF_SPEED := 1.25
const BUFF_MAX_ENERGY := 30
const BUFF_AFFINITY := 1.5
const BUFF_DISCOUNT := 0.9
## O livro-caixa (História 2): desconto de freguesia de confiança nas compras.
const FREGUESIA_DISCOUNT := 0.95
## Sorte: chance de vir um a mais (minério, coleta, lenha) e peso dobrado dos peixes raros.
const LUCK_EXTRA_CHANCE := 0.3
const RARE_FISH_WEIGHT := 15

## Bancada (Pacote T): o que se fabrica, com os materiais e quantos saem de uma vez.
const CRAFT_RECIPES := {
	"maca_do_amor": {"materials": {"maca": 1, "acucar": 1, "erva_do_amor": 1}, "amount": 1},
	"fence": {"materials": {"wood": 2}, "amount": 2},
	"fertilizer": {"materials": {"fiber": 3}, "amount": 2},
	"bait": {"materials": {"fiber": 1}, "amount": 3},
	"scarecrow": {"materials": {"wood": 5, "fiber": 5}, "amount": 1},
	"sprinkler": {"materials": {"copper_ore": 2, "iron_ore": 1, "wood": 2}, "amount": 1},
	"copper_ring": {"materials": {"copper_ore": 5, "fiber": 2}, "amount": 1},
	"quartz_amulet": {"materials": {"quartz": 2, "iron_ore": 2, "fiber": 2}, "amount": 1},
	"chair": {"materials": {"wood": 6}, "amount": 1},
	"small_table": {"materials": {"wood": 8, "stone": 2}, "amount": 1},
	"flower_pot": {"materials": {"stone": 4, "fiber": 2}, "amount": 1},
	"wooden_chest": {"materials": {"wood": 15, "copper_ore": 2}, "amount": 1},
	# Máquinas de produtos (livros no Empório).
	"jelly_pot": {"materials": {"wood": 10, "stone": 15}, "amount": 1},
	# C1: colmeia (livro no Empório; também vendida pronta).
	"beehive": {"materials": {"wood": 20, "fiber": 10, "copper_ore": 2}, "amount": 1},
	# C3: tear (livro no Empório): lã vira tecido.
	"loom": {"materials": {"wood": 30, "fiber": 20, "iron_ore": 2}, "amount": 1},
	"pickle_barrel": {"materials": {"wood": 25, "fiber": 10}, "amount": 1},
	"mayo_machine": {"materials": {"wood": 10, "stone": 10, "copper_ore": 3}, "amount": 1},
	"cheese_press": {"materials": {"wood": 20, "stone": 20, "copper_ore": 5}, "amount": 1},
	# Lavoura nova: palha contra a geada e as máquinas dos produtos novos.
	"mulch": {"materials": {"fiber": 2}, "amount": 4},
	"juicer": {"materials": {"wood": 15, "stone": 5, "copper_ore": 3}, "amount": 1},
	"flour_oven": {"materials": {"stone": 30, "wood": 20, "iron_ore": 2}, "amount": 1},
	"mortar": {"materials": {"wood": 8, "stone": 10}, "amount": 1},
	# Pacote U: máquinas da mina.
	"generator": {"materials": {"iron_ore": 5, "copper_ore": 5, "glow_stone": 3}, "amount": 1},
	"conveyor": {"materials": {"copper_ore": 2, "stone": 4}, "amount": 4},
	"drill": {"materials": {"iron_ore": 8, "copper_ore": 4, "glow_stone": 2}, "amount": 1},
	"crusher": {"materials": {"stone": 20, "iron_ore": 6}, "amount": 1},
	"washer": {"materials": {"iron_ore": 6, "copper_ore": 6, "wood": 10}, "amount": 1},
	"smelter": {"materials": {"stone": 30, "iron_ore": 10, "glow_stone": 5}, "amount": 1},
	# Pacote V: o Golem (lingotes das máquinas, núcleo de Pedra Luminosa e uma ametista de olho).
	"golem": {"materials": {"stone": 30, "iron_ingot": 4, "copper_ingot": 4, "glow_stone": 5, "amethyst": 1}, "amount": 1},
}
## Para que serve cada coisa da bancada (inventário e bancada).
const CRAFT_INFO := {
	"maca_do_amor": "Na mão, ofereça a um bicho adulto que tenha par do outro sexo: um filhote nasce em 3 dias.",
	"loom": "Ponha na fazenda ou em casa: lã vira tecido em 8 horas (lã fina: tecido de ouro).",
	"beehive": "Ponha na fazenda: dá mel a cada 3 dias (menos no inverno). Flores maduras a até 3 células mudam o mel.",
	"fence": "Cerca de madeira para enfeitar ou fechar um canto da fazenda.",
	"fertilizer": "Use na terra arada: a planta cresce mais rápido até a colheita.",
	"bait": "Na mochila, o peixe morde mais rápido e vem peixe melhor. Gasta uma por peixe.",
	"scarecrow": "Ponha na fazenda: os corvos não chegam a %d células dele.",
	"scarecrow_aurora": "O espantalho de pano florido da Aurora. Ponha na fazenda: os corvos não chegam a %d células dele.",
	"sprinkler": "Ponha na fazenda: rega sozinho as 8 células em volta toda manhã.",
	"copper_ring": "Na mochila: as ferramentas gastam 1 de energia a menos.",
	"quartz_amulet": "Na mochila: mais sorte na pesca, na Pedreira, no mato e na lenha.",
	"chair": "Móvel para a casa ou a fazenda.",
	"small_table": "Móvel para a casa ou a fazenda.",
	"flower_pot": "Enfeite para a casa ou a fazenda.",
	"jelly_pot": "Ponha na fazenda ou em casa: frutas viram geleia (rende mais que vender a fruta).",
	"pickle_barrel": "Ponha na fazenda ou em casa: legumes viram conserva (rende mais que vender o legume).",
	"mayo_machine": "Ponha na fazenda ou em casa: ovo vira maionese caseira (ovo grande dá maionese de ouro).",
	"cheese_press": "Ponha na fazenda ou em casa: leite vira queijo minas (leite especial dá queijo de ouro).",
	"mulch": "Palha: use na terra arada antes da geada. A planta coberta não perde qualidade no frio (vale até a colheita).",
	"juicer": "Ponha na fazenda ou em casa: abacaxi vira suco de abacaxi; maracujá vira suco de maracujá.",
	"flour_oven": "Ponha na fazenda: mandioca vira farinha de mandioca; amendoim vira paçoca.",
	"mortar": "Ponha na fazenda ou em casa: alho vira tempero pronto.",
	"wooden_chest": "Baú para pôr na casa, na fazenda ou na mina: abre o mesmo baú de casa (e recebe o que as máquinas mandam).",
	"generator": "Máquina da mina: queima Pedra Luminosa e dá energia às máquinas a até %d células.",
	"conveyor": "Esteira da mina: leva um item por vez na direção da seta. Usar gira; picareta recolhe.",
	"drill": "Máquina da mina: em cima de uma jazida, tira minério sozinha (precisa de energia).",
	"crusher": "Máquina da mina: mói minério (e abre geodos). Precisa de energia.",
	"washer": "Máquina da mina: lava o minério moído e vira concentrado. Precisa de energia.",
	"smelter": "Máquina da mina: funde o concentrado em lingote. Precisa de energia.",
	"golem": "Ajudante da fazenda: ponha no gramado e programe com blocos (arar, plantar, regar, colher, cuidar dos bichos). Trabalha com Pedra Luminosa.",
}
## Objetos que se põem no chão (segure e Usar numa célula livre à frente): onde podem ficar.
## Machado ou picareta na mão, Usar no objeto o devolve para a mochila.
const PLACEABLES := {
	"fence": ["farm"], "scarecrow": ["farm"], "scarecrow_aurora": ["farm"], "sprinkler": ["farm"],
	"chair": ["house", "farm"], "small_table": ["house", "farm"], "flower_pot": ["house", "farm"],
	"wooden_chest": ["house", "farm", "mine"],
	"cheese_press": ["farm", "house"], "mayo_machine": ["farm", "house"], "jelly_pot": ["farm", "house"], "pickle_barrel": ["farm", "house"],
	"beehive": ["farm"], "loom": ["farm", "house"],
	"juicer": ["farm", "house"], "flour_oven": ["farm"], "mortar": ["farm", "house"],
}
const PLACED_TEXTURES := {
	"fence": preload("res://assets/craft/fence_2x.png"), "scarecrow": preload("res://assets/craft/scarecrow_2x.png"),
	"scarecrow_aurora": preload("res://assets/craft/scarecrow_aurora_2x.png"),
	"sprinkler": preload("res://assets/craft/sprinkler_2x.png"), "chair": preload("res://assets/craft/chair_2x.png"),
	"small_table": preload("res://assets/craft/small_table_2x.png"), "flower_pot": preload("res://assets/craft/flower_pot_2x.png"),
	"wooden_chest": preload("res://assets/interior/bau.png"),
	"cheese_press": preload("res://assets/craft/cheese_press.png"), "mayo_machine": preload("res://assets/craft/mayo_machine.png"),
	"jelly_pot": preload("res://assets/craft/jelly_pot.png"), "pickle_barrel": preload("res://assets/craft/pickle_barrel.png"),
	"beehive": preload("res://assets/craft/beehive.png"), "loom": preload("res://assets/craft/loom.png"),
	"juicer": preload("res://assets/craft/juicer.png"), "flour_oven": preload("res://assets/craft/flour_oven.png"),
	"mortar": preload("res://assets/craft/mortar.png"),
}
## Objetos postos com arte 2x (o dobro do tamanho no mundo, desenhados em 0.5) que não animam.
## 04/12: cadeira, cerca, vaso e espantalho do Codex; 05/12: mesinha e irrigador (jatos: SprinklerVisual).
const PLACED_HD := ["wooden_chest", "juicer", "flour_oven", "mortar", "chair", "fence", "flower_pot", "scarecrow", "scarecrow_aurora", "small_table", "sprinkler"]

## Máquinas de produtos (passo 2 do plano): postas no chão, recebem o insumo e, depois de "minutes"
## de jogo, o produto fica pronto para pegar. "inputs": insumo -> [quantidade, qualidade forçada ("" =
## a do insumo)]. "value": nas que aceitam vários insumos, a quantidade é a que soma esse valor de
## venda (preço normal), no mínimo 1 — legume barato precisa de mais, abóbora de um só.
const ARTISAN := {
	"cheese_press": {"output": "queijo", "minutes": 360, "inputs": {"milk": [1, ""], "milk_large": [1, "ouro"], "chili": [3, ""]},
		# Lavoura nova: pimenta na prensa vira molho de pimenta.
		"outputs": {"chili": "molho_de_pimenta"}},
	"mayo_machine": {"output": "maionese", "minutes": 180, "inputs": {"egg": [1, ""], "egg_large": [1, "ouro"]}},
	"jelly_pot": {"output": "geleia", "minutes": 960, "value": 100,
		"inputs": {"strawberry": [0, ""], "watermelon": [0, ""], "blackberry": [0, ""], "pitanga": [0, ""], "guava": [0, ""],
			"passion_fruit": [0, ""], "winter_strawberry": [0, ""]}},
	"pickle_barrel": {"output": "conserva", "minutes": 1440, "value": 120,
		"inputs": {"turnip": [0, ""], "potato": [0, ""], "carrot": [0, ""], "tomato": [0, ""], "corn": [0, ""], "pumpkin": [0, ""],
			"sweet_potato": [0, ""], "kale": [0, ""], "spinach": [0, ""],
			"lettuce": [0, ""], "green_bean": [0, ""], "chili": [0, ""], "okra": [0, ""], "broccoli": [0, ""],
			"mel_silvestre": [1, ""], "mel_margarida": [1, ""], "mel_girassol": [1, ""], "mel_cravo": [1, ""]},
		# C1: mel no barril vira hidromel (o resto, conserva).
		"outputs": {"mel_silvestre": "hidromel", "mel_margarida": "hidromel", "mel_girassol": "hidromel", "mel_cravo": "hidromel"}},
	# C1: colmeia. Sem insumo ("auto"): trabalha sozinha e recomeça ao pegar o mel; para no inverno.
	# O mel sai da flor madura mais próxima (HONEY_FLOWERS, até HIVE_RADIUS células), conferida toda manhã.
	"beehive": {"output": "mel_silvestre", "minutes": 3 * 1440, "inputs": {}, "auto": true},
	# C3: tear. Lã fina sai como tecido de ouro.
	"loom": {"output": "tecido", "minutes": 480, "inputs": {"la": [1, ""], "la_fina": [1, "ouro"]}},
	# Lavoura nova: espremedor (sucos), casa de farinha (farinha e paçoca) e pilão (tempero).
	"juicer": {"output": "suco_de_abacaxi", "minutes": 240, "inputs": {"pineapple": [1, ""], "passion_fruit": [2, ""]},
		"outputs": {"passion_fruit": "suco_de_maracuja"}},
	"flour_oven": {"output": "farinha_de_mandioca", "minutes": 720, "inputs": {"cassava": [1, ""], "peanut": [3, ""]},
		"outputs": {"peanut": "pacoca"}},
	"mortar": {"output": "tempero_pronto", "minutes": 180, "inputs": {"garlic": [1, ""], "enguia_luminosa": [1, ""]},
		# Pacote Águas: a enguia-luminosa no pilão dá Pedra Luminosa.
		"outputs": {"enguia_luminosa": "glow_stone"}},
}
## Produtos das máquinas (têm qualidade).
const ARTISAN_PRODUCTS := ["queijo", "maionese", "geleia", "conserva", "hidromel", "tecido", "mel_silvestre", "mel_margarida", "mel_girassol", "mel_cravo",
	"molho_de_pimenta", "suco_de_abacaxi", "suco_de_maracuja", "farinha_de_mandioca", "pacoca", "tempero_pronto"]
## C1: flor (cultura madura) -> mel. Sem flor por perto: mel silvestre.
const HONEY_FLOWERS := {"daisy": "mel_margarida", "sunflower": "mel_girassol", "carnation": "mel_cravo"}
const HIVE_RADIUS := 3
const HIVE_OFF_SEASON := "winter"


## Produto da máquina para este insumo (o barril faz hidromel com mel).
static func artisan_output(machine: String, item_id: String) -> String:
	var spec: Dictionary = ARTISAN.get(machine, {})
	return String(spec.get("outputs", {}).get(base_of(item_id), spec.get("output", "")))


## Produtos que a máquina pode fazer (para validar o save).
static func artisan_outputs(machine: String) -> Array:
	var spec: Dictionary = ARTISAN.get(machine, {})
	var out := [String(spec.get("output", ""))]
	out.append_array(spec.get("outputs", {}).values())
	if spec.get("auto", false):
		out.append_array(HONEY_FLOWERS.values())
	return out


static func is_artisan(item_id: String) -> bool:
	return ARTISAN.has(item_id)


## Quanto do insumo (qualquer qualidade) a máquina pede de uma vez (0 = não aceita).
static func artisan_amount(machine: String, item_id: String) -> int:
	var spec: Dictionary = ARTISAN.get(machine, {})
	var base := base_of(item_id)
	if not spec.get("inputs", {}).has(base):
		return 0
	var fixed := int(spec["inputs"][base][0])
	if fixed > 0:
		return fixed
	return maxi(1, ceili(float(spec["value"]) / float(get_item(base).sell_price)))


## Qualidade do produto feito com o insumo.
static func artisan_quality(machine: String, item_id: String) -> String:
	var forced := String(ARTISAN[machine]["inputs"][base_of(item_id)][1])
	return forced if forced != "" else quality_of(item_id)


## "aceita: leite, leite grande" (para a tela da máquina e o livro).
static func artisan_inputs_text(machine: String) -> String:
	if ARTISAN[machine].get("auto", false):
		return "trabalha sozinha (flores por perto mudam o mel; para no inverno)"
	var names := PackedStringArray()
	for item_id: String in ARTISAN[machine]["inputs"]:
		names.append(item_name(item_id).to_lower())
	return "aceita: " + ", ".join(names)


## Duração curta: "45 min", "3h", "1 dia e 2h".
static func duration_text(minutes: int) -> String:
	if minutes < 60:
		return "%d min" % maxi(1, minutes)
	var days := minutes / 1440
	var hours := ceili((minutes % 1440) / 60.0)
	if hours == 24:
		days += 1
		hours = 0
	if days == 0:
		return "%dh" % hours
	var day_part := "1 dia" if days == 1 else "%d dias" % days
	return day_part if hours == 0 else "%s e %dh" % [day_part, hours]
const FERTILIZER := "fertilizer"
## Lavoura nova: palha na terra protege da geada (dias de "geada" no inverno: planta não resistente e
## sem palha fica marcada e a colheita sai sem qualidade).
const MULCH := "mulch"
const FROST_WEATHER := "geada"
const BAIT := "bait"
const BAIT_WAIT := 0.5
const SPRINKLER := "sprinkler"
const SCARECROW := "scarecrow"
## Tudo o que espanta corvo (o comum e o da Aurora).
const SCARECROWS: Array[String] = ["scarecrow", "scarecrow_aurora"]
const SCARECROW_RADIUS := 4
## Corvos: com CROW_MIN_CROPS ou mais plantas sem espantalho por perto, à noite um corvo pode
## comer uma (chance CROW_CHANCE).
const CROW_MIN_CROPS := 10
const CROW_CHANCE := 0.5
## Acessórios: valem enquanto estão na mochila (um basta).
const RING := "copper_ring"
const AMULET := "quartz_amulet"
const WORKBENCH_CELL := Vector2i(24, 4)

## Como se aprende cada receita (fogão e bancada). "type":
##   start: já se sabe; tv: programa "Cozinha do Vale" na TV aos domingos (na ordem de TV_RECIPES);
##   friend: o morador ensina na conversa ao chegar aos corações; milestone: ao completar uma marca
##   do diário (categoria, total, item opcional); book: livro à venda no Empório.
const RECIPE_SOURCES := {
	# Histórias de morador (21/12): a Helena ensina na noite de lua cheia.
	"cha_do_luar": {"type": "quest", "quest": "cha_lua_cheia"},
	"sopa_de_nabo": {"type": "start"}, "omelete": {"type": "start"}, "salada": {"type": "start"},
	"fence": {"type": "start"}, "fertilizer": {"type": "start"}, "maca_do_amor": {"type": "start"},
	"pure_de_batata": {"type": "tv"}, "pamonha": {"type": "tv"}, "caldo_de_peixe": {"type": "tv"},
	"doce_de_abobora": {"type": "tv"}, "bolo_de_milho": {"type": "tv"},
	"torta_de_morango": {"type": "friend", "npc": "cida", "hearts": 2,
		"line": "Você é de casa já, então lá vai: a receita da minha torta de morango. Não espalha, hein?"},
	"suco_de_pitanga": {"type": "friend", "npc": "lina", "hearts": 2,
		"line": "O vovô me ensinou a fazer suco de pitanga! Toma, eu escrevi a receita pra você. Com letra bonita!"},
	"sprinkler": {"type": "friend", "npc": "tiao", "hearts": 3,
		"line": "No meu tempo eu fiz um irrigador com cano de cobre que molhava a horta sozinho. Anota aí como se faz."},
	"doce_de_goiaba": {"type": "friend", "npc": "helena", "hearts": 2,
		"line": "Trouxe da cidade a receita de doce de goiaba da minha avó. Quero que fique com você."},
	"sopa_de_cogumelo": {"type": "friend", "npc": "helena", "hearts": 4,
		"line": "Sopa de cogumelo com leite: é o que eu faço quando alguém pega gripe. Guarda essa receita."},
	"bait": {"type": "milestone", "category": "caught", "target": 1},
	"peixe_assado": {"type": "milestone", "category": "caught", "target": 5},
	"scarecrow": {"type": "milestone", "category": "harvested", "target": 15},
	"pinhao_cozido": {"type": "milestone", "category": "foraged", "target": 5},
	"copper_ring": {"type": "milestone", "category": "mined", "target": 15},
	"quartz_amulet": {"type": "milestone", "category": "mined", "item": "quartz", "target": 1},
	"refogado_de_couve": {"type": "milestone", "category": "cooked", "target": 3},
	"chair": {"type": "book", "price": 150}, "small_table": {"type": "book", "price": 200},
	"flower_pot": {"type": "book", "price": 120}, "wooden_chest": {"type": "book", "price": 400},
	"moqueca": {"type": "book", "price": 600},
	# Máquinas de produtos.
	"jelly_pot": {"type": "book", "price": 300}, "pickle_barrel": {"type": "book", "price": 350}, "beehive": {"type": "book", "price": 400}, "loom": {"type": "book", "price": 450},
	"mayo_machine": {"type": "book", "price": 400}, "cheese_press": {"type": "book", "price": 600},
	# Lavoura nova: palha desde o começo; máquinas e o feijão tropeiro em livro; pratos pela TV,
	# amizade e marcos.
	"mulch": {"type": "start"},
	"juicer": {"type": "book", "price": 350}, "flour_oven": {"type": "book", "price": 500}, "mortar": {"type": "book", "price": 200},
	"feijao_tropeiro": {"type": "book", "price": 500},
	"salada_verde": {"type": "tv"}, "quiabo_refogado": {"type": "tv"},
	"mousse_de_maracuja": {"type": "friend", "npc": "cida", "hearts": 3,
		"line": "Mousse de maracujá é o doce que mais sai na minha mesa de domingo. Toma a receita, mas faz caprichado!"},
	"brocolis_gratinado": {"type": "friend", "npc": "helena", "hearts": 3,
		"line": "Brócolis gratinado com queijo minas: aprendi numa pensão da cidade e nunca mais esqueci."},
	"pe_de_moleque": {"type": "friend", "npc": "lina", "hearts": 3,
		"line": "A vovó deixou eu copiar a receita de pé de moleque! Precisa de amendoim e mel, viu?"},
	"pirao_de_peixe": {"type": "milestone", "category": "cooked", "target": 8},
	# Pacote U: as máquinas se aprendem descendo a mina.
	"generator": {"type": "milestone", "category": "mined", "item": "glow_stone", "target": 1},
	"conveyor": {"type": "milestone", "category": "mine_floor", "target": 3},
	"drill": {"type": "milestone", "category": "mine_floor", "target": 5},
	"crusher": {"type": "milestone", "category": "mine_floor", "target": 5},
	"washer": {"type": "milestone", "category": "mine_floor", "target": 8},
	"smelter": {"type": "milestone", "category": "mine_floor", "target": 10},
	# História 5 (20/12): o Golem se aprende com o caderno do Bastião (andar 12), quando a Joana forja
	# as juntas (quest "caderno_bastiao"); mais golens nos andares de GOLEM_FLOORS.
	"golem": {"type": "quest", "quest": "caderno_bastiao"},
}
const TV_RECIPES: Array[String] = ["pure_de_batata", "pamonha", "caldo_de_peixe", "doce_de_abobora", "bolo_de_milho", "salada_verde", "quiabo_refogado"]
const TV_COOKING_SHOW := "Cozinha do Vale"
## Dia da semana do programa: dias 7, 14, 21, 28... (domingo).
const TV_COOKING_WEEKDAY := 0
## Dica das marcas: [uma vez, várias (%d)].
const MILESTONE_TEXT := {"caught": ["pesque o primeiro peixe", "pesque %d peixes"], "harvested": ["colha algo", "colha %d vezes"],
	"foraged": ["colete algo no mato", "colete %d coisas no mato"], "mined": ["quebre uma pedra", "quebre %d pedras na Pedreira"],
	"cooked": ["cozinhe um prato", "cozinhe %d pratos"], "mine_floor": ["chegue ao andar 1 da mina", "chegue ao andar %d da mina"]}

## Lenha e mato da fazenda (Pacote T): nascem no gramado todo dia e ficam até alguém tirar.
## "tool": "" = com qualquer coisa na mão; "axe" = só com o machado. Cada golpe gasta "energy".
const AXE := "axe"
const DEBRIS := {
	"weeds": {"name": "Mato", "tool": "", "hits": 1, "drop": "fiber", "amount": 1, "energy": 1, "weight": 50, "frame": 0},
	"branch": {"name": "Galho", "tool": "axe", "hits": 1, "drop": "wood", "amount": 2, "energy": 2, "weight": 35, "frame": 1},
	"stump": {"name": "Toco", "tool": "axe", "hits": 3, "drop": "wood", "amount": 5, "energy": 3, "weight": 15, "frame": 2},
}
const DEBRIS_MAPS := ["farm"]
## Árvores (todas as do cenário e as plantadas): ciclo de vida e corte com o machado.
## Uma bolota no chão (caída de uma árvore grande ou plantada pelo jogador; não precisa regar) vira
## broto em TREE_STAGE_DAYS dias, árvore média em mais TREE_STAGE_DAYS e árvore grande em mais
## TREE_STAGE_DAYS. Estágios: "bolota" (pega com Usar), "broto", "media" e "grande" (as duas últimas
## bloqueiam a passagem). As árvores do cenário já nascem prontas (grande ou média, conforme o desenho)
## e não mudam; as plantadas crescem.
## Corte: "hits" golpes de machado (cada um gasta "energy"), dá "wood" madeiras e de acorns[0] a
## acorns[1] bolotas. A grande cortada na fazenda deixa um toco (lenha, DEBRIS "stump").
const ACORN := "acorn"
const TREE_MAPS := ["farm", "village", "quarry", "road"]
## Onde se planta bolota e onde a árvore grande solta bolota sozinha (a vila tem a agenda dos moradores:
## lá a árvore do cenário cortada só volta como bolota no mesmo lugar).
const TREE_PLANT_MAPS := ["farm", "quarry", "road"]
const TREE_STAGE_DAYS := 2
const TREE_STAGES := ["bolota", "broto", "media", "grande"]
const TREE_CUT := {
	"broto": {"name": "Broto", "hits": 1, "energy": 1, "wood": 0, "acorns": [0, 0]},
	"media": {"name": "Árvore média", "hits": 3, "energy": 2, "wood": 3, "acorns": [0, 1]},
	"grande": {"name": "Árvore grande", "hits": 5, "energy": 3, "wood": 7, "acorns": [1, 2]},
}
## Bolota que cai sozinha: chance por árvore grande por dia, até TREE_SEED_RADIUS células dela;
## no máximo TREE_WILD_MAX árvores nascidas sozinhas por mapa.
const TREE_SEED_CHANCE := 0.15
const TREE_SEED_RADIUS := 3
const TREE_WILD_MAX := 8


## Estágio de uma árvore plantada pela idade em dias.
static func tree_stage_for_age(age: int) -> String:
	return TREE_STAGES[clampi(age / TREE_STAGE_DAYS, 0, TREE_STAGES.size() - 1)]
const DEBRIS_FIRST_DAY := 8
const DEBRIS_PER_DAY := 3
const DEBRIS_MAX := 14
## Nível máximo de cada alvo de melhoria.
const UPGRADE_MAX := {"hoe": 3, "watering_can": 3, "pasture": 3, "barn": 2, "field": 2, "house": 3, "backpack": 4, "pickaxe": 3, "greenhouse": 2, "fishing_rod": 4, "stable": 2}
## Melhorias que só aparecem com a ferramenta comprada (flag).
const UPGRADE_NEEDS_FLAG := {"pickaxe": "pickaxe", "fishing_rod": "fishing_rod"}
## Lavoura ampliada (Pacote H-06): campo novo a sudeste, no gramado abaixo do pasto (o lado direito
## do campo original é a estrada). Viram campo as células sem obstáculo, caminho ou água.
const FIELD_EXPANSION := Rect2i(18, 13, 8, 4)
## Células em linha que a enxada/regador alcançam por nível (a energia é a de um uso só).
const TOOL_REACH := {1: 1, 2: 3, 3: 5}
## Pacote Abrigos (19/12): bichos por abrigo (galinheiro ou curral) em cada nível da ampliação.
const PASTURE_CAPACITY_BY_LEVEL := {1: 4, 2: 8, 3: 12}
## Abrigos dos animais (Pacote Abrigos, roteiro "Animais: onde dormem e quem vende"): quem mora em
## cada um e o mapa de dentro. O galinheiro reabre com a Pipoca do Seu Tião; o curral, com a reforma.
const SHELTERS := {
	"galinheiro": {"name": "Galinheiro", "kinds": ["chicken"], "map": "galinheiro"},
	"curral": {"name": "Curral", "kinds": ["cow", "sheep", "pig"], "map": "curral"},
}
## Rotina: em dia seco, fora do inverno, os bichos ficam no pasto do começo do dia (6h, quando o
## jogador acorda) às 18h; no resto, dentro.
const ANIMALS_OUT_FROM := 360
const ANIMALS_OUT_TO := 1080
## Bicho grande é encomenda (a Cida liga para a cidade): chega no sábado seguinte, na porteira.
const ANIMAL_ORDER_WEEKDAY := 6
## Foice (Joana) no mato: feno em vez de fibra.
const SICKLE := "sickle"
const HAY := "hay"
const SICKLE_HAY := 2
const NPCS := {
	"tiao": preload("res://data/npcs/tiao.tres"),
	"lina": preload("res://data/npcs/lina.tres"),
	"cida": preload("res://data/npcs/cida.tres"),
	"helena": preload("res://data/npcs/helena.tres"),
	# B1: pescador, ferreira e o filho dela (dados completos no .tres: agenda, aniversário, quadro).
	"zeca": preload("res://data/npcs/zeca.tres"),
	"joana": preload("res://data/npcs/joana.tres"),
	"juca": preload("res://data/npcs/juca.tres"),
	# D1: chegam no começo do ano 2 (arrives_year), avisados por carta.
	"rosa": preload("res://data/npcs/rosa.tres"),
	"tonho": preload("res://data/npcs/tonho.tres"),
	# História 3 (19/12): chegam no Ano 1 pela história (arrives_day / arrives_flag), com carta.
	"dita": preload("res://data/npcs/dita.tres"),
	"marina": preload("res://data/npcs/marina.tres"),
	"elias": preload("res://data/npcs/elias.tres"),
	"rafa": preload("res://data/npcs/rafa.tres"),
	# Ano 2 (20/12): a Enfermeira Bia (Posto de Saúde) e o Dr. Valter, que só visita (VISITORS).
	"bia": preload("res://data/npcs/bia.tres"),
	"valter": preload("res://data/npcs/valter.tres"),
	# Ano 3 (21/12): Dona Nena, da Pousada da Praça (marca "pousada").
	"nena": preload("res://data/npcs/nena.tres"),
}
## Ano 3 (21/12): os hóspedes da pousada, que visitam nos fins de semana. Não são moradores: ficam fora
## de NPCS (sem amizade, presente, quadro ou população); a agenda sai de visitor_rows.
const VISITOR_DEFS := {
	"visitante_casal_a": preload("res://data/npcs/visitante_casal_a.tres"),
	"visitante_casal_b": preload("res://data/npcs/visitante_casal_b.tres"),
	"visitante_familia_mae": preload("res://data/npcs/visitante_familia_mae.tres"),
	"visitante_familia_pai": preload("res://data/npcs/visitante_familia_pai.tres"),
	"visitante_familia_crianca": preload("res://data/npcs/visitante_familia_crianca.tres"),
	"visitante_mochileiro": preload("res://data/npcs/visitante_mochileiro.tres"),
	# Os pais da Lina (Codex, 21/12): vêm de ônibus a cada Festa da Colheita depois da "Carta para a
	# cidade" e ficam ao lado do Seu Tião (LINA_PARENTS_SPOTS).
	"pai_lina": preload("res://data/npcs/pai_lina.tres"),
	"mae_lina": preload("res://data/npcs/mae_lina.tres"),
}
## TV da casa: começa desligada; Usar liga e pergunta o canal (TvScreen). Cada canal dá algo que
## vale a pena: 1 natureza (previsão de amanhã e um segredo da lagoa, do mato ou da roça), 2 receitas
## (receita nova aos domingos; nos outros dias, como aprender uma que falta), 3 dicas (uma dica do
## jogo e a "cotação do dia", que revela o preço de venda de um item da mochila ainda não vendido).
const TV_CELL := Vector2i(4, 2)
const TV_CHANNEL := "Jornal do Vale"
const TV_CHANNELS := [
	{"name": "Vale Vivo", "topic": "Natureza e previsão do tempo", "host": "Repórter Jacu"},
	{"name": "Cozinha do Vale", "topic": "Receitas", "host": "Chef Dona Zélia"},
	{"name": "Dicas da Roça", "topic": "Dicas e cotação do dia", "host": "Professor Joca"},
]
## Dicas do canal 3, uma por dia (na ordem, pelo dia).
const TV_TIPS: Array[String] = [
	"Chuva, tempestade e neve regam a lavoura sozinhas. Dia de chuva é dia de ir pescar!",
	"Plantas fora da estação morrem na virada. Antes do dia 28, colha tudo ou plante só o que fica pronto a tempo.",
	"Morango e tomate rebrotam: depois da colheita, produzem de novo a cada 3 dias regados.",
	"Dormir com a energia zerada faz acordar gripado, com metade da energia. Descanse antes de esgotar!",
	"Às 2h da manhã quem ainda está na rua desmaia e acorda em casa com metade da energia. Durma cedo!",
	"Carinho todo dia nos animais: com carinho 5, a galinha dá ovo caipira grande e a vaca, leite especial.",
	"Mochila cheia não perde nada: a colheita espera no pé e a coleta fica no chão até ter espaço.",
	"O preço de cada coisa só aparece depois que você vende uma vez. Mande um de cada na caixa de envio!",
	"No concurso das festas, a nota é o preço de venda do que você inscreve. Guarde o seu melhor!",
	"As árvores grandes soltam bolotas sozinhas. Plante uma bolota: em 6 dias vira árvore grande.",
	"O Empório abre das 9h às 18h. Em dia de festa, a Dona Cida fecha a loja e vai para a praça.",
	"Comida de panela dá energia e, às vezes, um efeito bom. Leve um prato quando for para a mina!",
	"O coreto da praça tem um livro de restauração: doe coleções e o vale ganha chafariz, feira e postes acesos.",
]
const TV_FORECAST := {
	"sol": "Amanhã faz sol o dia inteiro. Dia bom para cuidar da roça!",
	"nublado": "Amanhã o céu fica nublado, mas sem chuva. Não esqueça de regar.",
	"chuva": "Amanhã chove no Vale Verde. A lavoura se rega sozinha!",
	"tempestade": "Alerta: amanhã tem tempestade! Trabalhar lá fora cansa mais.",
	"neve": "Amanhã cai neve. Agasalhe-se, e a terra fica molhada.",
	"geada": "Amanhã cai geada! Cubra com palha a mandioca e o morango-de-inverno, senão a colheita perde qualidade.",
}


## Segredo da natureza do dia (canal 1), tirado dos dados do jogo: alterna peixe da estação (horário e
## raridade), coleta da estação e o que se planta na estação.
static func tv_nature_tip(day: int) -> String:
	var season := season_of(day)
	match day % 3:
		0:
			var fish_ids: Array[String] = []
			for fish_id: String in FISH:
				if (FISH[fish_id]["seasons"] as Array).has(season):
					fish_ids.append(fish_id)
			var fish_id := fish_ids[(day / 3) % fish_ids.size()]
			var f: Dictionary = FISH[fish_id]
			var rarity: String = FISH_RARITY[int(f["rarity"])]["name"]
			var wet := " Em dia de chuva ele morde mais!" if int(f["wet"]) > 0 else ""
			var waters := PackedStringArray()
			for water: String in f.get("waters", []):
				waters.append(String(WATERS[water]["name"]))
			var deep := " Só no fundo: lance longe!" if String(f.get("zone", "")) == "fundo" else ""
			return "Segredo das águas: %s (%s) morde %s, das %dh às %dh (%s).%s%s" % [item_name(fish_id).to_lower(), rarity.to_lower(),
				seasons_text(PackedStringArray(f["seasons"])), int(f["from"]) / 60, (int(f["to"]) / 60) % 24, " e ".join(waters), deep, wet]
		1:
			var names := PackedStringArray()
			for item_id: String in FORAGE[season]:
				names.append(item_name(item_id).to_lower())
			return "No mato: nesta estação nascem %s na fazenda, na vila e na Estrada do Vale. Quem procura cedo acha mais!" % " e ".join(names)
	var crops := PackedStringArray()
	for crop_id: String in CROPS:
		if (CROPS[crop_id] as CropDefinition).grows_in(season):
			crops.append((CROPS[crop_id] as CropDefinition).display_name.to_lower())
	return "Na roça: nesta estação dá para plantar %s. O Empório só vende as sementes da estação." % ", ".join(crops)


## Falas da TV: previsão de amanhã, e se amanhã muda a estação, tem festa ou tem o programa de
## culinária (Pacote T).
static func tv_lines(weather_tomorrow: String, today: int) -> Array[String]:
	var lines: Array[String] = ["Boa noite, Vale Verde! Agora, a previsão do tempo.", String(TV_FORECAST.get(weather_tomorrow, TV_FORECAST["sol"]))]
	if is_tv_cooking_day(today + 1):
		lines.append("E amanhã é domingo: não perca o programa %s, com receita nova!" % TV_COOKING_SHOW)
	if season_of(today + 1) != season_of(today):
		lines.append("E amanhã começa %s%s!" % ["a " if season_of(today + 1) == "spring" else "o ", String(SEASON_NAMES[season_of(today + 1)]).to_lower()])
	var fest_id := festival_on(today + 1)
	if fest_id != "":
		lines.append("Não perca amanhã: %s, na praça da vila!" % festival(fest_id, year_of(today + 1))["name"])
	var birthday := birthday_on(today + 1)
	if birthday != "":
		lines.append("E amanhã é aniversário de %s. Que tal levar um presente?" % get_npc(birthday).display_name)
	return lines


## Relógio do dia (Pacote K, estilo Harvest Moon): acorda às 6h; à meia-noite o HUD avisa;
## às 2h o personagem desmaia e acorda em casa com metade da energia. A hora anda de 10 em
## 10 minutos, um passo a cada CLOCK_SECONDS_PER_STEP segundos de jogo (parada em menus e telas).
const DAY_START_MINUTES := 6 * 60
const MIDNIGHT_MINUTES := 24 * 60
const DAY_END_MINUTES := 26 * 60
const CLOCK_STEP_MINUTES := 10
const CLOCK_SECONDS_PER_STEP := 7.0

## Agenda dos moradores (Pacote K). Cada linha: [a partir de que minuto, mapa, célula, direção];
## (células da vila no mapa ampliado: a vila antiga foi deslocada de (8, 6))
## mapa "" = em casa (fora dos mapas do jogo). "wet": dias de chuva, tempestade ou neve.
## "doors": onde o morador aparece/some em cada mapa, pela origem/destino ("*" = qualquer, "" = casa).
## O Empório abre quando a Dona Cida está no balcão (9h–18h).
const NPC_SCHEDULES := {
	# E1: almoço, dias de chuva e o começo da noite dentro de casa (casa_tiao, casa_cida); de
	# madrugada continuam fora dos mapas (""), dormindo.
	"tiao": {
		"dry": [[360, ""], [480, "village", Vector2i(18, 14), Vector2i.DOWN], [720, "casa_tiao", Vector2i(3, 4), Vector2i.LEFT],
			[840, "village", Vector2i(29, 15), Vector2i.LEFT], [1080, "village", Vector2i(18, 14), Vector2i.DOWN],
			[1200, "casa_tiao", Vector2i(3, 4), Vector2i.LEFT], [1320, ""]],
		"wet": [[360, ""], [480, "casa_tiao", Vector2i(3, 4), Vector2i.LEFT], [600, "shop", Vector2i(7, 5), Vector2i.LEFT],
			[720, "casa_tiao", Vector2i(3, 4), Vector2i.LEFT], [1320, ""]],
		"doors": {"village": {"": Vector2i(26, 13), "shop": Vector2i(12, 13), "casa_tiao": Vector2i(26, 13)}, "shop": {"*": Vector2i(4, 6)},
			"casa_tiao": {"*": Vector2i(5, 6)}},
	},
	"lina": {
		"dry": [[360, ""], [540, "village", Vector2i(16, 17), Vector2i.RIGHT], [720, "casa_tiao", Vector2i(12, 9), Vector2i.RIGHT],
			[900, "farm", Vector2i(14, 12), Vector2i.UP], [1020, "casa_tiao", Vector2i(12, 9), Vector2i.RIGHT], [1200, ""]],
		"wet": [[360, ""], [480, "casa_tiao", Vector2i(12, 9), Vector2i.RIGHT], [1200, ""]],
		"doors": {"village": {"": Vector2i(26, 13), "farm": Vector2i(20, 1), "casa_tiao": Vector2i(26, 13)}, "farm": {"*": Vector2i(15, 18)},
			"casa_tiao": {"*": Vector2i(5, 6)}},
	},
	"cida": {
		"dry": [[360, ""], [540, "shop", Vector2i(4, 2), Vector2i.DOWN], [1080, "village", Vector2i(20, 15), Vector2i.DOWN],
			[1200, "casa_cida", Vector2i(4, 4), Vector2i.UP], [1320, ""]],
		"wet": [[360, ""], [540, "shop", Vector2i(4, 2), Vector2i.DOWN], [1080, "casa_cida", Vector2i(4, 4), Vector2i.UP], [1320, ""]],
		# Mora com a Helena na casa a oeste do Empório e atravessa a rua para abrir a loja.
		"doors": {"village": {"": Vector2i(5, 13), "shop": Vector2i(12, 13), "casa_cida": Vector2i(5, 13)}, "shop": {"*": Vector2i(4, 6)},
			"casa_cida": {"*": Vector2i(5, 6)}},
	},
	# Pacote S: Helena mora com a Dona Cida (casa a oeste do Empório); de manhã cuida das flores da
	# praça, à tarde fica na beira da lagoa da fazenda, à noitinha volta à praça. Com chuva, em casa.
	"helena": {
		"dry": [[360, ""], [540, "village", Vector2i(23, 17), Vector2i.UP], [780, "casa_cida", Vector2i(12, 8), Vector2i.UP],
			[900, "farm", Vector2i(10, 14), Vector2i.LEFT], [1080, "village", Vector2i(22, 15), Vector2i.DOWN],
			[1200, "casa_cida", Vector2i(12, 8), Vector2i.UP], [1320, ""]],
		"wet": [[360, ""], [480, "casa_cida", Vector2i(12, 8), Vector2i.UP], [1200, ""]],
		"doors": {"village": {"": Vector2i(5, 13), "farm": Vector2i(20, 1), "casa_cida": Vector2i(5, 13)}, "farm": {"*": Vector2i(15, 18)},
			"casa_cida": {"*": Vector2i(5, 6)}},
	},
}
## Depois do casamento (Pacote S), quem casou mora na casa do jogador: de manhã em casa, à tarde
## na beira da lagoa, à noite em casa de novo. Com chuva fica em casa o dia todo.
const SPOUSE_SCHEDULE := {
	"dry": [[360, "house", Vector2i(3, 4), Vector2i.DOWN], [600, "farm", Vector2i(10, 14), Vector2i.LEFT],
		[1020, "house", Vector2i(6, 4), Vector2i.DOWN]],
	"wet": [[360, "house", Vector2i(3, 4), Vector2i.DOWN], [1020, "house", Vector2i(6, 4), Vector2i.DOWN]],
	"doors": {"house": {"*": Vector2i(4, 6)}, "farm": {"*": Vector2i(21, 4)}, "village": {"*": Vector2i(20, 1)}},
}

## Oficina da Joana (22/12): onde ela trabalha, de frente para a bigorna.
const JOANA_FORGE_CELL := Vector2i(3, 4)
const JOANA_THURSDAY_ROWS := [[360, ""], [480, "oficina_joana", JOANA_FORGE_CELL, Vector2i.RIGHT],
	[600, "village", Vector2i(34, 8), Vector2i.DOWN], [720, "oficina_joana", JOANA_FORGE_CELL, Vector2i.RIGHT], [1140, ""]]
## História 3: agenda de casado de quem continua no ofício (a Joana segue na forja de dia).
const SPOUSE_SCHEDULES_BY := {
	"joana": {
		"dry": [[360, "house", Vector2i(3, 4), Vector2i.DOWN], [480, "oficina_joana", JOANA_FORGE_CELL, Vector2i.RIGHT],
			[1140, "house", Vector2i(6, 4), Vector2i.DOWN]],
		"wet": [[360, "house", Vector2i(3, 4), Vector2i.DOWN], [540, "oficina_joana", JOANA_FORGE_CELL, Vector2i.RIGHT],
			[1080, "house", Vector2i(6, 4), Vector2i.DOWN]],
		"doors": {"house": {"*": Vector2i(4, 6)}, "farm": {"*": Vector2i(21, 4)}, "village": {"*": Vector2i(20, 1)},
			"oficina_joana": {"*": Vector2i(4, 6)}},
	},
}

## Casando com a Joana, o Juca muda para a fazenda (o Quarto ampliado, nível 3, já é exigido para o
## pedido): dorme em casa, passa a manhã com os bichos, vai à praça e à Estrada como antes e volta
## para a fazenda no fim da tarde.
const JUCA_FARM_SCHEDULE := {
	"dry": [[360, "house", Vector2i(5, 4), Vector2i.DOWN], [540, "farm", Vector2i(16, 10), Vector2i.UP],
		[720, "village", Vector2i(15, 24), Vector2i.LEFT], [840, "road", Vector2i(22, 14), Vector2i.DOWN],
		[1020, "farm", Vector2i(16, 10), Vector2i.UP], [1140, "house", Vector2i(5, 4), Vector2i.DOWN]],
	"wet": [[360, "house", Vector2i(5, 4), Vector2i.DOWN]],
	"doors": {"house": {"*": Vector2i(4, 6)}, "farm": {"house": Vector2i(21, 4), "*": Vector2i(15, 18)},
		"village": {"*": Vector2i(20, 1)}, "road": {"*": Vector2i(20, 24)}},
}

## Relacionamento e casamento (Fase 7, Pacote S). Pretendente: Helena. Para pedir em casamento:
## 8 corações, a casa com o Quarto ampliado e o Pingente de quartzo (Empório, aparece com 6
## corações) na mão ao falar com ela. Aceito o pedido, o casamento é na manhã seguinte.
## História 3: os 5 candidatos do roteiro (Helena, Joana, Seu Elias, Rafa e Marina).
const MARRIAGE_CANDIDATES := ["helena", "joana", "elias", "rafa", "marina"]
## Como a caixa de fala chama quem casou e quem está noivo (padrão: "sua esposa" e "noiva").
const SPOUSE_TITLES := {"elias": ["seu marido", "noivo"], "rafa": ["seu marido", "noivo"]}
## História 3: o Seu Elias põe um pedido da cidade no quadro toda semana (quantidade em dobro,
## pagamento CITY_ORDER_BONUS vezes o do quadro).
const CITY_TRADER := "elias"
const CITY_ORDER_BONUS := 1.5
## História 3: a carpinteira. Com obra em andamento ela trabalha na fazenda, neste lugar e horário.
const CARPENTER := "dita"
const CARPENTER_FARM_FROM := 8 * 60
const CARPENTER_FARM_TO := 17 * 60
const CARPENTER_FARM_CELL := Vector2i(19, 9)
const PROPOSAL_HEARTS := 8
const PROPOSAL_HOUSE_LEVEL := 3
const PENDANT := "quartz_pendant"
const PENDANT_SHOP_HEARTS := 6
## Resposta do candidato ao pedido (accept, hearts, house, married).
static func proposal_line(npc_id: String, reason: String) -> String:
	var lines: Dictionary = PROPOSAL_LINES_BY.get(npc_id, PROPOSAL_LINES)
	return String(lines.get(reason, lines.get("married", PROPOSAL_LINES["married"])))


## Respostas ao pedido de cada candidato (quem não está aqui usa PROPOSAL_LINES, as da Helena).
const PROPOSAL_LINES_BY := {
	"joana": {
		"accept": "...Eu passei a vida inteira segurando tudo sozinha. Sim. Aceito. Amanhã na praça, e o Juca vai querer carregar as alianças.",
		"hearts": "Pingente bonito. Mas eu ainda nem te deixei segurar o martelo. Vamos devagar.",
		"house": "E o Juca? Ele vai junto, sabia? Sua casa precisa de mais um quarto antes.",
		"married": "Esse pingente eu tiro só para forjar. E ponho de volta logo depois.",
	},
	"elias": {
		"accept": "Eu, que nunca parei num lugar só... Sim! Amanhã, na praça. Pode deixar que o caminhão leva os convidados.",
		"hearts": "Que bonito. Mas a gente mal se conhece fora do quadro de pedidos, né? Ainda não.",
		"house": "Eu topo! Mas cabe um caminhoneiro na sua casa? Amplia o quarto primeiro.",
		"married": "Na cidade todo mundo pergunta do pingente. Eu digo que é do Vale Verde.",
	},
	"rafa": {
		"accept": "Espera, deixa eu... não, não vou fotografar isso. Vou só viver. Sim! Amanhã na praça. Meu pai vai chorar.",
		"hearts": "Que pingente lindo. Mas acho que ainda é cedo. Eu acabei de voltar, me dá um tempo.",
		"house": "Sim, mas... e o quarto escuro pras fotos? Sua casa precisa crescer um pouco antes.",
		"married": "Tirei umas cem fotos desse pingente. Nenhuma ficou à altura.",
	},
	"marina": {
		"accept": "Minha bolsa acaba e eu tinha medo de ter que ir embora. Agora não tenho mais. Sim! Amanhã, na praça.",
		"hearts": "É lindo... mas eu ainda nem sei se vou ficar no vale. Me deixa pensar mais um pouco.",
		"house": "Eu adoraria! Mas onde eu ia pôr o aquário e as mudas? Amplia o quarto primeiro.",
		"married": "Anotei no caderno: dia do pingente. Melhor registro da minha vida.",
	},
}
const PROPOSAL_LINES := {
	"accept": "...Isso é um pedido? Sim! Mil vezes sim! Amanhã cedo, na praça, com o Seu Tião celebrando. Eu levo as flores.",
	"hearts": "Que pingente lindo... Mas acho que a gente ainda precisa se conhecer melhor. Guarda ele com você, tá?",
	"house": "Eu adoraria! Mas... onde a gente ia morar? Sua casa mal cabe você e a enxada. Que tal ampliar o quarto primeiro?",
	"married": "Você já me deu o pingente mais bonito do vale. Eu uso todo dia, viu?",
}
## Falas especiais que aparecem uma vez, na primeira conversa do dia em que os corações chegam lá.
## História 3: os arcos dos 4 candidatos novos (2, 4, 6 e 8 corações), além da Helena. Pacote
## História 4: os outros moradores, com 2, 5 e 8 (o que deixam está em HEART_REWARDS).
const HEART_EVENTS := {
	"joana": {
		2: "O martelo que eu uso era do meu pai. Ninguém mais pega nele. Só estou te contando porque você perguntou com jeito.",
		4: "Às vezes eu queria que alguém segurasse a forja por um dia. Só um. Mas aí eu lembro do Juca e volto pro fogo.",
		6: "Você me deixou ajudar quando eu é que devia ajudar. Faz tempo que ninguém fazia isso por mim.",
		8: "Eu não sei pedir as coisas, então vou só dizer: gosto de você. Se quiser dizer alguma coisa de volta, a Cida vende pingente de quartzo.",
	},
	"elias": {
		2: "Sabe por que as crianças me chamam de Seu? Porque eu cheguei de caminhão, de boné, com cara de cansado. Pegou.",
		4: "A estrada é bonita, mas nunca é de ninguém. Aqui as coisas têm dono, têm nome. Estou começando a gostar disso.",
		6: "Na última quarta eu quase não desci pra cidade. Fiquei pensando em quem ia achar a caixa de envio vazia.",
		8: "Eu sempre fui embora de todo lugar. Daqui eu não quero ir. E acho que o motivo é você. A Cida tem um pingente, sabia?",
	},
	"rafa": {
		2: "Meu pai guarda as fotos do tio Dito numa lata de biscoito. Ele nunca abriu na minha frente.",
		4: "Fui embora porque achava que aqui não tinha nada pra fotografar. Eu estava errado sobre quase tudo.",
		6: "Ontem meu pai abriu a lata. A gente ficou uma hora olhando o tio Dito jovem. Acho que foi por sua causa que ele abriu.",
		8: "Tenho uma foto sua que eu nunca te mostrei. Fico olhando ela mais do que devia. Pronto, falei. A Cida vende uns pingentes, viu?",
	},
	"marina": {
		2: "Você sabia que a borboleta-azul só aparece onde a água é limpa? Ela é tipo um termômetro do vale.",
		4: "Minha bolsa acaba no fim do ano que vem. Eu achava que ia contar os dias pra voltar. Agora conto pra trás.",
		6: "Escrevi no relatório que o riacho é o mais vivo da região. Não escrevi que o vale também me deixou mais viva.",
		8: "Se eu ficar no vale, quero que seja por um motivo bom. Acho que encontrei. A Cida vende pingentes de quartzo, sabia?",
	},
	# Pacote História 4 (roteiro, "Cenas de coração"): os outros moradores com 2, 5 e 8 corações. Os
	# do Ano 1 contam um pedaço do passado; os que chegam depois seguem o molde ofício, dor e motivo.
	"tiao": {
		2: "Olha esta foto. Festa da Colheita de 1979: eu, magrelo, e a sua avó com a maior abóbora do vale no colo. Ela ganhou de lavada. Eu carreguei a abóbora.",
		5: "No ano em que o vale calou, a Aurora ficou sozinha lá em cima. Eu tinha a Lina pequena, a horta, as costas doendo... Fui adiando a visita. Quando subi, ela já tinha parado de plantar. Nunca me perdoei por isso.",
		8: "Toma. É a chave do galpão velho da fazenda; a Aurora me deu pra guardar. Tem madeira, pedra e um espantalho que ela mesma costurou. Agora é seu. Sempre foi, na verdade.",
	},
	"lina": {
		2: "Posso te contar um segredo? Tem noite que eu acho que o papai e a mamãe não vão voltar da cidade. Não conta pro vovô, ele fica triste.",
		5: "Olha meu caderno! Desenhei a sua fazenda do jeito que o vovô conta que era: cheia de bicho, de flor e de gente. Falta pouco pra ficar igual.",
		8: "Pessoal! Essa pessoa aqui é da minha família: é da fazenda! ...Pode, né? Eu já falei pra todo mundo.",
	},
	"cida": {
		2: "Sabe quanto o vale me deve de fiado? Metade. E eu não cobro. Quem vai cobrar de quem está começando de novo?",
		5: "Esse livro-caixa era do meu pai. Tem uma coluna inteira só pra Fazenda do Alto, da época da sua avó. Um dia eu queria ver essa coluna cheia de novo.",
		8: "Mandei pintar a placa nova do Empório: \"produtos da Fazenda do Alto\". Vai lá ver. Freguês bom a gente põe na placa.",
	},
	"zeca": {
		2: "Peixe gosta de assobio. Assim, ó: fiu-fiu-fiuuu. Funciona? Não sei. Mas pescar assobiando é melhor.",
		5: "O Dito, meu irmão, assobiava descendo a mina pra eu saber que estava tudo bem. Até o dia em que o assobio parou. Desde então eu só desço até a beira do riacho.",
		8: "Essa vara de bambu era do Dito. Ninguém pescou com ela desde aquele dia. Fica com você; ela gosta de peixe raro, e ele ia gostar de saber que voltou pra água.",
	},
	"juca": {
		2: "Posso ver a sua vaca de perto? De pertinho mesmo? Eu nunca fiz carinho numa vaca.",
		5: "Vou te contar uma coisa, mas não conta pra mãe: eu não quero ser ferreiro. Quero ser fazendeiro, igual você. Tenho medo de ela ficar triste.",
		8: "Vem ver! Fiz uma fazendinha de pedrinha na beira do riacho: tem casa, tem lavoura e tem uma placa com o seu nome. A Lina ajudou só um pouco.",
	},
	"rosa": {
		2: "Na cidade eu tinha 40 alunos numa sala só. Aqui são sete, e cada um me conta como foi o dia. Ainda estou me acostumando com tanto silêncio bom.",
		5: "Queria que a escola tivesse uma horta. Criança que planta aprende conta, paciência e de onde vem a comida. Você me ajuda a pensar como?",
		8: "A horta da escola nasceu! As crianças plantaram tudo sozinhas, do jeito que você ensinou. Separaram umas sementes de flor pra sua fazenda.",
	},
	"tonho": {
		2: "Fiz uma moda pra você. Chama \"Terra que lembra\". Não ri, que eu fico sem graça e erro a afinação.",
		5: "Sabe que eu nunca fiquei mais de um ano num lugar? Viola nas costas e estrada. É mais fácil ir embora antes de alguém pedir pra ficar.",
		8: "Comprei a casa velha atrás do coreto. Vou reformar devagar, com a Dita. Pela primeira vez eu não estou contando os dias pra ir embora.",
	},
	"dita": {
		2: "Olha esse encaixe: nem prego, nem cola. Meu tio-avô Bento fazia assim, e a casa dele está em pé faz setenta anos. Madeira boa conversa com a mão da gente.",
		5: "Na cidade eu montava móvel de caixa, tudo igual, tudo de aglomerado. Um dia a fábrica fechou e eu percebi que nunca tinha feito nada que durasse.",
		8: "Decidi: fico no vale. Aqui o que eu faço vira casa de gente, cocho de bicho, porta que fecha direito. Isso aqui é seu: sobrou da obra, e madeira boa não se joga fora.",
	},
	"helena": {
		2: "Sabe que você é a primeira pessoa que pergunta das minhas ervas sem rir? Obrigada por isso.",
		4: "Hoje acordei pensando na lagoa da sua fazenda... e em quem cuida dela. Bobagem minha.",
		6: "Quando eu vim da cidade, achei que ia ficar só um verão. Agora não consigo imaginar ir embora. Acho que a culpa é sua.",
		8: "Eu gosto muito de você. Pronto, falei. Não precisa responder agora... mas a tia vende uns pingentes de quartzo lindos, sabia?",
	},
	# Ano 2 (20/12): a Enfermeira Bia, no molde dos moradores novos (ofício, dor, motivo de ficar).
	"bia": {
		2: "Sabe o que eu mais faço no posto? Escuto. Metade da doença do vale é solidão. A outra metade é o Zeca que não usa chapéu.",
		5: "Minha avó morava num vale igual a este. Quando o posto de lá fechou, ela passou mal de madrugada e não tinha ninguém. Foi por isso que eu virei enfermeira.",
		8: "Me ofereceram um plantão na cidade, com salário de cidade. Eu disse não. Aqui eu sei o nome de todo mundo que eu cuido. Vou ficar, viu?",
	},
	# Ano 3 (21/12): Dona Nena, no mesmo molde (o ofício, a dor, o motivo de ficar).
	"nena": {
		2: "Sabe a que horas eu acordo? Quatro. A massa precisa de duas horas, e hóspede não espera pão. Trinta anos assim, meu bem. O forno é meu relógio.",
		5: "Eu tinha uma pousada na beira da rodovia velha. Quando abriram a estrada nova, o movimento sumiu numa semana. Fiquei servindo café pra cadeira vazia até o banco levar tudo.",
		8: "Me chamaram pra cozinhar num hotel grande da capital. Recusei. Aqui hóspede volta, e quem volta vira vizinho. Eu vou ficar, viu? Pode contar com o pão das seis.",
	},
}
## Cenas de passagem (Pacote História 4, roteiro "Eventos para popular o vale"): a vila vivendo sem
## o jogador. Tocam sozinhas quando ele está no mapa na hora certa e os atores estão lá: cada fala
## aparece no canto com o balão de reação sobre quem fala. Uma vez por estação cada.
## Campos: map, from/to (minutos), season, weekday (0 = domingo), dry (só sem chuva), actors,
## near (células até o primeiro ator; 0 = qualquer lugar do mapa), max_hearts ({morador: corações
## abaixo dos quais acontece}), lines [quem, fala, reação].
const PASSING_SCENES := {
	# Ano 2: no apagão, o Tonho toca no coreto escuro, só com o lampião ("blackout": só em dia de apagão).
	"viola_escuro": {"map": "village", "from": 1080, "to": 1260, "blackout": true, "actors": ["tonho"],
		"lines": [["tonho", "Apagou tudo? Então a viola acende. Chega mais perto, que no escuro a música vai mais longe.", "musica"],
			["tonho", "Essa aqui é de quando o vale ainda não tinha poste. O povo cantava pra achar o caminho de casa.", "musica"],
			["tonho", "Pronto. Ninguém se perdeu. Viola é o lampião mais antigo que tem.", "felicidade"]]},
	"sapo": {"map": "village", "from": 540, "to": 720, "season": "summer", "dry": true, "actors": ["lina", "juca"],
		"lines": [["juca", "Esse sapo é meu! Eu vi primeiro!", "irritacao"], ["lina", "Ele pulou no MEU pé. Então ele escolheu.", "irritacao"],
			["juca", "Sapo não escolhe nada, Lina!", "irritacao"], ["lina", "...Tá. Ele pode ser dos dois. Vai chamar Coronel.", "ideia"],
			["juca", "Coronel. Gostei.", "felicidade"]]},
	"peixe_1980": {"map": "village", "from": 1140, "to": 1200, "dry": true, "actors": ["tiao", "zeca"],
		"lines": [["zeca", "Era um tucunaré deste tamanho, Tião. Em 1980. Você estava lá.", "admiracao"],
			["tiao", "Estava, e era deste tamanho aqui. Um palmo, Zeca. Um palmo e meio, com boa vontade.", "duvida"],
			["zeca", "Você é que tinha a mão pequena.", "irritacao"], ["tiao", "Quarenta anos e ele não larga esse peixe.", "felicidade"]]},
	"galinha": {"map": "shop", "from": 540, "to": 660, "weekday": 3, "present": "elias", "actors": ["cida"],
		"lines": [["cida", "Volta aqui, sua danada! Ela pulou do caminhão do Elias e entrou direto no Empório!", "surpresa"],
			["cida", "Não, no balcão não! Nem no saco de farinha!", "irritacao"],
			["cida", "Pronto... peguei. Quarta-feira é sempre assim. Esse Elias ainda me mata.", "nervosismo"]]},
	"helena_livro": {"map": "farm", "from": 900, "to": 1080, "dry": true, "actors": ["helena"], "near": 3, "max_hearts": {"helena": 4},
		"lines": [["helena", "Ah! Você chegou de mansinho... Não é nada, é só um livro.", "vergonha"],
			["helena", "É de poesia. Ninguém na vila sabe que eu leio isso. Fica entre a gente?", "vergonha"]]},
	# Roteiro (alergias): o Rafa é alérgico a gato. Com o gato da fazenda perto dele (a visita de domingo
	# para fotografar a fazenda, ou em casa, se casou com ele), espirra ("pet": bicho de estimação e
	# "pet_near": células até ele).
	"rafa_gato": {"map": "farm", "from": 540, "to": 1200, "pet": "cat", "pet_near": 8, "actors": ["rafa"],
		"lines": [["rafa", "Que gato lindo! Vem cá, bichano, deixa eu fazer um retrato... Atchim!", "surpresa"],
			["rafa", "Atchim! ATCHIM! Desculpa. Sou alérgico a gato desde criança. Meu pai diz que é frescura.", "vergonha"],
			["rafa", "Mas olha essa pose. Segura assim que eu fotografo daqui. Bem daqui. De longe.", "felicidade"]]},
	"prego": {"map": "village", "from": 600, "to": 720, "weekday": 4, "dry": true, "actors": ["joana", "dita"],
		"lines": [["dita", "Joana, me diz uma coisa: prego é ferro ou é madeira?", "duvida"],
			["joana", "Ferro, Dita. Eu que faço.", "irritacao"], ["dita", "Mas só serve dentro da madeira. Então é meio madeira.", "ideia"],
			["joana", "...Toda quinta essa conversa.", "pausa"]]},
}
const PASSING_REPEAT_DAYS := 28
## Cheia do riacho: madeira que a Dita pede para consertar a ponte.
const FLOOD_WOOD := 10
const PASSING_LINE_SECONDS := 3.2


## O que algumas falas de coração deixam (Pacote História 4): itens, uma marca (GameState.flags) e o
## aviso no canto. A marca muda algo no jogo: o galpão do Tião, a placa do Empório, a vara do Dito
## (mais peixe raro), a horta da escola etc.
const HEART_REWARDS := {
	"tiao": {8: {"items": {"wood": 30, "stone": 20, "scarecrow_aurora": 1}, "flag": "galpao_tiao",
		"message": "Galpão velho aberto: madeira, pedra e o espantalho da Aurora."}},
	"cida": {8: {"flag": "placa_emporio", "message": "O Empório agora vende \"produtos da Fazenda do Alto\"."}},
	"zeca": {8: {"flag": "vara_dito", "message": "Vara de bambu do Dito: peixe raro morde mais."}},
	"juca": {8: {"flag": "fazendinha_juca", "message": "A fazendinha do Juca está na beira do riacho."}},
	"lina": {8: {"flag": "lina_tio", "message": "A Lina agora chama você de família."}},
	"rosa": {8: {"items": {"daisy_seed": 5, "sunflower_seed": 5, "carnation_seed": 5}, "flag": "horta_escola",
		"message": "A horta da escola nasceu."}},
	"tonho": {8: {"flag": "tonho_fica", "message": "O Tonho vai ficar no vale."}},
	"dita": {8: {"items": {"wood": 20}, "flag": "dita_fica", "message": "A Dita vai ficar no vale."}},
	"bia": {8: {"items": {"herbal_tea": 5}, "flag": "bia_fica", "message": "A Bia vai ficar no vale. Ela deixou 5 chás de ervas na sua mochila."}},
	"nena": {8: {"items": {"bolo_de_milho": 2}, "flag": "nena_fica", "message": "A Dona Nena vai ficar no vale. Ela deixou 2 bolos de milho na sua mochila."}},
}
## Ecos (roteiro, 12/12): as 8 lembranças do vale, na ordem do Diário. Cada uma: título, quem conta
## (id de morador, ou "bastiao"/"aurora" para quem não é morador), a pista que o Diário mostra antes
## de ver e as falas da cena. A arte de cada uma (quando o Codex entregar) fica em
## res://assets/ecos/eco_<id>.png (1280x720, sépia); sem ela, a cena usa um fundo sépia liso.
## O Eco final (Ano 2): toca no Dia da Aurora com os 8 de ECO_ORDER vistos.
const ECO_FINAL := "final"
const ECO_ORDER := ["chafariz", "semente", "livro", "banco", "lampiao", "mapa", "caderno", "pedra_mae"]
const ECO_ART_DIR := "res://assets/ecos/"
const ECO_NARRATOR_NAMES := {"bastiao": "Caderno do Bastião", "aurora": "Dona Aurora"}
const ECOS := {
	"chafariz": {"title": "O chafariz da inauguração", "narrator": "tiao",
		"hint": "Algo brilha no fundo do chafariz, à noite.",
		"lines": ["Essa moedinha... é de 1965, o ano em que o chafariz foi inaugurado. Eu tinha a idade do Juca, imagina.",
			"A praça encheu de gente de tudo quanto é canto do vale. Teve banda, bandeirinha e pipoca de graça pra criançada.",
			"A sua avó jogou a primeira moeda e fez um pedido. Nunca contou qual foi. Dizia que pedido contado não vale.",
			"Depois todo mundo jogou a sua. Eu joguei duas, porque era guloso até em pedido.",
			"Quando a água secou, anos depois, a gente achou que os pedidos tinham secado junto. E olha só: a água voltou."]},
	"semente": {"title": "A semente da Aurora", "narrator": "tiao",
		"hint": "O Seu Tião guarda alguma coisa da sua avó, mas só fala disso quando o verão chega.",
		"lines": ["Esse milho crioulo é da Aurora. Ela trouxe a semente da casa da mãe dela, amarrada num lenço.",
			"Todo começo de verão ela plantava a primeira fileira sozinha, de madrugada, antes de o sol esquentar. Dizia que a terra gosta de ser cumprimentada.",
			"Eu era rapazote e subia pra ajudar escondido do meu pai, que achava aquilo perda de tempo.",
			"Ela me ensinou a encostar a orelha no chão. 'Escuta, Tião. A terra responde quando a gente cuida dela.' Passei a vida tentando ouvir.",
			"Hoje, vendo você colher esse milho, eu juro que ouvi."]},
	"livro": {"title": "O livro-caixa", "narrator": "cida",
		"hint": "No fim de cada estação, a Dona Cida confere as contas do Empório até tarde.",
		"lines": ["Esse livro era do meu pai. Olha a letra dele: 'Fazenda do Alto, 30 cestas de milho, 12 de abóbora, 40 dúzias de ovos.' Numa semana só.",
			"Quando a sua avó descia com a carroça, a fila dobrava a esquina. O Empório vivia da Fazenda do Alto, e a vila vivia do Empório.",
			"No ano em que o vale calou, as linhas foram ficando curtas. Depois, em branco.",
			"Eu deixei o livro aberto nessa página, sabe? Feito quem deixa a luz da varanda acesa esperando alguém voltar.",
			"Semana passada eu escrevi uma linha nova. Com o nome da sua fazenda."]},
	"banco": {"title": "O banco da praça", "narrator": "tiao",
		"hint": "O Seu Tião senta no banco da praça ao fim da tarde, olhando para o coreto.",
		"lines": ["Senta aqui. Daqui se vê o coreto inteiro, do jeito que a gente via naquele tempo.",
			"Sábado era dia de banda. O Bastião tocava trombone mal pra burro, e a Aurora ria tanto que perdia o passo da dança.",
			"Eu dançava com quem sobrasse. Quase sempre sobrava a Cida pequena, que pisava no meu pé de propósito.",
			"Quando a mina fechou, a banda foi embora junto com os rapazes. O coreto ficou só com os pombos.",
			"Ouvir música aqui de novo... A Aurora ia dizer que agora sim o vale acordou."]},
	"lampiao": {"title": "O lampião do Dito", "narrator": "zeca",
		"hint": "Fundo na mina, alguém deixou uma luz que nunca voltou para casa.",
		"lines": ["Esse lampião é do Dito. Tá vendo o D riscado com prego? Fui eu que risquei, quando a gente era menino.",
			"Ele era o caçula e o mais corajoso. Descia primeiro e voltava assobiando, pra eu saber que estava tudo bem.",
			"No dia do desabamento eu fiquei na boca da mina esperando o assobio. Esperei até escurecer.",
			"Depois disso nunca mais desci. Fui pro riacho, onde a água corre e não prende ninguém.",
			"Obrigado por trazer ele de volta, ao menos a luz dele. Vou pendurar no rancho. Assim ele vê o rio."]},
	"mapa": {"title": "O mapa do pai", "narrator": "joana",
		"hint": "A Joana guarda um papel velho na forja e olha para a Pedreira quando acha que ninguém vê.",
		"lines": ["Meu pai fez esse mapa à mão. Cada galeria, cada escora, cada veio de ferro. Ele era o ferreiro da mina.",
			"Toda picareta do vale passava pela bigorna dele. Dizia que ferramenta boa salva vida, e por isso nunca tinha pressa.",
			"Depois do desabamento ele parou de falar da mina. Mas não parou de desenhar este mapa. Achei embaixo do colchão dele.",
			"Voltei pro vale pra reabrir a forja. Acho que, no fundo, voltei pra terminar este mapa.",
			"A entrada está escorada. Pode descer. Só me promete uma coisa: volta assobiando."]},
	"caderno": {"title": "O caderno do Bastião", "narrator": "bastiao",
		"hint": "Bem no fundo da mina, alguém trabalhava num projeto que nunca terminou.",
		"lines": ["Diário de projeto. Depois do que aconteceu, uma regra só: ninguém mais desce sozinho.",
			"Um ajudante de pedra, movido a Pedra Luminosa. Não cansa, não tem medo do escuro e não deixa ninguém para trás.",
			"A Aurora diz que eu estou desenhando um amigo, não uma máquina. Deve ter razão: desenhei um sorriso no rosto dele.",
			"Faltam as juntas dos braços e o programa. Se eu não terminar, que alguém da família termine. A pedra espera.",
			"Para quem achar: o programa é simples. Cuide primeiro, colha depois."]},
	"pedra_mae": {"title": "A Pedra-Mãe", "narrator": "aurora",
		"hint": "Dizem que as Pedras Luminosas têm uma mãe, lá no fundo de tudo.",
		"lines": ["Meu bem, se você chegou até aqui, desceu mais fundo do que eu jamais tive coragem.",
			"O Bastião me trouxe aqui uma vez, antes de tudo. A Pedra-Mãe brilha como se respirasse. Ele disse que o vale tinha um coração, e era esse.",
			"Quando a mina calou, achei que o coração tinha parado. Mas toda noite eu via um brilho fraquinho lá na Pedreira. Ele só estava esperando.",
			"Eu não consegui manter o vale de pé sozinha. Ninguém consegue. É pra isso que existem as vilas.",
			"Não cuide da fazenda por mim. Cuide do vale por vocês. E, de vez em quando, encosta a orelha no chão."]},
	# Ano 2 (20/12): o Eco final, no Dia da Aurora, com os 8 vistos. Fica fora de ECO_ORDER (não é moldura).
	"final": {"title": "O Caderno da Aurora", "narrator": "aurora",
		"hint": "Com os 8 Ecos, algo acontece no Dia da Aurora (28 de outono).",
		"lines": ["Última página. Escrevo devagar, que a mão já não obedece como antes.",
			"Passei a vida achando que tinha de segurar o vale sozinha. A fazenda, a feira, a saudade do Bastião. Segurei até cansar.",
			"Mas o vale nunca foi meu. Era do Tião que guardava semente, da Cida que guardava o livro, do Zeca que guardava o rio.",
			"Se alguém da família ler isto, saiba: eu não queria que você salvasse a fazenda. Queria que o vale voltasse a ser um lugar onde se fica.",
			"Se as luzes da praça estão acesas e tem gente no coreto, então deu certo. Obrigada por ficar.",
			"Com amor, Aurora."]},
}
## Diário, aba Moradores: onde a agenda põe o morador agora, em palavras ("" = em casa).
const PLACE_WORDS := {"": "em casa", "village": "na vila", "shop": "no Empório", "farm": "na sua fazenda",
	"road": "na Estrada", "quarry": "na Pedreira", "casa_tiao": "em casa", "casa_cida": "em casa", "mine": "na mina"}

## Resumo da manhã do casamento: linhas curtas (o resumo não quebra linha).
const WEDDING_LINES := ["Hoje foi o casamento com %s, na praça da vila!", "O Seu Tião celebrou, a Lina jogou pétalas e a Dona Cida chorou.", "Agora vocês moram juntos na fazenda."]
const SPOUSE_LINES := [
	"Bom dia! Já olhei as plantas: tão bonitas como você deixou ontem.",
	"Não esquece de comer, hein? Roça com fome não rende.",
	"Fiquei pensando na nossa lagoa hoje. Acho que tem peixe grande lá.",
	"A tia mandou dizer que o Empório recebeu sementes novas.",
	"Às vezes ainda acho engraçado: eu, da cidade, casada com quem cuida da terra. Melhor coisa que eu fiz.",
]
## De manhã (até as 12h), na primeira conversa do dia, quem casou entrega uma marmita.
const SPOUSE_GIFT_UNTIL := 720
const SPOUSE_GIFTS := ["sopa_de_nabo", "omelete", "salada", "pure_de_batata", "peixe_assado"]
## Amizade (Pacote K): 0–1000 pontos, um coração a cada 100. Conversar conta uma vez por dia;
## presente, um por dia por morador.
const FRIENDSHIP_MAX := 1000
const POINTS_PER_HEART := 100
const TALK_POINTS := 10
const GIFT_POINTS := {"love": 80, "like": 45, "neutral": 20, "dislike": -30, "allergy": -60}
## Diário (12/12): ordem das reações na ficha do morador e o rótulo de cada uma.
const TASTE_ORDER := ["love", "like", "dislike", "allergy"]
const TASTE_TITLES := {"love": "Ama", "like": "Gosta", "dislike": "Não gosta", "allergy": "Alergia"}
const REQUEST_POINTS := 100
## Aniversários: [estação, dia]. Longe das festas (primavera 12, verão 20, outono 14, inverno 24). No
## dia, o presente vale BIRTHDAY_MULTIPLIER vezes (para o bem e para o mal) e o morador comenta.
const BIRTHDAYS := {"lina": ["spring", 9], "tiao": ["summer", 16], "cida": ["autumn", 6], "helena": ["winter", 10]}
const BIRTHDAY_MULTIPLIER := 2
## Fala do aniversariante (conversa do dia, até ganhar presente).
const BIRTHDAY_LINES := {
	"lina": "Hoje é meu aniversário! O vovô prometeu bolo de fubá com cobertura!",
	"tiao": "Mais um aniversário, menino. Na minha idade a gente conta as primaveras... e eu nasci foi no verão!",
	"cida": "Hoje é meu aniversário, sabia? Fechei a conta do mês e ganhei uma cocada de mim mesma.",
	"helena": "É meu aniversário hoje. Primeiro longe da cidade... e o primeiro em que eu me sinto em casa.",
}
## Agradecimento do presente no aniversário (gostou ou amou).
const BIRTHDAY_THANKS := {
	"lina": "Você lembrou do meu aniversário! É o melhor presente de todos!",
	"tiao": "Lembrou do meu aniversário? Ô, rapaz... assim você me deixa emocionado.",
	"cida": "Presente de aniversário! Ai, que gentileza. Vou guardar com carinho.",
	"helena": "Você lembrou... Obrigada. Esse aniversário eu não vou esquecer.",
}

## Quadro de avisos da vila: toda semana (dias 1, 8, 15 e 22 da estação) BOARD_PER_WEEK moradores
## pregam um pedido (um item da estação ou do que você já consegue juntar, numa quantidade). Entrega-se
## no quadro ou conversando com quem pediu, até o fim da semana; paga BOARD_PAY vezes o valor de venda
## mais BOARD_BONUS (arredondado de 10 em 10) e dá BOARD_POINTS de amizade.
const BOARD_PER_WEEK := 3
const BOARD_PAY := 1.6
const BOARD_BONUS := 40
const BOARD_POINTS := 60
## Recado de cada morador no papel do quadro (%s = "5 nabos").
const BOARD_NOTES := {
	"tiao": ["Preciso de %s. Pago bem, palavra de Tião.", "Quem me arruma %s? O velho aqui agradece."],
	"lina": ["PROCURA-SE: %s!!! Recompensa da minha cofrinha.", "Alguém me traz %s? É segredo pra quê. Assinado: Lina"],
	"cida": ["Empório compra %s. Entrega no quadro ou no balcão.", "Encomenda: %s. Pagamento à vista."],
	"helena": ["Estou precisando de %s para um projeto. Obrigada!", "Alguém teria %s? Fico devendo um chá."],
}


## Morador que faz aniversário no dia ("" se ninguém). Só quem já mora no vale nesse ano.
static func birthday_on(day: int) -> String:
	for npc_id: String in NPCS:
		var date := birthday_of(npc_id)
		if not date.is_empty() and date[0] == season_of(day) and int(date[1]) == day_of_season(day) \
				and npc_arrived_by(npc_id, day):
			return npc_id
	return ""


## [estação, dia] do aniversário (tabela antiga ou .tres do morador); [] se não tiver.
static func birthday_of(npc_id: String) -> Array:
	if BIRTHDAYS.has(npc_id):
		return BIRTHDAYS[npc_id]
	var definition := get_npc(npc_id)
	if definition != null and definition.birthday_day > 0:
		return [definition.birthday_season, definition.birthday_day]
	return []


static func birthday_line(npc_id: String) -> String:
	if BIRTHDAY_LINES.has(npc_id):
		return BIRTHDAY_LINES[npc_id]
	var definition := get_npc(npc_id)
	return definition.birthday_line if definition != null and definition.birthday_line != "" else "Hoje é meu aniversário!"


static func birthday_thanks(npc_id: String) -> String:
	if BIRTHDAY_THANKS.has(npc_id):
		return BIRTHDAY_THANKS[npc_id]
	var definition := get_npc(npc_id)
	return definition.birthday_thanks if definition != null and definition.birthday_thanks != "" else "Você lembrou do meu aniversário! Obrigado!"


## Recados do morador no quadro de avisos ([] = não prega pedidos).
static func board_notes(npc_id: String) -> Array:
	if BOARD_NOTES.has(npc_id):
		return BOARD_NOTES[npc_id]
	var definition := get_npc(npc_id)
	return Array(definition.board_notes) if definition != null else []


## Agendas de todos os moradores (tabela antiga + as dos .tres).
static func npc_schedules() -> Dictionary:
	var out := NPC_SCHEDULES.duplicate()
	for npc_id: String in NPCS:
		var definition := get_npc(npc_id)
		if not out.has(npc_id) and definition != null and not definition.schedule.is_empty():
			out[npc_id] = definition.schedule
	# Ano 3: os hóspedes da pousada entram na agenda (só aparecem nos fins de semana de visita).
	for visitor_id: String in VISITOR_DEFS:
		out[visitor_id] = (VISITOR_DEFS[visitor_id] as NpcDefinition).schedule
	return out


## Lugar do morador na festa da praça: [célula, direção] ou [].
static func festival_spot(npc_id: String) -> Array:
	if FESTIVAL_SPOTS.has(npc_id):
		return FESTIVAL_SPOTS[npc_id]
	var definition := get_npc(npc_id)
	if definition != null and definition.festival_cell != Vector2i(-1, -1):
		return [definition.festival_cell, definition.festival_facing]
	return []


## Lojas dos moradores (B1) e lugares novos nos mapas (prédios, balcões), em dados.
const SHOPS := {
	"rancho": preload("res://data/shops/rancho.tres"),
	"ferraria": preload("res://data/shops/ferraria.tres"),
	# História 3: as obras da fazenda passam do Empório para a Dita quando ela chega.
	"carpintaria": preload("res://data/shops/carpintaria.tres"),
	# Ano 2: remédios caseiros da Bia, com as ervas da Helena.
	"posto": preload("res://data/shops/posto.tres"),
	# Ano 3: a padaria da Dona Nena, no balcão da pousada.
	"padaria": preload("res://data/shops/padaria.tres"),
}
const PLACES := {
	"rancho": preload("res://data/places/rancho.tres"),
	"ferraria": preload("res://data/places/ferraria.tres"),
	"mascate": preload("res://data/places/mascate.tres"),
	"correio": preload("res://data/places/correio.tres"),
	"estufa": preload("res://data/places/estufa.tres"),
	"barraca_festa": preload("res://data/places/barraca_festa.tres"),
	"estabulo": preload("res://data/places/estabulo.tres"),
	# Pacote Abrigos (19/12): galinheiro e curral da Aurora, de ruína a reformado.
	"galinheiro": preload("res://data/places/galinheiro.tres"),
	"curral": preload("res://data/places/curral.tres"),
	# História 3 (19/12): as casas dos moradores novos aparecem quando eles chegam (expansão da vila).
	"carpintaria": preload("res://data/places/carpintaria.tres"),
	"bancada_dita": preload("res://data/places/bancada_dita.tres"),
	"casa_rafa": preload("res://data/places/casa_rafa.tres"),
	"casa_elias": preload("res://data/places/casa_elias.tres"),
	"caminhao_elias": preload("res://data/places/caminhao_elias.tres"),
	"casa_marina": preload("res://data/places/casa_marina.tres"),
	# Ano 2: o Posto de Saúde da Bia, ao norte da praça.
	"posto_saude": preload("res://data/places/posto_saude.tres"),
	# Ano 2 (21/12): a escola e a casa da Rosa, a casa do Tonho (ruína até ele decidir ficar) e a placa
	# da vila na Estrada (com 10 moradores).
	"escola": preload("res://data/places/escola.tres"),
	"casa_rosa": preload("res://data/places/casa_rosa.tres"),
	"casa_tonho": preload("res://data/places/casa_tonho.tres"),
	"placa_vila": preload("res://data/places/placa_vila.tres"),
	# Ano 3 (21/12): a Pousada da Praça (a oeste da praça, com as mesas do café) e a Cooperativa do Vale
	# (no alto, do outro lado da rua do Seu Elias, com os caixotes).
	"pousada": preload("res://data/places/pousada.tres"),
	"mesa_pousada_cafe": preload("res://data/places/mesa_pousada_cafe.tres"),
	"mesa_pousada_flores": preload("res://data/places/mesa_pousada_flores.tres"),
	"cooperativa": preload("res://data/places/cooperativa.tres"),
	"caixotes_cooperativa": preload("res://data/places/caixotes_cooperativa.tres"),
	"laranjas_cooperativa": preload("res://data/places/laranjas_cooperativa.tres"),
}
## D2: cavalo. Onde ele espera em casa (frente do estábulo) e quanto mais rápido anda montado
## (na Estrada, mais ainda). Montado não usa ferramentas; portas e lugares fechados desmontam sozinho.
const STABLE_HOME := Vector2i(25, 8)
const HORSE_SPEED := 1.8
const HORSE_ROAD_SPEED := 2.6
const HORSE_ROAD_MAPS := ["road"]
const HORSE_DEFAULT_NAME := "Trovão"
## B3: cartas do correio (data/letters/cartas.tres).
const LETTERS: LetterBook = preload("res://data/letters/cartas.tres")


static func letter(letter_id: String) -> Dictionary:
	for entry: Dictionary in LETTERS.letters:
		if String(entry["id"]) == letter_id:
			return entry
	return {}


## "5× Isca" ou "100 moedas".
static func attach_text(attach: Dictionary) -> String:
	if attach.has("coins"):
		return "%d moedas" % int(attach["coins"])
	return "%d× %s" % [int(attach.get("qty", 1)), item_name(String(attach["item"]))]


## Remetente, título e texto da carta recebida, com {npc}, {love}, {collection}, {farm}, {player}.
static func letter_view(entry: Dictionary) -> Dictionary:
	var spec := letter(String(entry["letter"]))
	var from := String(spec.get("from", ""))
	var arg := String(entry.get("arg", ""))
	var values := {"npc": "", "love": "", "collection": "", "farm": GameState.farm_name,
		"player": GameState.player_name if GameState.player_name != "" else "vizinho(a)"}
	var npc := get_npc(arg)
	if npc != null:
		values["npc"] = npc.display_name
		values["love"] = item_name(npc.loves[0]).to_lower() if not npc.loves.is_empty() else "presentes"
	var collection := restore_collection(arg)
	if not collection.is_empty():
		values["collection"] = String(collection["name"])
	var sender := get_npc(from)
	return {"from": sender.display_name if sender != null else from, "title": String(spec.get("title", "")).format(values),
		"body": String(spec.get("body", "")).format(values), "attach": spec.get("attach", {})}


## Preço de um item numa loja de morador (o da loja ou o buy_price do item). Fica aqui, e não no
## ShopDefinition, para o recurso não depender do GameData (que o pré-carrega).
static func shop_price(shop: ShopDefinition, item_id: String) -> int:
	if shop.prices.has(item_id):
		return int(shop.prices[item_id])
	var item := get_item(item_id)
	return item.buy_price if item != null else 0


## Loja de morador que vende esta ferramenta única (SHOP_TOOLS), ou null (Empório).
static func tool_shop_for(tool_id: String) -> ShopDefinition:
	for shop: ShopDefinition in SHOPS.values():
		if shop.tools.has(tool_id):
			return shop
	return null


## Loja de morador que vende a melhoria deste alvo na hora (C4: varas), ou null.
static func upgrade_shop_for(target: String) -> ShopDefinition:
	for shop: ShopDefinition in SHOPS.values():
		if shop.upgrade_targets.has(target):
			return shop
	return null


## Loja que faz a melhoria deste alvo (ferramenta), ou null (então é no Empório). Só conta a loja de
## quem já mora no vale: antes da Dita chegar, as obras continuam no Empório.
static func forge_shop_for(target: String) -> ShopDefinition:
	for shop: ShopDefinition in SHOPS.values():
		if shop.forge_targets.has(target) and (shop.keeper == "" or npc_present(shop.keeper)):
			return shop
	return null


## O morador já mora no vale (D1: alguns chegam no ano 2; História 3: por data ou por marca).
static func npc_present(npc_id: String) -> bool:
	return npc_arrived_by(npc_id, GameState.day)


## O morador já morava no vale no dia `day`. A marca (arrives_flag) é a de agora: quem chega por
## marca conta desde que a marca existe.
static func npc_arrived_by(npc_id: String, day: int) -> bool:
	var definition := get_npc(npc_id)
	if definition == null or definition.arrives_year > year_of(day):
		return false
	if definition.arrives_day <= 0 and definition.arrives_flag == "":
		return true
	if definition.arrives_day > 0 and day >= definition.arrives_day:
		return true
	return definition.arrives_flag != "" and arrival_flag_ok(definition.arrives_flag)


static func arrival_flag_ok(flag: String) -> bool:
	# Ano 2: o Posto de Saúde abre no verão do Ano 2 com a vila passando de 10 moradores (contando os
	# outros, sem a própria Bia); o Dr. Valter só "está" no vale nos dias de visita.
	if flag == "posto":
		return GameState.day >= POSTO_ARRIVAL_DAY and GameState.population(["bia"]) >= POSTO_POPULATION
	if flag == "valter":
		return GameState.day == VALTER_VISIT_DAY or GameState.day == VOTE_DAY
	if flag.begins_with("restored:"):
		return GameState.is_restored(flag.trim_prefix("restored:"))
	return GameState.has_flag(flag)


## Moradores que já moram no vale, na ordem do catálogo.
static func present_npcs() -> Array[String]:
	var out: Array[String] = []
	for npc_id: String in NPCS:
		if npc_present(npc_id):
			out.append(npc_id)
	return out


## Retratos dos moradores (assets/ui/retratos.png, 32x32 cada, nesta ordem;
## tools/generate_calendar_placeholders.py).
const PORTRAIT_ORDER := ["lina", "tiao", "cida", "helena"]


## Retrato com expressão (Codex, 19/12): felicidade, tristeza, surpresa, irritacao ou vergonha.
## Sem a variante (ou expressão ""), o retrato normal.
static func npc_expression(npc_id: String, expression: String) -> Texture2D:
	if expression != "":
		var path := "res://assets/ui/expressoes/retrato_%s_%s.png" % [npc_id, expression]
		if ResourceLoader.exists(path):
			return load(path)
	return npc_portrait(npc_id)


# ---------------------------------------------------------------- retratos HD do Codex (20/12)

const HD_DIR := "res://assets/ui/retratos_hd/"
const HD_EXPRESSION_DIR := "res://assets/ui/expressoes_hd/"
const SEASON_SUFFIX := {"spring": "", "summer": "_verao", "autumn": "_outono", "winter": "_inverno"}
## Votos na cerimônia: uma expressão por fala.
const WEDDING_MOODS := ["ternura", "timidez", "emocao", "alegria"]
const WEDDING_VOWS := ["Nem acredito que chegou o dia.", "Tô com as mãos tremendo... segura elas pra mim?",
	"Prometo cuidar de você e desta terra, em todas as estações.", "Pronto! Agora é pra sempre. Vem, a vila toda tá esperando!"]


## Busto HD 96×96 (fundo transparente) na roupa da estação. id: morador, "jogador", "aurora",
## "aurora_jovem", "bastiao" ou "visitante_<x>". Expressão: a variante HD na roupa da estação
## (retrato_<id>_<estacao>_<emocao>; a primavera não leva sufixo). Sem a expressão daquela estação,
## fica o neutro da estação, sem trocar de roupa no meio da fala. null sem arte HD.
static func hd_portrait(id: String, expression := "", season_id := "") -> Texture2D:
	var season := season_id if season_id != "" else GameState.season()
	var suffix := String(SEASON_SUFFIX.get(season, ""))
	if expression != "":
		var with_season := HD_EXPRESSION_DIR + "retrato_%s%s_%s.png" % [id, suffix, expression]
		if ResourceLoader.exists(with_season):
			return load(with_season)
		if suffix == "":
			var spring := HD_EXPRESSION_DIR + "retrato_%s_%s.png" % [id, expression]
			if ResourceLoader.exists(spring):
				return load(spring)
	for path: String in [HD_DIR + "retrato_%s%s.png" % [id, suffix], HD_DIR + "retrato_%s.png" % id]:
		if ResourceLoader.exists(path):
			return load(path)
	return null


## Rosto de quem fala no diálogo: o busto HD; sem ele, o retrato 32×32 (com a expressão).
static func npc_face(npc_id: String, expression := "") -> Texture2D:
	var hd := hd_portrait(npc_id, expression)
	return hd if hd != null else npc_expression(npc_id, expression)


## Retrato da cerimônia (só no casamento): ternura, timidez, emocao ou alegria. hd: o busto 96×96.
static func wedding_portrait(npc_id: String, mood: String, hd := true) -> Texture2D:
	var path := "res://assets/ui/casamento/%sretrato_%s_%s.png" % ["hd/" if hd else "", npc_id, mood]
	return load(path) if ResourceLoader.exists(path) else null


## Expressão do rosto para a reação a um presente.
const GIFT_EXPRESSIONS := {"love": "felicidade", "like": "felicidade", "dislike": "irritacao", "allergy": "tristeza"}


static func npc_portrait(npc_id: String) -> Texture2D:
	var definition := get_npc(npc_id)
	if definition != null and definition.portrait != null:
		return definition.portrait
	var index := PORTRAIT_ORDER.find(npc_id)
	if index < 0:
		return null
	var frame := AtlasTexture.new()
	frame.atlas = preload("res://assets/ui/retratos.png")
	frame.region = Rect2(index * 32, 0, 32, 32)
	return frame


## "9 de primavera".
static func birthday_text(npc_id: String) -> String:
	var date := birthday_of(npc_id)
	return "%d de %s" % [int(date[1]), String(SEASON_NAMES[date[0]]).to_lower()] if not date.is_empty() else ""


## Semana do quadro de avisos (0 = a primeira do jogo) e o primeiro e o último dia dela.
static func board_week(day: int) -> int:
	return (day - 1) / 7


static func board_week_end(week: int) -> int:
	return week * 7 + 7


# ---------------------------------------------------------------- restaurar o vale (coleções)

## Projetos de restauração, na ordem do livro do coreto. Cada um tem 3 coleções; completar as 3
## restaura o lugar na manhã seguinte. "items": {item (qualquer qualidade): quantidade}; a chave
## RESTORE_ANY_GOLD pede colheitas de ouro de qualquer tipo. "reward": [item ou "coins", quantidade].
const RESTORE_ANY_GOLD := "@ouro"
const RESTORE_PROJECTS := {
	"chafariz": {"name": "Chafariz da praça", "perk": "O chafariz volta a jorrar e nasce mais coleta no vale (+1 por dia em cada mapa).",
		"collections": {
			"coleta_quente": {"name": "Coleta do sol", "items": {"blackberry": 1, "dandelion": 1, "pitanga": 1, "guava": 1}, "reward": ["fertilizer", 10]},
			"coleta_fria": {"name": "Coleta do frio", "items": {"mushroom": 1, "pinhao": 1, "lemon_balm": 1}, "reward": ["herbal_tea", 3]},
			"rio": {"name": "Peixes do rio", "items": {"lambari": 1, "tilapia": 1, "traira": 1, "bagre": 1}, "reward": ["bait", 20]},
		}},
	"feira": {"name": "Feira da vila", "perk": "As barracas da feira abrem aos sábados, com raridades que mudam toda semana.",
		"collections": {
			"horta": {"name": "Cesta da horta", "items": {"turnip": 2, "potato": 2, "carrot": 2, "tomato": 2, "corn": 2, "pumpkin": 2}, "reward": ["coins", 800]},
			"cozinha": {"name": "Cesta da cozinha", "items": {"queijo": 1, "maionese": 1, "geleia": 1, "conserva": 1}, "reward": ["coins", 1000]},
			"ouro": {"name": "Cesta de ouro", "items": {"@ouro": 5}, "reward": ["sprinkler", 2]},
		}},
	"luz": {"name": "Postes acesos", "perk": "Os postes da vila e da Estrada acendem à noite.",
		"collections": {
			"pedreira": {"name": "Pedras da pedreira", "items": {"stone": 50, "copper_ore": 10, "iron_ore": 5}, "reward": ["coins", 600]},
			"mata": {"name": "Coisas da mata", "items": {"wood": 50, "fiber": 20, "acorn": 5}, "reward": ["fertilizer", 10]},
			"brilho": {"name": "Brilho da mina", "items": {"quartz": 2, "glow_stone": 3, "amethyst": 1}, "reward": ["coins", 1200]},
		}},
}
## Com os 3 projetos restaurados, o coreto é reformado na manhã seguinte.
const RESTORE_FINAL := "coreto"
const RESTORE_FINAL_NAME := "Coreto da praça"
const RESTORE_FINAL_PERK := "O coreto é reformado, ganha luzes e a banda do vale toca nos fins de tarde."
const RESTORE_FINAL_REWARD := 5000
## Linhas do resumo da manhã quando um lugar fica pronto.
const RESTORE_DONE_LINES := {
	"chafariz": "O chafariz da praça voltou a jorrar! A nascente trouxe mais coleta para o vale.",
	"feira": "As barracas da feira foram consertadas. A feira abre aos sábados!",
	"luz": "Os postes da vila e da Estrada ganharam lampiões novos. À noite eles acendem.",
	"coreto": "O coreto foi reformado! O vale está restaurado. A associação deixou %d moedas de agradecimento.",
}

## Feira de sábado (com a feira restaurada). B2: as raridades saem da tabela em dados
## (data/fair/raridades.tres): as duas barracas da feira e a barraca do mascate, cada uma com as suas,
## sorteadas por peso com semente fixa pela semana (não mudam ao recarregar).
const FAIR_WEEKDAY := 6
const FAIR_TABLE: FairTable = preload("res://data/fair/raridades.tres")
## Total de raridades por feira (soma de FAIR_TABLE.per_stall).
const FAIR_PER_WEEK := 7
const FAIR_LIMIT := 5
const FAIR_STALL_NAMES := {"feira": "Feira do vale", "mascate": "Barraca do Mascate"}
const FAIR_RECIPE := "recipe:"


static func restore_collections() -> Array[String]:
	var out: Array[String] = []
	for project_id: String in RESTORE_PROJECTS:
		for collection_id: String in RESTORE_PROJECTS[project_id]["collections"]:
			out.append(collection_id)
	return out


static func restore_collection(collection_id: String) -> Dictionary:
	for project_id: String in RESTORE_PROJECTS:
		var collections: Dictionary = RESTORE_PROJECTS[project_id]["collections"]
		if collections.has(collection_id):
			return collections[collection_id]
	return {}


static func restore_project_of(collection_id: String) -> String:
	for project_id: String in RESTORE_PROJECTS:
		if RESTORE_PROJECTS[project_id]["collections"].has(collection_id):
			return project_id
	return ""


## O item serve para a chave da coleção? (a base, em qualquer qualidade; ou colheita de ouro)
static func restore_accepts(key: String, item_id: String) -> bool:
	if key == RESTORE_ANY_GOLD:
		var item: ItemDefinition = ITEMS.get(base_of(item_id))
		return quality_of(item_id) == "ouro" and item != null and item.kind == ItemDefinition.Kind.CROP
	return base_of(item_id) == key


static func restore_key_name(key: String) -> String:
	return "Colheita de ouro (qualquer)" if key == RESTORE_ANY_GOLD else item_name(key)


static func restore_reward_text(reward: Array) -> String:
	if String(reward[0]) == "coins":
		return "%d moedas" % int(reward[1])
	return "%s ×%d" % [item_name(reward[0]), int(reward[1])]


## Raridades da feira na semana: [[chave, preço], ...] de uma barraca ("" = todas). A chave é o
## item ou "recipe:<id>". Sementes "offseason" só entram fora da estação delas; "year" segura as
## novidades do ano 2 (D1). Semente do sorteio: barraca + semana (o ano entra na semana absoluta).
## Semente rara: não vende no Empório, só na feira/mascate (FAIR_TABLE) e em prêmios de festa.
static func is_rare_seed(item_id: String) -> bool:
	if crop_for_seed(item_id) == "" or get_item(item_id).buy_price > 0:
		return false
	for entry: Dictionary in FAIR_TABLE.entries:
		if String(entry["id"]) == item_id:
			return true
	return false


static func fair_stock(day: int, stall: String = "") -> Array:
	if stall == "":
		var all := []
		for each: String in FAIR_TABLE.per_stall:
			all.append_array(fair_stock(day, each))
		return all
	var pool: Array[Dictionary] = []
	for entry: Dictionary in FAIR_TABLE.entries:
		if String(entry.get("stall", "feira")) != stall or int(entry.get("year", 1)) > year_of(day):
			continue
		if entry.has("season") and String(entry["season"]) != season_of(day):
			continue
		if entry.get("offseason", false):
			var crop := get_crop(crop_for_seed(String(entry["id"])))
			if crop == null or crop.grows_in(season_of(day)):
				continue
		pool.append(entry)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("feira_%s_%d" % [stall, board_week(day)])
	var out := []
	for i in mini(int(FAIR_TABLE.per_stall.get(stall, 0)), pool.size()):
		var total := 0
		for entry in pool:
			total += maxi(1, int(entry.get("weight", 1)))
		var roll := rng.randi_range(1, total)
		var index := 0
		while roll > maxi(1, int(pool[index].get("weight", 1))):
			roll -= maxi(1, int(pool[index].get("weight", 1)))
			index += 1
		var pick: Dictionary = pool.pop_at(index)
		out.append([String(pick["id"]), int(pick["price"])])
	return out


## Nome na barraca: o do item, ou "Receita: Moqueca".
static func fair_name(key: String) -> String:
	if key.begins_with(FAIR_RECIPE):
		return "Receita: " + item_name(key.trim_prefix(FAIR_RECIPE))
	return item_name(key)


## A chave da feira existe (item do catálogo ou receita conhecida do jogo)?
static func fair_key_valid(key: String) -> bool:
	if key.begins_with(FAIR_RECIPE):
		return recipe_kind(key.trim_prefix(FAIR_RECIPE)) != ""
	return get_item(key) != null


## Chá de ervas (remédio do Empório): cura a gripe e devolve energia.
const MEDICINE_ENERGY := 30

## Pedidos dos moradores (Pacote K): um por morador, abre com os corações pedidos (e depois da
## primeira conversa); entrega-se com Usar no morador com o item na mão.
const REQUESTS := {
	"tiao_sopa": {"npc": "tiao", "hearts": 0, "item": "turnip", "quantity": 5, "reward": 250,
		"ask": "Me faz um favor? A Lina anda magrinha e eu queria fazer uma sopa de nabo. Me traz 5 nabos?",
		"thanks": "Cinco nabos dos bons! Hoje tem sopa lá em casa. Tome, pelo trabalho."},
	"lina_ovos": {"npc": "lina", "hearts": 2, "item": "egg", "quantity": 2, "reward": 150,
		"ask": "O vovô disse que ovo de galinha feliz é mais gostoso. Você me traz 2 ovos? Pra eu provar!",
		"thanks": "Eles são quentinhos! Vou guardar pro café. Toma, é da minha cofrinha!"},
	"helena_peixe": {"npc": "helena", "hearts": 1, "item": "tilapia", "quantity": 1, "reward": 200,
		"ask": "Prometi à tia um jantar especial e ela adora tilápia. Você pesca uma pra mim na sua lagoa?",
		"thanks": "Uma tilápia linda! A tia vai ficar boba. Toma, e obrigada de coração."},
	"cida_leite": {"npc": "cida", "hearts": 3, "item": "milk", "quantity": 2, "reward": 300,
		"ask": "Quero fazer doce de leite pra vender no Empório. Me consegue 2 litros de leite fresco?",
		"thanks": "Leite fresquinho! O doce vai sair uma beleza. Aqui, pagamento justo, como sempre."},
}

## Pesca (Pacote L): vara do Empório; Usar mirando a água da lagoa lança a boia. O peixe morde
## depois de um tempo e é preciso puxar (Usar de novo) antes que ele fuja.
const FISHING_ROD := "fishing_rod"
const FISHING_ROD_PRICE := 300
## Ferramentas extras do Empório (uma de cada; viram flag ao comprar), na ordem da hotbar.
const SHOP_TOOLS := {"fishing_rod": {"price": 300, "info": "pesca na lagoa da fazenda"},
	"pickaxe": {"price": 500, "info": "quebra as pedras da Pedreira"},
	"axe": {"price": 400, "info": "corta galhos e tocos da fazenda (madeira)"},
	"sickle": {"price": 350, "info": "corta o capim (mato) e dá feno para os bichos"}}

## Mineração (Pacote L-08): na Pedreira nascem pedras quebráveis todo dia (o que sobrou some).
## Picareta na mão, Usar na pedra: cada golpe gasta energia; a pedra quebra com "hits" golpes e
## dá o minério. Sorteio por peso.
const PICKAXE := "pickaxe"
const MINING_ENERGY := 4
const ROCKS_PER_DAY := 14
const ROCKS := {
	"stone": {"hits": 1, "drop": "stone", "weight": 60, "frame": 0},
	"copper": {"hits": 2, "drop": "copper_ore", "weight": 25, "frame": 1},
	"iron": {"hits": 3, "drop": "iron_ore", "weight": 12, "frame": 2},
	"quartz": {"hits": 3, "drop": "quartz", "weight": 3, "frame": 3},
}
const MINING_MAPS := ["quarry"]
const FISHING_ENERGY := 3
## C4: efeito de cada nível de vara: "zone" soma ao tamanho da zona verde, "drain" multiplica o quanto o
## medidor esvazia com o peixe fora da zona, "bait" = a isca funciona.
const ROD_LEVELS := {
	1: {"zone": 0.0, "drain": 1.0, "bait": false},
	2: {"zone": 0.05, "drain": 0.9, "bait": true},
	3: {"zone": 0.09, "drain": 0.75, "bait": true},
	4: {"zone": 0.14, "drain": 0.6, "bait": true},
}
## C4: iscas (gasta 1 por peixe pescado). "wait": multiplica a espera da mordida; "rare": quantas vezes
## dobra o peso dos peixes raros; "maps": só funciona nesses mapas ([] = qualquer água). A escolhida é
## a primeira desta lista que vale ali e que você tem na mochila.
const BAITS := {
	"isca_riacho": {"wait": 0.35, "rare": 1, "maps": ["road"]},
	# Pacote Águas: cada água com a sua isca (a do riacho já existia).
	"isca_minhoca": {"wait": 0.35, "rare": 1, "maps": ["farm"]},
	"isca_cupim": {"wait": 0.35, "rare": 1, "maps": ["quarry"]},
	"isca_rara": {"wait": 0.8, "rare": 2, "maps": []},
	"bait": {"wait": 0.5, "rare": 1, "maps": []},
}
const FISH_WAIT_MIN := 1.5
const FISH_WAIT_MAX := 4.5
const FISH_BITE_WINDOW := 0.9
## Peixes de lagoa brasileira: estações, faixa de horário (minutos), peso no sorteio e bônus
## em dia molhado. A lagoa tem sempre ao menos o lambari.
## Briga no anzol (minijogo da pesca): raridade (FISH_RARITY), tamanho em cm (mín, máx), dificuldade
## (0 = manso, 1 = brabo: zona verde menor, peixe mais rápido) e jeito de nadar:
##   "calmo"    sobe e desce devagar;  "misto" passeia e às vezes dá um tranco;
##   "fundo"    puxa para baixo e fica lá; "saltador" dá arrancadas para cima e para baixo.
## Pacote Águas (19/12): cada peixe tem as águas onde vive ("waters", ver WATERS) e, se só morde no
## fundo, "zone": "fundo" (lançar longe, vara de nível 2+). Sem "zone", morde na beira e no fundo.
const FISH := {
	"lambari": {"seasons": ["spring", "summer", "autumn", "winter"], "from": 360, "to": 1560, "weight": 40, "wet": 0,
		"rarity": 0, "size": [6, 14], "difficulty": 0.15, "motion": "calmo", "waters": ["lagoa", "riacho"]},
	"tilapia": {"seasons": ["spring", "summer", "autumn"], "from": 360, "to": 1080, "weight": 25, "wet": 0,
		"rarity": 0, "size": [15, 35], "difficulty": 0.3, "motion": "misto", "waters": ["lagoa"]},
	"carpa": {"seasons": ["spring", "summer", "autumn", "winter"], "from": 360, "to": 1560, "weight": 15, "wet": 15,
		"rarity": 1, "size": [30, 70], "difficulty": 0.45, "motion": "fundo", "waters": ["lagoa", "poco"]},
	"traira": {"seasons": ["summer", "autumn"], "from": 1020, "to": 1560, "weight": 15, "wet": 0,
		"rarity": 1, "size": [25, 55], "difficulty": 0.55, "motion": "saltador", "waters": ["lagoa"], "zone": "fundo"},
	"bagre": {"seasons": ["spring", "summer", "autumn", "winter"], "from": 1080, "to": 1560, "weight": 15, "wet": 10,
		"rarity": 1, "size": [25, 60], "difficulty": 0.4, "motion": "fundo", "waters": ["riacho"]},
	# Lendário (quest "O Tucunaré Velho", 14/12): peso 0 = nunca vem no sorteio comum; só a quest o
	# faz morder (GameState.roll_fish), na lagoa da fazenda, no verão, com chuva, das 18h às 20h.
	"tucunare_velho": {"seasons": ["summer"], "from": 1080, "to": 1200, "weight": 0, "wet": 0,
		"rarity": 2, "size": [95, 120], "difficulty": 0.8, "motion": "saltador", "waters": ["lagoa"]},
	"tucunare": {"seasons": ["summer"], "from": 360, "to": 1080, "weight": 4, "wet": 0,
		"rarity": 2, "size": [30, 75], "difficulty": 0.75, "motion": "saltador", "waters": ["lagoa"]},
	"pacu": {"seasons": ["summer", "autumn"], "from": 360, "to": 1080, "weight": 8, "wet": 0,
		"rarity": 1, "size": [25, 60], "difficulty": 0.5, "motion": "misto", "waters": ["lagoa"], "zone": "fundo"},
	# Riacho (Estrada): corrente.
	"piaba": {"seasons": ["spring", "summer", "autumn", "winter"], "from": 360, "to": 1200, "weight": 35, "wet": 0,
		"rarity": 0, "size": [5, 12], "difficulty": 0.1, "motion": "calmo", "waters": ["riacho"]},
	"cascudo": {"seasons": ["spring", "summer", "autumn", "winter"], "from": 360, "to": 1560, "weight": 20, "wet": 5,
		"rarity": 0, "size": [10, 30], "difficulty": 0.3, "motion": "fundo", "waters": ["riacho"]},
	"mandi": {"seasons": ["spring", "summer", "autumn", "winter"], "from": 1080, "to": 1560, "weight": 10, "wet": 5,
		"rarity": 1, "size": [15, 30], "difficulty": 0.4, "motion": "fundo", "waters": ["riacho"]},
	"jundia": {"seasons": ["winter"], "from": 360, "to": 1560, "weight": 10, "wet": 0,
		"rarity": 1, "size": [20, 50], "difficulty": 0.45, "motion": "fundo", "waters": ["riacho"]},
	"dourado": {"seasons": ["summer"], "from": 360, "to": 1080, "weight": 4, "wet": 0,
		"rarity": 2, "size": [40, 90], "difficulty": 0.8, "motion": "saltador", "waters": ["riacho"], "zone": "fundo"},
	# Lendário (21/12, quest "O Dourado-Rei" da Marina): só morde com a quest, no riacho, de manhã
	# cedo no verão ou em qualquer hora da cheia (GameState.roll_fish).
	"dourado_rei": {"seasons": ["summer"], "from": 360, "to": 1560, "weight": 0, "wet": 0,
		"rarity": 2, "size": [110, 140], "difficulty": 0.85, "motion": "saltador", "waters": ["riacho"]},
	# Poço da Pedreira: fundo e frio, água de mina.
	"piau": {"seasons": ["spring", "summer", "autumn", "winter"], "from": 360, "to": 1440, "weight": 30, "wet": 0,
		"rarity": 0, "size": [15, 35], "difficulty": 0.3, "motion": "misto", "waters": ["poco"]},
	"truta": {"seasons": ["winter", "spring"], "from": 360, "to": 1080, "weight": 10, "wet": 0,
		"rarity": 1, "size": [25, 55], "difficulty": 0.55, "motion": "saltador", "waters": ["poco"]},
	"curimbata": {"seasons": ["autumn"], "from": 360, "to": 1560, "weight": 8, "wet": 0,
		"rarity": 1, "size": [30, 60], "difficulty": 0.5, "motion": "fundo", "waters": ["poco"], "zone": "fundo"},
	# Lendário (21/12, quest "A Carpa de Pedra" da Joana): só morde com a quest, no inverno, na hora do
	# almoço da pedreira (12h às 14h), como o pai da Joana tentava.
	"carpa_de_pedra": {"seasons": ["winter"], "from": 720, "to": 840, "weight": 0, "wet": 0,
		"rarity": 2, "size": [80, 110], "difficulty": 0.8, "motion": "fundo", "waters": ["poco"]},
	# Lago subterrâneo (mina, andar 15 em diante): sem estação nem hora lá embaixo.
	"bagre_cego": {"seasons": ["spring", "summer", "autumn", "winter"], "from": 360, "to": 1560, "weight": 40, "wet": 0,
		"rarity": 0, "size": [15, 35], "difficulty": 0.3, "motion": "fundo", "waters": ["lago_subterraneo"]},
	"enguia_luminosa": {"seasons": ["spring", "summer", "autumn", "winter"], "from": 360, "to": 1560, "weight": 6, "wet": 0,
		"rarity": 2, "size": [40, 80], "difficulty": 0.7, "motion": "saltador", "waters": ["lago_subterraneo"], "zone": "fundo"},
	# Lendário (História 5, quest "A Pedra-Mãe"): peso 0 = só morde com a quest (GameState.roll_fish).
	"peixe_eco": {"seasons": ["spring", "summer", "autumn", "winter"], "from": 360, "to": 1560, "weight": 0, "wet": 0,
		"rarity": 2, "size": [50, 90], "difficulty": 0.8, "motion": "misto", "waters": ["lago_subterraneo"]},
}
## Pacote Águas: as águas de pesca. "maps": onde fica (a mina vale em qualquer andar com lago);
## "fallback": o que morde quando nada mais está na hora.
const WATERS := {
	"lagoa": {"name": "Lagoa da fazenda", "maps": ["farm"], "fallback": "lambari"},
	"riacho": {"name": "Riacho", "maps": ["road"], "fallback": "piaba"},
	"poco": {"name": "Poço da Pedreira", "maps": ["quarry"], "fallback": "piau"},
	"lago_subterraneo": {"name": "Lago subterrâneo", "maps": ["mine"], "fallback": "bagre_cego"},
}
## Encerramentos de capítulo (Codex, 20/12): uma ilustração 1280×720 por fase da Progressão do roteiro,
## mostrada uma vez quando a fase acontece. 03, 05 e 06 ainda não têm o evento da história no jogo.
const CHAPTERS := [
	{"id": "01_chegada", "title": "Capítulo 1 · A chegada"},
	{"id": "02_o_vale_acorda", "title": "Capítulo 2 · O vale acorda"},
	{"id": "03_fartura_e_ameaca", "title": "Capítulo 3 · Fartura e ameaça"},
	{"id": "04_as_luzes", "title": "Capítulo 4 · As luzes"},
	{"id": "05_a_vila_cresce", "title": "Capítulo 5 · A vila cresce"},
	{"id": "06_o_vale_que_fica", "title": "Capítulo 6 · O vale que fica"},
]
## Placa do epílogo: área livre para a população, em px do quadro de 640×360.
const CHAPTER_PLAQUE := Rect2(37, 246, 135, 33)


static func chapter_title(id: String) -> String:
	for chapter: Dictionary in CHAPTERS:
		if chapter["id"] == id:
			return String(chapter["title"])
	return ""


## Peças de luz nas casas (Codex, 20/12, docs/arte_luzes_interiores.md): por fundo, [peça, canto em px
## da arte 2x do fundo, apoio, base bloqueada (x, y, largura, altura em px do fundo; só lareiras)].
## Apoio "mesa": a peça vai presa ao móvel embaixo dela, desenhada por cima; "parede": logo acima do
## fundo. A arte de apagados/ é trocada pela acesa e ganha halo pelo InteriorLights.
const LIGHT_LAYOUT := {
	"fundo_casa_tiao_v3_2x": [["velas_trio", Vector2(366, 366), "mesa"]],
	"fundo_casa_cida_v3_2x": [["castical", Vector2(247, 364), "mesa"]],
	"fundo_carpintaria_2x": [["lareira_tijolo", Vector2(352, 102), "parede", Rect2(356, 174, 120, 40)]],
	"fundo_casa_marina_2x": [["lampiao_parede", Vector2(388, 78), "parede"]],
	"fundo_casa_rafa_2x": [["lareira_reboco", Vector2(680, 372), "parede", Rect2(684, 444, 120, 40)]],
	"fundo_casa_elias_2x": [["lareira_pedra", Vector2(238, 102), "parede", Rect2(242, 174, 120, 40)],
		["lampiao_ferro", Vector2(812, 174), "mesa"]],
	"fundo_quarto": [["vela_pires", Vector2(356, 94), "mesa"]],
	"fundo_emporio": [["lampiao_cobre", Vector2(145, 124), "mesa"]],
	# Interiores modulares do Codex (22/12): as mesmas peças nos fundos "_neutro". A casa do Tião
	# troca as velas daqui pelas velas modulares da mesa (tiao/velas_trio); a do Elias leva o lampião
	# para cima da bancada nova.
	# Halos sob medida do Codex (23/12): {"halo": png em assets/interior/, "halo_center": centro em px do fundo}.
	"fundo_casa_cida_neutro": [["castical", Vector2(247, 364), "mesa", {"halo": "casa_cida/halo_castical", "halo_center": Vector2(256, 370)}]],
	"fundo_cabana_neutro": [["vela_pires", Vector2(351, 97), "mesa"]],
	"fundo_emporio_neutro": [["lampiao_cobre", Vector2(145, 124), "mesa"]],
	"fundo_carpintaria_neutro": [["lareira_tijolo", Vector2(352, 102), "parede", Rect2(356, 174, 120, 40),
		{"halo": "dita/halo_lareira", "halo_center": Vector2(416, 188)}]],
	"fundo_casa_marina_neutro": [["lampiao_parede", Vector2(388, 78), "parede"]],
	"fundo_casa_rafa_neutro": [["lareira_reboco", Vector2(680, 372), "parede", Rect2(684, 444, 120, 40)]],
	"fundo_casa_elias_neutro": [["lareira_pedra", Vector2(238, 102), "parede", Rect2(242, 174, 120, 40),
		{"halo": "elias/halo_lareira", "halo_center": Vector2(302, 190)}],
		["lampiao_ferro", Vector2(847, 167), "mesa", {"halo": "elias/halo_lampiao", "halo_center": Vector2(859, 196)}]],
}
## Caderno da Marina (Codex, 20/12): a ordem das águas nas páginas e as três borboletas do vale (as
## cores de scripts/fx/butterflies.gd, na mesma ordem dos tints).
const CADERNO_WATERS := ["lagoa", "riacho", "poco", "lago_subterraneo"]
const CADERNO_BUTTERFLIES := [
	{"id": "amarela", "name": "Borboleta-amarela", "note": "A mais comum. Pousa nos girassóis e some quando o tempo fecha."},
	{"id": "lilas", "name": "Borboleta-lilás", "note": "Gosta das flores roxas. Voa baixinho, quase rente às pétalas."},
	{"id": "branca", "name": "Borboleta-branca", "note": "Tímida: aparece de manhã cedo e foge da sombra de quem chega."},
]
## No fundo, os peixes raros pesam mais (multiplica) e saem maiores (curva do tamanho mais aberta).
const DEEP_RARE_MULT := 2
const DEEP_SIZE_CURVE := 1.2
## O fundo fica a até tantas células além da beira, na direção em que se lança.
const DEEP_CAST_REACH := 2
## Lago subterrâneo: andar da mina a partir do qual o salão tem lago.
const MINE_LAKE_FROM := 15
## História 5 (20/12): os objetos da história no chão da mina, por andar (GameState.mine_relic diz
## quando cada um aparece): o lampião do Dito (Eco 5), o caderno do Bastião (Eco 7) e a Pedra-Mãe
## (Eco 8). "art": a peça (sem arte própria ainda; ver ARTE_PENDENTE), "light": cor e força do brilho.
const MINE_RELICS := {
	"lampiao": {"floor": 7, "name": "Lampião velho", "art": "res://assets/mine/lampiao_dito.png",
		"light": [Color("#ffcf8a"), 0.25]},
	"caderno": {"floor": 12, "name": "Caderno de projeto", "art": "res://assets/mine/caderno_bastiao.png",
		"light": [Color("#ffe3b0"), 0.2]},
	"pedra_mae": {"floor": 25, "name": "Pedra-Mãe", "art": "res://assets/mine/pedra_mae.png",
		"anim": ["res://assets/mine/pedra_mae_anim.png", 8, 4, 12.0],
		"light": [Color(0.45, 1.0, 0.92), 1.6]},
}
## Receita que vem de história: de onde ela sai (dica do caderno de receitas).
const QUEST_RECIPE_HINTS := {"caderno_bastiao": "caderno do Bastião, no andar 12 da mina (a Joana forja as juntas)",
	"cha_lua_cheia": "a Helena ensina numa noite de lua cheia (dia 15), na lagoa da fazenda"}
## Com a Pedra-Mãe (História 5), cada Pedra Luminosa carrega mais o golem.
const GOLEM_STONE_CHARGE_MAE := 40
## Seu Zeca na boca da mina às terças (História 5, depois de "O irmão Dito"), em dia seco.
const ZECA_MINE_SCHEDULE := [[360, ""], [420, "road", Vector2i(26, 13), Vector2i(0, 1)],
	[600, "quarry", Vector2i(13, 3), Vector2i(0, -1)], [900, "road", Vector2i(26, 13), Vector2i(0, 1)],
	[1080, "village", Vector2i(19, 26), Vector2i(0, 1)], [1200, ""]]
## Achados no anzol: chance por mordida e o peso de cada objeto (vale pouco na venda).
const FISH_FIND_CHANCE := 0.05
const FISH_FINDS := {"bota_velha": 50, "garrafa_com_bilhete": 30, "moeda_antiga_1965": 20}
## Raridade: nome e cor (HUD da pesca).
const FISH_RARITY := [
	{"name": "Comum", "color": Color(0.78, 0.8, 0.76)},
	{"name": "Incomum", "color": Color(0.45, 0.85, 0.5)},
	{"name": "Raro", "color": Color(1.0, 0.78, 0.3)},
]
## Minijogo (barra vertical, posições de 0 = fundo a 1 = topo): a zona verde sobe enquanto Usar está
## apertado e cai sozinha; peixe dentro da zona enche o medidor, fora dele esvazia.
const FISH_BAR_START := 0.3
const FISH_BAR_FILL := 0.2
const FISH_BAR_DRAIN := 0.14
## Tamanho da zona verde: do peixe mais manso ao mais brabo.
const FISH_ZONE_EASY := 0.32
const FISH_ZONE_HARD := 0.2
const FISH_ZONE_LIFT := 2.4
const FISH_ZONE_GRAVITY := 1.8
const FISH_ZONE_DRAG := 2.0
const FISH_ZONE_MAX_SPEED := 1.0

## Coleta (Pacote L): o que nasce no mato de cada estação, na fazenda e na vila. Cada mapa ganha
## FORAGE_PER_DAY itens por dia, até FORAGE_MAX no chão; o que é de outra estação murcha.
const FORAGE := {
	"spring": ["blackberry", "dandelion", "erva_do_amor"],
	"summer": ["pitanga", "guava"],
	"autumn": ["mushroom", "pinhao", "erva_do_amor"],
	"winter": ["pinhao", "lemon_balm"],
}
const FORAGE_MAPS := ["farm", "village", "road"]
const FORAGE_FIRST_DAY := 3
const FORAGE_PER_DAY := 2
const FORAGE_MAX := 5

## Festivais das estações (Fase 7, Pacote P): um dia por estação, na praça da vila, das 10h às
## 18h, com chuva ou sol. Nesse dia os moradores vão todos para a festa e o Empório não abre.
## O Seu Tião apresenta o concurso: o jogador inscreve um item do tipo pedido (uma vez por festa)
## e a nota é o preço de venda do item: "first" ou mais = 1º lugar, "second" ou mais = 2º, senão 3º.
const FESTIVAL_START_MINUTES := 600
const FESTIVAL_END_MINUTES := 1080
const FESTIVAL_HOST := "tiao"
const FESTIVAL_TALK_BONUS := 20
const FESTIVAL_PRIZES := {1: 500, 2: 250, 3: 80}
const FESTIVALS := {
	"primavera": {"season": "spring", "day": 12, "name": "Festa da Primavera",
		"contest": "Concurso da Horta", "kinds": ["CROP"], "first": 80, "second": 40,
		"invite": "o concurso da horta: traga a melhor colheita da sua roça",
		"lines": {"tiao": "Hoje é a Festa da Primavera! Tem concurso da horta. Quer inscrever alguma colheita?",
			"lina": "Olha as bandeirinhas! Eu ajudei a pendurar as azuis!",
			"cida": "Fechei o Empório hoje: festa é festa. Prove o bolo de fubá!"}},
	"lagoa": {"season": "summer", "day": 20, "name": "Festa da Lagoa",
		"contest": "Concurso de Pesca", "kinds": ["FISH"], "first": 100, "second": 60,
		"invite": "o concurso de pesca: traga o melhor peixe da lagoa",
		"lines": {"tiao": "Festa da Lagoa! No meu tempo eu tirava cada tucunaré... Quer inscrever um peixe?",
			"lina": "O vovô diz que já pescou um peixe do meu tamanho. Eu não acredito!",
			"cida": "Calor bom pra festa. Trouxe limonada pra todo mundo."}},
	"colheita": {"season": "autumn", "day": 14, "name": "Festa da Colheita",
		"contest": "Concurso da Colheita", "kinds": ["CROP"], "first": 160, "second": 85,
		"invite": "o concurso da colheita: traga o maior orgulho da sua lavoura",
		"lines": {"tiao": "A Festa da Colheita é a mais antiga do vale. Vai inscrever o quê esse ano?",
			"lina": "Teve abóbora maior que eu no ano passado!",
			"cida": "Época de fartura! Quem colhe bem, vende bem."}},
	"pinhao": {"season": "winter", "day": 24, "name": "Festa do Pinhão",
		"contest": "Concurso de Quitutes", "kinds": ["PRODUCT"], "first": 100, "second": 50,
		"invite": "o concurso de quitutes: traga o melhor ovo ou leite do seu sítio",
		"lines": {"tiao": "Pinhão na chapa e fogueira acesa! Tem concurso de quitutes da fazenda. Quer inscrever?",
			"lina": "Pinhão quentinho é a melhor coisa do inverno!",
			"cida": "Quentão sem álcool pra criançada, e pra quem vai dirigir a carroça!"}},
}
## D1: variações das festas por ano e as brincadeiras da barraca (data/festivals/festas.tres).
const FESTIVAL_BOOK: FestivalBook = preload("res://data/festivals/festas.tres")
## D1: pedidos extras do quadro (a partir do ano 2), em data/board/pedidos_extras.tres.
const BOARD_EXTRAS: BoardExtras = preload("res://data/board/pedidos_extras.tres")


## A festa como ela é naquele ano (0 = ano atual): a base de FESTIVALS com a variação mais nova
## que já vale (nome, concurso, falas mescladas, brincadeira).
static func festival(festival_id: String, year: int = 0) -> Dictionary:
	if year <= 0:
		year = GameState.year()
	var out: Dictionary = FESTIVALS[festival_id].duplicate(true)
	out["activity"] = String(FESTIVAL_BOOK.base_activity.get(festival_id, "argolas"))
	var best := 0
	for variant: Dictionary in FESTIVAL_BOOK.variants:
		if String(variant["id"]) != festival_id or int(variant.get("year", 1)) > year or int(variant.get("year", 1)) < best:
			continue
		best = int(variant.get("year", 1))
		for key: String in variant:
			if key == "lines":
				(out["lines"] as Dictionary).merge(variant["lines"], true)
			elif key != "id" and key != "year":
				out[key] = variant[key]
	return out


## Onde cada morador fica na festa (praça da vila).
# ---------------------------------------------------------------- Ano 2 (20/12)

## Enfermeira Bia: chega no verão do Ano 2, com a vila passando de 10 moradores (marca "posto").
const POSTO_ARRIVAL_DAY := 141
const POSTO_POPULATION := 10
## Desmaio com a Bia no vale: acorda com 3/4 da energia (sem ela, metade).
const FAINT_ENERGY_BIA := 0.75
## Dr. Valter, da Mineradora Serra Alta: visita a praça no outono do Ano 1 (dia 15) e volta no dia da
## votação (28 de inverno do Ano 2). Não mora no vale (não conta na população).
const VISITORS: Array[String] = ["valter"]
const VALTER_VISIT_DAY := 71
const VOTE_DAY := 224
const VALTER_ROWS := [[360, ""], [540, "village", Vector2i(16, 23), Vector2i(0, 1)], [960, ""]]
const VALTER_VOTE_ROWS := [[360, ""], [570, "village", Vector2i(16, 23), Vector2i(0, -1)], [900, ""]]
## A assembleia (dia da votação) e o Dia da Aurora (28 de outono, do Ano 2 em diante): os moradores
## se juntam na praça (no lugar de festa de cada um) entre "from" e "to".
const VOTE_FROM := 600
const VOTE_TO := 840
const AURORA_SEASON := "autumn"
const AURORA_DAY := 28
const AURORA_FROM := 1020
const AURORA_TO := 1200
## Sinais de "vale vivo" que pesam na votação (cada um vale um): os 4 projetos, a população, o
## relatório da Marina (peixes avistados), os Ecos e a Moda do Vale.
const VOTE_POPULATION := 12
const VOTE_FISH_REPORT := 12
const VOTE_ECOS := 6
const VOTE_SIGNS := 8
## Seu Zeca doente (quest "Coração de pescador"): a partir do dia 8 do inverno do Ano 2 ele fica na
## porta do rancho; a Bia percebe depois de dois dias.
const ZECA_SICK_FROM_DAY := 8
const ZECA_SICK_ROWS := [[360, ""], [480, "road", Vector2i(28, 15), Vector2i(0, 1)], [1020, ""]]
## Tonho no apagão: toca no coreto escuro.
const TONHO_BLACKOUT_ROWS := [[360, ""], [1080, "village", Vector2i(22, 26), Vector2i(0, -1)], [1260, ""]]
## O que se diz na assembleia sobre cada sinal de vale vivo.
const VOTE_SIGN_WORDS := {"chafariz": "o chafariz jorrando", "feira": "a feira de sábado", "luz": "as luzes da praça",
	"coreto": "o coreto com banda", "populacao": "a vila cheia de gente", "relatorio_marina": "o relatório da Marina sobre o riacho",
	"ecos": "as lembranças da Aurora", "moda_do_vale": "a Moda do Vale"}
## Dia da Aurora com o Seu Tião, na praça.
const AURORA_DAY_LINES: Array[String] = [
	"Hoje é o Dia da Aurora. A vila inteira vem pra praça, cada um com uma lembrança dela.",
	"A Cida trouxe o livro-caixa, o Zeca trouxe o lampião do Dito, a Lina trouxe um desenho de borboleta. Eu trouxe semente de milho, como sempre.",
	"Ela ia rir de ver tanta gente parada por causa dela. Depois ia mandar todo mundo de volta pro trabalho.",
]
## Dr. Valter: na visita do outono do Ano 1 e no dia da votação.
const VALTER_VISIT_LINES: Array[String] = [
	"Boa tarde! Valter, da Mineradora Serra Alta. Estou fazendo um levantamento do vale.",
	"A Mina Velha tem minério para trinta anos. Com máquina moderna, a gente tira tudo em dez. Emprego, estrada asfaltada, progresso.",
	"O riacho? Bom, ele vai precisar mudar de lugar. Mas riacho a gente arruma outro. A Associação vai votar, no fim do ano que vem. Pense com carinho.",
]
const VALTER_VOTE_LINES: Array[String] = [
	"Dia de votação. Eu trouxe os papéis, o mapa e um bolo de fubá da cidade, pra ninguém dizer que eu não sei chegar.",
	"Seja qual for o resultado, eu respeito. Mas é a última vez que a mineradora faz proposta para este vale.",
]
const VALTER_AFTER_LINES: Array[String] = [
	"A vila votou. Eu faço relatório para a diretoria e volto pra cidade. Vale bonito, o de vocês. Teimoso, mas bonito.",
]

# ---------------------------------------------------------------- histórias de morador (21/12)

## Lua cheia: dia 15 de qualquer estação. A Helena fica na lagoa da fazenda até as 22h.
const FULL_MOON_DAY := 15
const HELENA_MOON_ROWS := [[360, ""], [540, "village", Vector2i(23, 17), Vector2i.UP], [780, "casa_cida", Vector2i(12, 8), Vector2i.UP],
	[900, "farm", Vector2i(10, 14), Vector2i.LEFT], [1320, ""]]
## Aula de campo: na quarta de sol, a Rosa leva a turma à fazenda das 9h às 11h.
const ROSA_FIELD_ROWS := [[360, ""], [540, "farm", Vector2i(13, 14), Vector2i.DOWN], [660, "escola", Vector2i(8, 3), Vector2i(0, 1)],
	[840, "village", Vector2i(17, 25), Vector2i(0, 1)], [1080, ""]]
## Encomenda de flores da escola (depois da Aula de campo): toda segunda, 3 flores iguais por um valor fixo.
const SCHOOL_FLOWERS: Array[String] = ["sunflower", "carnation", "daisy"]
const SCHOOL_FLOWER_COUNT := 3
const SCHOOL_FLOWER_PAY := 300
## Juca ajudante (Cem galinhas): aos domingos recolhe os ovos e guarda no baú de casa.
const JUCA_EGG_WEEKDAY := 0
## Cenas de coração que esperam uma história (a de 6 da Helena espera "A carta que ela não mandou").
const HEART_EVENT_NEEDS := {"helena": {6: "carta_helena"}}
## A carta da Helena: inverno, dias 1 a 3, das 9h às 13h, com 5 corações.
const HELENA_LETTER_DAYS := 3
const HELENA_LETTER_HEARTS := 5


## A carta que a Helena não mandou.
const HELENA_LETTER_LINES: Array[String] = [
	"Bom dia, {player}. Posso te mostrar uma coisa? A universidade me escreveu. Querem que eu volte para terminar o mestrado em botânica.",
	"É um ano na cidade. Eu escrevi a resposta faz uma semana. Está aqui no bolso. Não mandei.",
	"O que você acha que eu devo fazer? Pode ser sincero.",
]
const HELENA_STAY_LINES: Array[String] = [
	"Você quer que eu fique? ...Então eu fico. Olha: rasguei a carta.",
	"O mestrado pode esperar. As ervas daqui não esperam, e eu também não quero esperar. Mas guarda esse pedido, que um dia eu vou cobrar.",
]
const HELENA_GO_LINES: Array[String] = [
	"Você acha que eu devo ir? ...É. Acho que eu precisava ouvir isso de alguém que não fosse eu.",
	"Eu mando a carta hoje. Faço o semestre de inverno e volto para o plantio do verão. As mudas eu deixo com a Lina, que já sabe regar.",
]
## Onde os pais da Lina ficam na Festa da Colheita (ao lado do Seu Tião, em (18,14)).
const LINA_PARENTS_SPOTS := {"pai_lina": Vector2i(17, 14), "mae_lina": Vector2i(16, 14)}
## Turma da Rosa (Codex, 21/12): as quatro crianças da aula de campo, em volta da professora.
const ROSA_CLASS_ART := ["npc_turma_rosa_01", "npc_turma_rosa_02", "npc_turma_rosa_03", "npc_turma_rosa_04"]
## Easter egg: sábado à noite, quem entra na casa da Rosa pode pegá-la provando o biquíni (metade das
## vezes, sorteio fixo pelo dia). Ela expulsa o jogador.
const ROSA_BIKINI_WEEKDAY := 6
const ROSA_BIKINI_FROM := 1080
const ROSA_BIKINI_TO := 1260
const ROSA_BIKINI_CELL := Vector2i(12, 6)
const ROSA_BIKINI_LINES: Array[String] = [
	"AAAAH! {player}?! Não se bate mais na porta neste vale?!",
	"É um biquíni, tá? Pra Festa do Verão... ou pra lagoa... ou pra ninguém, que eu nem sei se vou usar!",
	"FORA! Agora! E se contar pro Tonho, eu te reprovo em matemática!",
]
const ROSA_BIKINI_AGAIN: Array[String] = [
	"DE NOVO?! {player}, isso já é perseguição!",
	"Sábado à noite é o meu dia de provar roupa, todo mundo no vale sabe! Menos você, pelo jeito. FORA!",
]


## A aula de campo da Rosa está acontecendo agora na fazenda (a turma aparece em volta dela).
static func rosa_class_on_farm(minutes: int) -> bool:
	var rows: Array = ROSA_FIELD_ROWS
	return not GameState.is_wet_today() and weekday(GameState.day) == 3 and GameState.quest_status("aula_campo") == "active" \
		and npc_present("rosa") and minutes >= int(rows[1][0]) and minutes < int(rows[2][0])


## Easter egg da Rosa: hoje, a esta hora, ela está provando o biquíni em casa?
static func rosa_bikini(minutes: int) -> bool:
	if not npc_present("rosa") or weekday(GameState.day) != ROSA_BIKINI_WEEKDAY or GameState.festival_today() != "" \
			or GameState.spouse == "rosa" or minutes < ROSA_BIKINI_FROM or minutes >= ROSA_BIKINI_TO:
		return false
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(["biquini", GameState.weather_seed, GameState.day])
	return rng.randf() < 0.5


## Os pais da Lina na Festa da Colheita (depois da Carta para a cidade).
const LINA_PARENTS_LINES: Array[String] = [
	"{player}! Olha quem veio! O papai e a mamãe! Eles leram a carta e vieram de ônibus!",
	"(Ao lado do Tião, um casal acena de longe. A mãe segura o desenho de borboleta.)",
	"Eles disseram que vão vir em toda Festa da Colheita. E que eu posso ficar com o vovô, porque aqui eu sou feliz. Eu sou mesmo.",
]


# ---------------------------------------------------------------- Ano 3 (21/12)

## O Ano 3 começa no dia 225 (1 da primavera). Dois desbloqueios, um por semana no máximo:
## - Pousada da Praça (Dona Nena): 8 feiras boas seguidas, ou pelo tempo no dia 15 da primavera.
## - Cooperativa do Vale (Seu Elias): 2.000 itens vendidos pela caixa de envio, ou no dia 1 do verão.
## Quem chega segundo espera YEAR3_UNLOCK_GAP dias depois do primeiro.
const YEAR3_FIRST_DAY := 225
const POUSADA_FAIRS := 8
const POUSADA_LATE_DAY := 239
const COOP_ITEMS := 2000
const COOP_LATE_DAY := 253
const YEAR3_UNLOCK_GAP := 7
## Feira boa: a semana (domingo a sábado) com feira no sábado em que a caixa de envio rendeu isto ou mais.
const FAIR_GOOD_EARNED := 1000
## Cooperativa: a caixa de envio paga 10% a mais; o produto da semana (uma colheita da estação), 50%.
const COOP_BONUS := 0.10
const COOP_WEEK_BONUS := 0.5
const COOP_ELIAS_ROWS := [[360, ""], [480, "cooperativa", Vector2i(11, 4), Vector2i(0, 1)],
	[1020, "village", Vector2i(29, 7), Vector2i(0, -1)], [1200, ""]]
const COOP_ELIAS_WET_ROWS := [[360, ""], [480, "cooperativa", Vector2i(11, 4), Vector2i(0, 1)], [1080, ""]]
## Padaria da Dona Nena: toda sexta de manhã leva do baú de casa até estas quantidades, pagando 25% a mais.
## Cada linha: [itens aceitos, do melhor para o comum; quantos].
const BAKERY_WEEKDAY := 5
const BAKERY_ORDER := [[["egg_large", "egg"], 6], [["milk_large", "milk"], 3], [["farinha_de_mandioca"], 1]]
const BAKERY_PAY := 1.25
## Hóspedes da pousada: sábado e domingo (sem festa), das 9h às 17h. Dois dos três grupos por dia.
## No sábado ficam na feira, no domingo na praça; com chuva, no café da pousada.
const VISITOR_GROUPS := [["visitante_casal_a", "visitante_casal_b"],
	["visitante_familia_mae", "visitante_familia_pai", "visitante_familia_crianca"], ["visitante_mochileiro"]]
const VISITOR_FROM := 540
const VISITOR_TO := 1020
## Lugar de cada um: [sábado (feira), domingo (praça), chuva (pousada)], com a direção.
const VISITOR_SPOTS := {
	"visitante_casal_a": [[Vector2i(30, 13), Vector2i.UP], [Vector2i(15, 26), Vector2i.UP], [Vector2i(9, 8), Vector2i.LEFT]],
	"visitante_casal_b": [[Vector2i(31, 13), Vector2i.UP], [Vector2i(16, 26), Vector2i.UP], [Vector2i(13, 7), Vector2i.DOWN]],
	"visitante_familia_mae": [[Vector2i(34, 13), Vector2i.UP], [Vector2i(21, 26), Vector2i.UP], [Vector2i(5, 8), Vector2i.LEFT]],
	"visitante_familia_pai": [[Vector2i(35, 13), Vector2i.UP], [Vector2i(22, 26), Vector2i.UP], [Vector2i(4, 7), Vector2i.DOWN]],
	"visitante_familia_crianca": [[Vector2i(33, 13), Vector2i.UP], [Vector2i(20, 26), Vector2i.UP], [Vector2i(6, 7), Vector2i.DOWN]],
	"visitante_mochileiro": [[Vector2i(32, 14), Vector2i.UP], [Vector2i(26, 23), Vector2i.LEFT], [Vector2i(9, 6), Vector2i.DOWN]],
}
## Lembranças: cada hóspede quer levar uma por dia (sorteada da lista dele), pagando 50% a mais.
const VISITOR_PAY := 1.5
const VISITOR_WISHES := {
	"visitante_casal_a": ["geleia", "mel_silvestre", "mel_margarida", "sunflower", "tecido"],
	"visitante_casal_b": ["queijo", "mel_girassol", "conserva", "molho_de_pimenta", "hidromel"],
	"visitante_familia_mae": ["doce_de_leite", "geleia", "strawberry", "suco_de_maracuja", "la"],
	"visitante_familia_pai": ["queijo", "pamonha", "pe_de_moleque", "tempero_pronto", "corn"],
	"visitante_familia_crianca": ["pacoca", "pe_de_moleque", "doce_de_goiaba", "strawberry", "egg"],
	"visitante_mochileiro": ["pacoca", "queijo", "mel_silvestre", "peixe_assado", "doce_de_abobora"],
}
## Epílogo: uma semana depois da segunda chegada, a vila se reúne na praça às 17h (repete todo dia,
## fora de festa, até o jogador ouvir o Seu Tião). Depois, o capítulo 6 e o jogo segue livre.
const EPILOGUE_GAP := 7
const EPILOGUE_FROM := 1020
const EPILOGUE_TO := 1200
const EPILOGUE_LINES: Array[String] = [
	"Chegou, {player}. Senta aqui. Olha a praça: a Dona Nena trouxe pão de queijo pra vila inteira, o Elias fechou a Cooperativa mais cedo e o Tonho afinou a viola duas vezes.",
	"Quando você chegou, a placa da entrada não dizia nada. Hoje a Associação repintou: {population} moradores e contando. O \"e contando\" eu pintei de novo. Continua sendo a parte mais importante.",
]
const EPILOGUE_RIACHO: Array[String] = [
	"E o riacho continua lá, correndo do mesmo jeito que corria quando a Aurora era menina. O Zeca jura que o tucunaré dele voltou. Deixa ele jurar.",
]
const EPILOGUE_LICENCA: Array[String] = [
	"A mineradora ficou com a Pedreira de cima, como a votação mandou. Mas o riacho está protegido em lei, e ano que vem a gente conversa de novo. Com mais gente na praça. Olha quanta gente.",
]
const EPILOGUE_END: Array[String] = [
	"A Aurora dizia que vale não se salva. Vale se habita. Você habitou, {player}. A gente só foi chegando junto.",
	"Agora vai. A fazenda continua sua, o vale continua nosso, e amanhã o sol nasce do mesmo lado. Não tem fim, não. Tem é o dia seguinte.",
]


## Hóspedes da pousada hoje (lista vazia fora do fim de semana, em festa ou sem a pousada).
static func visitors_on(day_number: int) -> Array[String]:
	var out: Array[String] = []
	var wd := weekday(day_number)
	if not GameState.has_flag("pousada") or (wd != 0 and wd != FAIR_WEEKDAY) or festival_on(day_number) != "":
		return out
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(["visitas", GameState.weather_seed, day_number])
	var skip := rng.randi_range(0, VISITOR_GROUPS.size() - 1)
	for i in VISITOR_GROUPS.size():
		if i != skip:
			for visitor_id: String in VISITOR_GROUPS[i]:
				out.append(visitor_id)
	return out


## Agenda do hóspede hoje: da porta da pousada até o lugar dele, e de volta às 17h. Os pais da Lina:
## na Festa da Colheita (depois da carta), das 10h às 19h, ao lado do Seu Tião.
static func visitor_rows(visitor_id: String, wet: bool) -> Array:
	if LINA_PARENTS_SPOTS.has(visitor_id):
		if GameState.festival_today() != "colheita" or not GameState.has_flag("lina_carta"):
			return []
		return [[DAY_START_MINUTES, ""], [600, "village", LINA_PARENTS_SPOTS[visitor_id], Vector2i.DOWN], [1140, ""]]
	if not visitors_on(GameState.day).has(visitor_id):
		return []
	var spots: Array = VISITOR_SPOTS[visitor_id]
	if wet:
		return [[DAY_START_MINUTES, ""], [VISITOR_FROM, "pousada", spots[2][0], spots[2][1]], [VISITOR_TO, ""]]
	var spot: Array = spots[0] if weekday(GameState.day) == FAIR_WEEKDAY else spots[1]
	return [[DAY_START_MINUTES, ""], [VISITOR_FROM, "village", spot[0], spot[1]], [VISITOR_TO, ""]]


## O que o hóspede quer levar hoje (sorteio fixo pelo dia).
static func visitor_wish(visitor_id: String, day_number: int) -> String:
	var wishes: Array = VISITOR_WISHES.get(visitor_id, [])
	if wishes.is_empty():
		return ""
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(["lembranca", visitor_id, day_number])
	return String(wishes[rng.randi_range(0, wishes.size() - 1)])


## Quanto o hóspede paga pela lembrança (50% a mais, arredondado de 5 em 5).
static func visitor_price(item_id: String) -> int:
	return maxi(10, int(round(get_item(item_id).sell_price * VISITOR_PAY / 5.0)) * 5)


## Produto da semana da Cooperativa: uma colheita da estação (sorteio fixo pela semana).
static func coop_week_item(day_number: int) -> String:
	var pool: Array[String] = []
	for crop_id: String in CROPS:
		var crop := get_crop(crop_id)
		if crop.grows_in(season_of(day_number)) and not pool.has(crop.harvest_item_id):
			pool.append(crop.harvest_item_id)
	if pool.is_empty():
		return ""
	pool.sort()
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(["cooperativa", board_week(day_number)])
	return pool[rng.randi_range(0, pool.size() - 1)]


## Mascate fora de época (Ano 2 em diante): um dia sorteado por estação, barraca na praça com 1 raridade.
const MASCATE_EXTRA_ITEMS := 1


## Dia (1–28) da visita extra do Mascate na estação de `day` (sorteio fixo pela partida, nunca sábado
## nem dia de festa).
static func mascate_extra_day(day_number: int) -> int:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([GameState.weather_seed, "mascate", year_of(day_number), season_of(day_number)])
	var first := day_number - day_of_season_of(day_number) + 1
	for i in 40:
		var d := rng.randi_range(3, 26)
		if weekday(first + d - 1) != FAIR_WEEKDAY and festival_on(first + d - 1) == "":
			return d
	return 3


static func day_of_season_of(day_number: int) -> int:
	return (day_number - 1) % DAYS_PER_SEASON + 1


## A linha da agenda com a reunião na praça entre `from` e `to`: antes e depois, a rotina de sempre.
static func with_gathering(rows: Array, from: int, to: int, spot: Array) -> Array:
	var out: Array = []
	var at_to: Array = [0, ""]
	for row: Array in rows:
		if int(row[0]) < from:
			out.append(row)
		if int(row[0]) <= to:
			at_to = row
	out.append([from, "village", spot[0], spot[1]])
	var back := at_to.duplicate()
	back[0] = to
	out.append(back)
	for row: Array in rows:
		if int(row[0]) > to:
			out.append(row)
	return out


const FESTIVAL_SPOTS := {
	"helena": [Vector2i(22, 15), Vector2i.DOWN],
	"tiao": [Vector2i(18, 14), Vector2i.DOWN],
	"lina": [Vector2i(16, 17), Vector2i.RIGHT],
	"cida": [Vector2i(20, 15), Vector2i.DOWN],
}

## Diário (Fase 7, Pacote Q): o que o jogador já colheu, pescou, coletou e minerou (contagem
## por item) e quanto já ganhou com a caixa de envio.
const JOURNAL_CATEGORIES := ["harvested", "caught", "foraged", "mined", "cooked"]
const JOURNAL_TITLES := {"harvested": "Colheitas", "caught": "Peixes", "foraged": "Coleta", "mined": "Minérios", "cooked": "Receitas"}
## Conquistas: "type" diz o que conta.
##   count: total na categoria (ou de um "item"); collection: um de cada item da categoria;
##   earned: moedas ganhas na caixa; hearts: corações com "npcs" moradores (0 = todos);
##   festival_win: um 1º lugar; animals: animais no pasto; upgrades_max: tudo no nível máximo.
const ACHIEVEMENTS := {
	"primeira_colheita": {"name": "Primeira colheita", "info": "Colha qualquer coisa da lavoura.", "type": "count", "category": "harvested", "target": 1},
	"mao_na_terra": {"name": "Mão na terra", "info": "Colha 200 vezes.", "type": "count", "category": "harvested", "target": 200},
	"horta_completa": {"name": "Horta completa", "info": "Colha cada uma das culturas do vale.", "type": "collection", "category": "harvested"},
	"primeiro_peixe": {"name": "Fisgou!", "info": "Pesque um peixe.", "type": "count", "category": "caught", "target": 1},
	"lagoa_inteira": {"name": "Conhece as águas", "info": "Pesque cada peixe de cada água do vale.", "type": "collection", "category": "caught"},
	"mateiro": {"name": "Mateiro", "info": "Colete cada coisa que nasce no mato.", "type": "collection", "category": "foraged"},
	"pedra_sobre_pedra": {"name": "Pedra sobre pedra", "info": "Quebre 50 pedras na Pedreira.", "type": "count", "category": "mined", "target": 50},
	"brilho_quartzo": {"name": "Brilho do quartzo", "info": "Ache um quartzo.", "type": "count", "category": "mined", "item": "quartz", "target": 1},
	"pe_de_meia": {"name": "Pé-de-meia", "info": "Ganhe 10.000 moedas com a caixa de envio.", "type": "earned", "target": 10000},
	"amigo_do_vale": {"name": "Amigo do vale", "info": "Chegue a 5 corações com um morador.", "type": "hearts", "npcs": 1, "target": 5},
	"querido_por_todos": {"name": "Querido por todos", "info": "Chegue a 5 corações com todos os moradores.", "type": "hearts", "npcs": 0, "target": 5},
	"campeao_da_festa": {"name": "Campeão da festa", "info": "Ganhe o 1º lugar num concurso de festival.", "type": "festival_win", "target": 1},
	"granja_cheia": {"name": "Granja cheia", "info": "Tenha 10 animais no pasto.", "type": "animals", "target": 10},
	"cozinheiro": {"name": "Cozinha de vó", "info": "Cozinhe cada receita do fogão.", "type": "collection", "category": "cooked"},
	"casamento": {"name": "Laço de fita", "info": "Case-se no vale.", "type": "married", "target": 1},
	"tudo_de_ouro": {"name": "Tudo de ouro", "info": "Compre todas as melhorias do Empório.", "type": "upgrades_max", "target": 1},
	"bom_vizinho": {"name": "Bom vizinho", "info": "Entregue 10 pedidos do quadro de avisos.", "type": "board", "target": 10},
	"vale_restaurado": {"name": "Vale restaurado", "info": "Complete as coleções do livro do coreto e reforme o coreto.", "type": "restore", "target": 4},
}

const SHOP_OPEN_MINUTES := 540
const SHOP_CLOSE_MINUTES := 1080

## Mapas por ID estável (o save guarda o ID do mapa onde o jogador está).

const MAPS := {
	"farm": "res://scenes/maps/farm.tscn",
	"house": "res://scenes/maps/house.tscn",
	"village": "res://scenes/maps/village.tscn",
	# Estrada do Vale (atualização dos mapas): liga a fazenda, a vila e a Pedreira.
	"road": "res://scenes/maps/road.tscn",
	"shop": "res://scenes/maps/shop.tscn",
	"quarry": "res://scenes/maps/quarry.tscn",
	# E1: casas da vila por dentro (montadas em código, HomeMap + GameData.HOMES).
	"casa_tiao": "res://scenes/maps/casa_tiao.tscn",
	"casa_cida": "res://scenes/maps/casa_cida.tscn",
	# C2: a estufa por dentro (montada em código, GreenhouseMap).
	"greenhouse": "res://scenes/maps/greenhouse.tscn",
	# Pacote Abrigos (19/12): galinheiro e curral por dentro (montados em código, ShelterMap).
	"galinheiro": "res://scenes/maps/galinheiro.tscn",
	"curral": "res://scenes/maps/curral.tscn",
	# História 3: casas dos moradores novos.
	"carpintaria": "res://scenes/maps/carpintaria.tscn",
	"casa_marina": "res://scenes/maps/casa_marina.tscn",
	"casa_rafa": "res://scenes/maps/casa_rafa.tscn",
	"casa_elias": "res://scenes/maps/casa_elias.tscn",
	"posto_saude": "res://scenes/maps/posto_saude.tscn",
	"escola": "res://scenes/maps/escola.tscn",
	"casa_rosa": "res://scenes/maps/casa_rosa.tscn",
	"casa_tonho": "res://scenes/maps/casa_tonho.tscn",
	# Ano 3: a pousada (térreo e quartos) e a cooperativa.
	"pousada": "res://scenes/maps/pousada.tscn",
	"pousada_quartos": "res://scenes/maps/pousada_quartos.tscn",
	"cooperativa": "res://scenes/maps/cooperativa.tscn",
	# Oficina da Joana (22/12): a ferraria por dentro (ResidentHomeMap).
	"oficina_joana": "res://scenes/maps/oficina_joana.tscn",
	# Pacote U: a mina (um mapa só; o andar vem de GameState.mine_floor e é gerado por código).
	"mine": "res://scenes/maps/mine.tscn",
	# Só em builds de depuração (alçapão na casa); ver DebugTools e DebugRoom.
	"debug_room": "res://scenes/maps/debug_room.tscn",
}
## Música de cada mapa (faixas do Autoload Music).
## E1: casas da vila por dentro. "furniture": [png, célula de base esquerda, largura (na escala 0,5 do HomeMap), células
## bloqueadas, opções opcionais {"floor": tapete no chão sem colisão, "flip": espelhado, "dx"/"dy": desloca N px}].
## "residents": quem mora lá (com corações suficientes, a porta abre fora de hora). Abertas das 8h às 20h.
## Casas v3 com cômodos: "walls"/"floors"/"passages" em px do jogo (ver HomeMap._build_rooms) e
## "door_cells" (a soleira ocupa duas células). Móveis altos longe das janelas (decisão do Marcos, 26/11).
const HOMES := {
	"casa_tiao": {"name": "Casa do Seu Tião", "size": Vector2i(16, 11), "door": Vector2i(4, 10), "entry": Vector2i(4, 9),
		"door_cells": [Vector2i(4, 10), Vector2i(5, 10)],
		"village_entry": "porta_tiao", "residents": ["tiao", "lina"],
		# v3 (Codex, 27/11): sala com cozinha à esquerda, quarto do Tião em cima à direita, quartinho
		# da Lina embaixo. Medidas em px do jogo (metade de docs/arte_casa_tiao_v3_geometria.json).
		# Interior modular (Codex, 22/12): fundo com vidros transparentes e móveis de tiao/ com 10 px de
		# sombra embaixo ("shadow_px"), nas mesmas células. Fogão, lampião e as três velas da mesa têm luz
		# modular (InteriorLights.MODULAR), cada um com fase própria.
		"backdrop": "res://assets/interior/fundo_casa_tiao_neutro.png", "shadow_px": 10,
		"walls": [Rect2(0, 0, 512, 82), Rect2(0, 0, 16.5, 352), Rect2(496, 0, 16, 352),
			Rect2(0, 331, 138.5, 21), Rect2(170.5, 331, 341.5, 21), Rect2(138.5, 343, 32, 9),
			Rect2(295.5, 0, 9, 104), Rect2(295.5, 140.5, 9, 101), Rect2(295.5, 279.5, 9, 72.5),
			Rect2(304.5, 172, 191.5, 62)],
		"floors": [Rect2(16.5, 85.5, 279, 245.5), Rect2(304.5, 85.5, 191.5, 86.5), Rect2(304.5, 237, 191.5, 94)],
		"passages": [Rect2(295.5, 104, 9, 36.5), Rect2(295.5, 241.5, 9, 38)],
		"furniture": [["tiao/tapete_trancado", Vector2i(4, 7), 4, [], {"floor": true, "dy": -20}],
			["tiao/radio_mesinha", Vector2i(1, 3), 1, [Vector2i(1, 3)]],
			["tiao/cadeira_balanco", Vector2i(2, 3), 1, [Vector2i(2, 3)]],
			["tiao/fogao_apagado", Vector2i(4, 3), 1, [Vector2i(4, 3)], {"luz": "fogao_tiao", "phase": 0}],
			["tiao/cesto_lenha", Vector2i(5, 3), 1, [Vector2i(5, 3)]],
			["tiao/vaso", Vector2i(8, 9), 1, [Vector2i(8, 9)]],
			["tiao/mesa", Vector2i(5, 6), 2, [Vector2i(5, 6), Vector2i(6, 6)]],
			# As velas ficam em cima da mesa: ordenam logo depois dela ("sort_dy" desce só a base).
			["tiao/velas_trio_apagado", Vector2i(5, 5), 2, [], {"dy": 10, "sort_dy": 22.5, "luz": "velas_tiao", "phase": 6}],
			["tiao/cadeira_simples", Vector2i(4, 6), 1, [Vector2i(4, 6)]],
			["tiao/cadeira_simples", Vector2i(7, 6), 1, [Vector2i(7, 6)]],
			["tiao/cadeira_simples", Vector2i(5, 7), 1, [Vector2i(5, 7)], {"dx": 16}],
			["tiao/estante", Vector2i(1, 9), 2, [Vector2i(1, 9), Vector2i(2, 9)]],
			["tiao/guarda_roupa", Vector2i(11, 3), 1, [Vector2i(11, 3)]],
			["tiao/criado_mudo", Vector2i(12, 3), 1, [Vector2i(12, 3)]],
			["tiao/cama_tiao", Vector2i(13, 3), 2, [Vector2i(13, 3), Vector2i(14, 3)]],
			["tiao/lampiao_banquinho_apagado", Vector2i(6, 3), 1, [Vector2i(6, 3)], {"luz": "lampiao_tiao", "phase": 3}],
			["tiao/cabideiro_chapeu", Vector2i(10, 4), 1, [Vector2i(10, 4)]],
			["tiao/cama_lina", Vector2i(13, 8), 2, [Vector2i(13, 8), Vector2i(14, 8)]],
			["tiao/criado_mudo", Vector2i(12, 8), 1, [Vector2i(12, 8)]],
			["tiao/cadeira_simples", Vector2i(11, 8), 1, [Vector2i(11, 8)]]]},
	"casa_cida": {"name": "Casa da Dona Cida", "size": Vector2i(16, 11), "door": Vector2i(11, 10), "entry": Vector2i(11, 9),
		"door_cells": [Vector2i(11, 10), Vector2i(12, 10)],
		"village_entry": "porta_cida", "residents": ["cida", "helena"],
		# v3 (Codex, 27/11): cozinha à esquerda, quarto da Cida e da Helena em cima à direita, sala
		# embaixo. Medidas em px do jogo (metade de docs/arte_casa_cida_v3_geometria.json).
		# Interior modular (Codex, 22/12): móveis de casa_cida/ nas mesmas células, com 10 px de sombra
		# embaixo; o fogão tem luz modular e o castiçal continua pelo LIGHT_LAYOUT.
		"backdrop": "res://assets/interior/fundo_casa_cida_neutro.png", "shadow_px": 10,
		"walls": [Rect2(0, 0, 256, 89), Rect2(256, 0, 256, 82), Rect2(0, 0, 16, 352), Rect2(497.5, 0, 14.5, 352),
			Rect2(0, 332.5, 358, 19.5), Rect2(403.5, 332.5, 108.5, 19.5), Rect2(358, 344, 45.5, 8),
			Rect2(253.5, 0, 5.5, 220), Rect2(259, 161.5, 96, 56), Rect2(405, 161.5, 92.5, 56)],
		"floors": [Rect2(16, 92.5, 237.5, 240), Rect2(259, 85.5, 238.5, 76), Rect2(259, 220, 238.5, 112.5)],
		"passages": [Rect2(355, 161.5, 50, 58.5), Rect2(253.5, 220, 5.5, 112.5)],
		"furniture": [["casa_cida/tapete_retalhos", Vector2i(10, 8), 4, [], {"floor": true}],
			["casa_cida/guarda_louca", Vector2i(1, 4), 1, [Vector2i(1, 3), Vector2i(1, 4)]],
			["casa_cida/pia", Vector2i(2, 3), 2, [Vector2i(2, 3), Vector2i(3, 3)]],
			["casa_cida/fogao_apagado", Vector2i(4, 3), 1, [Vector2i(4, 3)], {"luz": "fogao_cida"}],
			["casa_cida/filtro_barro", Vector2i(5, 3), 1, [Vector2i(5, 3)]],
			["casa_cida/bancada", Vector2i(6, 3), 1, [Vector2i(6, 3)]],
			["casa_cida/flores_amarelas", Vector2i(7, 3), 1, [Vector2i(7, 3)]],
			["casa_cida/mesa_cozinha", Vector2i(3, 6), 2, [Vector2i(3, 6), Vector2i(4, 6)]],
			["casa_cida/cadeira", Vector2i(2, 6), 1, [Vector2i(2, 6)]],
			["casa_cida/cadeira", Vector2i(5, 6), 1, [Vector2i(5, 6)]],
			["casa_cida/cadeira", Vector2i(3, 7), 1, [Vector2i(3, 7)], {"dx": 16}],
			["casa_cida/cama_cida", Vector2i(9, 3), 2, [Vector2i(9, 3), Vector2i(10, 3)]],
			["casa_cida/bau", Vector2i(11, 3), 1, [Vector2i(11, 3)]],
			["casa_cida/criado_mudo", Vector2i(12, 3), 1, [Vector2i(12, 3)]],
			["casa_cida/cama_helena", Vector2i(13, 3), 2, [Vector2i(13, 3), Vector2i(14, 3)]],
			["casa_cida/comoda", Vector2i(1, 9), 2, [Vector2i(1, 9), Vector2i(2, 9)]],
			["casa_cida/sofa", Vector2i(13, 7), 2, [Vector2i(13, 7), Vector2i(14, 7)]],
			["casa_cida/mesa_centro", Vector2i(13, 8), 2, [Vector2i(13, 8), Vector2i(14, 8)], {"dy": -4}],
			["casa_cida/maquina_costura", Vector2i(8, 7), 1, [Vector2i(8, 7)]],
			["casa_cida/flores_rosas", Vector2i(9, 7), 1, [Vector2i(9, 7)]],
			["casa_cida/margaridas", Vector2i(10, 7), 1, [Vector2i(10, 7)]]]},
}
const HOME_OPEN := 480
const HOME_CLOSE := 1200
const HOME_FRIEND_HEARTS := 6
## C2: lavouras de dentro (estufa): planta em qualquer estação, nada morre na virada, a chuva não rega.
const INDOOR_FIELDS := ["greenhouse"]
const MAP_MUSIC := {"galinheiro": "fazenda", "curral": "fazenda", "carpintaria": "casa", "casa_marina": "casa", "casa_rafa": "casa", "casa_elias": "casa", "posto_saude": "casa", "escola": "casa", "casa_rosa": "casa", "casa_tonho": "casa", "pousada": "casa", "pousada_quartos": "casa", "cooperativa": "casa", "oficina_joana": "casa", "casa_tiao": "casa", "casa_cida": "casa", "greenhouse": "fazenda", "farm": "fazenda", "house": "casa", "village": "vila", "shop": "emporio", "quarry": "vila", "road": "fazenda", "debug_room": "casa", "mine": "casa"}
## Pacote M: ao ar livre a música muda à noite (a partir das 19h) e nos dias de chuva.
const OUTDOOR_MUSIC := ["farm", "village", "quarry", "road"]
const NIGHT_MUSIC_FROM := 1140


static func music_for(map_id: String, minutes: int, wet: bool, clock_on: bool) -> String:
	var base: String = MAP_MUSIC.get(map_id, "")
	if not OUTDOOR_MUSIC.has(map_id):
		return base
	if clock_on and minutes >= NIGHT_MUSIC_FROM:
		return "noite"
	if wet:
		return "chuva"
	return base
## Ferramentas que o jogador sempre tem: primeiros slots da hotbar, nunca no inventário.
const TOOLS: Array[String] = ["hoe", "watering_can"]
## Quantidade temporária de balanceamento; o resto se compra na barraca.
const STARTER_INVENTORY := {"turnip_seed": 5}
const STARTER_EQUIPPED := "hoe"


static func get_crop(crop_id: String) -> CropDefinition:
	return CROPS.get(crop_id)


static func get_animal(kind: String) -> AnimalDefinition:
	return ANIMALS.get(kind)


## Melhoria que leva o alvo ao próximo nível ("" se já está no máximo).
## Minérios que a melhoria pede (item -> quantidade); {} se não pedir nada.
static func upgrade_materials(upgrade_id: String) -> Dictionary:
	return UPGRADES.get(upgrade_id, {}).get("materials", {})


## "3 minério de ferro + 2 quartzo" (sem as quantidades que já tem).
static func materials_text(materials: Dictionary) -> String:
	var parts := PackedStringArray()
	for item_id: String in materials:
		parts.append("%d %s" % [materials[item_id], item_name(item_id).to_lower()])
	return " + ".join(parts)


static func next_upgrade(target: String, current_level: int) -> String:
	for upgrade_id: String in UPGRADES:
		if UPGRADES[upgrade_id]["target"] == target and int(UPGRADES[upgrade_id]["level"]) == current_level + 1:
			return upgrade_id
	return ""


## Estação de um dia do calendário (dia 1 = 1º da primavera do ano 1).
## Onde o morador está nesse minuto: {at, map, cell, facing}; map "" = em casa. Sem agenda: {}.
## festival: dia de festa (Pacote P) — todos na praça das 10h às 18h, com chuva ou sol.
static func npc_slot(npc_id: String, minutes: int, wet: bool, festival: bool = false) -> Dictionary:
	var rows := _schedule_rows(npc_id, wet, festival)
	if rows.is_empty():
		# Sem agenda (ou morador que ainda não chegou ao vale, D1): fica em casa.
		return {"at": 0, "map": "", "cell": Vector2i.ZERO, "facing": Vector2i.DOWN}
	var index := 0
	for i in rows.size():
		if int(rows[i][0]) <= minutes:
			index = i
	return _slot_from(rows[index])


## Onde estava antes do trecho atual (para saber por qual porta chega). Antes do primeiro: em casa.
static func npc_previous_slot(npc_id: String, minutes: int, wet: bool, festival: bool = false) -> Dictionary:
	var rows := _schedule_rows(npc_id, wet, festival)
	var index := -1
	for i in rows.size():
		if int(rows[i][0]) <= minutes:
			index = i
	return _slot_from(rows[index - 1]) if index >= 1 else {"at": 0, "map": "", "cell": Vector2i.ZERO, "facing": Vector2i.DOWN}


## Célula por onde o morador entra/sai de map_id vindo de (ou indo para) other_map; (-1,-1) se não houver.
## A porta da casa do Tonho, quando ele decide ficar (8 corações) e a casa sai da ruína.
const TONHO_HOME_DOOR := Vector2i(31, 27)


static func npc_door(npc_id: String, map_id: String, other_map: String) -> Vector2i:
	if npc_id == "tonho" and map_id == "village" and other_map == "" and GameState.has_flag("tonho_fica"):
		return TONHO_HOME_DOOR
	var doors: Dictionary = _schedule_of(npc_id).get("doors", {}).get(map_id, {})
	for key in [other_map, "*", ""]:
		if doors.has(key):
			return doors[key]
	return Vector2i(-1, -1)


static func _schedule_rows(npc_id: String, wet: bool, festival: bool = false) -> Array:
	if VISITOR_DEFS.has(npc_id):
		return visitor_rows(npc_id, wet)
	var schedule := _schedule_of(npc_id)
	if schedule.is_empty() or (GameState.spouse != npc_id and not npc_present(npc_id)):
		return []
	var spot := festival_spot(npc_id)
	if festival and not spot.is_empty():
		if GameState.spouse == npc_id:
			# Casados vão à festa saindo de casa e voltam para casa.
			return [schedule["dry"][0], [FESTIVAL_START_MINUTES, "village", spot[0], spot[1]], schedule["dry"][-1]]
		return [[DAY_START_MINUTES, ""], [FESTIVAL_START_MINUTES, "village", spot[0], spot[1]], [FESTIVAL_END_MINUTES, ""]]
	# Ano 2: o Dr. Valter só aparece na visita e na votação.
	if npc_id == "valter":
		if GameState.day == VALTER_VISIT_DAY:
			return VALTER_ROWS
		return VALTER_VOTE_ROWS if GameState.day == VOTE_DAY else []
	var rows := _routine_rows(npc_id, schedule, wet)
	# Ano 2: assembleia da votação e Dia da Aurora: todos na praça, no lugar de festa de cada um.
	var gathering := GameState.gathering_today()
	if not gathering.is_empty() and not spot.is_empty() and not rows.is_empty():
		return with_gathering(rows, int(gathering["from"]), int(gathering["to"]), spot)
	return rows


static func _routine_rows(npc_id: String, schedule: Dictionary, wet: bool) -> Array:
	# Ano 2: Seu Zeca doente fica na porta do rancho; o Tonho toca no apagão.
	if npc_id == "zeca" and GameState.has_flag("zeca_doente"):
		return ZECA_SICK_ROWS
	# Oficina da Joana (23/12): nas manhãs secas de quinta ela sai à porta da ferraria (a conversa do
	# prego com a Dita, PASSING "prego") e volta para a forja ao meio-dia.
	if npc_id == "joana" and not wet and weekday(GameState.day) == 4 and GameState.spouse != "joana":
		return JOANA_THURSDAY_ROWS
	if npc_id == "tonho" and GameState.blackout_today():
		return TONHO_BLACKOUT_ROWS
	# Histórias de morador: a Helena na lagoa na lua cheia; a Rosa com a turma na fazenda.
	if npc_id == "helena" and not wet and GameState.day_of_season() == FULL_MOON_DAY and GameState.spouse != "helena":
		return HELENA_MOON_ROWS
	if npc_id == "rosa" and not wet and weekday(GameState.day) == 3 and GameState.quest_status("aula_campo") == "active":
		return ROSA_FIELD_ROWS
	var key := "wet" if wet else "dry"
	# Ano 3: com a Cooperativa aberta, o Seu Elias passa o dia na mesa de registro (menos às quartas,
	# quando desce para a cidade).
	if npc_id == CITY_TRADER and GameState.has_flag("cooperativa") and weekday(GameState.day) != 3:
		return COOP_ELIAS_WET_ROWS if wet else COOP_ELIAS_ROWS
	# História 3: com obra da Carpintaria em andamento, a Dita passa o dia trabalhando na fazenda.
	if npc_id == CARPENTER and GameState.works_pending() and not wet:
		return [[DAY_START_MINUTES, ""], [CARPENTER_FARM_FROM, "farm", CARPENTER_FARM_CELL, Vector2i.UP], [CARPENTER_FARM_TO, ""]]
	# História 5: depois de "O irmão Dito", o Seu Zeca passa as manhãs de terça na boca da mina.
	if npc_id == "zeca" and not wet and GameState.has_flag("zeca_mina") and weekday(GameState.day) == 2:
		return ZECA_MINE_SCHEDULE
	# História 3: rotina por dia da semana ("wed_dry": o Elias viaja às quartas), antes da estação.
	var weekday_key := "%s_%s" % [WEEKDAY_KEYS[weekday(GameState.day)], key]
	if schedule.has(weekday_key):
		return schedule[weekday_key]
	# B1: rotina por estação ("summer_dry", "winter_wet"...), senão a de sempre.
	var seasonal := "%s_%s" % [GameState.season(), key]
	return schedule.get(seasonal, schedule.get(key, []))


## Agenda do morador: a de casado (SPOUSE_SCHEDULE) para quem casou com o jogador.
static func _schedule_of(npc_id: String) -> Dictionary:
	if GameState.spouse == npc_id and npc_id != "":
		return SPOUSE_SCHEDULES_BY.get(npc_id, SPOUSE_SCHEDULE)
	# Roteiro (casamento com a Joana): o Juca muda junto e dorme no quarto das crianças da fazenda.
	if npc_id == "juca" and GameState.spouse == "joana":
		return JUCA_FARM_SCHEDULE
	if NPC_SCHEDULES.has(npc_id):
		return NPC_SCHEDULES[npc_id]
	var definition := get_npc(npc_id)
	return definition.schedule if definition != null else {}


static func _slot_from(row: Array) -> Dictionary:
	return {"at": int(row[0]), "map": String(row[1]),
		"cell": row[2] if row.size() > 2 else Vector2i.ZERO, "facing": row[3] if row.size() > 3 else Vector2i.DOWN}


## "6:00", "13:40", "0:10" (depois da meia-noite volta a 0).
static func clock_text(minutes: int) -> String:
	return "%d:%02d" % [(minutes / 60) % 24, minutes % 60]


static func season_of(day: int) -> String:
	return SEASONS[((day - 1) / DAYS_PER_SEASON) % SEASONS.size()]


static func day_of_season(day: int) -> int:
	return (day - 1) % DAYS_PER_SEASON + 1


static func year_of(day: int) -> int:
	return (day - 1) / (DAYS_PER_SEASON * SEASONS.size()) + 1


## "Primavera, dia 3" (com o ano a partir do segundo).
static func calendar_text(day: int) -> String:
	var text := "%s, dia %d" % [SEASON_NAMES[season_of(day)], day_of_season(day)]
	return text + (" · ano %d" % year_of(day) if year_of(day) > 1 else "")


## Tempo de jogo: "45 min", "3 h 05 min".
static func play_time_text(seconds: float) -> String:
	var total_minutes := int(seconds) / 60
	if total_minutes < 60:
		return "%d min" % total_minutes
	return "%d h %02d min" % [total_minutes / 60, total_minutes % 60]


## "Fisgou!", "Pé-de-meia!" (nome com exclamação, sem dobrar).
static func achievement_title(achievement_id: String) -> String:
	var title := String(ACHIEVEMENTS[achievement_id]["name"])
	return title if title.ends_with("!") else title + "!"


## Itens de uma categoria do diário, na ordem do catálogo (para a coleção e a tela).
static func journal_items(category: String) -> Array[String]:
	var out: Array[String] = []
	match category:
		"harvested":
			for item_id: String in ITEMS:
				if get_item(item_id).kind == ItemDefinition.Kind.CROP:
					out.append(item_id)
		"caught":
			for fish_id: String in FISH:
				out.append(fish_id)
		"foraged":
			for season: String in SEASONS:
				for item_id: String in FORAGE[season]:
					if not out.has(item_id):
						out.append(item_id)
		"cooked":
			for dish_id: String in RECIPES:
				out.append(dish_id)
		"mined":
			for rock: Dictionary in ROCKS.values():
				if not out.has(rock["drop"]):
					out.append(rock["drop"])
			for item_id: String in MINE_FINDS:
				if not out.has(item_id):
					out.append(item_id)
	return out


## ID do festival desse dia do calendário, ou "".
static func festival_on(day: int) -> String:
	for festival_id: String in FESTIVALS:
		var f: Dictionary = FESTIVALS[festival_id]
		if f["season"] == season_of(day) and int(f["day"]) == day_of_season(day):
			return festival_id
	return ""


## O item vale para o concurso do festival (pelo tipo).
static func contest_accepts(festival_id: String, item_id: String) -> bool:
	var item := get_item(item_id)
	if item == null or not FESTIVALS.has(festival_id):
		return false
	return festival(festival_id)["kinds"].has(ItemDefinition.Kind.keys()[item.kind])


## Colocação (1, 2 ou 3) de um item no concurso: pela nota (preço de venda).
static func contest_place(festival_id: String, item_id: String) -> int:
	var f: Dictionary = festival(festival_id)
	var score := get_item(item_id).sell_price
	if score >= int(f["first"]):
		return 1
	if score >= int(f["second"]):
		return 2
	return 3


## Com artigo, para frases: "na primavera e no outono".
static func seasons_text(seasons: PackedStringArray) -> String:
	var parts := PackedStringArray()
	for season: String in seasons:
		parts.append(("na " if season == "spring" else "no ") + String(SEASON_NAMES[season]).to_lower())
	if parts.size() <= 1:
		return "".join(parts)
	return ", ".join(parts.slice(0, parts.size() - 1)) + " e " + parts[parts.size() - 1]


static func get_npc(npc_id: String) -> NpcDefinition:
	return NPCS.get(npc_id, VISITOR_DEFS.get(npc_id))


static func get_item(item_id: String) -> ItemDefinition:
	if item_id.contains(QUALITY_SEP):
		return _quality_item(item_id)
	return ITEMS.get(item_id)


# ---------------------------------------------------------------- qualidade (prata e ouro)

## Colheitas (e produtos das máquinas) têm qualidade: normal, prata e ouro. Cada qualidade é uma pilha
## própria, com id "base@prata" / "base@ouro": vale QUALITY_PRICE vezes mais, ganha uma estrelinha no
## ícone e conta mais no concurso e no presente. Receitas, pedidos e máquinas aceitam qualquer qualidade
## (GameState.count_any / remove_any, gastando a pior primeiro).
const QUALITY_SEP := "@"
const QUALITIES: Array[String] = ["prata", "ouro"]
const QUALITY_NAMES := {"prata": "de prata", "ouro": "de ouro"}
const QUALITY_PRICE := {"prata": 1.25, "ouro": 1.5}
## Presente de qualidade: pontos de amizade a mais.
const QUALITY_GIFT := {"prata": 1.25, "ouro": 1.5}
## Chance de prata e de ouro na colheita: [prata, ouro], sem e com adubo. Sortudo soma QUALITY_LUCK.
const QUALITY_CHANCE := {"plain": [0.18, 0.04], "fertilized": [0.35, 0.15]}
const QUALITY_LUCK := 0.08
const QUALITY_STAR_COLORS := {"prata": [Color("#e6ecf2"), Color("#8c98a6")], "ouro": [Color("#ffd84a"), Color("#c47f12")]}
static var _quality_cache := {}


## O item pode ter qualidade? (colheitas da lavoura e produtos das máquinas)
static func has_quality(item_id: String) -> bool:
	var item: ItemDefinition = ITEMS.get(base_of(item_id))
	return item != null and (item.kind == ItemDefinition.Kind.CROP or ARTISAN_PRODUCTS.has(item.id))


static func base_of(item_id: String) -> String:
	return item_id.get_slice(QUALITY_SEP, 0)


## "" (normal), "prata" ou "ouro".
static func quality_of(item_id: String) -> String:
	return item_id.get_slice(QUALITY_SEP, 1) if item_id.contains(QUALITY_SEP) else ""


static func with_quality(item_id: String, quality: String) -> String:
	var base := base_of(item_id)
	return base if quality == "" or not has_quality(base) else base + QUALITY_SEP + quality


## O item e as qualidades dele, da pior para a melhor.
static func quality_variants(item_id: String) -> Array[String]:
	var base := base_of(item_id)
	var out: Array[String] = [base]
	if has_quality(base):
		for q: String in QUALITIES:
			out.append(base + QUALITY_SEP + q)
	return out


## Todos os ids de item na ordem do catálogo, com as qualidades logo depois de cada um (para as listas).
static func all_item_ids() -> Array[String]:
	var out: Array[String] = []
	for item_id: String in ITEMS:
		out.append_array(quality_variants(item_id))
	return out


static func _quality_item(item_id: String) -> ItemDefinition:
	if _quality_cache.has(item_id):
		return _quality_cache[item_id]
	var base: ItemDefinition = ITEMS.get(base_of(item_id))
	var quality := quality_of(item_id)
	if base == null or not QUALITIES.has(quality) or not has_quality(base.id):
		return null
	var item := base.duplicate() as ItemDefinition
	item.id = item_id
	item.display_name = "%s %s" % [base.display_name, QUALITY_NAMES[quality]]
	item.sell_price = int(round(base.sell_price * float(QUALITY_PRICE[quality])))
	item.buy_price = 0
	item.icon = _starred_icon(base.icon, quality)
	_quality_cache[item_id] = item
	return item


## Ícone com a estrelinha da qualidade no canto de baixo à esquerda.
static func _starred_icon(icon: Texture2D, quality: String) -> Texture2D:
	if icon == null:
		return null
	var image := icon.get_image()
	if image == null:
		return icon
	image = image.duplicate()
	image.decompress()
	image.convert(Image.FORMAT_RGBA8)
	var unit := maxi(1, image.get_width() / 16)
	var star := ["..#..", ".###.", "#####", ".###.", "#.#.#"]
	var fill: Color = QUALITY_STAR_COLORS[quality][0]
	var edge: Color = QUALITY_STAR_COLORS[quality][1]
	var top := image.get_height() - 6 * unit
	for y in star.size():
		for x in 5:
			if star[y][x] != "#":
				continue
			for dy in unit:
				for dx in unit:
					image.set_pixel(unit + x * unit + dx, top + y * unit + dy, fill if y < 4 else edge)
	# Contorno escuro em volta da estrela.
	var outline := Color(0.12, 0.08, 0.06)
	for y in range(-1, 6):
		for x in range(-1, 6):
			var inside: bool = y >= 0 and y < 5 and x >= 0 and x < 5 and star[y][x] == "#"
			if inside:
				continue
			var near := false
			for n: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var ny := y + n.y
				var nx := x + n.x
				if ny >= 0 and ny < 5 and nx >= 0 and nx < 5 and star[ny][nx] == "#":
					near = true
			if near:
				for dy in unit:
					for dx in unit:
						var px := unit + x * unit + dx
						var py := top + y * unit + dy
						if px >= 0 and py >= 0 and px < image.get_width() and py < image.get_height():
							image.set_pixel(px, py, outline)
	return ImageTexture.create_from_image(image)


const TOOL_ICONS := {
	"hoe": [preload("res://assets/items/hoe_2.png"), preload("res://assets/items/hoe_3.png")],
	"watering_can": [preload("res://assets/items/watering_can_2.png"), preload("res://assets/items/watering_can_3.png")],
	"pickaxe": [preload("res://assets/items/pickaxe_2.png"), preload("res://assets/items/pickaxe_3.png")],
	# Varas 2 (bambu), 3 (fibra) e 4 (mestre); a de nível 1 é o ícone do item.
	"fishing_rod": [preload("res://assets/items/fishing_rod_2.png"), preload("res://assets/items/fishing_rod_3.png"),
		preload("res://assets/items/fishing_rod_4.png")],
}


static func item_icon(item_id: String, level: int = 1) -> Texture2D:
	var variants: Array = TOOL_ICONS.get(item_id, [])
	if level >= 2 and level - 2 < variants.size():
		return variants[level - 2]
	var item := get_item(item_id)
	return item.icon if item != null else null


static func item_name(item_id: String) -> String:
	var item := get_item(item_id)
	return item.display_name if item != null else item_id


static func is_tool_item(item_id: String) -> bool:
	return TOOLS.has(item_id) or SHOP_TOOLS.has(item_id)


## Cultura plantada por esta semente ("" se o item não for semente).
static func crop_for_seed(item_id: String) -> String:
	for crop_id: String in CROPS:
		if (CROPS[crop_id] as CropDefinition).seed_item_id == item_id:
			return crop_id
	return ""


## Colheitas, produtos dos animais, peixes e coleta podem ser presente (sementes, ração, remédio e
## ferramentas não).
static func is_giftable(item_id: String) -> bool:
	var item := get_item(item_id)
	return item != null and item.kind in [ItemDefinition.Kind.CROP, ItemDefinition.Kind.PRODUCT,
		ItemDefinition.Kind.FISH, ItemDefinition.Kind.FORAGE, ItemDefinition.Kind.MINERAL, ItemDefinition.Kind.DISH]


## Peixes que podem morder agora (estação e hora), com o peso de cada um no sorteio. water: a água
## (WATERS; "" = qualquer uma); deep: a boia está no fundo (sem isso, os peixes só de fundo não vêm).
static func fish_weights(season: String, minutes: int, wet: bool, water: String = "", deep: bool = false) -> Dictionary:
	var out := {}
	for fish_id: String in FISH:
		var f: Dictionary = FISH[fish_id]
		# Lendários (peso 0) só mordem pela quest deles (GameState.roll_fish).
		if int(f["weight"]) == 0 and int(f["wet"]) == 0:
			continue
		if water != "" and not (f.get("waters", []) as Array).has(water):
			continue
		if water != "" and String(f.get("zone", "")) == "fundo" and not deep:
			continue
		# Lá embaixo não tem estação nem hora.
		if water == "lago_subterraneo" or (f["seasons"].has(season) and minutes >= int(f["from"]) and minutes < int(f["to"])):
			out[fish_id] = int(f["weight"]) + (int(f["wet"]) if wet else 0)
	if out.is_empty():
		out[String(WATERS.get(water, {}).get("fallback", "lambari"))] = 1
	return out


## Pacote Águas: a água de pesca de um mapa ("" = nenhuma conhecida; a mina conta em qualquer andar).
static func water_of(map_id: String) -> String:
	if map_id.begins_with("mine"):
		return "lago_subterraneo"
	for water: String in WATERS:
		if (WATERS[water]["maps"] as Array).has(map_id):
			return water
	return ""


## Peixes de uma água (para o diário e a TV), na ordem do catálogo.
static func fish_of_water(water: String) -> Array[String]:
	var out: Array[String] = []
	for fish_id: String in FISH:
		if (FISH[fish_id].get("waters", []) as Array).has(water):
			out.append(fish_id)
	return out


## Lembrança (Pacote S, pingente): vai para a mão, não se vende nem vira presente comum.
static func is_keepsake(item_id: String) -> bool:
	var item := get_item(item_id)
	return item != null and item.kind == ItemDefinition.Kind.KEEPSAKE


## Prato do fogão (Pacote R): come pela hotbar.
static func is_food(item_id: String) -> bool:
	var item := get_item(item_id)
	return item != null and item.kind == ItemDefinition.Kind.DISH


## "2 nabo + 1 leite" (ingredientes da receita).
static func ingredients_text(dish_id: String) -> String:
	return materials_text(RECIPES[dish_id]["ingredients"])


static func is_medicine(item_id: String) -> bool:
	var item := get_item(item_id)
	return item != null and item.kind == ItemDefinition.Kind.MEDICINE


## Pedido de um morador ("" se não houver).
static func request_for(npc_id: String) -> String:
	for request_id: String in REQUESTS:
		if REQUESTS[request_id]["npc"] == npc_id:
			return request_id
	return ""


## Itens que se pode guardar no inventário (ferramentas não).
static func is_storable(item_id: String) -> bool:
	return get_item(item_id) != null and not is_tool_item(item_id)


# ---------------------------------------------------------------- craft e receitas (Pacote T)

## Dia da semana: 1 = segunda ... 6 = sábado, 0 = domingo (o dia 1 do jogo é segunda).
static func weekday(day: int) -> int:
	return day % 7


const WEEKDAY_NAMES := ["Dom", "Seg", "Ter", "Qua", "Qui", "Sex", "Sáb"]
## Chaves das rotinas por dia da semana (NpcDefinition.schedule: "wed_dry", "sat_wet"...).
const WEEKDAY_KEYS := ["sun", "mon", "tue", "wed", "thu", "fri", "sat"]
const WEEKDAY_LONG := ["domingo", "segunda", "terça", "quarta", "quinta", "sexta", "sábado"]


static func is_tv_cooking_day(day: int) -> bool:
	return weekday(day) == TV_COOKING_WEEKDAY


## "cook" (fogão) ou "craft" (bancada); "" se não for receita.
static func recipe_kind(recipe_id: String) -> String:
	if RECIPES.has(recipe_id):
		return "cook"
	if CRAFT_RECIPES.has(recipe_id):
		return "craft"
	return ""


static func is_placeable(item_id: String) -> bool:
	return PLACEABLES.has(item_id)


## Vai para a hotbar (segura na mão): sementes, chá, pratos, pingente, adubo e o que se põe no chão.
static func is_hand_item(item_id: String) -> bool:
	return crop_for_seed(item_id) != "" or is_medicine(item_id) or is_food(item_id) or is_keepsake(item_id) \
		or is_placeable(item_id) or item_id == FERTILIZER or is_machine(item_id) or item_id == GOLEM or item_id == ACORN \
		or item_id == LOVE_APPLE


## Efeitos do prato ("Pé ligeiro, Sortudo"); "" se não tiver.
static func buffs_text(dish_id: String) -> String:
	var names := PackedStringArray()
	for buff: String in RECIPES.get(dish_id, {}).get("buffs", []):
		names.append(BUFFS[buff]["name"])
	return ", ".join(names)


## Como aprender a receita, para a lista do fogão/bancada ("TV aos domingos", "Dona Cida, 2 ♥"...).
static func recipe_hint(recipe_id: String) -> String:
	var source: Dictionary = RECIPE_SOURCES.get(recipe_id, {})
	match String(source.get("type", "")):
		"tv":
			return "programa %s, na TV aos domingos" % TV_COOKING_SHOW
		"friend":
			var npc := get_npc(source["npc"])
			return "%s ensina com %d ♥" % [npc.display_name if npc != null else source["npc"], source["hearts"]]
		"milestone":
			if source.has("item"):
				return "ache %s %s" % [item_name(source["item"]).to_lower(), "na mina" if source["item"] == "glow_stone" else "na Pedreira"]
			var texts: Array = MILESTONE_TEXT.get(source["category"], ["", "%d"])
			return String(texts[0]) if int(source["target"]) == 1 else String(texts[1]) % int(source["target"])
		"book":
			return "livro no Empório"
		"quest":
			return String(QUEST_RECIPE_HINTS.get(String(source.get("quest", "")), "história de morador"))
	return ""


## Receitas que o Empório vende como livro, na ordem do catálogo.
static func book_recipes() -> Array[String]:
	var out: Array[String] = []
	for recipe_id: String in RECIPE_SOURCES:
		if String(RECIPE_SOURCES[recipe_id]["type"]) == "book":
			out.append(recipe_id)
	return out


## Para que serve um item da bancada, ou "".
static func craft_info(item_id: String) -> String:
	var info := String(CRAFT_INFO.get(item_id, ""))
	if SCARECROWS.has(item_id):
		return info % SCARECROW_RADIUS
	return info % GENERATOR_RADIUS if item_id == "generator" else info


# ---------------------------------------------------------------- mina (Pacote U)

## Cada andar é um salão aberto cercado de rocha maciça para cavar (MineMap). Sem fundo: quanto
## mais fundo, rocha mais dura e veios mais ricos. Gerado pela semente da partida e pelo andar; o que
## foi cavado fica salvo (GameState.mine).
const MINE_SIZE := Vector2i(30, 20)
const MINE_ARRIVAL := Vector2i(4, 10)
const MINE_LADDER_UP := Vector2i(2, 9)
const MINE_ELEVATOR := Vector2i(2, 11)
## Elevador: andar 1 e cada múltiplo deste já alcançado.
const MINE_ELEVATOR_STEP := 5
## Golpes: rocha comum 1 + andar / MINE_HARDNESS_FLOORS (até MINE_MAX_HITS); veio +1; picareta
## melhor tira 1 por nível. Energia: rocha 1, veio MINING_ENERGY (descontos de tool_cost).
const MINE_HARDNESS_FLOORS := 8
const MINE_MAX_HITS := 5
const MINE_STONE_CHANCE := 0.25
## Fração da rocha que tem veio: começa em 10% e cresce até 22%.
const MINE_ORE_DENSITY := 0.10
const MINE_ORE_DENSITY_MAX := 0.22
## Veios: item, andar mínimo, peso e quadro do tile (linha 2 do mina_tiles.png).
## Pelagens e plumagens do Codex (20/12): três por espécie além da de sempre. A folha fica em
## res://assets/animals/pelagens/<id>/ (algumas cores se repetem entre espécies: use o par espécie e id).
## Telas de carregamento do Codex (20/12): uma paisagem por região, escolhida pelo mapa e pelo
## progresso. Interiores usam a região de fora (abrigos e estufa: a fazenda; casas da vila: a vila).
const LOADING_DIR := "res://assets/ui/carregamento/"
const LOADING_REGION := {"farm": "farm", "greenhouse": "farm", "galinheiro": "farm", "curral": "farm", "debug_room": "farm",
	"backdrop": "farm", "house": "house", "road": "road", "village": "village", "shop": "shop", "quarry": "quarry",
	"mine": "mine", "casa_tiao": "village", "casa_cida": "village", "carpintaria": "village", "casa_marina": "village",
	"casa_rafa": "village", "casa_elias": "village", "posto_saude": "village",
	"escola": "village", "casa_rosa": "village", "casa_tonho": "village", "pousada": "village", "pousada_quartos": "village",
	"cooperativa": "village", "oficina_joana": "village"}
const LOADING_NAMES := {"farm": "Fazenda do Alto", "house": "Casa", "road": "Estrada do Vale", "village": "Vila",
	"shop": "Empório", "quarry": "Pedreira", "mine": "Mina Velha"}

## Fotos do Rafa (álbum do Diário): as paisagens das regiões e as festas. Cada foto chega pelo Rafa
## no dia seguinte em que fica possível (ele já mora no vale e o lugar ou a festa já existe).
## need: "" (sempre), "restored:<id>", "mine_open", "festa:<id>:1" (a do ano 1, que o Seu Zeca
## fotografou e o Rafa revelou) ou "festa:<id>:2" (a partir do ano 2).
const PHOTOS := [
	{"id": "farm", "path": "res://assets/ui/carregamento/farm.png", "title": "A fazenda do alto", "need": ""},
	{"id": "house", "path": "res://assets/ui/carregamento/house.png", "title": "A casa da fazenda", "need": ""},
	{"id": "road", "path": "res://assets/ui/carregamento/road.png", "title": "A Estrada do Vale", "need": ""},
	{"id": "village_inicial", "path": "res://assets/ui/carregamento/village_inicial.png", "title": "A praça seca", "need": ""},
	{"id": "village_chafariz", "path": "res://assets/ui/carregamento/village_chafariz.png", "title": "O chafariz de volta",
		"need": "restored:chafariz"},
	{"id": "village", "path": "res://assets/ui/carregamento/village.png", "title": "O coreto restaurado", "need": "restored:coreto"},
	{"id": "shop", "path": "res://assets/ui/carregamento/shop.png", "title": "O Empório da Cida", "need": ""},
	{"id": "quarry_fechada", "path": "res://assets/ui/carregamento/quarry_fechada.png", "title": "A pedreira fechada", "need": ""},
	{"id": "quarry", "path": "res://assets/ui/carregamento/quarry.png", "title": "A pedreira aberta", "need": "mine_open"},
	{"id": "mine", "path": "res://assets/ui/carregamento/mine.png", "title": "A Mina Velha", "need": "mine_open"},
	{"id": "festa_primavera", "path": "res://assets/ui/festivais/primavera.png", "title": "Concurso da Horta", "need": "festa:primavera:1"},
	{"id": "festa_quermesse", "path": "res://assets/ui/festivais/quermesse_primavera.png", "title": "Pescaria de prendas", "need": "festa:primavera:2"},
	{"id": "festa_lagoa", "path": "res://assets/ui/festivais/lagoa.png", "title": "Concurso de Pesca", "need": "festa:lagoa:1"},
	{"id": "festa_regata", "path": "res://assets/ui/festivais/regata_canoas.png", "title": "Regata de Canoas", "need": "festa:lagoa:2"},
	{"id": "festa_colheita", "path": "res://assets/ui/festivais/colheita.png", "title": "A abóbora gigante", "need": "festa:colheita:1"},
	{"id": "festa_milho", "path": "res://assets/ui/festivais/milho.png", "title": "Quitutes de milho", "need": "festa:colheita:2"},
	{"id": "festa_pinhao", "path": "res://assets/ui/festivais/pinhao.png", "title": "O tacho de pinhão", "need": "festa:pinhao:1"},
	{"id": "festa_arraia", "path": "res://assets/ui/festivais/arraia_pinhao.png", "title": "A quadrilha", "need": "festa:pinhao:2"},
]
const PHOTOGRAPHER := "rafa"


static func photo(photo_id: String) -> Dictionary:
	for entry: Dictionary in PHOTOS:
		if entry["id"] == photo_id:
			return entry
	return {}


## Ilustração da festa do Codex: a do ano 1 ou, a partir do ano 2, a da segunda edição.
const FESTIVAL_PICTURES := {"primavera": ["primavera", "quermesse_primavera"], "lagoa": ["lagoa", "regata_canoas"],
	"colheita": ["colheita", "milho"], "pinhao": ["pinhao", "arraia_pinhao"]}


static func festival_picture(festival_id: String, year: int) -> String:
	var pair: Array = FESTIVAL_PICTURES.get(festival_id, [])
	return "" if pair.is_empty() else "res://assets/ui/festivais/%s.png" % pair[0 if year <= 1 else 1]


## Dia absoluto da festa no ano `year`.
static func festival_day(festival_id: String, year: int) -> int:
	var f: Dictionary = FESTIVALS[festival_id]
	return (year - 1) * DAYS_PER_SEASON * SEASONS.size() + SEASONS.find(f["season"]) * DAYS_PER_SEASON + int(f["day"])


# ---------------------------------------------------------------- filhotes e cria (20/12)

## Todo bicho comprado (ou encomendado) chega filhote: cresce com YOUNG_CARE_DAYS dias em que comeu E
## ganhou carinho; filhote não produz. Cada um é macho ou fêmea. Um casal adulto da mesma espécie
## que ganha a maçã do amor tem um filhote BIRTH_DAYS dias depois (se houver lugar no abrigo).
const YOUNG_CARE_DAYS := 4
const BIRTH_DAYS := 3
const LOVE_APPLE := "maca_do_amor"
const BREEDS := ["chicken", "cow", "sheep", "pig"]
const SEX_NAMES := {"m": "macho", "f": "fêmea"}
const SEX_ICONS := {"m": "res://assets/ui/sexo_macho.png", "f": "res://assets/ui/sexo_femea.png"}
const BABY_NAMES := {"chicken": "pintinho", "cow": "bezerro", "sheep": "cordeiro", "pig": "leitão", "dog": "filhote",
	"cat": "filhote", "horse": "potro"}


## Silo de feno do curral (Codex, 20/12): com o curral reformado, o feno da foice vai para o silo
## (o que não cabe, para a mochila) e o cocho tira dele primeiro. Capacidade por nível do curral.
const SILO_PER_LEVEL := 120
const SILO_CELL := Vector2i(26, 11)
const SILO_HATCH := Vector2(185, 134)


## Descanso: das 20h às 6h, dentro do abrigo, os bichos dormem.
const ANIMALS_SLEEP_FROM := 1200
const ANIMALS_SLEEP_TO := 360
const ANIMAL_COATS := {
	"chicken": ["cobre", "azul", "dourada"],
	"cow": ["holandesa", "caramelo", "chocolate"],
	"sheep": ["prata", "carvao", "canela"],
	"pig": ["marfim", "ardosia", "ruivo"],
	"dog": ["creme", "chocolate", "preto"],
	"cat": ["prata", "castanho", "creme"],
	"horse": ["dourado", "preto", "tordilho"],
}
const MINE_ORES := {
	"copper": {"drop": "copper_ore", "from": 1, "weight": 40, "frame": 0},
	"iron": {"drop": "iron_ore", "from": 4, "weight": 25, "frame": 1},
	"gold": {"drop": "gold_ore", "from": 10, "weight": 15, "frame": 2},
	"glow": {"drop": "glow_stone", "from": 3, "weight": 14, "frame": 8},
	"geode": {"drop": "geode", "from": 2, "weight": 7, "frame": 4},
	"amethyst": {"drop": "amethyst", "from": 5, "weight": 3, "frame": 5},
	"emerald": {"drop": "emerald", "from": 12, "weight": 2, "frame": 6},
	"ruby": {"drop": "ruby", "from": 20, "weight": 1.5, "frame": 7},
	"diamond": {"drop": "diamond", "from": 30, "weight": 1, "frame": 5, "row": 1},
}
## Jazidas (no chão do salão): a broca posta em cima tira o minério sem acabar.
const MINE_DEPOSITS := {
	"copper": {"drop": "copper_ore", "from": 1, "frame": 0},
	"iron": {"drop": "iron_ore", "from": 4, "frame": 1},
	"gold": {"drop": "gold_ore", "from": 10, "frame": 2},
	"glow": {"drop": "glow_stone", "from": 3, "frame": 3},
}
const MINE_DEPOSITS_PER_FLOOR := 2
## O que a mina dá (coleção do diário).
const MINE_FINDS := ["glow_stone", "gold_ore", "geode", "amethyst", "emerald", "ruby", "diamond"]
## Cor da rocha por faixa de andares (a cada 10 andares escurece/muda).
const MINE_ROCK_TINTS := [Color(1, 0.96, 0.9), Color(0.86, 0.9, 1.0), Color(0.86, 0.78, 0.96), Color(1.0, 0.78, 0.74)]
const MINE_DARK := Color(0.82, 0.8, 0.88) # o escuro de verdade vem da escuridão da mina (MineLighting)


static func mine_rock_hits(floor_number: int, is_ore: bool, pickaxe_level: int) -> int:
	var hits := 1 + floor_number / MINE_HARDNESS_FLOORS + (1 if is_ore else 0)
	return maxi(1, mini(hits, MINE_MAX_HITS) - (pickaxe_level - 1))


static func mine_ore_density(floor_number: int) -> float:
	return minf(MINE_ORE_DENSITY + floor_number * 0.003, MINE_ORE_DENSITY_MAX)


static func elevator_floors(deepest: int) -> Array[int]:
	var out: Array[int] = []
	if deepest >= 1:
		out.append(1)
	for f in range(MINE_ELEVATOR_STEP, deepest + 1, MINE_ELEVATOR_STEP):
		out.append(f)
	return out


# ---------------------------------------------------------------- automação (Pacote U)

## Máquinas da mina (ficam no GameState.factory, por andar). Postas como os objetos (segurar e Usar
## numa célula livre); a frente (saída) é para onde o jogador está olhando. Picareta recolhe.
## "power": precisa de energia de um gerador perto; "minutes": tempo de um item; "cap": limite.
const MACHINES := {
	"generator": {"name": "Gerador luminoso", "power": false},
	"conveyor": {"name": "Esteira", "power": false},
	"drill": {"name": "Broca", "power": true, "minutes": 60, "cap": 10},
	"crusher": {"name": "Britador", "power": true, "cap": 20},
	"washer": {"name": "Lavadora", "power": true, "cap": 20},
	"smelter": {"name": "Fundição", "power": true, "cap": 20},
}
## Entrada -> [saída, minutos]. O geodo vira um sorteio de GEODE_LOOT.
const MACHINE_RECIPES := {
	"crusher": {"copper_ore": ["copper_crushed", 30], "iron_ore": ["iron_crushed", 30], "gold_ore": ["gold_crushed", 40],
		"geode": ["?", 20]},
	"washer": {"copper_crushed": ["copper_concentrate", 30], "iron_crushed": ["iron_concentrate", 30],
		"gold_crushed": ["gold_concentrate", 40]},
	"smelter": {"copper_concentrate": ["copper_ingot", 60], "iron_concentrate": ["iron_ingot", 60],
		"gold_concentrate": ["gold_ingot", 80]},
}
const GEODE_LOOT := {"quartz": 30, "amethyst": 25, "glow_stone": 15, "iron_ore": 15, "emerald": 8, "ruby": 5, "diamond": 2}
## Gerador: cada Pedra Luminosa dá GENERATOR_CHARGE passos de 10 min de uma máquina trabalhando;
## guarda até GENERATOR_FUEL_CAP pedras; alcança GENERATOR_RADIUS células (em qualquer direção).
const GENERATOR_CHARGE := 24
const GENERATOR_FUEL_CAP := 20
const GENERATOR_RADIUS := 5
## A fábrica anda em passos de 10 minutos de jogo (com o relógio e durante a noite).
const FACTORY_STEP := 10
## Direções (índice salvo): direita, baixo, esquerda, cima. Girar = próximo índice.
const DIRS: Array[Vector2i] = [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP]


static func is_machine(item_id: String) -> bool:
	return MACHINES.has(item_id)


static func dir_index(dir: Vector2i) -> int:
	return maxi(0, DIRS.find(dir))


## O que a máquina aceita (para a tela e para as esteiras).
static func machine_accepts(kind: String, item_id: String) -> bool:
	if kind == "generator":
		return item_id == "glow_stone"
	return MACHINE_RECIPES.get(kind, {}).has(item_id)


## "mine_7" -> "mine"; os outros mapas ficam iguais (chave do estado por andar).
static func base_map(state_id: String) -> String:
	return "mine" if state_id.begins_with("mine_") else state_id


# ---------------------------------------------------------------- golens (Pacote V)

## O Golem de pedra: um ajudante da fazenda programado com blocos (como no Scratch). Cada golem
## tem uma memória de GOLEM_MEMORY blocos, gasta energia por ação (como o jogador) até o limite do
## dia e só trabalha com carga de Pedra Luminosa.
const GOLEM := "golem"
## Andares da mina que liberam cada golem: o 1º (e a receita) no 12, o 2º no 18 e o 3º no 25.
const GOLEM_FLOORS: Array[int] = [12, 18, 25]
const GOLEM_MEMORY := 16
## Blocos dentro de blocos: no máximo GOLEM_MAX_DEPTH níveis.
const GOLEM_MAX_DEPTH := 5
## Carga (bateria): cada Pedra Luminosa dá GOLEM_STONE_CHARGE, até GOLEM_CHARGE_MAX.
const GOLEM_CHARGE_MAX := 120
const GOLEM_STONE_CHARGE := 30
## Energia que o golem aguenta gastar num dia (renova toda manhã, como a do jogador).
const GOLEM_DAILY := 60
## Bolso do golem (colheitas e produtos até guardar no baú ou pôr na caixa de envio).
const GOLEM_BAG := 40
## Ritmo: o golem pensa em passos de meio minuto de jogo; andar uma célula é 1 passo, cada ação 2.
const GOLEM_TICKS_PER_MINUTE := 2
const GOLEM_ACTION_TICKS := 2
## Quanto custa cada ação (como as ferramentas do jogador).
const GOLEM_COSTS := {"till": 2, "plant": 1, "water": 1, "harvest": 1, "feed": 1, "pet": 1, "collect": 1, "store": 0, "ship": 0}
## Horários em que o golem começa o programa do dia.
const GOLEM_START_TIMES: Array[int] = [360, 480, 720, 1080]
## Onde o golem para para usar o baú/caixa (frente da casa) e para cuidar dos bichos (no pasto, ao lado do cocho).
const GOLEM_YARD_SPOT := Vector2i(21, 4)
const GOLEM_PASTURE_SPOT := Vector2i(23, 6)
const GOLEM_REPEAT_MAX := 9
## Tamanho da fazenda em células (o mapa da área no editor e o limite do bloco "Na área").
const GOLEM_FARM_SIZE := Vector2i(30, 20)
## Blocos: categoria (cor da paleta), texto e se tem blocos dentro.
const GOLEM_BLOCKS := {
	"till": {"cat": "acao", "name": "Arar"},
	"plant": {"cat": "acao", "name": "Plantar"},
	"water": {"cat": "acao", "name": "Regar"},
	"harvest": {"cat": "acao", "name": "Colher"},
	"feed": {"cat": "bicho", "name": "Alimentar os bichos"},
	"pet": {"cat": "bicho", "name": "Fazer carinho"},
	"collect": {"cat": "bicho", "name": "Recolher produtos"},
	"store": {"cat": "bicho", "name": "Guardar no baú"},
	"ship": {"cat": "bicho", "name": "Pôr na caixa de envio"},
	"area": {"cat": "area", "name": "Na área", "body": true},
	"each": {"cat": "laco", "name": "Para cada canteiro", "body": true},
	"repeat": {"cat": "laco", "name": "Repetir", "body": true},
	"if": {"cat": "cond", "name": "Se", "body": true},
}
## Ordem da paleta.
const GOLEM_PALETTE: Array[String] = ["area", "each", "repeat", "if", "till", "plant", "water", "harvest",
	"feed", "pet", "collect", "store", "ship"]
const GOLEM_CATEGORY_COLORS := {
	"acao": Color(0.36, 0.62, 0.3), "bicho": Color(0.78, 0.5, 0.22), "area": Color(0.26, 0.5, 0.74),
	"laco": Color(0.82, 0.66, 0.16), "cond": Color(0.6, 0.36, 0.7),
}
## Ações que agem nos canteiros (na área, ou no canteiro do "Para cada").
const GOLEM_CELL_ACTIONS: Array[String] = ["till", "plant", "water", "harvest"]
## Condições do "Se" ([texto, texto com "não"]): as de canteiro olham o canteiro do "Para cada" (fora dele, algum da área).
const GOLEM_CONDS := {
	"mature": ["o canteiro estiver maduro", "o canteiro não estiver maduro"],
	"dry": ["o canteiro estiver seco", "o canteiro não estiver seco"],
	"empty": ["o canteiro estiver vazio", "o canteiro não estiver vazio"],
	"untilled": ["a terra estiver sem arar", "a terra já estiver arada"],
	"rain": ["estiver chovendo", "não estiver chovendo"],
	"bag_full": ["o bolso estiver cheio", "o bolso não estiver cheio"],
	"hungry": ["algum bicho estiver com fome", "nenhum bicho estiver com fome"],
	"product": ["algum bicho tiver produto", "nenhum bicho tiver produto"],
}
const GOLEM_CELL_CONDS: Array[String] = ["mature", "dry", "empty", "untilled"]
const GOLEM_STATUS := {"idle": "Parado", "waiting": "Esperando a hora", "working": "Trabalhando", "returning": "Voltando para o posto",
	"done": "Terminou o programa de hoje", "tired": "Cansou: chegou ao limite do dia", "no_charge": "Sem carga: precisa de Pedra Luminosa",
	"empty": "Sem programa"}


## Quantos golens os andares já alcançados permitem.
static func golem_limit(deepest_floor: int) -> int:
	return GOLEM_FLOORS.filter(func(f: int) -> bool: return deepest_floor >= f).size()


static func golem_start_text(minutes: int) -> String:
	return "%dh" % (minutes / 60) if minutes % 60 == 0 else "%dh%02d" % [minutes / 60, minutes % 60]


## Sementes, na ordem das plantas do jogo (para o bloco Plantar).
static func seed_ids() -> Array[String]:
	var out: Array[String] = []
	for crop_id: String in CROPS:
		out.append((CROPS[crop_id] as CropDefinition).seed_item_id)
	return out
