-- =============================================================================
-- Georreferenciamento das temporadas/eventos para mapa e rota no app
-- Coordenadas aproximadas de pracas, cais, centro e bairros de Barreiras.
-- =============================================================================

update cultura.events set latitude = -12.1446, longitude = -44.9968,
  location = coalesce(location, 'Barreiras'), neighborhood = coalesce(neighborhood, 'Centro')
where id in (
  '17000000-0000-4000-8000-000000000001',
  '17000000-0000-4000-8000-000000000002',
  '17000000-0000-4000-8000-000000000005',
  '17000000-0000-4000-8000-000000000007',
  '17000000-0000-4000-8000-000000000008',
  '17000000-0000-4000-8000-000000000009',
  '17000000-0000-4000-8000-000000000011',
  '17000000-0000-4000-8000-000000000013',
  '17000000-0000-4000-8000-000000000014',
  '17000000-0000-4000-8000-000000000017',
  '17000000-0000-4000-8000-000000000018'
);

update cultura.events set latitude = -12.1628672, longitude = -44.9922725,
  location = 'Anfiteatro da Praca da Juventude Esmail Figueiredo',
  neighborhood = 'Morada da Lua'
where id in (
  '17000000-0000-4000-8000-000000000003',
  '17000000-0000-4000-8000-000000000004'
);

update cultura.events set latitude = -12.1463257, longitude = -44.9997382,
  location = 'Cais do Rio Grande', neighborhood = 'Centro'
where id in (
  '17000000-0000-4000-8000-000000000006',
  '17000000-0000-4000-8000-000000000012',
  '17000000-0000-4000-8000-000000000016',
  '17000000-0000-4000-8000-000000000019'
);

update cultura.events set latitude = -12.1478658, longitude = -44.9975388,
  location = 'Praca Castro Alves', neighborhood = 'Centro'
where id = '17000000-0000-4000-8000-000000000010';

update cultura.events set latitude = -12.1412281, longitude = -44.9994150,
  location = 'Parque de Exposicoes', neighborhood = 'Barreirinhas'
where id = '17000000-0000-4000-8000-000000000015';

update cultura.events set latitude = -12.1499097, longitude = -45.0008202,
  location = 'Rua Barao de Cotegipe, Centro', neighborhood = 'Centro'
where id = '17000000-0000-4000-8000-000000000020';
