## Catálogo dos dados do jogo, por ID estável. Lista explícita (preload) para funcionar no APK.
class_name GameData
extends RefCounted

const CROPS := {
	"turnip": preload("res://data/crops/turnip.tres"),
}
const ITEMS := {
	"turnip_seed": preload("res://data/items/turnip_seed.tres"),
	"turnip": preload("res://data/items/turnip.tres"),
}
## Quantidade temporária: sem loja ainda (Pacote D), é a única fonte de sementes.
const STARTER_INVENTORY := {"turnip_seed": 5}


static func get_crop(crop_id: String) -> CropDefinition:
	return CROPS.get(crop_id)


static func item_name(item_id: String) -> String:
	var item: ItemDefinition = ITEMS.get(item_id)
	return item.display_name if item != null else item_id
