## Falas da Lina, 8 anos (Pacote Falas). Exagera tudo; fala das borboletas; sente falta dos pais.
## Formato e condições: ver scripts/story/falas.gd.
extends RefCounted

const LINES := [
	# Estação e clima
	["Primavera é a MELHOR estação do mundo inteiro! Tem flor em todo lugar e borboleta em todo lugar! | Eu contei umas mil borboletas hoje. Tá, talvez umas vinte. Mas pareciam mil!", {"s": "spring"}],
	["Sabia que as borboletas gostam mais de margarida amarela? Eu fiz uma pesquisa científica. | Fiquei sentada uma tarde inteira olhando. O vovô disse que isso é ciência, sim.", {"s": "spring", "w": "sol"}],
	["Tá chovendo e as borboletas sumiram todas! Pra onde elas vão quando chove? | Eu acho que elas se escondem debaixo das folhas e ficam fofocando. Igual a Dona Cida.", {"s": "spring", "w": "chuva"}],
	["Amanhã é a Festa da Primavera! Eu vou de vestido amarelo e vou ganhar o concurso! | Tá, eu não tenho horta. Mas vou torcer por você tão forte que vai valer!", {"s": "spring", "vespera": true}],
	["Tá TÃO quente que eu acho que o meu chinelo derreteu! O Juca disse que dá pra fritar ovo na pedra da praça. | A gente tentou. Não deu. Mas ficou cheirando a ovo o dia todo.", {"s": "summer"}],
	["Melancia no verão é a coisa mais gostosa que existe. Depois de morango. E de cenoura. | Tá, é a terceira coisa mais gostosa. Mas é muito gostosa!", {"s": "summer", "w": "sol", "taste": ["watermelon", "like"]}],
	["Chuva de verão é quentinha! O vovô deixou eu pisar na poça, mas só de galocha. | Eu pisei em vinte e três poças. Bati o recorde do Juca!", {"s": "summer", "w": "chuva"}],
	["O Juca disse que no riacho tem um peixe que é mais velho que o vovô. Eu não acredito. | Nada é mais velho que o vovô. Ele mesmo que falou!", {"s": "summer"}],
	["No outono as folhas ficam laranja, vermelho e amarelo. Parece que as árvores estão indo pra uma festa! | Eu junto as mais bonitas e guardo no meu caderno de desenho.", {"s": "autumn"}],
	["Você vai plantar abóbora? Quando colher, a vovó... quer dizer, o vovô faz doce de abóbora! | É o meu doce preferido de todos os tempos. Do universo inteiro.", {"s": "autumn", "taste": ["doce_de_abobora", "love"]}],
	["Chuva de outono é fria e chata. Não dá pra ver borboleta nem pra brincar no riacho. | Hoje eu vou desenhar. Vou desenhar a sua fazenda com sol, pra chuva ficar com inveja.", {"s": "autumn", "w": "chuva"}],
	["Festa da Colheita amanhã! Tem bolo de milho, tem música e o vovô vai dançar! | Ele diz que não dança. Mas dança. Eu vi ano passado.", {"s": "autumn", "vespera": true}],
	["Brrrr! No inverno as borboletas dormem. O vovô disse que elas viram lagarta de novo. | Eu acho que não é bem assim. Mas é bonito pensar.", {"s": "winter"}],
	["NEVE! Neve de verdade! Eu fiz um boneco e coloquei uma cenoura de nariz. | Depois eu comi o nariz. O boneco ficou triste. Mas eu estava com fome!", {"s": "winter", "w": "neve", "taste": ["carrot", "love"]}],
	["No inverno o vovô fica mais tempo em casa e conta história de antigamente. | Teve uma de um engenheiro que fazia boneco de pedra. Você acredita? Eu acredito.", {"s": "winter", "w": "sol"}],
	["A Festa do Pinhão é amanhã! O pinhão é tipo uma semente gigante que dá pra comer. | Eu como uns trinta. Depois fico com dor de barriga. Mas vale a pena!", {"s": "winter", "vespera": true}],
	# Hora e lugar
	["Bom dia! Eu já acordei faz um tempão, tipo umas duas horas. Já olhei TODAS as flores da vila. | Tem uma florzinha roxa perto da cerca que nasceu hoje. Eu dei o nome de Rosinha.", {"t": "manha", "m": "village"}],
	["Eu adoro vir aqui na sua fazenda de tarde! Tem mais borboleta aqui do que na vila inteira. | Acho que é porque você planta com carinho. Borboleta sabe dessas coisas.", {"m": "farm"}],
	["Posso ficar mais um pouquinho? Só até a borboleta azul voltar. Ela passou aqui agorinha! | Se o vovô perguntar, diz que eu estava aprendendo sobre agricultura.", {"m": "farm", "t": "tarde"}],
	["Já tá escurecendo e eu ainda não fui pra casa! O vovô vai fazer aquela cara de \"Lina...\" | Tchau! Quer dizer, já vou. Mas antes: você viu como a lua está grande?", {"t": "noite"}],
	["Eu vim no Empório comprar bala, mas a Dona Cida disse que bala estraga dente. | Aí ela me deu uma de graça. A Dona Cida é brava por fora e mole por dentro, igual pão de queijo.", {"m": "shop"}],
	["A estrada é muito comprida pra perna de criança! Mas eu vim porque o Juca está no riacho. | Ele disse que viu um sapo gigante. Eu preciso ver com os meus próprios olhos.", {"m": "road"}],
	["Domingo é dia de pescar com o vovô e o Seu Zeca! Eu nunca pego nada, mas faço muito barulho. | O Seu Zeca diz que eu espanto os peixes. Eu digo que estou avisando eles.", {"wd": [0]}],
	["De manhã eu cuido das flores da praça. Ninguém me pediu, mas alguém tem que cuidar. | Se você tiver flor sobrando, a praça agradece. E eu também!", {"t": "manha"}],
	# Amizade
	["Você chegou agora no vale? O vovô disse que você é neto da Dona Aurora. Ou neta? Eu esqueci. | Não importa! Você tem a fazenda com mais borboleta do mundo!", {"hx": 2}],
	["Eu tenho oito anos. Quase nove. Tipo, quase quase. | Quantos anos você tem? Não precisa dizer, o vovô disse que é falta de educação perguntar.", {"hx": 2}],
	["Eu gosto muito de morango. Muito mesmo. Tipo, se alguém me der morango eu fico feliz o dia inteiro. | Não estou pedindo, tá? Só estou informando.", {"hx": 2, "taste": ["strawberry", "love"]}],
	["Você sabia que a minha mãe e o meu pai moram na cidade? Eles mandam carta todo mês. | O vovô lê pra mim. Às vezes eu peço pra ele ler duas vezes.", {"h": 3, "hx": 5}],
	["Eu fiz um desenho de você! Você está segurando uma enxada gigante e tem um sol sorrindo. | Eu ia colocar uma vaca, mas não sei desenhar vaca. Parece um cachorro com chifre.", {"h": 3, "hx": 5}],
	["O Juca é o meu melhor amigo, mas você é a minha pessoa adulta preferida. São categorias diferentes. | O vovô não conta. Ele é o meu vovô, é outra categoria também.", {"h": 3, "hx": 5}],
	["Posso te contar um segredo? Às vezes eu fico com medo de a mamãe e o papai esquecerem de mim. | Mas aí eu lembro que eles mandam carta. Quem esquece não manda carta, né?", {"h": 6, "hx": 8}],
	["O vovô está ficando velhinho. Ele demora mais pra levantar do banco. | Você ajuda ele, se precisar? Eu sou pequena demais pra carregar ele.", {"h": 6, "hx": 8}],
	["Quando eu crescer eu quero ser bióloga de borboleta. Ou fazendeira. Ou as duas coisas! | Você deixa eu estudar as borboletas da sua fazenda quando eu for cientista?", {"h": 6, "hx": 8}],
	["Eu contei pra Rosinha, a minha flor da praça, que você é a pessoa mais legal do vale. | Ela não respondeu porque flor não fala. Mas eu sei que ela concordou.", {"h": 9}],
	["Quando a mamãe vier me visitar, eu vou levar ela pra conhecer você primeiro. Antes até do Empório! | Ela precisa saber quem cuida das borboletas do vale.", {"h": 9}],
	["Você é tipo da família agora. O vovô disse isso e eu concordei com a cabeça bem forte. | Família é quem fica, né? E você ficou.", {"h": 9}],
	# O que o jogador fez
	["O chafariz voltou! Eu já joguei três moedinhas e fiz três pedidos. Não posso contar quais. | Tá, um eu conto: era pra chover morango. Ainda não funcionou.", {"need": ["restored:chafariz"]}],
	["Feira de sábado! O mascate tinha uma pena de pavão e eu quase chorei de tão bonita. | Não tinha dinheiro. Mas eu fiquei olhando bem muito, e olhar é de graça.", {"need": ["restored:feira"]}],
	["Agora a praça fica acesa de noite! Dá pra ver as mariposas dançando em volta da luz. | Mariposa é tipo borboleta que gosta de festa à noite. Eu li num livro.", {"need": ["restored:luz"]}],
	["A gente contou sete borboletas, lembra? Eu desenhei cada uma no caderno com nome e tudo. | A minha preferida é a número quatro. Dei o nome de Aurora, igual a sua avó.", {"need": ["quest:borboletas"]}],
	["Você tem vaca de verdade?! Eu posso fazer carinho? Prometo que não vou assustar. | O Juca disse que vaca morde. Vaca não morde, né? Diz que não morde.", {"need": ["animais"]}],
	["O vovô disse que você foi lá no fundão da mina. Você viu algum monstro? Tinha dragão? | Eu acho que tinha dragão. Mas você tem coragem demais pra ter medo.", {"need": ["mina:5"]}],
	["O seu boneco de pedra é a coisa mais incrível que eu já vi! Ele me deu tchau. Juro! | Tá, talvez ele tenha só levantado o braço pra regar. Mas foi um tchau, eu sei que foi.", {"need": ["golem"]}],
	["A Festa do Pinhão foi a melhor! Eu comi tanto que o vovô teve que me carregar. | Brincadeira. Ele não aguenta. Eu andei sozinha, mas bem devagarinho.", {"need": ["year:2"], "s": "spring"}],
	["Você plantou cenoura? Cenoura é a minha segunda coisa preferida! Depois de morango. | Eu como crua, com terra e tudo. O vovô diz que terra faz bem. Acho que ele está brincando.", {"s": "spring", "taste": ["carrot", "love"]}],
	["Você casou! Teve festa e tudo! Eu fiquei com a cesta de flor e joguei pétala em todo mundo. | Joguei uma no Seu Zeca e ele espirrou. Foi o melhor dia do ano.", {"need": ["married"]}],
	# Fofoca da vila
	["O Juca disse que quer ser pescador igual o Seu Zeca. Mas ele não consegue ficar quieto nem um minuto. | Eu cronometrei. Ele ficou parado seis segundos. Recorde dele.", {}],
	["A Helena tem cheiro de chá. Sempre. Eu acho que ela toma banho de chá. | Perguntei pra ela. Ela riu muito e não respondeu. Isso quer dizer que sim!", {}],
	["A Joana é muito forte! Ela levanta martelo que eu não consigo nem arrastar. | O Juca diz que a mãe dele é a mulher mais forte do Brasil. Eu acho que do mundo.", {}],
	["O Seu Zeca contou que já pescou um peixe que falava. Eu acreditei por uns dez minutos. | Depois o vovô disse que o Seu Zeca exagera. Eu nunca exagero. Nunquinha.", {}],
	["Couve e espinafre são as comidas mais horríveis do universo. Parece grama molhada. | Não me dá couve, tá? Nem se for de presente. Principalmente se for de presente.", {"taste": ["kale", "dislike"]}],
	["Amanhã é dia de festa! Eu já sei o que vou vestir, o que vou comer e com quem vou dançar. | Vou dançar com o vovô, com o Juca e com você. Nessa ordem. Ou não.", {"vespera": true}],
	["A professora Rosa ensina a gente a contar com grão de milho. Eu já sei a tabuada do sete! | Sete vezes sete é quarenta e nove. Viu? Eu sou praticamente uma gênia.", {"need": ["present:rosa"]}],
	["O Tonho toca viola no coreto e eu danço sozinha no meio da praça. | Ele disse que vai fazer uma música com o meu nome. Vai chamar \"Lina das Borboletas\". Eu escolhi.", {"need": ["present:tonho"]}],
	# Memória e história
	["O vovô tem uma foto da sua avó com uma abóbora GIGANTE. Tipo maior que eu! | Eu acho que ela usava magia. Ou muito adubo. O vovô diz que era carinho.", {}],
	["Eu desenhei a sua fazenda do jeito que o vovô conta que era antes. Tinha vaca, galinha e um moinho! | Você pode fazer ficar assim de novo? Eu ajudo a desenhar o plano.", {"h": 3}],
	["O vovô disse que antigamente o vale era cheio de criança. Tinha escola e tudo. | Agora é só eu e o Juca. Às vezes é meio silencioso demais.", {}],
	["Sabe o chafariz? O vovô disse que, quando secou, o vale ficou mudo. Ele chama de \"o ano em que o vale calou\". | Eu não gosto desse nome. Parece história de dar medo.", {}],
	["Eu ouvi uma risada perto do chafariz e não tinha ninguém lá. O vovô disse que era eco. | Eco de quem? Ele só sorriu e não respondeu. Adulto é muito misterioso.", {"need": ["eco:chafariz"]}],
	["Eu achei um desenho velho no sótão do vovô. Era uma fazenda com uma moça de chapéu de palha. | Embaixo estava escrito \"Aurora, 1979\". Era a sua avó! Ela era bonita igual você.", {"h": 5}],
	# Carta para a cidade (21/12)
	["O Seu Elias disse que entregou a carta na mão da mamãe. Na mão! | Ela chorou um pouquinho, ele contou. Chorar de feliz conta?", {"need": ["flag:lina_carta"]}],
	["O papai e a mamãe vêm na Festa da Colheita. O vovô já está limpando a casa desde agora. | Ele diz que é poeira. Eu acho que é saudade.", {"need": ["flag:lina_carta"]}],
]

const FAREWELLS := [
	"Tchau! Eu tenho que ir porque a borboleta azul voltou e ela não espera ninguém!",
	"Já falei demais hoje. O vovô diz que a minha boca não tem freio. Tchau!",
	"Volta amanhã que eu vou ter mais coisa pra contar. Tipo umas cem coisas.",
	"Tenho que ir! O Juca está me esperando pra uma missão secreta. Não posso contar qual!",
	"Tchau, tchau! Cuida bem das flores, tá?",
]
