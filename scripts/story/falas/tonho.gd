## Falas do Tonho Violeiro (Pacote Falas, chega no Ano 2). Andarilho poético; viola, estrada e coreto.
## Formato e condições: ver scripts/story/falas.gd.
extends RefCounted

const LINES := [
	# Estação e clima
	["Primavera é a estação das modas alegres. Tudo floresce, até a corda da viola fica mais leve. | Estou compondo uma sobre as borboletas da Lina. Ela já pediu três refrões.", {"s": "spring"}],
	["Chuva fina de primavera dá vontade de tocar baixinho, só pra acompanhar o barulho do telhado. | A melhor música do mundo é a da chuva. Eu só faço o acompanhamento.", {"s": "spring", "w": "chuva"}],
	["No verão eu toco até mais tarde no coreto. A noite demora a chegar e o povo demora a ir. | Tem noite que eu só paro quando a última estrela aparece.", {"s": "summer", "w": "sol"}],
	["Trovão é o bumbo do céu, meu avô dizia. Hoje a orquestra lá em cima está completa. | Mas a viola não gosta de umidade. Fica em casa, enrolada no pano.", {"s": "summer", "w": "chuva"}],
	["Outono é a estação das modas de saudade. Folha caindo, gente lembrando. | Aprendi a tocar com o meu avô, numa viola de dez cordas. Cada corda conta uma história.", {"s": "autumn"}],
	["Pamonha no outono, com milho verde e queijo... é a coisa mais musical que existe. | Não ri. Tem comida que canta. Pamonha é uma delas.", {"s": "autumn", "taste": ["pamonha", "love"]}],
	["Inverno é a estação do pinhão e da fogueira. Não tem viola melhor que a tocada perto do fogo. | Pinhão cozido na brasa e uma moda antiga. O que mais o homem precisa?", {"s": "winter", "taste": ["pinhao_cozido", "love"]}],
	["A neve abafa o som de tudo. A viola fica com um eco bonito, como se tocasse dentro de uma igreja. | Fui pra praça às seis da manhã tocar pra ninguém. Foi o melhor show da minha vida.", {"s": "winter", "w": "neve"}],
	["Meu aniversário é no inverno. Eu sempre passei sozinho, na estrada, em pensão de beira de rodovia. | Esse ano vai ser no vale. Já é presente suficiente.", {"s": "winter", "h": 3}],
	["Amanhã tem festa! Já afinei a viola, já ensaiei as modas e já escolhi o chapéu. | Só falta saber se o Seu Tião vai dançar. Ele diz que não, mas dança.", {"vespera": true}],
	# Hora e lugar
	["Bom dia? Já é dia? Músico acorda tarde, {player}. A noite é o nosso expediente. | Mas eu levantei pra ver o sol nascer na serra. Dá uma moda bonita.", {"t": "manha"}],
	["De tardinha eu toco no coreto. Se quiser pedir uma moda, é só falar. | Tenho umas trezentas no repertório. Duzentas eu sei a letra inteira.", {"t": "tarde", "m": "village"}],
	["A noite está bonita. O coreto iluminado, o povo sentado, a viola afinada. | Fazia anos que eu procurava um lugar assim. Achei no fim do mapa.", {"t": "noite", "m": "village"}],
	["A sua fazenda tem um som próprio, sabia? Vento no milho, galinha, água da lagoa. | Se eu fosse gravar um disco, gravaria aqui. Sem viola, só a fazenda tocando.", {"m": "farm"}],
	["Vim no Empório comprar corda nova. A Dona Cida não vende corda de viola. | Vendeu barbante. Diz que funciona. Não funciona. Mas a intenção foi boa.", {"m": "shop"}],
	["A Estrada me lembra os anos que eu andei de cidade em cidade com a viola nas costas. | Cada curva era uma moda nova. Mas nenhuma era casa.", {"m": "road"}],
	# Amizade
	["Tonho, violeiro. Vim de longe atrás de um lugar com coreto e gente que goste de moda. | Coreto tem. Gente que gosta de moda, estou descobrindo.", {"hx": 2}],
	["Couve e espinafre eu não como. Tem gosto de ensaio que deu errado. | Hidromel, por outro lado... é como mel que aprendeu a cantar.", {"hx": 2, "taste": ["hidromel", "love"]}],
	["Eu nunca fiquei mais de um ano num lugar. Sempre tinha uma estrada chamando. | Vamos ver quanto tempo o vale me segura. Já faz uns meses e a estrada ainda não chamou.", {"hx": 2}],
	["Você tem cara de quem gosta de moda caipira. Tá, todo mundo do interior tem. | Mas você escuta de verdade. Dá pra ver no olho. Isso é raro.", {"h": 3, "hx": 5}],
	["Milho cozido com manteiga. Não precisa de mais nada. É a música mais simples e a mais bonita. | Toda moda boa tem que ter milho no meio. Nem que seja na letra.", {"h": 3, "hx": 5, "taste": ["corn", "like"]}],
	["Estou compondo uma moda sobre o vale. Uma estrofe pra cada morador. | A sua estrofe eu ainda não terminei. Você é difícil de rimar.", {"h": 3, "hx": 5}],
	["Minha mãe dizia que eu ia acabar sozinho, tocando pra estrada. Quase acertou. | Mas a estrada me trouxe até aqui. E aqui ninguém está sozinho.", {"h": 6, "hx": 8}],
	["Eu tinha uma moda que nunca terminei. Era sobre um lugar pra ficar. | Agora eu sei o final dela. Faltava conhecer o vale. E faltava conhecer você.", {"h": 6, "hx": 8}],
	["Comprei a casa velha atrás do coreto. Paguei em moda: a Cida aceitou três apresentações no Empório. | Brincadeira. Paguei em dinheiro. Mas ela pediu as três apresentações também.", {"h": 9}],
	["Você é a primeira pessoa que me fez querer parar de andar. | Não sei se isso é uma moda ou uma confissão. Talvez seja as duas coisas.", {"h": 9}],
	# O que o jogador fez
	["O coreto pronto foi o que me trouxe pro vale. Eu vi da estrada e parei o caminhão de carona. | Disse pro motorista: \"Aqui eu desço.\" Ele perguntou por quê. Eu disse: \"Tem coreto.\"", {"need": ["restored:coreto"]}],
	["Na feira de sábado eu toco de manhã e passo o chapéu. Ganho mais em um sábado que em uma semana na estrada. | E ainda ganho pamonha da Dona Cida. Ela finge que é pagamento, mas é carinho.", {"need": ["restored:feira"]}],
	["Com o chafariz jorrando, a praça tem música própria. A água faz o ritmo e eu só acompanho. | Tem tarde que eu nem toco. Fico só ouvindo.", {"need": ["restored:chafariz"]}],
	["Você casou! Eu toquei na festa, lembra? Escolhi a moda mais bonita que eu sei. | Compus uma nova pra vocês. Ainda não tem nome. Mas tem o cheiro da sua fazenda.", {"need": ["married"]}],
	["Ouvi que você foi fundo na mina. Lá embaixo deve ter um eco bonito. | Um dia eu desço com a viola. Só até o primeiro andar. Tenho medo de escuro, não conta pra ninguém.", {"need": ["mina:5"]}],
	# Fofoca da vila
	["O Seu Tião pede sempre a mesma moda. \"Chalana.\" Toda tarde. | Eu toco. Ele fecha o olho e eu sei que ele está dançando com alguém que não está mais aqui.", {}],
	["A Lina dança no meio da praça quando eu toco. Sozinha, girando, com os braços abertos. | Ela diz que está dançando com as borboletas. Eu acredito.", {}],
	["O Juca quer aprender viola. Tirou um som que espantou os pombos da praça inteira. | Disse que foi ótimo. Menti. Mas ele tem ritmo. Com prática, vai longe.", {}],
	["O Seu Zeca finge que não gosta de música. Mas bate o pé no ritmo toda vez que eu toco. | Pego ele no flagra e ele para. Depois começa de novo.", {}],
	["A Helena chora quando eu toco moda triste. Ela diz que é a poeira. | Não tem poeira no coreto. Mas eu deixo ela achar que tem.", {}],
	# Memória e história
	["O Seu Tião me contou que antigamente tinha banda no coreto toda tarde. Banda de verdade, com tuba. | Eu sou só um violeiro. Mas faço o barulho de uma banda inteira, se precisar.", {}],
	["Encontrei uma partitura velha dentro do coreto, embaixo de uma tábua solta. \"Valsa da Aurora\". | Não sei quem escreveu. Mas toquei. Ficou bonita. O Tião chorou.", {"h": 3}],
	["Às vezes, de madrugada, eu ouço uma música vindo da praça vazia. Uma tuba, um trompete. | Eu acho que é o vale lembrando da banda. Eu toco junto. Ninguém mais escuta.", {"need": ["restored:coreto"]}],
	["Teve um tempo em que o vale era famoso pelas festas. Vinha gente de três cidades. | A sua avó dançava no coreto até o sol nascer, dizem. Eu queria ter tocado pra ela.", {"h": 4}],
	# Ano 2
	["A Moda do Vale já tem até coreografia. A Lina inventou, o Juca erra, e todo mundo dança igual. | Música que o povo canta sem querer é música que ficou. Essa ficou.", {"need": ["quest:moda_do_vale"]}],
	["Ontem apagou a luz da praça e eu toquei no escuro. Ninguém foi embora. | Quando a vila prefere ficar no escuro ouvindo viola, é porque a vila é boa.", {"s": "winter"}],
]

const FAREWELLS := [
	"Vou afinar a viola. A moda de hoje não vai se tocar sozinha.",
	"Já falamos hoje, {player}. Passa no coreto de tardinha.",
	"Até mais. Se ouvir uma viola triste, sou eu pensando.",
	"Vou indo. A estrada não me chama mais, mas o coreto chama.",
]
