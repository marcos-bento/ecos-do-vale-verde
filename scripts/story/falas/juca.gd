## Falas do Juca, 8 anos (Pacote Falas). Curioso, agitado; riacho, bichos, quer ser fazendeiro.
## Formato e condições: ver scripts/story/falas.gd.
extends RefCounted

const LINES := [
	# Estação e clima
	["Primavera tem girino no riacho! Milhões de girinos! Eu peguei um com a mão e ele escorregou. | Daqui a pouco eles viram sapo. Eu vou ter um exército de sapos.", {"s": "spring"}],
	["Sol! Dia de riacho! Minha mãe disse que só posso ir depois do almoço. | Eu almocei às dez. Ela disse que não vale. Adulto inventa regra no meio do jogo.", {"s": "spring", "w": "sol"}],
	["Tá chovendo e a minha mãe não deixa eu ir no riacho. Diz que vira correnteza. | Mas é justamente quando o peixe sai da toca! O Seu Zeca disse. Injustiça!", {"s": "spring", "w": "chuva"}],
	["Amanhã tem festa! Vai ter bolo de milho? Fala que vai ter bolo de milho. | Bolo de milho é a melhor coisa que a minha mãe faz. Na verdade é a única. Mas é boa!", {"s": "spring", "vespera": true, "taste": ["bolo_de_milho", "like"]}],
	["Verão é o melhor! Tem melancia, tem riacho, tem meu aniversário! | Eu faço anos no fim do verão. Já pode começar a pensar no presente. Melancia serve!", {"s": "summer", "taste": ["watermelon", "love"]}],
	["Que calor! Eu enfiei a cabeça no chafariz e a Dona Cida brigou comigo. | Mas ficou fresquinho. Valeu a bronca.", {"s": "summer", "w": "sol"}],
	["Trovão! Eu não tenho medo de trovão. Nem um pouquinho. Tá, um pouquinho. | Mas só quando é muito alto. E quando é de noite. E quando estou sozinho.", {"s": "summer", "w": "chuva"}],
	["Amanhã tem concurso de pesca e eu vou pegar o maior peixe! O Seu Zeca vai me ajudar. | Ele disse que não pode ajudar porque ele também concorre. Mas vai me dar dica secreta.", {"s": "summer", "vespera": true}],
	["No outono tem amora no mato! Eu como tanta que a minha língua fica roxa. | A Lina diz que parece língua de girafa. Girafa tem língua roxa? Ela jura que sim.", {"s": "autumn", "taste": ["blackberry", "like"]}],
	["As folhas estão caindo e eu faço montanhas pra pular em cima! | Teve uma que tinha um ouriço dentro. Não pula em montanha sem olhar antes. Lição aprendida.", {"s": "autumn", "w": "sol"}],
	["Chuva fria! Eu fiquei na forja com a minha mãe a tarde toda. Ela me deixou bater num prego. | Errei o prego e acertei a bigorna. Fez um barulhão. Ela riu. Ela quase nunca ri.", {"s": "autumn", "w": "chuva"}],
	["Amanhã é a Festa da Colheita! Vai ter doce de abóbora! É o melhor doce do mundo! | Melhor que o da Lina? A Lina diz que o dela é melhor. Ela está errada.", {"s": "autumn", "vespera": true, "taste": ["doce_de_abobora", "love"]}],
	["No inverno o riacho fica muito gelado. Eu enfiei o pé e quase virei picolé. | A minha mãe esquentou o meu pé na forja. Não dentro da forja, perto. Calma.", {"s": "winter"}],
	["NEVE! Eu e a Lina fizemos um boneco do tamanho do Seu Tião! | Tá, do tamanho da metade dele. Mas tinha chapéu e tudo. Roubei o chapéu do Seu Zeca. Devolvi.", {"s": "winter", "w": "neve"}],
	["No inverno a minha mãe trabalha menos e a gente joga dominó de noite. | Eu sempre ganho. Acho que ela deixa. Mas não fala pra ela que eu sei.", {"s": "winter", "w": "sol"}],
	["Festa do Pinhão amanhã! Eu vou comer cem pinhões. Ou cinquenta. Ou o que couber. | Ano passado eu comi trinta e tive que deitar no banco da praça. Valeu cada um.", {"s": "winter", "vespera": true}],
	# Hora e lugar
	["Bom dia! Eu já fui no coreto, na praça, no chafariz e voltei. Tudo antes do café. | A minha mãe diz que eu tenho bicho-carpinteiro. Eu não sei o que é, mas parece legal.", {"t": "manha", "m": "village"}],
	["De tarde eu fico no riacho com o Seu Zeca. Ele me ensina a pescar e eu ensino ele a pular pedra. | Ele não consegue pular pedra. Mas finge que não quer.", {"t": "tarde", "m": "road"}],
	["Tá ficando de noite! A minha mãe vai me chamar de \"Juca\" bem alto, com aquela voz. | Quando ela fala \"Juca\" daquele jeito é porque eu estou atrasado. Tchau! Quer dizer, já vou.", {"t": "noite"}],
	["Uau, a sua fazenda é ENORME! Dá pra plantar umas mil melancias aqui. | Você vai plantar melancia, né? Fala que vai. Eu ajudo a comer.", {"m": "farm"}],
	["Eu vim com a Lina ver as suas borboletas. Ela gosta de borboleta. Eu gosto de besouro. | Besouro é mais forte. Borboleta é mais bonita. A gente brigou e depois fez as pazes.", {"m": "farm", "t": "tarde"}],
	["A Dona Cida tem bala no pote de vidro do balcão. Ela só dá se a mão estiver limpa. | Eu lavei a mão no chafariz. Ganhei duas. Vale a pena ser limpo de vez em quando.", {"m": "shop"}],
	["O riacho é o melhor lugar do vale. Tem peixe, sapo, pedra lisa e o Seu Zeca. | Quando eu crescer eu vou morar aqui do lado. Numa casinha de madeira com uma vaca.", {"m": "road"}],
	["Domingo o Seu Tião leva a Lina pra pescar. Eu vou junto, mesmo sem convite. | Ninguém reclama. O Seu Zeca diz que mais um não espanta peixe. A Lina espanta.", {"wd": [0]}],
	# Amizade
	["Oi! Você tem bicho na fazenda? Vaca? Galinha? Cavalo? Dragão? | Tá, dragão não. Mas se tiver, eu quero ver primeiro.", {"hx": 2}],
	["Couve, espinafre e refogado de couve são as piores coisas do mundo. Parece mato fervido. | Se você me der couve, eu vou fingir que gostei. Mas vou dar pro cachorro.", {"hx": 2, "taste": ["kale", "dislike"]}],
	["Eu tenho oito anos, quase nove! Sou o segundo mais velho das crianças do vale. | Só tem duas crianças: eu e a Lina. Ela é mais velha por três dias. Mas eu sou mais alto.", {"hx": 2}],
	["Você é muito legal! Você deixa eu ver as coisas e não grita quando eu mexo. | Quer dizer, quase não mexo. Só um pouquinho.", {"h": 3, "hx": 5}],
	["Ovo é a coisa mais estranha do mundo. Sai da galinha e vira comida. Como pode? | Eu gosto de ovo cozido. E de ovo frito. E de ovo mexido. Todo ovo.", {"h": 3, "hx": 5, "taste": ["egg", "like"]}],
	["A minha mãe trabalha muito. Às vezes ela esquece de comer. Eu levo pão pra ela na forja. | Ela diz que eu sou o homem da casa. Eu digo que ela é. Ela ri.", {"h": 3, "hx": 5}],
	["Posso te contar um segredo? Eu não quero ser ferreiro. Quero ser fazendeiro. Igual você. | Mas não conta pra minha mãe. Ela ia ficar triste. Ela quer que eu cuide da forja.", {"h": 6, "hx": 8}],
	["Eu ensinei a Lina a pular pedra no riacho. Ela pula três vezes. Eu pulo cinco. | Você pula quantas? Aposto que dez. Você manda bem em tudo.", {"h": 6, "hx": 8}],
	["Às vezes eu sinto falta do meu pai. Eu nem lembro dele direito. Ele ficou na cidade. | A minha mãe não fala dele. Eu não pergunto. Mas você é legal igual eu imagino que ele seria.", {"h": 6, "hx": 8}],
	["Eu fiz uma fazendinha de pedra no riacho. Tem cerca, tem lavoura e tem uma placa com o seu nome. | Foi a coisa mais difícil que eu já fiz. Levei três tardes.", {"h": 9}],
	["Quando eu crescer, eu quero ter uma fazenda do lado da sua. Pra gente ser vizinho de verdade. | A Lina vai morar do outro lado. A gente vai ser o vale inteiro.", {"h": 9}],
	["Você é o meu ídolo. Pronto, falei. Não ri. | Tá, pode rir um pouquinho. Mas é verdade.", {"h": 9}],
	# O que o jogador fez
	["O chafariz voltou! Eu fui o primeiro a jogar moedinha. Pedi uma bicicleta. | Ainda não chegou. Mas eu acho que demora porque vem da cidade.", {"need": ["restored:chafariz"]}],
	["Você viu a moedinha que eu achei no chafariz? Era antiga! Tinha um homem de bigode nela. | O Seu Tião disse que vale muito. Eu guardo no bolso. Toda hora eu confiro se está lá.", {"need": ["quest:moedinha"]}],
	["Feira de sábado! O mascate tinha um apito de passarinho. Eu comprei com a minha mesada. | Agora o vale inteiro sabe quando eu chego. A minha mãe não gostou.", {"need": ["restored:feira"]}],
	["Com os postes acesos dá pra brincar de pega-pega de noite! Até as oito, minha mãe disse. | A Lina se esconde atrás do poste. Mas a sombra dela entrega. Eu sempre acho.", {"need": ["restored:luz"]}],
	["Você tem vaca! Eu vi! Ela tem uma mancha que parece o mapa do vale. | Posso dar o nome? Eu queria chamar ela de Torresmo. Não? Tá. Pensa no caso.", {"need": ["animais"]}],
	["O seu robô de pedra é o máximo! Ele rega a planta sozinho. Eu quero um pra arrumar o meu quarto. | A minha mãe disse que robô de pedra não arruma quarto. Mas ela nunca tentou.", {"need": ["golem"]}],
	["Você foi lá no fundo da mina? Tem morcego? Tem tesouro? Tem esqueleto? | A minha mãe não deixa eu chegar nem perto. Me conta tudo, com detalhe.", {"need": ["mina:5"]}],
	["Você pescou o Tucunaré Velho! O Seu Zeca contou pra todo mundo na praça. Três vezes. | Ele disse que você pesca melhor que todo mundo no vale, menos ele. Isso é um elogio gigante.", {"need": ["quest:tucunare_velho"]}],
	["Você casou! Teve bolo! Eu comi quatro pedaços e a minha mãe não viu. | Agora você casou de verdade. Vai ter filho? Se tiver, eu ensino a pular pedra.", {"need": ["married"]}],
	["Morango é muito bom, mas torta de morango é melhor ainda. É morango com casca de bolo. | Se você fizer uma, eu juro que lavo a mão antes de comer. Juro de mindinho.", {"h": 2, "taste": ["torta_de_morango", "love"]}],
	# Fofoca da vila
	["A Lina tem medo de sapo. Eu não tenho medo de nada. Tá, de abelha eu tenho. | A minha mãe diz que eu tenho alergia. Eu fico todo empolado. Parece um sapo, até.", {"taste": ["mel_silvestre", "allergy"]}],
	["O Seu Zeca disse que o peixe vem se eu ficar quietinho. Mas eu não consigo ficar quieto. | Hoje eu fiquei quieto nove segundos. A Lina cronometrou. É o meu novo recorde.", {}],
	["O Seu Tião dorme no banco da praça e ronca igual trator. A gente faz silêncio pra ouvir. | Ele diz que não ronca. A Lina gravou numa concha. Não funcionou, mas a ideia era boa.", {}],
	["A Dona Cida tem um caderninho com o nome de todo mundo que deve pra ela. | O meu nome está lá. Eu devo uma bala desde o ano passado. Estou juntando.", {}],
	["A Helena me ensinou que dente-de-leão dá pra comer. Eu comi. Tem gosto de grama amarga. | Ela disse que é saudável. Saudável é sempre amargo. Por que o mundo é assim?", {}],
	["Amanhã é festa! Eu vou ganhar todos os jogos. O de corrida de saco, o de ovo na colher e o de quem come mais. | O último eu já ganhei três anos seguidos. Sou o campeão do vale.", {"vespera": true}],
	["A professora Rosa passa dever de casa. Eu faço no riacho com o pé na água. | Ela diz que a letra fica tremida. É por causa dos peixes que me fazem cócegas.", {"need": ["present:rosa"]}],
	["O Tonho me deixou tocar a viola dele. Saiu um barulho horrível. Ele disse que foi ótimo. | Eu acho que ele estava mentindo. Mas foi uma mentira legal.", {"need": ["present:tonho"]}],
	# Memória e história
	["O Seu Zeca tinha um irmão chamado Dito. Ele morreu na mina, há muito tempo. | O Seu Zeca não fala disso. Mas ele fica olhando pra Pedreira quando acha que ninguém está vendo.", {"h": 3}],
	["A minha mãe diz que o vovô dela era ferreiro da mina. Ele fazia lampião e picareta. | Eu queria ter conhecido ele. Ele devia ser forte igual a minha mãe. Ou mais.", {}],
	["O Seu Tião disse que antigamente tinha um monte de criança no vale. Tipo vinte! | Vinte crianças! Dava pra fazer dois times de futebol e ainda sobrava gente pro gol.", {}],
	["Eu achei uma pedra no riacho com um desenho riscado. Parecia uma casa com um moinho. | O Seu Zeca disse que era coisa do tempo da sua avó. Eu guardei. Quer ver?", {"h": 2}],
	["Eu ouvi um barulho de moeda caindo na água perto do chafariz. Mas não tinha ninguém lá. | O Seu Tião disse que era eco. Eco de moeda? Isso existe? Eu acho isso muito sinistro.", {"need": ["eco:chafariz"]}],
	["A minha mãe tem um mapa velho da mina, do vovô dela. Ela guarda numa gaveta trancada. | Eu já vi uma vez. Tinha um X desenhado lá no fundo. Será que é tesouro?", {}],
	# Cem galinhas (21/12)
	["Domingo eu sou ajudante oficial de galinheiro. Tenho até crachá. Fiz com papelão. | Não converso mais com elas. Só dou bom dia. Bom dia pode.", {"need": ["flag:juca_ajudante"]}],
	# Casou com a Joana: o Juca mora na fazenda.
	["Eu moro numa fazenda! Uma fazenda DE VERDADE! Acordei com o galo e nem reclamei. | Tá, reclamei um pouco. Mas depois fui ver as galinhas e passou.", {"need": ["flag:juca_na_fazenda"], "m": "farm"}],
	["Minha mãe disse que agora eu posso ser fazendeiro se eu quiser. Ela que disse, eu não pedi! | Quer dizer, pedi umas trinta vezes. Mas ela que disse.", {"need": ["flag:juca_na_fazenda"]}],
]

const FAREWELLS := [
	"Tchau! Tenho que ir no riacho antes que o sapo gigante fuja!",
	"Já falei com você hoje! Amanhã eu conto mais coisa. Tipo umas vinte.",
	"Tenho que ir, a Lina está me esperando pra missão secreta!",
	"Tchau, tchau! Se vir a minha mãe, eu fui no Seu Zeca. É verdade, juro!",
	"Até amanhã! Cuida bem da vaca. Ou da galinha. Ou do que você tiver!",
]
