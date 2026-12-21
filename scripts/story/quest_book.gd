## Livro de quests (roteiro, Pacote História 1, 14/12): as quests únicas dos moradores, em dados.
##
## Cada quest:
##   "npc", "title", "summary"   quem dá, o nome no Jornal e uma linha de resumo
##   "hint"    a pista que o Jornal mostra antes de começar: {"hearts": n, "text": "..."} (e os
##             mesmos "needs" do início, abaixo, menos a janela de hora e lugar)
##   "start"   quando começa (falando com o morador): "hearts", "seasons", "from"/"to" (minutos),
##             "weekdays" (0 = domingo), "sunny", "map", "season_day_min" e "needs" (lista de
##             condições: "restored:<projeto>", "flag:<flag>", "quest:<quest concluída>",
##             "shipped:<n>" (colheitas vendidas pela caixa), "pasture_room" (lugar no pasto))
##   "start_lines"  o que o morador fala ao dar a quest
##   "start_items" / "start_animal"  o que o morador dá ao começar ({"kind", "name"} vai direto ao pasto)
##   "steps"   em ordem. Cada passo tem "text" (o Jornal) e, opcionalmente:
##       "goal"   o que fazer: {"type": "bloom", "crop", "count", "map"} (plantas maduras agora),
##                {"type": "items", "items": {id: qtd}} (entregues na conversa),
##                {"type": "harvest", "item", "count"} (colhidos desde o começo do passo),
##                {"type": "caught", "item"} (pescado desde o começo do passo),
##                {"type": "event", "event"} (acontece no mapa; ver GameState.quest_event),
##                {"type": "variety", "count"} (colheitas diferentes na mochila, 1 de cada, entregues)
##                Sem "goal" e sem "talk", o passo termina na hora (a quest que é só uma cena).
##       "talk"   com quem relatar: {"npc", e a mesma janela do início}; sem "talk", o passo
##                termina sozinho quando o objetivo é cumprido
##       "lines"  o que o morador fala ao relatar; "remind" = fala de lembrete se ainda falta
##   "reward"  {"money", "items": {id: qtd}, "friendship" (com o npc da quest), "flag", "recipe"}
## Pacote História 5 (20/12): "needs" também aceita "mine:<andar>" (o andar mais fundo alcançado), e os
## objetos da mina (lampião, caderno, Pedra-Mãe) chegam pelo "event" (GameState.mine_relic).
class_name QuestBook
extends RefCounted

const ORDER := ["pipoca", "borboletas", "mapa_do_pai", "moedinha", "semente_aurora", "tucunare_velho",
	"livro_caixa", "banco_vazio", "irmao_dito", "caderno_bastiao", "pedra_mae",
	"coracao_pescador", "moda_do_vale", "viga_mestra", "cha_lua_cheia", "cem_galinhas", "carta_cidade", "aula_campo",
	"dourado_rei", "carpa_de_pedra"]
## Colheitas vendidas pela caixa de envio para o Seu Tião dar a galinha Pipoca (História 2).
const PIPOCA_SHIPPED := 30

