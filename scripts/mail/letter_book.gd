## Cartas do correio (B3), em dados. Cada carta é um Dictionary:
##   "id"       único
##   "from"     quem manda: id de morador (vira o nome) ou texto livre ("Associação do Vale")
##   "title", "body"  texto; aceita {npc} (nome do morador), {love} (o que ele adora),
##              {collection} (nome da coleção), {farm} (nome da fazenda), {player} (seu nome)
##   "trigger"  quando chega (de manhã):
##       {"type": "day", "day": 3}                    a partir do dia absoluto 3
##       {"type": "date", "season": "summer", "day": 1, "year": 1}   nessa data ("year" opcional = todo ano)
##       {"type": "hearts", "npc": "lina", "hearts": 3}
##       {"type": "fair_eve"}                        véspera de feira (feira restaurada), toda semana
##       {"type": "birthday_eve"}                    véspera de aniversário de qualquer morador, todo ano
##       {"type": "collection_done"}                 coleção do coreto completada ontem (uma carta por coleção)
##       {"type": "restored", "project": "feira"}    lugar restaurado nesta manhã
##       {"type": "npc_arrived", "npc": "x"}          morador novo chegou (D1: arrives_year)
##       {"type": "quest", "quest": "mapa_do_pai"}    história do roteiro concluída (História 2)
##   "attach"   opcional: {"item": "fertilizer", "qty": 5} ou {"coins": 100} (recebido uma vez só)
class_name LetterBook
extends Resource

@export var letters: Array[Dictionary] = []
