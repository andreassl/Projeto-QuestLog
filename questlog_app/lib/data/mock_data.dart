import 'package:flutter/material.dart';

import '../models/activity.dart';
import '../models/game.dart';

const List<Game> allGames = [
  Game(
    'Hades II',
    Color(0xFF166534),
    trending: true,
    genre: 'Indie',
    studio: 'Supergiant Games',
    releaseYear: 2025,
    rating: 4.8,
    steamAppId: 1145350,
    synopsis:
        'Lute além do Submundo usando magia sombria para enfrentar o Titã do Tempo nesta sequência direta do premiado roguelike de ação.',
    platforms: ['PC', 'Nintendo Switch'],
  ),
  Game(
    'Clair Obscur: Expedition 33',
    Color(0xFF3730A3),
    trending: true,
    genre: 'RPG',
    studio: 'Sandfall Interactive',
    releaseYear: 2025,
    rating: 4.8,
    steamAppId: 1903340,
    synopsis:
        'Lidere a Expedição 33 em uma jornada desesperada para destruir a Artífice antes que ela pinte a morte mais uma vez, misturando turnos e reações em tempo real.',
    platforms: ['PC', 'PlayStation 5', 'Xbox Series'],
  ),
  Game(
    'Elden Ring',
    Color(0xFF8C5E1A),
    trending: true,
    genre: 'RPG',
    studio: 'FromSoftware',
    releaseYear: 2022,
    rating: 4.9,
    steamAppId: 1245620,
    synopsis:
        'Explore as Terras Intermédias em um mundo aberto vasto e implacável para restaurar o Anel Prístino e se tornar um Lorde Prístino.',
    platforms: ['PC', 'PlayStation', 'Xbox'],
  ),
  Game(
    'Blue Prince',
    Color(0xFF0369A1),
    trending: true,
    genre: 'Estratégia',
    studio: 'Dogubomb',
    releaseYear: 2025,
    rating: 4.6,
    steamAppId: 1569580,
    synopsis:
        'Desvende os segredos de uma mansão cujos cômodos mudam de lugar a cada dia enquanto você tenta alcançar o misterioso Quarto 46.',
    platforms: ['PC', 'PlayStation 5', 'Xbox Series'],
  ),
  Game(
    'Hollow Knight',
    Color(0xFF1E3A8A),
    trending: true,
    genre: 'Indie',
    studio: 'Team Cherry',
    releaseYear: 2017,
    rating: 4.9,
    steamAppId: 367520,
    synopsis:
        'Desça às profundezas do reino arruinado de Hallownest em um metroidvania desenhado à mão repleto de chefes desafiadores e segredos.',
    platforms: ['PC', 'Nintendo Switch', 'PlayStation', 'Xbox'],
  ),
  Game(
    'Persona 5 Royal',
    Color(0xFFB91C1C),
    trending: true,
    genre: 'RPG',
    studio: 'Atlus',
    releaseYear: 2020,
    rating: 4.9,
    steamAppId: 1687950,
    synopsis:
        'Equilibre a rotina escolar em Tóquio durante o dia e invada os Palácios da mente de adultos corruptos à noite como líder dos Phantom Thieves.',
    platforms: ['PC', 'Nintendo Switch', 'PlayStation', 'Xbox'],
  ),
  Game(
    'Red Dead Redemption 2',
    Color(0xFF9A3412),
    genre: 'Aventura',
    studio: 'Rockstar Games',
    releaseYear: 2018,
    rating: 4.9,
    steamAppId: 1174180,
    synopsis:
        'Acompanhe Arthur Morgan e a gangue Van der Linde tentando sobreviver ao fim da era dos fora da lei no coração dos Estados Unidos.',
    platforms: ['PC', 'PlayStation', 'Xbox'],
  ),
  Game(
    'Baldur\'s Gate 3',
    Color(0xFF7C2D12),
    genre: 'RPG',
    studio: 'Larian Studios',
    releaseYear: 2023,
    rating: 4.9,
    steamAppId: 1086940,
    synopsis:
        'Reúna seu grupo nos Reinos Esquecidos em um RPG com liberdade quase infinita de escolhas, combate tático por turnos e narrativa ramificada.',
    platforms: ['PC', 'PlayStation 5', 'Xbox Series'],
  ),
  Game(
    'Celeste',
    Color(0xFF6D28D9),
    genre: 'Indie',
    studio: 'Maddy Makes Games',
    releaseYear: 2018,
    rating: 4.8,
    steamAppId: 504230,
    synopsis:
        'Ajude Madeline a escalar a Montanha Celeste superando centenas de telas de plataforma precisas e enfrentando seus próprios desafios internos.',
    platforms: ['PC', 'Nintendo Switch', 'PlayStation', 'Xbox'],
  ),
  Game(
    'Stardew Valley',
    Color(0xFF047857),
    genre: 'Indie',
    studio: 'ConcernedApe',
    releaseYear: 2016,
    rating: 4.8,
    steamAppId: 413150,
    synopsis:
        'Herde a antiga fazenda do seu avô no Vale do Orvalho, cultive a terra, explore cavernas e construa laços com os moradores da vila.',
    platforms: ['PC', 'Mobile', 'Nintendo Switch', 'PlayStation', 'Xbox'],
  ),
  Game(
    'Balatro',
    Color(0xFF991B1B),
    genre: 'Estratégia',
    studio: 'LocalThunk',
    releaseYear: 2024,
    rating: 4.8,
    steamAppId: 2379780,
    synopsis:
        'Combine mãos de pôquer com curingas absurdos e multiplicadores explosivos neste roguelike de construção de baralho impossível de largar.',
    platforms: ['PC', 'Mobile', 'Nintendo Switch', 'PlayStation', 'Xbox'],
  ),
  Game(
    'God of War Ragnarök',
    Color(0xFF1D4ED8),
    genre: 'Aventura',
    studio: 'Santa Monica Studio',
    releaseYear: 2022,
    rating: 4.8,
    steamAppId: 2322010,
    synopsis:
        'Kratos e Atreus percorrem os Nove Reinos em busca de respostas enquanto as forças de Asgard se preparam para a batalha profetizada do fim do mundo.',
    platforms: ['PC', 'PlayStation'],
  ),
  Game(
    'Cyberpunk 2077',
    Color(0xFFB45309),
    genre: 'RPG',
    studio: 'CD Projekt Red',
    releaseYear: 2020,
    rating: 4.6,
    steamAppId: 1091500,
    synopsis:
        'Assuma o papel de V em Night City, uma megalópole obcecada por poder, glamour e modificações corporais.',
    platforms: ['PC', 'PlayStation 5', 'Xbox Series'],
  ),
  Game(
    'Sekiro: Shadows Die Twice',
    Color(0xFF334155),
    genre: 'Ação',
    studio: 'FromSoftware',
    releaseYear: 2019,
    rating: 4.8,
    steamAppId: 814380,
    synopsis:
        'Domine a lâmina e o ritmo preciso de deflexões no Japão feudal do período Sengoku para resgatar seu jovem lorde.',
    platforms: ['PC', 'PlayStation', 'Xbox'],
  ),
  Game(
    'Civilization VI',
    Color(0xFF0F766E),
    genre: 'Estratégia',
    studio: 'Firaxis Games',
    releaseYear: 2016,
    rating: 4.5,
    steamAppId: 289070,
    synopsis:
        'Construa um império capaz de resistir ao teste do tempo, da Idade da Pedra à Era da Informação, por meio de diplomacia, ciência ou guerra.',
    platforms: ['PC', 'Nintendo Switch', 'PlayStation', 'Xbox', 'Mobile'],
  ),
  Game(
    'Slay the Spire',
    Color(0xFF4338CA),
    genre: 'Estratégia',
    studio: 'Mega Crit',
    releaseYear: 2019,
    rating: 4.8,
    steamAppId: 646570,
    synopsis:
        'Monte um baralho único a cada subida, descubra relíquias bizarras e enfrente criaturas cada vez mais difíceis até o topo da Torre.',
    platforms: ['PC', 'Mobile', 'Nintendo Switch', 'PlayStation', 'Xbox'],
  ),
  Game(
    'Rocket League',
    Color(0xFF0284C7),
    genre: 'Ação',
    studio: 'Psyonix',
    releaseYear: 2015,
    rating: 4.4,
    steamAppId: 252950,
    synopsis:
        'Futebol em alta velocidade com carros movidos a foguete, física maluca e partidas competitivas cheias de jogadas aéreas.',
    platforms: ['PC', 'Nintendo Switch', 'PlayStation', 'Xbox'],
  ),
  Game(
    'Persona 3 Reload',
    Color(0xFF1E40AF),
    genre: 'RPG',
    studio: 'Atlus',
    releaseYear: 2024,
    rating: 4.8,
    steamAppId: 2161700,
    synopsis:
        'Descubra a Hora Sombria escondida entre um dia e outro e desperte seu Persona ao lado da SEES para desvendar os mistérios da torre Tártaro.',
    platforms: ['PC', 'PlayStation', 'Xbox'],
  ),
  Game(
    'Pizza Tower',
    Color(0xFFC2410C),
    genre: 'Indie',
    studio: 'Tour De Pizza',
    releaseYear: 2023,
    rating: 4.7,
    steamAppId: 2231450,
    synopsis:
        'Corra em velocidade absurda como Peppino Spaghetti para destruir a Torre de Pizza e salvar seu restaurante em um jogo de plataforma frenético.',
    platforms: ['PC', 'Nintendo Switch'],
  ),
  Game(
    'The Witcher 3: Wild Hunt',
    Color(0xFF475569),
    genre: 'RPG',
    studio: 'CD Projekt Red',
    releaseYear: 2015,
    rating: 4.9,
    steamAppId: 292030,
    synopsis:
        'Como o bruxo Geralt de Rívia, cace monstros por contratos e atravesse um continente devastado pela guerra em busca da Criança da Profecia.',
    platforms: ['PC', 'Nintendo Switch', 'PlayStation', 'Xbox'],
  ),
];

final List<Game> trendingGames =
    allGames.where((game) => game.trending).toList();

const List<Activity> activities = [
  Activity(
    'Alice avaliou Hades II com 5 estrelas',
    'Há 2h',
    Color(0xFF38BDF8),
  ),
  Activity(
    'Guilherme zerou Clair Obscur: Expedition 33',
    'Ontem',
    Color(0xFFFF7A2F),
  ),
  Activity(
    'André adicionou Blue Prince ao backlog',
    'Há 2 dias',
    Color(0xFF8B5CF6),
  ),
];