const QUESTS := {
	"pipoca": {
		"npc": "tiao", "title": "A galinha Pipoca",
		"summary": "O Seu Tião guardou uma galinha da linhagem das galinhas da Aurora.",
		"hint": {"hearts": 0, "text": "O Seu Tião diz que fazenda que vende bem pela caixa de envio merece companhia no pasto."},
		"start": {"needs": ["shipped:30", "pasture_room"]},
		"start_lines": [
			"Fiquei sabendo pelo caminhão da cidade: a Fazenda do Alto já mandou mais de trinta cestas de colheita. Trinta! A Cida não fala de outra coisa.",
			"Então chegou a hora. Lá em casa tem uma galinha, a Pipoca, neta da neta das galinhas da sua avó. Eu cuidei da linhagem esse tempo todo.",
			"Já mandei levar pro seu pasto. Dá ração todo dia e um carinho de vez em quando, que galinha bem tratada bota ovo grande. E agora a Cida vai te vender bicho também, eu já avisei."],
		"start_animal": {"kind": "chicken", "name": "Pipoca"},
		"steps": [{
			"text": "Fazer carinho na Pipoca, no pasto da fazenda",
			"goal": {"type": "event", "event": "carinho"}}],
		"reward": {"friendship": 80},
	},
	"borboletas": {
		"npc": "lina", "title": "Sete borboletas",
		"summary": "A Lina quer as borboletas de volta na fazenda da vovó Aurora.",
		"hint": {"hearts": 1, "text": "A Lina vive falando das borboletas que enchiam a fazenda no tempo da sua avó."},
		"start": {"hearts": 2, "seasons": ["spring"], "from": 900, "to": 1020, "sunny": true, "map": "farm"},
		"start_lines": [
			"Sabia que o vovô diz que a sua fazenda era cheia de borboleta? Amarela, azul, laranja, de tudo quanto é cor! Ele fala que parecia confete.",
			"Ele diz que elas foram embora quando as flores sumiram. Se a gente plantar flor de novo, será que elas voltam? Eu acho que voltam.",
			"Planta margarida pra mim? Umas cinco! Quando elas abrirem, eu venho numa tarde de sol e a gente conta as borboletas juntos. Combinado?"],
		"steps": [{
			"text": "Cultivar 5 margaridas na fazenda até florescerem e mostrá-las à Lina numa tarde de sol (15h às 17h)",
			"goal": {"type": "bloom", "crop": "daisy", "count": 5, "map": "farm"},
			"talk": {"npc": "lina", "from": 900, "to": 1020, "sunny": true, "map": "farm"},
			"remind": "As margaridas ainda não abriram todas... Faltam %s! Eu espero. Eu sou boa de esperar. Mais ou menos.",
			"lines": [
				"Olha! Olha ali, em cima da margarida! Uma, duas, três... quatro, cinco, seis... SETE! Sete borboletas!",
				"O vovô vai chorar quando eu contar. Ele chora fácil, mas é de alegria, tá? Ele diz que é a terra lembrando das coisas boas.",
				"Toma, eu guardei umas sementes de margarida da horta da escola. Planta mais, que aí vem mais borboleta. E amanhã eu volto pra contar de novo!"]}],
		"reward": {"friendship": 150, "items": {"daisy_seed": 10}},
	},
	"mapa_do_pai": {
		"npc": "joana", "title": "O mapa do pai",
		"summary": "A Joana quer escorar a entrada da Mina Velha, como o pai dela fazia.",
		"hint": {"hearts": 1, "text": "O portão da Mina Velha está fechado. A Joana guarda um papel velho na forja e olha para a Pedreira quando acha que ninguém vê.", "needs": ["flag:pickaxe"]},
		"start": {"hearts": 2, "weekdays": [2, 4], "from": 600, "to": 960, "needs": ["flag:pickaxe"]},
		"start_lines": [
			"Você tem andado pela Pedreira, né? Eu vejo a poeira na sua bota. Senta aqui um minuto.",
			"Esse papel é um mapa da Mina Velha. Meu pai desenhou à mão, cada galeria e cada escora. Ele era o ferreiro da mina.",
			"O portão da mina está fechado desde o desabamento, e ninguém desce sem escora nova. Me traz 50 pedras e 10 minérios de cobre da Pedreira que eu faço as cintas e a gente escora do jeito dele."],
		"steps": [{
			"text": "Levar 50 pedras e 10 minérios de cobre para a Joana (terça ou quinta, das 10h às 16h)",
			"goal": {"type": "items", "items": {"stone": 50, "copper_ore": 10}},
			"talk": {"npc": "joana", "weekdays": [2, 4], "from": 600, "to": 960},
			"remind": "Ainda falta: %s. Sem pressa, mas sem enrolar também. Escora mal feita não perdoa.",
			"lines": [
				"Tudo aqui. Pedra boa e cobre limpo. Você tem mão pra isso.",
				"Escorei hoje cedo, viga por viga, conferindo no mapa. Meu pai ia gostar de ver.",
				"O portão da Mina Velha está aberto. Desce devagar, andar por andar. E leva comida, que lá embaixo a fome chega antes do cansaço."],
			"eco": "mapa"}],
		"reward": {"friendship": 150, "money": 400},
	},
	"moedinha": {
		"npc": "juca", "title": "A moedinha do chafariz",
		"summary": "O Juca viu algo brilhando no fundo do chafariz, de noite.",
		"hint": {"hearts": 0, "text": "Desde que o chafariz voltou a jorrar, o Juca fica olhando para o fundo dele.", "needs": ["restored:chafariz"]},
		"start": {"hearts": 1, "needs": ["restored:chafariz"]},
		"start_lines": [
			"Psiu! Vem cá. Ontem de noite eu vi uma coisa brilhando no fundo do chafariz. Brilhando DIFERENTE, sabe? Não é moedinha nova.",
			"Só que minha mãe não me deixa sair depois das oito. Você é grande, pode sair a hora que quiser!",
			"Vai lá de noite, entre as oito e as dez, que é quando brilha. Depois me conta! Não, conta pro Seu Tião, ele sabe tudo de coisa antiga."],
		"steps": [
			{"text": "Procurar no chafariz da praça entre 20h e 22h",
			 "goal": {"type": "event", "event": "moeda"}},
			{"text": "Mostrar a moeda antiga ao Seu Tião",
			 "talk": {"npc": "tiao"},
			 "lines": [
				"O que é isso na sua mão? Deixa eu ver de perto... Minha nossa senhora. Onde você achou isso?",
				"No chafariz. Claro. Claro que era lá. Senta aqui que essa história é comprida."],
			 "eco": "chafariz"}],
		"reward": {"friendship": 120, "money": 200},
	},
	"semente_aurora": {
		"npc": "tiao", "title": "A semente da Aurora",
		"summary": "O Seu Tião guardou o milho crioulo da sua avó por todos esses anos.",
		"hint": {"hearts": 2, "text": "O Seu Tião guarda alguma coisa da sua avó, mas só fala disso quando o verão chega."},
		"start": {"hearts": 3, "seasons": ["summer"], "from": 360, "to": 720},
		"start_lines": [
			"Bom dia. Hoje é dia de plantar milho, sabia? A sua avó plantava a primeira fileira no começo de todo verão, de madrugada.",
			"Eu guardei a semente dela esse tempo todo. Ia replantando um pé no meu quintal todo ano, só pra não deixar morrer.",
			"Toma. É milho crioulo, da família dela. Planta na Fazenda do Alto e me traz notícia quando colher cinco espigas."],
		"start_items": {"corn_seed": 5},
		"steps": [{
			"text": "Colher 5 espigas de milho e contar ao Seu Tião",
			"goal": {"type": "harvest", "item": "corn", "count": 5},
			"talk": {"npc": "tiao"},
			"remind": "Como está o milho? Faltam %s. Milho gosta de água todo dia, viu? Feito gente.",
			"lines": [
				"Cinco espigas. Cinco! Deixa eu segurar uma.",
				"É o cheiro do quintal da Aurora. Eu não sentia esse cheiro fazia trinta anos."],
			"eco": "semente"}],
		"reward": {"friendship": 200, "money": 300},
	},
	"tucunare_velho": {
		"npc": "zeca", "title": "O Tucunaré Velho",
		"summary": "Na lagoa da fazenda vive um tucunaré enorme que ninguém nunca tirou da água.",
		"hint": {"hearts": 1, "text": "O Seu Zeca jura que há um peixe enorme na lagoa da sua fazenda.", "needs": ["flag:fishing_rod"]},
		"start": {"hearts": 2, "seasons": ["summer"], "season_day_min": 21, "needs": ["flag:fishing_rod"]},
		"start_lines": [
			"Gostou da Festa da Lagoa? Então deixa eu te contar do peixe que nunca apareceu em festa nenhuma.",
			"Na lagoa da sua fazenda mora um tucunaré velho, do tamanho de um menino. Eu e o meu irmão tentamos pegar ele a vida inteira.",
			"Ele só sobe em fim de tarde de chuva, das seis às oito, no verão. Se você pegar, me traz pra eu ver com estes olhos. Depois ele é seu."],
		"steps": [{
			"text": "Pescar o Tucunaré Velho na lagoa da fazenda (verão, chuva, 18h às 20h) e mostrar ao Seu Zeca",
			"goal": {"type": "caught", "item": "tucunare_velho"},
			"talk": {"npc": "zeca"},
			"remind": "Ainda nada do velho? Chuva, fim de tarde, verão, na lagoa da sua fazenda. E segura firme, que ele puxa feito boi.",
			"lines": [
				"Não. Não acredito. É ele! Olha a cicatriz no rabo, foi o Dito que fez, com anzol de arame, em mil novecentos e setenta e pouco.",
				"Cinquenta anos atrás desse peixe e quem tira é você. O vale tem dessas coisas.",
				"Fica com ele, que é seu por direito. E toma isso aqui: é o que eu ganhei na última festa da lagoa que eu venci. Quero que fique com quem merece."]}],
		"reward": {"friendship": 200, "money": 600},
	},
	"livro_caixa": {
		"npc": "cida", "title": "O livro-caixa",
		"summary": "No último dia da estação, a Dona Cida confere o estoque do Empório no livro do pai dela.",
		"hint": {"hearts": 3, "text": "No último dia de cada estação, a Dona Cida fica no Empório até tarde conferindo as contas num livro velho."},
		"start": {"hearts": 4, "season_day_min": 28, "from": 960, "to": 1080, "map": "shop"},
		"start_lines": [
			"Último dia da estação: dia de fechar o livro. Esse aqui era do meu pai, e do pai dele antes.",
			"Tem uma coluna que eu nunca mais preenchi: \"o que a Fazenda do Alto mandou\". Ficou em branco desde o ano em que o vale calou.",
			"Me traz uma de cada colheita que você tiver, cinco diferentes, que eu quero escrever de novo naquela coluna. Pago o que valem, não precisa ficar com cara de quem foi roubado."],
		"steps": [{
			"text": "Levar à Dona Cida, no Empório, 5 colheitas diferentes (1 de cada)",
			"goal": {"type": "variety", "count": 5},
			"talk": {"npc": "cida", "map": "shop"},
			"remind": "Ainda faltam %s. Uma de cada, que o livro gosta de variedade.",
			"lines": [
				"Deixa eu ver... uma, duas, três, quatro, cinco. Cada uma na sua linha, com o nome da sua fazenda do lado.",
				"Pronto. A coluna voltou a ter tinta. Senta aí, que eu vou te mostrar a primeira página."],
			"eco": "livro"}],
		"reward": {"friendship": 150, "money": 250, "flag": "freguesia"},
	},
	"banco_vazio": {
		"npc": "tiao", "title": "O banco vazio",
		"summary": "Com o coreto reformado, o Seu Tião quer companhia no banco da praça.",
		"hint": {"hearts": 4, "text": "O Seu Tião senta no banco da praça ao fim da tarde, olhando para o coreto.", "needs": ["restored:coreto"]},
		"start": {"hearts": 5, "from": 1080, "to": 1200, "sunny": true, "map": "village", "needs": ["restored:coreto"]},
		"start_lines": [
			"Boa tarde. Senta aqui um minuto? Esse banco é grande demais pra um velho só.",
			"Faz trinta anos que eu sento aqui olhando um coreto quebrado. Hoje ele está inteiro, e eu fiquei sem saber o que fazer com os olhos.",
			"Então eu vou fazer o que sei: contar. Fecha os olhos que eu te levo pra um sábado de antigamente."],
		"steps": [{"text": "Sentar com o Seu Tião no banco da praça", "eco": "banco"}],
		"reward": {"friendship": 200},
	},
	"irmao_dito": {
		"npc": "zeca", "title": "O irmão Dito",
		"summary": "O Seu Zeca perdeu o irmão, o Dito, no desabamento da Mina Velha.",
		"hint": {"hearts": 0, "text": "O Seu Zeca nunca chega perto da Pedreira. Dizem que o irmão dele ficou na mina.", "needs": ["quest:mapa_do_pai"]},
		"start": {"needs": ["mine:5"]},
		"start_lines": [
			"Fiquei sabendo que você já passou do andar cinco. A Joana contou. Contou baixinho, que ela sabe que eu não gosto do assunto.",
			"O meu irmão, o Dito, trabalhava no andar sete. Era o caçula e o mais corajoso. No dia do desabamento ele desceu com o lampião dele e não voltou.",
			"Eu nunca tive coragem de descer. Se você passar por lá e achar um lampião velho, com um D riscado de prego... traz pra mim? Só isso. Só a luz dele."],
		"steps": [
			{"text": "Procurar o lampião do Dito no andar 7 da mina",
			 "goal": {"type": "event", "event": "lampiao"}},
			{"text": "Levar o lampião do Dito ao Seu Zeca",
			 "talk": {"npc": "zeca"},
			 "lines": [
				"Isso na sua mão... deixa eu ver. O D riscado. Fui eu que risquei, com um prego da forja, quando a gente era menino.",
				"Senta aqui do meu lado. Faz muito tempo que eu não falo dele em voz alta."],
			 "eco": "lampiao"}],
		"reward": {"friendship": 200, "flag": "zeca_mina"},
	},
	"caderno_bastiao": {
		"npc": "joana", "title": "O caderno do Bastião",
		"summary": "No andar 12 da mina estava o caderno de projeto do seu avô, o engenheiro Bastião.",
		"hint": {"hearts": 0, "text": "Bem no fundo da mina, no andar 12, alguém trabalhava num projeto que nunca terminou.", "needs": ["flag:caderno_bastiao"]},
		"start": {"needs": ["flag:caderno_bastiao"]},
		"start_lines": [
			"Que caderno é esse? Deixa eu ver... É a letra do seu avô! O meu pai falava do Bastião: o único engenheiro que descia de bota de borracha e lápis atrás da orelha.",
			"Um ajudante de pedra. Ele desenhou tudo: o corpo, o núcleo de Pedra Luminosa, até o sorriso. Só faltaram as juntas dos braços, e junta é trabalho de forja.",
			"Me traz 2 lingotes de ferro que eu forjo as juntas do jeito do desenho. O resto você monta na bancada, seguindo o caderno."],
		"steps": [{
			"text": "Levar 2 lingotes de ferro para a Joana forjar as juntas do golem",
			"goal": {"type": "items", "items": {"iron_ingot": 2}},
			"talk": {"npc": "joana"},
			"remind": "Ainda falta: %s. A fornalha da mina funde ferro, se você tiver minério.",
			"lines": [
				"Ferro bom. Me dá a tarde... pronto. Duas juntas, cada uma com o encaixe que o Bastião desenhou na margem.",
				"Olha o que ele escreveu do lado: 'Cuide primeiro, colha depois.' Dá pra ver de onde a sua família tirou o jeito.",
				"Agora é com você. Pedra, lingote, Pedra Luminosa e um olho de ametista. Monta na bancada e me mostra quando ele sorrir."]}],
		"reward": {"friendship": 150, "recipe": "golem"},
	},
	"pedra_mae": {
		"npc": "joana", "title": "A Pedra-Mãe",
		"summary": "O mapa do pai da Joana termina numa seta, lá no fundo da mina, com uma palavra só: respira.",
		"hint": {"hearts": 2, "text": "A Joana diz que o mapa do pai dela termina numa seta, lá no fundo, com a palavra \"respira\".", "needs": ["quest:caderno_bastiao"]},
		"start": {"hearts": 3, "needs": ["quest:caderno_bastiao", "mine:15"]},
		"start_lines": [
			"Você já viu o lago lá embaixo, depois do andar quinze? Meu pai marcou ele no mapa. E embaixo do lago desenhou uma seta e escreveu: 'respira'.",
			"Os mineiros antigos contavam de um peixe prateado, quase transparente, que sobe desse lago. Diziam que ele nasce perto da Pedra-Mãe, a mãe de todas as Pedras Luminosas.",
			"Eu achava que era história de mineiro. Mas o caderno do seu avô fala dela também. Pesca esse peixe pra mim? Se ele existe, a Pedra-Mãe existe."],
		"steps": [
			{"text": "Pescar o Peixe-Eco no lago subterrâneo (andar 15 em diante) e mostrar à Joana",
			 "goal": {"type": "caught", "item": "peixe_eco"},
			 "talk": {"npc": "joana"},
			 "remind": "Nada do peixe ainda? É no lago lá embaixo, do andar quinze pra baixo. Dizem que ele morde quando a gente esquece que está pescando.",
			 "lines": [
				"Ele existe. Olha as escamas contra a luz: tem pó de Pedra Luminosa dentro delas.",
				"No mapa, a seta aponta pro andar vinte e cinco. É lá que ele nasce. É lá que a pedra respira.",
				"Desce com cuidado. E quando achar, encosta a mão nela. Meu pai dizia que ela é quente, feito bicho."]},
			{"text": "Descer ao andar 25 da mina e encostar a mão na Pedra-Mãe",
			 "goal": {"type": "event", "event": "pedra_mae"}}],
		"reward": {"friendship": 200, "items": {"glow_stone": 10}, "flag": "pedra_mae"},
	},
	"coracao_pescador": {
		"npc": "bia", "title": "Coração de pescador",
		"summary": "No inverno, o Seu Zeca deixou de aparecer no Rancho. A Bia está preocupada.",
		"hint": {"hearts": 0, "text": "A Bia diz que no inverno os mais velhos do vale escondem quando estão doentes."},
		"start": {"needs": ["zeca_sumido"]},
		"start_lines": [
			"{player}, faz dois dias que o Seu Zeca não abre o Rancho. Ele está sentado na porta de casa, de cobertor, e não deixa ninguém chegar perto.",
			"Pescador velho é assim: acha que pedir ajuda espanta o peixe. Mas comigo ele não vai falar, eu sou a enfermeira.",
			"Leva pra ele um chá de ervas e um peixe, que é a língua que ele entende. Se ele aceitar, vem me chamar que eu desço com a maleta."],
		"steps": [
			{"text": "Levar um chá de ervas e um lambari ao Seu Zeca, na porta do rancho (Estrada)",
			 "goal": {"type": "items", "items": {"herbal_tea": 1, "lambari": 1}},
			 "talk": {"npc": "zeca"},
			 "remind": "Hum? Eu tô bem. Só cansado. ...Se fosse trazer alguma coisa, que fosse %s. Mas não precisa, viu?",
			 "lines": [
				"Chá e lambari. Quem te ensinou a me pegar pelo estômago? Foi a Bia, aposto.",
				"Tá bom, tá bom. O peito anda chiando faz uns dias. Desde que o frio apertou eu não consigo puxar a rede.",
				"Pode chamar a moça do posto. Só não conta pro Tião, que ele vai rir de mim até o verão."]},
			{"text": "Chamar a Bia no Posto de Saúde",
			 "talk": {"npc": "bia"},
			 "lines": [
				"Ele deixou? Então já está melhorando, que o pior do Zeca é a teimosia.",
				"Vou descer agora com a maleta. Xarope de mel, compressa quente e três dias sem pôr o pé no riacho gelado.",
				"Obrigada, {player}. Cuidar de alguém começa por alguém reparar que ele sumiu."]}],
		"reward": {"friendship": 200, "flag": "pesca_inverno", "clear_flag": "zeca_doente"},
	},
	"moda_do_vale": {
		"npc": "tonho", "title": "A Moda do Vale",
		"summary": "O Tonho quer compor uma moda com as histórias de quem mora no vale.",
		"hint": {"hearts": 1, "text": "O Tonho anda dizendo que o vale merece uma moda própria, mas que ainda faltam histórias.", "needs": ["year:2"]},
		"start": {"seasons": ["winter"], "season_day_min": 18, "weekdays": [5], "from": 1080, "to": 1260, "map": "village", "needs": ["year:2"]},
		"start_lines": [
			"Sexta-feira, coreto aceso e a viola afinada. Só falta a letra.",
			"Toda vila boa tem a sua moda. A do Vale Verde ainda não existe, e eu não sei inventar história dos outros.",
			"Me ajuda? Pergunta pro Tião, pro Zeca, pra Cida, pra Joana e pra Helena um causo do vale. Eu faço a música em volta."],
		"steps": [
			{"text": "Ouvir um causo do Seu Tião", "talk": {"npc": "tiao"},
			 "lines": ["Um causo pra moda do Tonho? Então anota: o dia em que a Aurora plantou milho de madrugada e o sol nasceu atrasado só pra ver.",
				"Não ri, que é verdade. Pelo menos do jeito que eu lembro."]},
			{"text": "Ouvir um causo do Seu Zeca", "talk": {"npc": "zeca"},
			 "lines": ["Causo? Tenho mil. Mas pra moda vai o do Dito assobiando na boca da mina, que o vale inteiro sabia de cor.",
				"Fala pro Tonho que o assobio é em sol. Ele vai entender."]},
			{"text": "Ouvir um causo da Dona Cida", "talk": {"npc": "cida"},
			 "lines": ["O causo do Empório é o fiado da Aurora. Ela pagava sempre, mas pagava em abóbora. Meu pai tinha abóbora até no teto.",
				"Põe isso na moda e eu desconto dez por cento no ingresso. Não tem ingresso? Então desconto na conversa."]},
			{"text": "Ouvir um causo da Joana", "talk": {"npc": "joana"},
			 "lines": ["O causo da forja é curto: meu pai batia o martelo no ritmo da banda do coreto. A vila dançava sem saber por quê.",
				"Diz pro Tonho que a batida é de dois por quatro. Ferreiro também sabe música."]},
			{"text": "Ouvir um causo da Helena", "talk": {"npc": "helena"},
			 "lines": ["O meu é das ervas: a Aurora dizia que erva-cidreira plantada perto da porta faz visita ficar mais um pouquinho.",
				"Acho que funcionou comigo. Vim pra um verão e fiquei."]},
			{"text": "Levar os causos ao Tonho no coreto (sexta, das 18h às 21h)",
			 "talk": {"npc": "tonho", "weekdays": [5], "from": 1080, "to": 1260, "map": "village"},
			 "lines": [
				"Cinco causos. Um milho que acordou o sol, um assobio em sol, abóbora no teto, martelo em dois por quatro e cidreira na porta.",
				"Escuta só... (o Tonho toca, e a praça para pra ouvir.)",
				"\"Ô vale que calou um dia, hoje canta de manhã...\" Pronto. Tem dono agora: é do vale inteiro. A partir de hoje, é a música das festas."]}],
		"reward": {"friendship": 250, "flag": "moda_do_vale"},
	},
	"viga_mestra": {
		"npc": "dita", "title": "A viga mestra",
		"summary": "A Dita quer abrir a Carpintaria com uma viga de madeira de lei, como manda a tradição.",
		"hint": {"hearts": 0, "text": "A Dita diz que oficina nova só abre com uma viga de madeira de lei."},
		"start": {"seasons": ["summer"]},
		"start_lines": [
			"Bom dia! Prego e martelo eu trouxe da cidade. O que falta é a viga mestra.",
			"Carpintaria que se preza abre com uma viga de árvore grande, cortada por quem vai usar a oficina. Ou por um amigo da oficina, que é você.",
			"Corta uma árvore grande, dessas antigas, e me traz a madeira. Em troca, a sua primeira obra sai pela metade do preço."],
		"steps": [
			{"text": "Cortar uma árvore grande com o machado",
			 "goal": {"type": "event", "event": "arvore_grande"}},
			{"text": "Levar 7 de madeira de lei à Dita",
			 "goal": {"type": "items", "items": {"wood": 7}},
			 "talk": {"npc": "dita"},
			 "remind": "Ainda falta: %s. Madeira de árvore grande, viu? Galho fino não segura telhado.",
			 "lines": [
				"Olha esse veio! Madeira que viu muito inverno. Essa vai segurar o telhado até o Juca ficar velho.",
				"Pronto: a viga mestra está no lugar. Pode encomendar a primeira obra, que sai pela metade do preço."]}],
		"reward": {"friendship": 150, "flag": "viga_mestra"},
	},
	"cha_lua_cheia": {
		"npc": "helena", "title": "Chá de lua cheia",
		"summary": "A Helena conta que a erva-cidreira colhida na lua cheia vira um chá diferente.",
		"hint": {"hearts": 2, "text": "A Helena some nas noites de lua cheia (dia 15). Dizem que vai até a lagoa da sua fazenda."},
		"start": {"hearts": 3, "season_day": 15, "from": 1200, "to": 1320, "map": "farm"},
		"start_lines": [
			"Psiu! Não assusta os sapos. Lua cheia, lagoa parada... é a noite certa.",
			"A minha avó dizia que erva-cidreira guardada em noite de lua cheia vira chá do luar: acalma, mas deixa o corpo pronto para o dia seguinte.",
			"Junta 2 erva-cidreira e me encontra aqui na próxima lua cheia, das 20h às 22h. Eu te ensino o resto."],
		"steps": [{
			"text": "Levar 2 erva-cidreira à Helena numa noite de lua cheia (dia 15, 20h às 22h, na lagoa da fazenda)",
			"goal": {"type": "items", "items": {"lemon_balm": 2}},
			"talk": {"npc": "helena", "season_day": 15, "from": 1200, "to": 1320, "map": "farm"},
			"remind": "Ainda falta: %s. Ela nasce no inverno, na beira da mata. Guarda até a lua encher.",
			"lines": [
				"Isso. Agora segura as folhas contra a luz da lua... um minuto só... pronto.",
				"Água quase fervendo, nunca fervendo. Duas folhas, três minutos, e um desejo bobo enquanto espera.",
				"A receita é sua: o chá do luar. Faz no fogão de casa. E não conta pra ninguém que eu falei do desejo."]}],
		"reward": {"friendship": 150, "recipe": "cha_do_luar"},
	},
	"cem_galinhas": {
		"npc": "juca", "title": "Cem galinhas",
		"summary": "O Juca jura que sabe cuidar de galinha. Quer provar cuidando das suas por um dia.",
		"hint": {"hearts": 1, "text": "O Juca anda dizendo que vai ter cem galinhas quando crescer."},
		"start": {"seasons": ["summer"], "from": 840, "to": 1080, "needs": ["chickens:4"]},
		"start_lines": [
			"Você tem quatro galinhas! Quatro! Eu vou ter cem quando crescer.",
			"Deixa eu cuidar das suas amanhã? Eu sei tudo: milho de manhã, água fresca e conversar com elas. Galinha gosta de conversa.",
			"Pode deixar comigo. Amanhã você vai ver."],
		"steps": [
			{"text": "Deixar o Juca cuidar das galinhas até amanhã",
			 "goal": {"type": "event", "event": "dia_do_juca"}},
			{"text": "Ouvir o Juca contar como foi o dia",
			 "talk": {"npc": "juca"},
			 "lines": [
				"Então... a Pipoca dormiu no telhado. E a outra também. E uma comeu a alface da horta. Mas todas voltaram!",
				"Eu aprendi uma coisa: galinha não gosta de conversa. Galinha gosta de silêncio e de milho.",
				"Posso ser seu ajudante? Domingo eu passo lá e recolho os ovos pra você. Prometo não conversar com elas."]}],
		"reward": {"friendship": 150, "flag": "juca_ajudante"},
	},
	"carta_cidade": {
		"npc": "lina", "title": "Carta para a cidade",
		"summary": "A Lina escreveu uma carta para os pais, que moram na cidade.",
		"hint": {"hearts": 2, "text": "No fim de cada estação (dia 28), a Lina fica escrevendo na casa do Tião."},
		"start": {"hearts": 2, "season_day": 28, "from": 1020, "to": 1200, "map": "casa_tiao", "needs": ["present:elias"]},
		"start_lines": [
			"Fiz uma carta pro papai e pra mamãe. Tem desenho de borboleta e de galinha. E de você.",
			"O vovô diz que o correio da cidade demora. Mas o Seu Elias vai pra cidade toda quarta, de caminhão.",
			"Leva pra ele? Tem que ser na terça, que na quarta bem cedinho ele já saiu."],
		"steps": [{
			"text": "Entregar a carta da Lina ao Seu Elias numa terça (ele vai para a cidade às quartas)",
			"talk": {"npc": "elias", "weekdays": [2]},
			"lines": [
				"Carta da Lina? Vai na boleia, do lado do meu café, que é o lugar mais seguro do caminhão.",
				"Eu conheço o prédio dos pais dela. Entrego na mão. E se eles quiserem mandar resposta, eu trago na volta."]}],
		"reward": {"friendship": 150, "flag": "lina_carta"},
	},
	"aula_campo": {
		"npc": "rosa", "title": "Aula de campo",
		"summary": "A Rosa quer levar a turma para conhecer uma fazenda de verdade.",
		"hint": {"hearts": 1, "text": "A Rosa diz que as crianças nunca viram de perto de onde vem a comida.", "needs": ["year:2"]},
		"start": {"hearts": 2, "needs": ["year:2"]},
		"start_lines": [
			"Tenho seis alunos, e nenhum sabe de onde vem a cenoura. Um acha que é do Empório. Literalmente do Empório.",
			"Posso levar a turma na sua fazenda numa quarta de sol, das 9h às 11h? Eles precisam ver planta, bicho e máquina.",
			"Prometo que ninguém leva galinha pra casa. Quase ninguém."],
		"steps": [{
			"text": "Receber a turma da Rosa na fazenda numa quarta de sol, das 9h às 11h, com plantação, bicho e máquina",
			"goal": {"type": "farm_show"},
			"talk": {"npc": "rosa", "weekdays": [3], "sunny": true, "from": 540, "to": 660, "map": "farm"},
			"remind": "Ainda falta na fazenda: %s. A turma quer ver de tudo um pouco!",
			"lines": [
				"Olha só a cara deles! O Juca já explicou o irrigador três vezes, cada vez de um jeito.",
				"Plantaram uma semente cada um, fizeram carinho no bicho e ninguém caiu na lagoa. Dia perfeito.",
				"A escola quer fazer uma encomenda fixa: toda segunda, 3 flores iguais para enfeitar a sala. Girassol, cravo ou margarida. Pagamos direitinho."]}],
		"reward": {"friendship": 200, "flag": "escola_flores"},
	},
	# Pacote Águas (21/12): os dois lendários que faltavam, um para cada água nova.
	"dourado_rei": {
		"npc": "marina", "title": "O Dourado-Rei",
		"summary": "A Marina viu na corredeira do riacho um dourado do tamanho de uma canoa.",
		"hint": {"hearts": 2, "text": "A Marina anda pela beira do riacho de manhã cedo, com o binóculo apontado para a corredeira.",
			"needs": ["present:marina", "flag:fishing_rod"]},
		"start": {"hearts": 3, "seasons": ["summer"], "needs": ["present:marina", "flag:fishing_rod"]},
		"start_lines": [
			"{player}, preciso te contar uma coisa e você vai achar que eu fiquei tempo demais no sol.",
			"Hoje cedo, na corredeira, subiu um dourado de mais de um metro. Dourado não fica desse tamanho num riacho deste. Não devia.",
			"O Zeca chama de Dourado-Rei e diz que ele só sobe de manhãzinha no verão, ou quando o riacho enche. Se você pescar, me deixa medir? Eu preciso desse registro."],
		"steps": [{
			"text": "Pescar o Dourado-Rei no riacho da Estrada (verão, das 6h às 9h, ou na cheia) e mostrar à Marina",
			"goal": {"type": "caught", "item": "dourado_rei"},
			"talk": {"npc": "marina"},
			"remind": "Nada do Dourado-Rei? De manhãzinha, no verão, na corredeira do riacho. Com a cheia ele sobe a qualquer hora.",
			"lines": [
				"Cento e vinte e oito centímetros. Escamas de ouro velho, e uma nadadeira cortada, de anzol antigo. Ele já escapou de alguém.",
				"Um peixe desses só chega a essa idade num riacho limpo, com mata na beira e ninguém tirando água demais. É o melhor relatório que o vale podia ter.",
				"Vou mandar para a universidade com a sua foto. E o seu nome no caderno, do lado do dele. O peixe é seu, eu só queria a medida."]}],
		"reward": {"friendship": 200, "money": 600, "items": {"isca_rara": 5}},
	},
	"carpa_de_pedra": {
		"npc": "joana", "title": "A Carpa de Pedra",
		"summary": "O pai da Joana passou anos tentando pescar a carpa cinzenta do Poço da Pedreira na hora do almoço.",
		"hint": {"hearts": 3, "text": "No inverno, a Joana às vezes olha para o Poço da Pedreira e fala de um peixe com escama de pedra.",
			"needs": ["quest:mapa_do_pai", "flag:fishing_rod"]},
		"start": {"hearts": 4, "seasons": ["winter"], "needs": ["quest:mapa_do_pai", "flag:fishing_rod"]},
		"start_lines": [
			"Meu pai comia a marmita em cinco minutos e passava o resto do almoço com a vara no Poço da Pedreira. Todo inverno.",
			"Ele dizia que lá embaixo mora uma carpa cinzenta, com escama que parece lasca de granito. A Carpa de Pedra. Nunca tirou ela da água. Nem uma vez.",
			"Eu nunca tive paciência para pescar. Você tem. Inverno, meio-dia, no poço. Se pegar, me mostra?"],
		"steps": [{
			"text": "Pescar a Carpa de Pedra no Poço da Pedreira (inverno, das 12h às 14h) e mostrar à Joana",
			"goal": {"type": "caught", "item": "carpa_de_pedra"},
			"talk": {"npc": "joana"},
			"remind": "A carpa do meu pai só sobe no inverno, na hora do almoço. Meio-dia em ponto, no Poço da Pedreira.",
			"lines": [
				"É ela. Olha a escama. Parece mesmo lasca de pedra. Ele não estava inventando.",
				"Sabe o que é engraçado? Eu passei a vida achando que ele pescava para fugir da gente. Ele pescava para ter história para contar no jantar.",
				"Fica com ela. E leva isso: é o anzol dele. Forjei de novo, do mesmo ferro. Ele ia querer que ficasse com quem pegou."]}],
		"reward": {"friendship": 250, "money": 600, "items": {"isca_rara": 3, "iron_ingot": 3}},
	},
}


