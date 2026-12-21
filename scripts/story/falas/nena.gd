## Falas da Dona Nena (Ano 3, 21/12). Padeira e dona da Pousada da Praça: forno, hóspedes e o vale que
## recebe. Formato e condições: ver scripts/story/falas.gd.
extends RefCounted

const LINES := [
	# Estação e clima
	["Primavera é tempo de pão de queijo com ovo novo. A galinha bota mais, e eu asso mais. | Hóspede de primavera chega com sono e sai com sacola.", {"s": "spring"}],
	["Chuva fina e forno aceso. Não existe cheiro melhor no mundo, meu bem. | Dia de chuva os hóspedes ficam no café da pousada. Eu sirvo até cansar a garrafa.", {"w": "chuva"}],
	["No verão a massa cresce sozinha, de tanto calor. Tenho que acordar mais cedo pra alcançar ela. | Às três e meia. Não conta pra ninguém.", {"s": "summer", "w": "sol"}],
	["Outono é bolo de milho, que o milho do vale está no ponto. | A receita é da minha mãe. Ela dizia: milho bom não pede açúcar, pede paciência.", {"s": "autumn"}],
	["No inverno o forno vira lareira. Os hóspedes descem do quarto e sentam no chão da padaria pra esquentar. | Eu deixo. Chão de padaria é o mais quente da casa.", {"s": "winter"}],
	["Amanhã tem festa! Já separei três fornadas. Se faltar pão na festa, a culpa é da Cida, que pediu bolo também.", {"vespera": true}],
	# Hora e lugar
	["Bom dia! Pão saiu às seis, café está passado. Senta um pouquinho antes da roça, meu bem.", {"t": "manha", "m": "pousada"}],
	["De tarde eu fecho a padaria e venho ver a praça. Trinta anos de balcão e eu ainda gosto de ver gente passar.", {"t": "tarde", "m": "village"}],
	["Lá em cima ficam os quartos. Um pequeno pro mochileiro, dois grandes pras famílias. | Tem gente que vem só pra dormir sem barulho de carro. Aqui o barulho é de galinha.", {"m": "pousada"}],
	# Amizade
	["Você que é o dono da {farm}? Os hóspedes perguntam do morango, do queijo, do mel. Eu aponto pra sua porteira.", {"hx": 3}],
	["Peixe cru eu não encaro. Trabalhei anos do lado da peixaria da rodoviária. | Ovo, leite e farinha: isso sim é presente de padeira.", {"hx": 4, "taste": ["egg_large", "love"]}],
	["Quando a pousada da rodovia fechou, eu jurei que nunca mais abria porta pra ninguém. | Jurei errado. Porta fechada é que dá tristeza.", {"h": 3, "hx": 7}],
	["Sabe o que eu mais gosto? Quando um hóspede volta e pergunta pelo Juca, pela Lina, pelo Seu Tião. | Aí eu sei que ele não veio ver o vale. Veio ver a gente.", {"h": 6}],
	# O que o jogador fez
	["O Seu Elias leva meus pães para a cidade às quartas, na Cooperativa. Diz que vendeu tudo em uma hora. | Eu acho que ele come metade no caminho. Mas vendeu a outra metade, então tudo bem.", {"need": ["flag:cooperativa"]}],
	["A Associação contou que o vale votou pelo riacho. Foi isso que me fez vir, sabia? Lugar que escolhe ficar é lugar que recebe bem.", {"need": ["flag:riacho_salvo"]}],
	["Vi o coreto aceso da estrada, na primeira noite. Achei que era festa. Era só terça-feira. | Foi aí que eu decidi: é aqui.", {"need": ["restored:coreto"]}],
	["Você casou! Quero fazer o bolo do aniversário de casamento. Não aceito não como resposta.", {"need": ["married"]}],
]
