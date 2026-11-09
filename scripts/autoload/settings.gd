## Leitura e gravação de preferências (som, música) em um ConfigFile, fora do save do jogo.
## Cada chamada lê o arquivo inteiro e regrava só a chave pedida, para Sfx e Music não se atropelarem.
class_name Settings
extends RefCounted


static func load_value(path: String, section: String, key: String, default: Variant) -> Variant:
	var config := ConfigFile.new()
	if config.load(path) != OK:
		return default
	return config.get_value(section, key, default)


static func save_value(path: String, section: String, key: String, value: Variant) -> void:
	var config := ConfigFile.new()
	config.load(path) # tudo bem se ainda não existir
	config.set_value(section, key, value)
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	config.save(path)
