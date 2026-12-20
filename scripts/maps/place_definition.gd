## Lugar novo num mapa, definido em dados (B1 em diante): prédio, balcão, caixa de correio, porta...
## MapPlaces cria o Interactable com o sprite e bloqueia as células ao abrir o mapa, sem mexer
## na cena (.tscn). A arte fica em `texture`: trocar o PNG pela arte final basta.
class_name PlaceDefinition
extends Resource

@export var id := ""
@export var map_id := ""
@export var kind: Interactable.Kind = Interactable.Kind.NOTICE
@export var display_name := ""
## Células que respondem ao Usar (também ficam bloqueadas).
@export var cells: Array[Vector2i] = []
## Outras células bloqueadas (paredes do prédio).
@export var blocked: Array[Vector2i] = []
@export var texture: Texture2D
## Escala do desenho: 1 = arte 1x; 0.5 = arte em densidade 2x (o PNG tem o dobro de pixels e aparece
## do mesmo tamanho). A base continua no pé: a margem de baixo da arte é medida em pixels de tela.
@export_range(0.25, 1.0, 0.25) var texture_scale := 1.0
## Célula do "pé" do sprite: o desenho fica com o meio da base no fundo desta célula.
@export var foot := Vector2i.ZERO
## Deslocamento horizontal do desenho em pixels (prédio de largura par: meia célula).
@export var foot_offset_x := 0
## Porta: destino. NOTICE: locked_message é o texto.
@export var target_map := ""
@export var target_entry := ""
@export var locked_message := ""
## NPC_SHOP: id da loja.
@export var shop_id := ""
## Só aparece com esta flag (ex.: prédio construído); "" = sempre.
@export var needs_flag := ""
## Condição extra: "fair_day" (só em dia de feira, B2), "upgrade:<alvo>:<nível>" (melhoria comprada,
## C2); "" = nenhuma.
@export var condition := ""
## Aviso por cima do desenho: "mail" (bandeirinha de carta nova, B3); "" = nenhum.
@export var indicator := ""
## Pacote Abrigos (19/12): enquanto `ruin_until` não vale (mesmas condições de `condition`), o lugar
## aparece com `ruin_texture`, sem porta (Usar mostra `ruin_message`). Ex.: galinheiro em ruína.
@export var ruin_texture: Texture2D
@export var ruin_until := ""
@export var ruin_message := ""
## História 3: terreno da obra (células). Com o lugar no mapa, o que estava desenhado ali (moitas,
## pedras, árvores, sombras e folhas) sai e o bloqueio delas também; árvore não nasce de novo ali.
@export var clear_area := Rect2i()
## Entrada nomeada criada junto (porta de prédio novo: onde o jogador aparece ao sair dele).
@export var entry_id := ""
@export var entry_cell := Vector2i.ZERO


## Tamanho do desenho na tela (já com a escala).
func art_size() -> Vector2:
	return Vector2.ZERO if texture == null else texture.get_size() * texture_scale