## Condições "needs" ("restored:chafariz", "flag:pickaxe", "quest:borboletas").
static func needs_met(needs: Array) -> bool:
	for need: String in needs:
		var parts := need.split(":")
		match parts[0]:
			"restored":
				if not GameState.is_restored(parts[1]):
					return false
			"flag":
				if not GameState.has_flag(parts[1]):
					return false
			"quest":
				if GameState.quest_status(parts[1]) != "done":
					return false
			"shipped":
				if GameState.crops_shipped < int(parts[1]):
					return false
			"year":
				# Ano 2: a partir desse ano.
				if GameState.year() < int(parts[1]):
					return false
			"zeca_sumido":
				# Ano 2: o Seu Zeca doente há dois dias (Coração de pescador).
				if not GameState.has_flag("zeca_doente") or GameState.day < int(GameState.happenings.get("zeca_doente_desde", 0)) + 1:
					return false
			"present":
				# O morador já mora no vale (ex.: o Seu Elias, para levar a carta da Lina).
				if not GameData.npc_present(parts[1]):
					return false
			"chickens":
				# Cem galinhas: quantas galinhas a fazenda tem.
				if GameState.animal_count("chicken") < int(parts[1]):
					return false
			"mine":
				# História 5: o andar mais fundo da mina alcançado.
				if GameState.mine_deepest() < int(parts[1]):
					return false
			"pasture_room":
				# Pacote Abrigos: a Pipoca precisa de lugar no galinheiro.
				if not GameState.has_room_for_animal("chicken"):
					return false
	return true


