## Falas da Joana (Pacote Falas). Curta e seca até confiar; ferraria, o pai ferreiro da mina, o Juca.
## Formato e condições: ver scripts/story/falas.gd.
extends RefCounted

const LINES := [
	# Estação e clima
	["Primavera. A forja fica menos quente de dia. Bom pra trabalho fino. | Se for melhorar ferramenta, agora é a hora.", {"s": "spring"}],
	["Sol bom. Abri a porta da forja pra entrar ar. | O Juca vai sumir no riacho. Se vir ele, manda voltar pro almoço.", {"s": "spring", "w": "sol"}],
	["Chuva. Ferro molhado enferruja se não secar direito. | Seca bem a sua enxada antes de guardar. Senão volta aqui. E eu cobro.", {"s": "spring", "w": "chuva"}],
	["Muita flor na primavera. Eu espirro a estação inteira. | Não me traz flor. Não é desfeita. É o meu nariz que não perdoa.", {"s": "spring", "taste": ["daisy", "allergy"]}],
	["Verão e forja não combinam. Aqui dentro passa de cinquenta graus. | Eu trabalho cedo e paro no meio do dia. Quem é burro trabalha no calor.", {"s": "summer"}],
	["Dia seco. Bom pra têmpera. A lâmina sai mais dura. | Se quiser um machado melhor, traz o minério essa semana.", {"s": "summer", "w": "sol"}],
	["Temporal. O telhado da forja pinga em três lugares. | O Juca põe balde. Ele acha divertido. Eu acho que preciso de telha.", {"s": "summer", "w": "chuva"}],
	["Festa amanhã. Vou fechar a forja à tarde. Não por gosto. O Juca insiste. | Ele quer que eu ganhe na pesca. Eu nunca pesquei na vida.", {"s": "summer", "vespera": true}],
	["Outono. Todo mundo quer ferramenta pronta antes do inverno. | Tem fila na forja. Se quiser, chega cedo.", {"s": "autumn"}],
	["Esse vento de outono atiça o fogo da forja. Bom pra fundir ouro. | Ouro é teimoso. Precisa de fogo alto e paciência. Igual gente.", {"s": "autumn", "w": "sol"}],
	["Chuva fria. A mão demora pra esquentar. | Mas a forja esquenta tudo. Pode entrar, se quiser fugir da chuva.", {"s": "autumn", "w": "chuva", "h": 2}],
	["É o meu aniversário que vem aí, no outono. Não precisa lembrar. | Mas se lembrar, ouro, rubi ou moqueca. Nessa ordem. Não estou pedindo.", {"s": "autumn", "h": 3, "taste": ["gold_ingot", "love"]}],
	["Inverno. A forja é o lugar mais quente do vale. Todo mundo aparece. | O Tião vem se esquentar e fica três horas. Eu cobro aluguel de cadeira.", {"s": "winter"}],
	["Neve. O Juca quer fazer boneco. Eu disse que ajudo depois do expediente. | Ele vai cobrar. Ele sempre cobra.", {"s": "winter", "w": "neve"}],
	["Inverno é bom pra trabalho de mina. Lá embaixo a temperatura é sempre a mesma. | Se for descer, leva comida. A mina não perdoa estômago vazio.", {"s": "winter", "w": "sol"}],
	["Festa do Pinhão amanhã. Vou levar bolo de milho. É a única coisa que eu sei cozinhar. | Não comenta. Eu sei que fica meio duro.", {"s": "winter", "vespera": true, "taste": ["bolo_de_milho", "like"]}],
	# Hora e lugar
	["Bom dia. Forja acesa desde as oito. | Se veio pra melhorar ferramenta, deixa no balcão.", {"t": "manha", "m": "village"}],
	["Tarde de forja. Barulho de martelo a tarde inteira. | Se quer conversar, fala alto. Ou espera eu parar.", {"t": "tarde", "m": "village"}],
	["Já é noite. Fechei a forja. Não tem mais encomenda hoje. | Volta amanhã cedo.", {"t": "noite", "hx": 4}],
	["Noite. Fechei a forja, mas ainda estou com a cabeça no ferro. | Fica um pouco. Não tenho pressa pra dormir.", {"t": "noite", "h": 5}],
	["Na sua fazenda? Vim ver a cerca. O Juca disse que está torta. | Está. Mas é cerca de madeira. Madeira não é comigo.", {"m": "farm"}],
	["Empório da Cida. Vim comprar farinha. Não é passeio. | A Cida me deu desconto. Não sei por quê. Desconfio.", {"m": "shop"}],
	["A Estrada. Vim buscar o Juca no riacho. De novo. | Ele promete voltar às cinco. Nunca volta às cinco.", {"m": "road"}],
	["Quinta eu entrego encomenda na vila. Fecho a forja das três às cinco. | Se precisar de mim nesse horário, procura na praça.", {"wd": [4]}],
	# Amizade
	["Ferro bom se conhece pelo som da bigorna. | Gente também. Mas eu ainda não ouvi o seu.", {"hx": 2}],
	["Joana. Ferreira. Mãe do Juca. | O resto você descobre se ficar no vale.", {"hx": 2}],
	["Morango é doce demais. Não gosto. | Se for me dar alguma coisa, dá ferro. Ferro é útil.", {"hx": 2, "taste": ["strawberry", "dislike"]}],
	["Você volta sempre. Isso é bom. A maioria some depois da primeira encomenda. | Eu gosto de freguês fiel. E de gente que não reclama do preço.", {"h": 3, "hx": 5}],
	["Lingote de ferro, de cobre, quartzo. Coisa que serve pra forja eu sempre aceito. | Parece pouco. Pra mim é muito. Material bom é difícil de achar.", {"h": 3, "hx": 5, "taste": ["iron_ingot", "like"]}],
	["Eu voltei pro vale porque na cidade não tinha lugar pra ferreira. | Mandavam eu trabalhar no balcão. Eu, que forjo desde os doze. Aqui, a forja é minha.", {"h": 3, "hx": 5}],
	["O Juca gosta de você. Muito. Ele fala de você mais do que fala de mim. | Eu não ligo. Ele precisa de outros adultos por perto. Eu não posso ser tudo.", {"h": 6, "hx": 8}],
	["Eu passei tanto tempo sendo forte que esqueci como é pedir ajuda. | Não estou pedindo agora. Mas... obrigada por estar aí. Só isso.", {"h": 6, "hx": 8}],
	["Meu pai tinha um martelo que rachou no desabamento. Eu guardo ele embaixo da bigorna. | Não conserto. Tem coisa que a gente guarda rachada pra lembrar.", {"h": 6, "hx": 8}],
	["Eu não sou de falar muito. Você já percebeu. | Mas com você eu falo. Isso quer dizer alguma coisa. Não me faz explicar.", {"h": 9}],
	["Às vezes eu imagino a forja com o nome da sua fazenda na placa. Ao lado do meu. | Bobagem. Esquece. ...Ou não esquece. Tanto faz.", {"h": 9}],
	["Eu confiaria a minha vida a você. E a do Juca, que vale mais que a minha. | Não digo isso pra qualquer um. Digo pra quase ninguém.", {"h": 9}],
	# O que o jogador fez
	["O chafariz voltou. O cano era de cobre, do tempo do meu pai. Ainda bom. | Ferro velho bem feito dura mais que gente. Pena.", {"need": ["restored:chafariz"]}],
	["Feira no sábado. Vendi três facas e uma panela. Mais que o mês todo. | Não esperava. O vale está acordando, {player}. Você ajudou.", {"need": ["restored:feira"]}],
	["Os postes acesos. Eu que fiz as luminárias. A Cida pagou em farinha. | Funciona. Agora a forja não é a única luz da vila à noite.", {"need": ["restored:luz"]}],
	["Você está descendo fundo na mina. Andar dez, eu soube. | Meu pai conhecia aquelas galerias de olho fechado. Eu tenho os mapas dele. Se precisar, pede.", {"need": ["mina:10"]}],
	["O mapa do meu pai te ajudou na mina? Ele desenhou cada galeria à mão, com régua e tinta. | Eu nunca tive coragem de usar. Você usou. Fico feliz.", {"need": ["quest:mapa_do_pai"]}],
	["Você trouxe ouro da mina. Ouro de verdade, bom de fundir. | Faz trinta anos que essa forja não via ouro desse vale. O meu pai ia sorrir.", {"need": ["mina:15"]}],
	["Aquele ajudante de pedra. Vi as juntas. Trabalho de engenheiro. | Desenho do Bastião, aposto. O meu pai dizia que ele era o melhor da mina. Agora eu acredito.", {"need": ["golem"]}],
	["Você tem vaca. O Juca não fala de outra coisa. | Se puder, deixa ele ver de perto. Ele quer ser fazendeiro. Ainda não me contou, mas eu sei.", {"need": ["animais"]}],
	["Casou. Parabéns. Casamento é como solda: precisa de calor dos dois lados. | Se um lado esfria, racha. Cuida do seu.", {"need": ["married"]}],
	["Coreto pronto. Eu forjei os parafusos do teto. Duzentos e quarenta. | Contei um por um. Não estou reclamando. Estou orgulhosa.", {"need": ["restored:coreto"]}],
	# Fofoca da vila
	["O Juca quer ser pescador igual o Zeca. Ou fazendeiro igual você. Menos ferreiro. | Tudo bem. Desde que seja feliz. E que lave a mão antes de comer.", {}],
	["A Cida apagou a minha dívida do caderninho. Ela acha que eu não sei. | Eu sei. Vou pagar em ferradura. Ela nem tem cavalo. Mas vai ter.", {}],
	["O Zeca pediu pra eu afiar os anzóis dele. De novo. Ele perde um por dia. | Faço de graça. Ele cuida do Juca à tarde. É troca justa.", {}],
	["A Helena vem aqui comprar faca pra cortar erva. Compra uma por mês. | Não sei o que ela faz com as facas. Prefiro não perguntar.", {}],
	["O Tião vem se esquentar na forja e conta a mesma história. O dourado de dois metros. | Eu nunca vi o dourado. O Zeca diz que era bagre. Acredito no Zeca.", {}],
	["Vem um caminhoneiro morar no vale, dizem. Vai precisar de ferradura nova pro caminhão. | Não, caminhão não tem ferradura. Mas vai precisar de solda. Tudo precisa de solda.", {"s": "autumn"}],
	["Amanhã é festa. O Juca já escolheu a roupa dele e a minha. | A minha tem babado. Vou usar. Não comenta.", {"vespera": true}],
	["A professora Rosa pediu um sino pra escola. Eu forjei. Ficou bom. | Agora o vale inteiro sabe quando é hora do recreio. O Juca adora.", {"need": ["present:rosa"]}],
	# Memória e história
	["Meu pai era o ferreiro da mina. Fazia picareta, trilho, lampião. Tudo de ferro do vale. | Depois do desabamento ele não forjou mais nada. Eu herdei a forja e o silêncio dele.", {"h": 3}],
	["Quando eu era criança, a mina tinha mais de cem homens. Era barulho de martelo do amanhecer até a noite. | Agora tem eu e a minha forja. E o eco das galerias vazias.", {}],
	["A sua avó encomendou uma enxada com o meu pai. Disse: \"Faz pra durar mais que eu.\" | Durou. Está na sua casa até hoje, aposto. Ferro do meu pai não quebra.", {}],
	["O Bastião, o seu avô, e o meu pai trabalhavam juntos. Engenheiro e ferreiro. | Os dois saíram da mina naquele dia. Mas os dois deixaram alguma coisa lá dentro.", {"h": 5}],
	["Tem dia em que eu ouço o som de martelo vindo da Pedreira. Ninguém trabalha lá. | O Zeca diz que é o vale lembrando. Eu não acredito nessas coisas. Mas escuto.", {"need": ["eco:chafariz"]}],
	["Meu pai sempre dizia que a mina não era maldita. Era só mal cuidada. | Eu acho que ele tinha razão. Se alguém cuidar, ela pode voltar a ser boa. Mas não grande. Boa.", {"h": 4}],
	# História 5: a mina
	["Ainda penso naquele caderno do seu avô. Cada parafuso desenhado com régua. | Meu pai e ele planejaram as escoras juntos. Lendo o caderno, parece que os dois estão conversando de novo.", {"need": ["quest:caderno_bastiao"]}],
	["A Pedra-Mãe existe. Eu desenhei ela no mapa do meu pai, do lado da seta dele. | Agora o mapa está terminado. Ele nunca teve coragem de descer até lá. Você teve, e eu fui junto, no mapa.", {"need": ["quest:pedra_mae"]}],
]

const FAREWELLS := [
	"Já falei. A forja não espera.",
	"Volta amanhã. Hoje o ferro está quente e eu também.",
	"Tchau, {player}. E fala pro Juca voltar pra casa, se vir ele.",
	"Tenho encomenda. Até amanhã.",
	"Chega de conversa. Mas foi bom.",
]
