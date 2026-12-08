-- =============================================================================
-- Ajuste de acentuação do conteúdo cultural exibido no aplicativo.
-- =============================================================================

update cultura.categories set
  name = 'Música e Manifestações Culturais',
  description = 'Música, Carnaval, Lavagem do Kimarrei, São João e manifestações culturais do oeste baiano.'
where id = '00000000-0000-4000-8000-000000000107';

update cultura.categories set
  name = 'Memória e Patrimônio',
  description = 'Cais do Rio Grande, Catedral de São João Batista, casarões, memória e patrimônio de Barreiras.'
where id = '00000000-0000-4000-8000-000000000109';

update cultura.categories set description = 'Literatura, leitura, feiras e festivais literários de Barreiras, como a FLIB, a FLIBARG e o Festival Literário Ancestralidade.'
where id = '00000000-0000-4000-8000-000000000101';
update cultura.categories set description = 'Rodas, grupos e projetos de capoeira e cultura popular, como o Grupo Esquiva, o Grupo Iuna, o Pé na Ginga e a Casa de Pai Ogum.'
where id = '00000000-0000-4000-8000-000000000102';
update cultura.categories set description = 'Hip-hop, graffiti, rap e coletivos como Faraó Oeste e as Batalhas do Oeste-BA.'
where id = '00000000-0000-4000-8000-000000000103';
update cultura.categories set description = 'Batalhas de rima, poesia falada e slams que ocupam praças e espaços culturais de Barreiras.'
where id = '00000000-0000-4000-8000-000000000104';
update cultura.categories set description = 'Skate de rua, pista municipal e o I Desafio de Skate e Patins de Barreiras.'
where id = '00000000-0000-4000-8000-000000000105';
update cultura.categories set description = 'Patinação, encontros de rua e a pista de patinação e skate do Parque Multiuso.'
where id = '00000000-0000-4000-8000-000000000106';
update cultura.categories set description = 'Artes visuais, artesanato, cerâmica e saberes manuais do cerrado e da Bahia.'
where id = '00000000-0000-4000-8000-000000000108';

update cultura.entities set
  description = 'Associação cultural de capoeira em Barreiras, com atuação desde 1985 no ensino da capoeira para crianças, adolescentes e adultos.',
  history = 'O Grupo de Capoeira Esquiva mantém aulas e atividades culturais em Barreiras, contribuindo para a formação de gerações de capoeiristas.'
where id = '11000000-0000-4000-8000-000000000001';
update cultura.entities set
  description = 'Grupo de capoeira de Barreiras que já recebeu homenagem da Câmara Municipal por sua contribuição à cultura barreirense.',
  history = 'O grupo foi homenageado pela Câmara Municipal de Barreiras e segue atuando na preservação da capoeira.'
where id = '11000000-0000-4000-8000-000000000002';
update cultura.entities set
  description = 'Bloco responsável pela Lavagem do Kimarrei, festa que abre o calendário cultural de Barreiras no Cais do Rio Grande desde 1997.',
  history = 'A Lavagem do Kimarrei acontece todos os anos no dia 1 de janeiro, no entorno do Cais do Rio Grande, e antecede o carnaval da cidade.'
where id = '11000000-0000-4000-8000-000000000003';
update cultura.entities set
  description = 'Coletivo de batalhas de rima e hip-hop que organiza encontros em Barreiras e no oeste baiano.',
  history = 'As Batalhas do Oeste-BA divulgam a cena do hip-hop regional e convidam a juventude para encontros de rima em espaços públicos.'
where id = '11000000-0000-4000-8000-000000000004';
update cultura.entities set
  name = 'Faraó Oeste',
  description = 'Coletivo de hip-hop do oeste baiano com batalhas, eventos e produção audiovisual.',
  history = 'O coletivo movimenta a cena de rap e hip-hop em Barreiras e divulga artistas da região.'
where id = '11000000-0000-4000-8000-000000000005';
update cultura.entities set
  description = 'Casa de matriz africana no bairro Santa Luzia, em Barreiras, mantida por Mãe Gildete de Ogum e sede do projeto A Cor da Cultura: Ogunhê.',
  history = 'A casa promove oficinas e uma grande roda de capoeira na Praça Castro Alves como culminância de suas ações culturais.'
where id = '11000000-0000-4000-8000-000000000006';
update cultura.entities set
  description = 'Batalha de rima que ocupa espaços públicos de Barreiras e fortalece a cultura hip-hop local.',
  history = 'O coletivo mantém encontros de rima e incentiva a participação de duplas e artistas da cidade.'