## As colheitas diferentes da mochila que vão para a entrega "variety": as mais baratas primeiro.
static func variety_items(count: int) -> Array[String]:
	var crops: Array[String] = []
	for item_id: String in GameState.inventory:
		if GameState.item_count(item_id) <= 0:
			continue
		var item := GameData.get_item(item_id)
		var base := GameData.base_of(item_id)
		if item != null and item.kind == ItemDefinition.Kind.CROP and item_id == base and not crops.has(item_id):
			crops.append(item_id)
	crops.sort_custom(func(a: String, b: String) -> bool:
		var pa := GameData.get_item(a).sell_price
		var pb := GameData.get_item(b).sell_price
		return pa < pb or (pa == pb and a < b))
	return crops.slice(0, count)


## A janela (estação, dia da semana, hora, sol, mapa) vale agora? `map_id` = onde o jogador está.
static func window_ok(window: Dictionary, map_id: String) -> bool:
	if window.has("seasons") and not (window["seasons"] as Array).has(GameState.season()):
		return false
	if window.has("season_day_min") and GameState.day_of_season() < int(window["season_day_min"]):
		return false
	if window.has("season_day_max") and GameState.day_of_season() > int(window["season_day_max"]):
		return false
	if window.has("season_day") and GameState.day_of_season() != int(window["season_day"]):
		return false
	if window.has("weekdays") and not (window["weekdays"] as Array).has(GameData.weekday(GameState.day)):
		return false
	if window.has("from") and (GameState.minutes < int(window["from"]) or GameState.minutes >= int(window["to"])):
		return false
	if bool(window.get("sunny", false)) and GameState.is_wet_today():
		return false
	if window.has("map") and String(window["map"]) != map_id:
		return false
	return true


