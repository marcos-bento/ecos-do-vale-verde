## Falas da Professora Rosa (Pacote Falas, chega no Ano 2). Didática, animada; escola, crianças e o quadro.
## Formato e condições: ver scripts/story/falas.gd.
extends RefCounted

const LINES := [
	# Estação e clima
	["Primavera é a minha estação preferida pra dar aula. Eu levo as crianças pra contar pétalas na praça. | A Lina conta mais rápido que eu. O Juca conta e come. Cada um aprende do seu jeito.", {"s": "spring"}],
	["Com chuva, a aula fica dentro da sala e as crianças ficam olhando pela janela o tempo todo. | Hoje eu desisti e dei aula sobre a chuva. De onde vem, pra onde vai. Prestaram atenção!", {"s": "spring", "w": "chuva"}],
	["Meu aniversário é na primavera, perto do fim. As crianças já estão cochichando sobre isso. | Eu finjo que não percebo. É a melhor parte de ser professora.", {"s": "spring", "h": 2}],
	["No verão eu dou aula no pátio, debaixo da mangueira da praça. As crianças rendem mais. | E eu também. Sala fechada no verão é castigo pra todo mundo.", {"s": "summer", "w": "sol"}],
	["Temporal de verão e a escola ficou sem luz. A gente contou histórias à luz de vela. | O Juca contou uma de um peixe falante. Eu acho que ele ouviu do Seu Zeca.", {"s": "summer", "w": "chuva"}],
	["No outono eu ensino as crianças sobre colheita. Levo milho, abóbora e batata pra sala. | Ano que vem quero levar as crianças pra ver uma colheita de verdade. Na sua fazenda, se puder.", {"s": "autumn"}],
	["Chuva de outono é perfeita pra leitura. Hoje a turma leu um livro inteiro em voz alta. | Cada um leu uma página. A Lina leu três, porque ninguém conseguiu fazer ela parar.", {"s": "autumn", "w": "chuva"}],
	["No inverno a escola fica gelada. A Joana forjou um fogareiro pra sala. Agora é o lugar mais quente da vila. | Depois da forja dela, claro. Nada ganha da forja.", {"s": "winter"}],
	["Neve! As crianças não conseguiam pensar em outra coisa. Então a aula foi sobre neve. | Fizemos floco de papel, medimos a altura na praça e depois guerra de bola. Educação completa.", {"s": "winter", "w": "neve"}],
	["Amanhã é festa e a escola vai apresentar uma música. A gente ensaia há duas semanas. | O Juca esquece a letra todo ensaio. Mas canta tão alto que ninguém percebe.", {"vespera": true}],
	# Hora e lugar
	["Bom dia! Toda manhã eu leio os recados do quadro de avisos. É o jornal do vale. | Hoje tinha um pedido da Dona Cida e um desenho da Lina. O desenho era melhor.", {"t": "manha", "m": "village"}],
	["De tarde, depois da aula, eu venho pra praça corrigir caderno no banco do coreto. | O Seu Tião senta do lado e comenta cada erro de ortografia. Ele é mais rígido que eu.", {"t": "tarde", "m": "village"}],
	["Já é noite e eu ainda tenho trinta cadernos pra corrigir. Seis alunos, cinco matérias. | Tá, são só seis cadernos. Mas a letra do Juca vale por vinte.", {"t": "noite"}],
	["Que fazenda linda! Eu adoraria trazer a turma pra uma aula aqui. Ciências ao vivo. | Prometo que as crianças não vão pisar na lavoura. Quer dizer, vou tentar.", {"m": "farm"}],
	["Vim comprar caderno no Empório. A Dona Cida cobra preço de custo pra escola. | Ela diz que é investimento. Eu digo que é bondade. A gente nunca concorda.", {"m": "shop"}],
	["Fui até o riacho com a turma estudar os bichos da água. O Seu Zeca deu uma aula melhor que a minha. | Ele sabe o nome de cada peixe, a idade e a história da família dele.", {"m": "road"}],
	# Amizade
	["Muito prazer! Sou a Rosa, a professora da escolinha. As crianças só falam da sua fazenda. | Eu precisava conhecer a pessoa por trás de tantas histórias.", {"hx": 2}],
	["Girassol é a minha flor preferida. Ele segue o sol o dia inteiro, sem desistir. | Eu tento ser assim com os alunos. Seguir a luz deles, mesmo quando está nublado.", {"hx": 2, "taste": ["sunflower", "love"]}],
	["Pedra de presente, não, por favor. Eu tenho uma coleção de pedras que as crianças me deram. | É uma coleção enorme. Muito enorme. Não precisa aumentar.", {"hx": 2, "taste": ["stone", "dislike"]}],
	["Na cidade eu tinha uma sala com quarenta alunos. Não sabia o nome de todos até junho. | Aqui eu tenho seis e sei até o nome do cachorro de cada um. Isso é ensinar de verdade.", {"h": 3, "hx": 5}],
	["Doce de goiaba é a minha fraqueza. A minha avó fazia em tacho de cobre, mexendo o dia todo. | Quando alguém me dá um, eu fico criança de novo.", {"h": 3, "hx": 5, "taste": ["doce_de_goiaba", "love"]}],
	["Você sabe que é o assunto preferido da turma? Na redação \"Quem eu admiro\", três falaram de você. | Os outros três falaram do Seu Zeca. É uma disputa acirrada.", {"h": 3, "hx": 5}],
	["Eu queria que a escola tivesse uma horta. Pras crianças aprenderem de onde vem a comida. | Você me ajudaria? Eu sei ensinar, mas não sei plantar nem nabo.", {"h": 6, "hx": 8}],
	["Às vezes eu me pergunto se fiz certo em deixar a cidade. Aí a Lina lê um livro inteiro sozinha. | E eu tenho certeza. Fiz certo.", {"h": 6, "hx": 8}],
	["Você é uma das razões pela qual a escola reabriu. Mais famílias, mais crianças, mais futuro. | Eu nunca te agradeci direito. Obrigada, {player}. De coração.", {"h": 9}],
	["Vou ficar no vale. Não é contrato, não é cargo. Decidi. | Quando eu cheguei, achava que era temporário. Agora as crianças são minhas também.", {"h": 9}],
	# O que o jogador fez
	["Com os postes acesos eu posso dar aula de astronomia na praça. As crianças aprenderam o Cruzeiro do Sul. | O Juca jura que viu uma estrela cadente. Era um vagalume. Não contei pra ele.", {"need": ["restored:luz"]}],
	["O coreto pronto virou sala de aula ao ar livre! Às sextas a gente faz leitura lá. | O Tonho às vezes toca baixinho no fundo. Parece trilha sonora de filme.", {"need": ["restored:coreto"]}],
	["Levei a turma pra ver os seus bichos. A Lina chorou de emoção quando a vaca lambeu a mão dela. | O Juca quis subir no lombo. Eu não deixei. Ele ficou emburrado a tarde inteira.", {"need": ["animais"]}],
	["Você casou! As crianças fizeram um cartaz enorme pra vocês. Tem coração, flor e uma vaca. | Por algum motivo sempre tem uma vaca. Acho que é influência do Juca.", {"need": ["married"]}],
	["O seu ajudante de pedra virou tema de redação. \"Se eu tivesse um golem.\" | O Juca escreveu que mandaria ele fazer o dever de casa. Tirou nota baixa, mas pela honestidade ganhou ponto.", {"need": ["golem"]}],
	# Fofoca da vila
	["A Lina sabe a tabuada do sete melhor que eu. Ela canta enquanto conta. | Agora a turma toda canta a tabuada. A escola parece um coral desafinado.", {}],
	["O Juca entrega o dever de casa sempre molhado. Ele faz no riacho, com o pé na água. | Eu já desisti de brigar. Pelo menos ele faz.", {}],
	["O Seu Tião vem toda manhã ler o quadro de avisos comigo. Ele comenta cada recado. | Na verdade, ele só quer companhia. E eu também. Nos damos muito bem.", {}],
	["A Helena me ensinou a fazer chá de cidreira pra acalmar. Eu tomo antes da aula do Juca. | Funciona. Um pouco. Bem pouco. Mas ajuda.", {}],
	["O Tonho prometeu ensinar música pra turma. Às quartas, depois do recreio. | Seis crianças e seis violas. Eu já comprei protetor de ouvido.", {"need": ["present:tonho"]}],
	# Memória e história
	["O Seu Tião me contou que esta escola já teve oitenta alunos, no tempo da sua avó. | Quando eu cheguei, ela estava fechada havia vinte anos. Tinha passarinho morando na sala.", {}],
	["Achei no armário da escola um caderno de chamada antigo. Tinha o nome da Joana pequenininha, com letra torta. | E, na última página, a assinatura de uma tal de Aurora, como professora substituta.", {"h": 3}],
	["A sua avó deu aula aqui por um ano, sabia? Substituindo a professora que ficou doente. | O Seu Tião diz que ela ensinava as crianças a plantar feijão no algodão. Eu faço isso até hoje.", {"h": 4}],
	["As crianças desenharam o vale do jeito que imaginam que era antes. Tinha moinho, banda e feira. | E tinha uma fazenda grande lá no alto. Parecia muito com a sua.", {}],
]

const FAREWELLS := [
	"Preciso ir, tenho cadernos me esperando. Até amanhã!",
	"Foi bom conversar, mas a sineta não toca sozinha.",
	"Vou indo, {player}. Lição de casa pra você: descansar.",
	"Até mais! E se vir o Juca, lembra ele do dever.",
]