where id = '11000000-0000-4000-8000-000000000007';

update cultura.artists set
  biography = 'Cantor e compositor barreirense, um dos nomes mais conhecidos da música baiana.'
where id = '12000000-0000-4000-8000-000000000001';
update cultura.artists set
  name = 'Márcia Rasia',
  artistic_name = 'Márcia Rasia',
  biography = 'Escritora e professora, organizadora da Feira Literária Intercultural da Bacia do Rio Grande (FLIBARG).'
where id = '12000000-0000-4000-8000-000000000002';
update cultura.artists set
  biography = 'Skatista barreirense com participação no I Desafio de Skate e Patins de Barreiras.'
where id = '12000000-0000-4000-8000-000000000003';
update cultura.artists set
  name = 'Gildete de Ogum',
  artistic_name = 'Mãe Gildete de Ogum',
  biography = 'Mãe de santo e liderança cultural da Casa de Pai Ogum, no bairro Santa Luzia; idealizadora do projeto A Cor da Cultura: Ogunhê.'
where id = '12000000-0000-4000-8000-000000000004';

update cultura.projects set
  title = 'FLIB - Festa Literária Internacional de Barreiras',
  description = 'Festa Literária Internacional de Barreiras, que reúne escritores, editoras, leitores e atividades culturais na programação de aniversário da cidade.',
  objectives = 'Fortalecer a literatura local e nacional, aproximar autores e leitores e consolidar Barreiras no circuito literário.'
where id = '13000000-0000-4000-8000-000000000001';
update cultura.projects set
  title = 'FLIBARG - Feira Literária Intercultural da Bacia do Rio Grande',
  description = 'Feira Literária Intercultural da Bacia do Rio Grande, no Parque Natural Engenheiro Geraldo Rocha, com literatura, música, teatro, cinema e saberes locais.',
  objectives = 'Celebrar a diversidade cultural do Oeste da Bahia e integrar literatura, artes e comunidade.'
where id = '13000000-0000-4000-8000-000000000002';
update cultura.projects set
  title = 'Festival Literário Ancestralidade, Fazeres e Expressões Afro-Brasileiras',
  description = 'Festival literário na Praça Castro Alves com rodas de conversa, exposições, oficinas, apresentações culturais, feiras de livros e gastronomia afro-brasileira.',
  objectives = 'Celebrar a literatura, a oralidade e as manifestações culturais afro-brasileiras.'
where id = '13000000-0000-4000-8000-000000000003';
update cultura.projects set
  title = 'Projeto A Cor da Cultura: Ogunhê',
  description = 'Projeto cultural da Casa de Pai Ogum que promove oficinas e uma grande roda de capoeira na Praça Castro Alves.',
  objectives = 'Valorizar a cultura de matriz africana e a capoeira em Barreiras.'
where id = '13000000-0000-4000-8000-000000000004';
update cultura.projects set
  title = 'Projeto Pé na Ginga na Praça',
  description = 'Projeto de capoeira na praça que realizou seu primeiro batizado em Barreiras, conectando gerações e promovendo disciplina, respeito e cidadania.',
  objectives = 'Fortalecer a capoeira como prática cultural e comunitária.'
where id = '13000000-0000-4000-8000-000000000005';
update cultura.projects set
  description = 'Evento da Secretaria de Educação, Cultura, Esporte e Lazer, dentro do Programa Brincar e Viver, na pista do Parque Multiuso Dom Ricardo Weberberger.'
where id = '13000000-0000-4000-8000-000000000006';
update cultura.projects set
  description = 'Batalha de rima em espaço público de Barreiras, organizada pelo coletivo Batalha do Beco.',
  objectives = 'Abrir espaço para a rima, a poesia e a juventude da cidade.'
where id = '13000000-0000-4000-8000-000000000007';
update cultura.projects set
  description = 'Festa que abre o ano cultural de Barreiras, realizada desde 1997 no Cais do Rio Grande e organizada pelo Bloco Kimarrei.',
  objectives = 'Celebrar a cultura popular e abrir o calendário do carnaval barreirense.'
where id = '13000000-0000-4000-8000-000000000008';
update cultura.projects set
  title = 'Carnaval de Barreiras',
  description = 'Carnaval cultural e de trios elétricos, considerado o maior do interior da Bahia, com programação no Cais e nas avenidas da cidade.',
  objectives = 'Promover a festa popular e a música baiana.'