## Texto curto da janela para o Jornal ("verão, terça ou quinta, 10h às 16h, na fazenda").
static func window_text(window: Dictionary) -> String:
	var parts := PackedStringArray()
	if window.has("seasons"):
		parts.append(" ou ".join((window["seasons"] as Array).map(func(s: String) -> String: return GameData.SEASON_NAMES[s].to_lower())))
	if window.has("season_day"):
		parts.append("dia %d" % int(window["season_day"]))
	if window.has("weekdays"):
		parts.append(" ou ".join((window["weekdays"] as Array).map(func(d: int) -> String: return GameData.WEEKDAY_LONG[d])))
	if window.has("from"):
		parts.append("%dh às %dh" % [int(window["from"]) / 60, int(window["to"]) / 60])
	if bool(window.get("sunny", false)):
		parts.append("dia de sol")
	if window.has("map"):
		parts.append(String(GameData.PLACE_WORDS.get(String(window["map"]), "")))
	return ", ".join(parts)


## Quanto falta do objetivo do passo: {"done": bool, "have": int, "need": int, "missing": "texto"}.
static func goal_progress(quest_id: String, goal: Dictionary) -> Dictionary:
	match String(goal.get("type", "")):
		"bloom":
			var have := 0
			var tiles: Dictionary = GameState.farms.get(String(goal["map"]), {})
			for cell in tiles:
				var tile: Dictionary = tiles[cell]
				if String(tile.get("crop_id", "")) == String(goal["crop"]):
					var crop := GameData.get_crop(goal["crop"])
					if crop != null and crop.is_mature(int(tile.get("growth_days", 0))):
						have += 1
			var need := int(goal["count"])
			return {"done": have >= need, "have": mini(have, need), "need": need,
				"missing": "%d %s" % [need - mini(have, need), GameData.item_name(goal["crop"]).to_lower()]}
		"items":
			var missing := PackedStringArray()
			var have_all := 0
			var need_all := 0
			for item_id: String in goal["items"]:
				var need := int(goal["items"][item_id])
				var have := mini(GameState.item_count(item_id), need)
				have_all += have
				need_all += need
				if have < need:
					missing.append("%d %s" % [need - have, GameData.item_name(item_id).to_lower()])
			return {"done": missing.is_empty(), "have": have_all, "need": need_all, "missing": " e ".join(missing)}
		"harvest", "caught":
			var category := "harvested" if goal["type"] == "harvest" else "caught"
			var have := GameState.journal_count(category, goal["item"]) - int(GameState.quests.get(quest_id, {}).get("base", 0))
			var need := int(goal.get("count", 1))
			return {"done": have >= need, "have": clampi(have, 0, need), "need": need,
				"missing": "%d %s" % [need - clampi(have, 0, need), GameData.item_name(goal["item"]).to_lower()]}
		"variety":
			var need := int(goal["count"])
			var have := variety_items(need).size()
			return {"done": have >= need, "have": have, "need": need,
				"missing": "%d %s" % [need - have, "colheita diferente" if need - have == 1 else "colheitas diferentes"]}
		"event":
			var done := (GameState.quests.get(quest_id, {}).get("events", []) as Array).has(goal["event"])
			return {"done": done, "have": 1 if done else 0, "need": 1, "missing": ""}
		"farm_show":
			# Aula de campo: planta, bicho e máquina na fazenda.
			var missing := PackedStringArray()
			if not farm_has_crop():
				missing.append("uma plantação")
			if GameState.animals.is_empty():
				missing.append("um bicho")
			if not farm_has_machine():
				missing.append("uma máquina (irrigador ou golem)")
			return {"done": missing.is_empty(), "have": 3 - missing.size(), "need": 3, "missing": ", ".join(missing)}
	return {"done": true, "have": 0, "need": 0, "missing": ""}


static func farm_has_crop() -> bool:
	var tiles: Dictionary = GameState.farms.get("farm", {})
	for cell in tiles:
		if String((tiles[cell] as Dictionary).get("crop_id", "")) != "":
			return true
	return false


static func farm_has_machine() -> bool:
	if not GameState.golems.is_empty():
		return true
	for key in GameState.placed.get("farm", {}):
		if String(GameState.placed["farm"][key]) == "sprinkler":
			return true
	return false


## Item cujo contador o passo acompanha (para guardar a base quando o passo começa).
static func goal_base(goal: Dictionary) -> int:
	match String(goal.get("type", "")):
		"harvest":
			return GameState.journal_count("harvested", goal["item"])
		"caught":
			return GameState.journal_count("caught", goal["item"])
	return 0
