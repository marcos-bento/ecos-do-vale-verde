## Catálogo dos dados do jogo, por ID estável. Lista explícita (preload) para funcionar no APK.
## A ordem dos dicionários é a ordem de exibição (hotbar, loja, caixa de envio).
class_name GameData
extends RefCounted

const CROPS := {
	"turnip": preload("res://data/crops/turnip.tres"),
	"potato": preload("res://data/crops/potato.tres"),
	"carrot": preload("res://data/crops/carrot.tres"),
}
const ITEMS := {
	"hoe": preload("res://data/items/hoe.tres"),
	"watering_can": preload("res://data/items/watering_can.tres"),
	"turnip_seed": preload("res://data/items/turnip_seed.tres"),
	"potato_seed": preload("res://data/items/potato_seed.tres"),
	"carrot_seed": preload("res://data/items/carrot_seed.tres"),
	"turnip": preload("res://data/items/turnip.tres"),
	"potato": preload("res://data/items/potato.tres"),
	"carrot": preload("res://data/items/carrot.tres"),
}
const NPCS := {
	"tiao": preload("res://data/npcs/tiao.tres"),
	"lina": preload("res://data/npcs/lina.tres"),
	"cida": preload("res://data/npcs/cida.tres"),
}
## Mapas por ID estável (o save guarda o ID do mapa onde o jogador está).
const MAPS := {
	"farm": "res://scenes/maps/farm.tscn",
	"house": "res://scenes/maps/house.tscn",
	"village": "res://scenes/maps/village.tscn",
	"shop": "res://scenes/maps/shop.tscn",
}
## Música de cada mapa (faixas do Autoload Music).
const MAP_MUSIC := {"farm": "fazenda", "house": "casa", "village": "vila", "shop": "emporio"}
## Ferramentas que o jogador sempre tem: primeiros slots da hotbar, nunca no inventário.
const TOOLS: Array[String] = ["hoe", "watering_can"]
## Quantidade temporária de balanceamento; o resto se compra na barraca.
const STARTER_INVENTORY := {"turnip_seed": 5}
const STARTER_EQUIPPED := "hoe"


static func get_crop(crop_id: String) -> CropDefinition:
	return CROPS.get(crop_id)


static func get_npc(npc_id: String) -> NpcDefinition:
	return NPCS.get(npc_id)


static func get_item(item_id: String) -> ItemDefinition:
	return ITEMS.get(item_id)


static func item_name(item_id: String) -> String:
	var item := get_item(item_id)
	return item.display_name if item != null else item_id


static func is_tool_item(item_id: String) -> bool:
	return TOOLS.has(item_id)


## Cultura plantada por esta semente ("" se o item não for semente).
static func crop_for_seed(item_id: String) -> String:
	for crop_id: String in CROPS:
		if (CROPS[crop_id] as CropDefinition).seed_item_id == item_id:
			return crop_id
	return ""


## Itens que se pode guardar no inventário (ferramentas não).
static func is_storable(item_id: String) -> bool:
	return ITEMS.has(item_id) and not is_tool_item(item_id)