where id = '13000000-0000-4000-8000-000000000009';
update cultura.projects set
  title = 'Arraiá do Parque - São João de Barreiras',
  description = 'Festa de São João de Barreiras no parque de exposições, com quadrilhas e apresentações culturais.',
  objectives = 'Manter viva a tradição junina e a cultura popular do oeste baiano.'
where id = '13000000-0000-4000-8000-000000000010';
update cultura.projects set
  description = 'Romaria de quase 300 anos ao Santuário do Senhor dos Aflitos, no povoado do Cantinho, com saída da Catedral São João Batista.',
  objectives = 'Preservar a tradição religiosa e a memória cultural do município.'
where id = '13000000-0000-4000-8000-000000000011';

update cultura.media set title = 'Cais do Rio Grande', description = 'Vista do Cais de Barreiras em 2017, marco da história fluvial e do encontro da cidade com o Rio Grande.' where id = '14000000-0000-4000-8000-000000000001';
update cultura.media set title = 'Catedral São João Batista', description = 'Catedral de Barreiras, referência religiosa e arquitetônica do centro da cidade.' where id = '14000000-0000-4000-8000-000000000002';
update cultura.media set title = 'Centro histórico de Barreiras', description = 'Vista da área central de Barreiras, com destaque para a ocupação urbana e os casarões históricos.' where id = '14000000-0000-4000-8000-000000000003';
update cultura.media set title = 'Barreiras antiga', description = 'Registro histórico da cidade de Barreiras, parte da memória urbana e do patrimônio local.' where id = '14000000-0000-4000-8000-000000000004';
update cultura.media set title = 'Rio Grande e Ponte Ciro Pedrosa', description = 'O Rio Grande e a Ponte Ciro Pedrosa, paisagem que atravessa a história e o cotidiano de Barreiras.' where id = '14000000-0000-4000-8000-000000000005';
update cultura.media set title = 'Pôr do sol em Barreiras', description = 'Paisagem do pôr do sol em Barreiras, no oeste da Bahia.' where id = '14000000-0000-4000-8000-000000000006';
update cultura.media set title = 'Carnaval de Barreiras - Bloco As Raparigas', description = 'Registro do Bloco As Raparigas no Carnaval de Barreiras, uma das manifestações populares da cidade.' where id = '14000000-0000-4000-8000-000000000007';
update cultura.media set title = 'Carnaval de Barreiras - foliões', description = 'Foliões e blocos no Carnaval de Barreiras, festa popular do interior baiano.' where id = '14000000-0000-4000-8000-000000000008';
update cultura.media set description = 'Imagem de referência sobre a roda de capoeira, prática cultural presente em grupos e projetos de Barreiras.' where id = '14000000-0000-4000-8000-000000000009';
update cultura.media set description = 'Imagem de referência sobre batalhas de rima e a cultura hip-hop que movimenta a juventude de Barreiras.' where id = '14000000-0000-4000-8000-000000000010';
update cultura.media set title = 'Poesia falada e slam', description = 'Imagem de referência sobre poesia falada e slams, linguagens presentes nas batalhas de rima e na cena cultural de Barreiras.' where id = '14000000-0000-4000-8000-000000000011';
update cultura.media set title = 'Graffiti e cultura hip-hop', description = 'Imagem de referência sobre graffiti e cultura hip-hop, expressões presentes na cena urbana de Barreiras.' where id = '14000000-0000-4000-8000-000000000012';
update cultura.media set title = 'Skate de rua', description = 'Imagem de referência sobre o skate de rua, esporte e cultura juvenil presente em Barreiras.' where id = '14000000-0000-4000-8000-000000000013';
update cultura.media set title = 'Pista de patinação e skate', description = 'Imagem de referência sobre pista de patinação e skate, equipamento público de lazer e esporte.' where id = '14000000-0000-4000-8000-000000000014';
update cultura.media set title = 'Feira do livro', description = 'Imagem de referência sobre feiras literárias, espaços de encontro entre leitores, autores e editoras.' where id = '14000000-0000-4000-8000-000000000015';
update cultura.media set title = 'Livros e leitura', description = 'Imagem de referência sobre a cultura do livro e o encontro com a leitura.' where id = '14000000-0000-4000-8000-000000000016';
update cultura.media set title = 'Cerâmica e artesanato baiano', description = 'Imagem de referência sobre a cerâmica e o artesanato baiano, saberes manuais e tradição.' where id = '14000000-0000-4000-8000-000000000017';
update cultura.media set title = 'Saulo Fernandes em show', description = 'O cantor e compositor barreirense Saulo Fernandes em apresentação pública.' where id = '14000000-0000-4000-8000-000000000018';

update cultura.cultural_spaces set name = 'Praça Castro Alves', description = 'Praça central de Barreiras usada para festivais, rodas, feiras e manifestações culturais.' where id = '15000000-0000-4000-8000-000000000001';
update cultura.cultural_spaces set name = 'Cais do Rio Grande - Praça Landulfo Alves', address = 'Cais do Rio Grande', description = 'Área do cais histórico de Barreiras, palco da Lavagem do Kimarrei e de manifestações culturais.' where id = '15000000-0000-4000-8000-000000000002';
update cultura.cultural_spaces set name = 'Catedral São João Batista', address = 'Rua Anfilófio Lopes, Centro', description = 'Catedral da Diocese de Barreiras e marco religioso e arquitetônico da cidade.' where id = '15000000-0000-4000-8000-000000000003';
update cultura.cultural_spaces set name = 'Praça Duque de Caxias', description = 'Praça no entorno do cais, usada durante a Lavagem do Kimarrei e festas populares.' where id = '15000000-0000-4000-8000-000000000004';
update cultura.cultural_spaces set name = 'Parque Multiuso Dom Ricardo Weberberger', description = 'Espaço público com pista de skate, palco de workshops e desafios de skate e patins.' where id = '15000000-0000-4000-8000-000000000005';
update cultura.cultural_spaces set name = 'Parque Natural Engenheiro Geraldo Rocha', description = 'Parque municipal que recebe a FLIBARG, a Expoagro e outras programações culturais e ambientais.' where id = '15000000-0000-4000-8000-000000000006';
update cultura.cultural_spaces set name = 'Casa de Pai Ogum', description = 'Casa de matriz africana no bairro Santa Luzia, sede do projeto A Cor da Cultura: Ogunhê.' where id = '15000000-0000-4000-8000-000000000007';
update cultura.cultural_spaces set name = 'Rio Grande em Barreiras', description = 'O Rio Grande corta a cidade e é parte central da paisagem, da história e do lazer de Barreiras.' where id = '15000000-0000-4000-8000-000000000008';

update cultura.home_banners set title = 'FLIB - Festa Literária Internacional de Barreiras', subtitle = 'Literatura, encontros e a força da palavra' where id = '16000000-0000-4000-8000-000000000002';
update cultura.home_banners set title = 'Hip-Hop e Batalhas de Rima', subtitle = 'A voz da juventude ocupa a cidade' where id = '16000000-0000-4000-8000-000000000004';
update cultura.home_banners set title = 'Memória e Patrimônio', subtitle = 'Cais, catedral, casarões e história viva' where id = '16000000-0000-4000-8000-000000000007';
update cultura.home_banners set title = 'Música e São João', subtitle = 'O som e a festa do oeste baiano' where id = '16000000-0000-4000-8000-000000000009';
update cultura.home_banners set title = 'Espaços culturais', subtitle = 'Praças, cais, parques e lugares de encontro' where id = '16000000-0000-4000-8000-000000000010';
update cultura.home_banners set subtitle = 'Um acervo feito por muitas mãos' where id = '16000000-0000-4000-8000-000000000001';

update cultura.home_sections set title = 'Música e Dança', subtitle = 'O som e o corpo do oeste baiano' where id = '00000000-0000-4000-8000-000000000308';
update cultura.home_sections set title = 'Memórias de Barreiras', subtitle = 'Patrimônio, arquivo e história viva' where id = '00000000-0000-4000-8000-000000000311';
update cultura.home_sections set title = 'Espaços Culturais', subtitle = 'Praças, parques e lugares de encontro' where id = '00000000-0000-4000-8000-000000000314';
update cultura.home_sections set subtitle = 'Criação, cerâmica e saberes manuais' where id = '00000000-0000-4000-8000-000000000312';
update cultura.home_sections set subtitle = 'Vídeos, entrevistas, fotografias e registros' where id = '00000000-0000-4000-8000-000000000315';
update cultura.home_sections set subtitle = 'Patrimônio, arquivo e história viva' where id = '00000000-0000-4000-8000-000000000311';
