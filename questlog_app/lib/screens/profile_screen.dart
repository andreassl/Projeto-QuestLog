import 'package:flutter/material.dart';

// Se você já tiver a LoginScreen criada, descomente a linha abaixo:
// import 'login_screen.dart';

import '../state/questlog_store.dart';

class ProfileScreen extends StatefulWidget {
  final VoidCallback? onLogout;

  const ProfileScreen({super.key, this.onLogout});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // Paleta seguindo o tema escuro do QuestLog
  static const Color _bgDark = Color(0xFF0F1115);
  static const Color _cardDark = Color(0xFF181B22);
  static const Color _borderDark = Color(0xFF262B36);
  static const Color _accentOrange = Color(0xFFFF7A2F);
  static const Color _accentBlue = Color(0xFF38BDF8);
  static const Color _textMuted = Color(0xFF9CA3AF);

  // Catálogo local para trocar o Top 4 Favoritos
  final List<_ProfileGame> _catalog = const [
    _ProfileGame(
      title: 'Elden Ring',
      genre: 'RPG de Ação',
      gradient: [Color(0xFF8C5E1A), Color(0xFF241B10)],
    ),
    _ProfileGame(
      title: 'Hades II',
      genre: 'Roguelike',
      gradient: [Color(0xFF166534), Color(0xFF0F172A)],
    ),
    _ProfileGame(
      title: 'Persona 5 Royal',
      genre: 'JRPG',
      gradient: [Color(0xFFB91C1C), Color(0xFF18181B)],
    ),
    _ProfileGame(
      title: 'Hollow Knight',
      genre: 'Metroidvania',
      gradient: [Color(0xFF1E3A8A), Color(0xFF0F172A)],
    ),
    _ProfileGame(
      title: 'Celeste',
      genre: 'Plataforma',
      gradient: [Color(0xFF6D28D9), Color(0xFF1E1B4B)],
    ),
    _ProfileGame(
      title: 'Red Dead 2',
      genre: 'Aventura',
      gradient: [Color(0xFF9A3412), Color(0xFF1C1917)],
    ),
    _ProfileGame(
      title: 'Clair Obscur',
      genre: 'RPG',
      gradient: [Color(0xFF3730A3), Color(0xFF111827)],
    ),
    _ProfileGame(
      title: 'Stardew Valley',
      genre: 'Simulação',
      gradient: [Color(0xFF047857), Color(0xFF14281D)],
    ),
  ];

  late List<_ProfileGame> _topFavorites;

  final List<_UserReview> _reviews = [
    const _UserReview(
      gameTitle: 'Hades II',
      rating: 5,
      status: 'Zerado',
      platform: 'PC',
      reviewText:
          'Combate ainda mais refinado que o primeiro e trilha sonora absurda.',
      date: 'Hoje',
    ),
    const _UserReview(
      gameTitle: 'Elden Ring',
      rating: 5,
      status: 'Platinado',
      platform: 'PC',
      reviewText:
          'Exploração sem igual. Cada canto do mapa recompensa a curiosidade.',
      date: 'Há 3 dias',
    ),
    const _UserReview(
      gameTitle: 'Clair Obscur',
      rating: 4,
      status: 'Jogando',
      platform: 'PC',
      reviewText:
          'Direção de arte incrível e combate por turnos super dinâmico.',
      date: 'Há 1 semana',
    ),
  ];

  final List<_ProfileGame> _backlog = [
    const _ProfileGame(
      title: 'Blue Prince',
      genre: 'Puzzle • PC',
      gradient: [Color(0xFF0369A1), Color(0xFF0F172A)],
    ),
    const _ProfileGame(
      title: 'Persona 5 Royal',
      genre: 'JRPG • PC',
      gradient: [Color(0xFFB91C1C), Color(0xFF18181B)],
    ),
    const _ProfileGame(
      title: 'Hollow Knight',
      genre: 'Metroidvania • Switch',
      gradient: [Color(0xFF1E3A8A), Color(0xFF0F172A)],
    ),
  ];

  final List<_CustomGameList> _customLists = const [
    _CustomGameList(
      title: 'Melhores Indies',
      subtitle: 'Obras-primas feitas por estúdios pequenos',
      gameCount: 12,
      icon: Icons.auto_awesome,
    ),
    _CustomGameList(
      title: 'Para Platinar em 2026',
      subtitle: 'Meta de 100% nas conquistas',
      gameCount: 5,
      icon: Icons.emoji_events_outlined,
    ),
    _CustomGameList(
      title: 'Co-op com os Amigos',
      subtitle: 'Para jogar em call no fim de semana',
      gameCount: 8,
      icon: Icons.groups_outlined,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _topFavorites = _catalog.take(4).toList();
    questLogStore.addListener(_onQuestLogChanged);
  }

  @override
  void dispose() {
    questLogStore.removeListener(_onQuestLogChanged);
    super.dispose();
  }

  void _onQuestLogChanged() {
    if (mounted) setState(() {});
  }

  int get _finishedCount => _allReviews
      .where((r) => r.status == 'Zerado' || r.status == 'Platinado')
      .length;

  List<_UserReview> get _allReviews => [
    for (final entry in questLogStore.logEntries)
      _UserReview(
        gameTitle: entry.gameTitle,
        rating: entry.rating,
        status: entry.status,
        platform: entry.platform,
        reviewText: entry.reviewText,
        date: _formatReviewDate(entry.date),
      ),
    ..._reviews,
  ];

  double get _averageRating {
    final reviews = _allReviews;
    if (reviews.isEmpty) return 0.0;
    final total = reviews.fold<int>(0, (sum, r) => sum + r.rating);
    return total / reviews.length;
  }

  String _formatReviewDate(DateTime date) {
    final now = DateTime.now();
    if (date.year == now.year &&
        date.month == now.month &&
        date.day == now.day) {
      return 'Hoje';
    }

    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  void _confirmLogout() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: _cardDark,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: _borderDark),
          ),
          title: const Text(
            'Sair da conta',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          content: const Text(
            'Deseja realmente sair da sua conta no QuestLog?',
            style: TextStyle(color: _textMuted),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text(
                'Cancelar',
                style: TextStyle(color: _textMuted),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.of(dialogContext).pop();

                if (widget.onLogout != null) {
                  widget.onLogout!();
                  return;
                }

                // Se você já tiver a LoginScreen, descomente o bloco abaixo
                // e o import lá no topo do arquivo:
                //
                // Navigator.of(context).pushAndRemoveUntil(
                //   MaterialPageRoute(builder: (_) => const LoginScreen()),
                //   (route) => false,
                // );

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Logout acionado! Conecte à LoginScreen no onLogout.',
                    ),
                  ),
                );
              },
              child: const Text('Sair'),
            ),
          ],
        );
      },
    );
  }

  void _openChangeFavoriteSheet(int slotIndex) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: _cardDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Escolher Favorito #${slotIndex + 1}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: _catalog.length,
                    separatorBuilder: (_, __) =>
                        const Divider(color: _borderDark, height: 1),
                    itemBuilder: (_, index) {
                      final game = _catalog[index];
                      final isSelected =
                          _topFavorites[slotIndex].title == game.title;
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Container(
                          width: 36,
                          height: 48,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(6),
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: game.gradient,
                            ),
                          ),
                          child: const Icon(
                            Icons.sports_esports,
                            color: Colors.white70,
                            size: 18,
                          ),
                        ),
                        title: Text(
                          game.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          game.genre,
                          style: const TextStyle(
                            color: _textMuted,
                            fontSize: 12,
                          ),
                        ),
                        trailing: isSelected
                            ? const Icon(
                                Icons.check_circle,
                                color: _accentOrange,
                              )
                            : null,
                        onTap: () {
                          setState(() {
                            _topFavorites[slotIndex] = game;
                          });
                          Navigator.of(sheetContext).pop();
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _removeFromBacklog(int index) {
    final removedGame = _backlog[index];
    setState(() {
      _backlog.removeAt(index);
    });

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${removedGame.title} removido do backlog'),
        action: SnackBarAction(
          label: 'Desfazer',
          textColor: _accentOrange,
          onPressed: () {
            setState(() {
              _backlog.insert(index, removedGame);
            });
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgDark,
      body: SafeArea(
        child: DefaultTabController(
          length: 3,
          child: NestedScrollView(
            headerSliverBuilder: (context, innerBoxIsScrolled) {
              return [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildProfileHeader(),
                        const SizedBox(height: 18),
                        _buildStatsRow(),
                        const SizedBox(height: 22),
                        _buildTopFavoritesSection(),
                      ],
                    ),
                  ),
                ),
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _TabBarDelegate(
                    backgroundColor: _bgDark,
                    tabBar: const TabBar(
                      indicatorColor: _accentOrange,
                      indicatorWeight: 2.5,
                      labelColor: Colors.white,
                      unselectedLabelColor: _textMuted,
                      dividerColor: _borderDark,
                      tabs: [
                        Tab(text: 'Reviews'),
                        Tab(text: 'Backlog'),
                        Tab(text: 'Listas'),
                      ],
                    ),
                  ),
                ),
              ];
            },
            body: TabBarView(
              children: [
                _buildReviewsTab(),
                _buildBacklogTab(),
                _buildListsTab(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Se quiser usar sua foto local, troque o child por:
        // backgroundImage: AssetImage('assets/images/lulu.jpg'),
        Container(
          padding: const EdgeInsets.all(2.5),
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [_accentOrange, _accentBlue],
            ),
          ),
          child: const CircleAvatar(
            radius: 32,
            backgroundColor: _cardDark,
            child: Icon(Icons.person, color: Colors.white, size: 34),
          ),
        ),
        const SizedBox(width: 14),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'André Luiz',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 2),
              Text(
                '@andreassl',
                style: TextStyle(
                  color: _accentBlue,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 6),
              Text(
                'Zerando o backlog aos poucos. Fã de RPGs, indies e desafios de platina.',
                style: TextStyle(
                  color: _textMuted,
                  fontSize: 13,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: _confirmLogout,
          tooltip: 'Sair da conta',
          icon: const Icon(Icons.logout, color: Colors.redAccent),
        ),
      ],
    );
  }

  Widget _buildStatsRow() {
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            label: 'Zerados',
            value: '$_finishedCount',
            icon: Icons.check_circle_outline,
            iconColor: _accentOrange,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatCard(
            label: 'Backlog',
            value: '${_backlog.length}',
            icon: Icons.bookmark_outline,
            iconColor: _accentBlue,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatCard(
            label: 'Média',
            value: _averageRating.toStringAsFixed(1),
            icon: Icons.star_rounded,
            iconColor: _accentOrange,
          ),
        ),
      ],
    );
  }

  Widget _buildTopFavoritesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Top 4 Favoritos',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Toque para editar',
              style: TextStyle(
                color: _textMuted,
                fontSize: 12,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: List.generate(_topFavorites.length, (index) {
            final game = _topFavorites[index];
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  right: index == _topFavorites.length - 1 ? 0 : 8,
                ),
                child: GestureDetector(
                  onTap: () => _openChangeFavoriteSheet(index),
                  child: AspectRatio(
                    aspectRatio: 0.72,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: _borderDark),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: game.gradient,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Align(
                            alignment: Alignment.topRight,
                            child: Container(
                              padding: const EdgeInsets.all(3),
                              decoration: BoxDecoration(
                                color: Colors.black.withAlpha(110),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Icon(
                                Icons.edit,
                                size: 12,
                                color: Colors.white70,
                              ),
                            ),
                          ),
                          Text(
                            game.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              height: 1.15,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildReviewsTab() {
    final reviews = _allReviews;
    if (reviews.isEmpty) {
      return const Center(
        child: Text(
          'Nenhuma review registrada ainda.',
          style: TextStyle(color: _textMuted),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: reviews.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, index) {
        final review = reviews[index];
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: _cardDark,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: _borderDark),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      review.gameTitle,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: _accentOrange.withAlpha(38),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      review.status,
                      style: const TextStyle(
                        color: _accentOrange,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  ...List.generate(5, (starIdx) {
                    return Icon(
                      starIdx < review.rating
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      color: starIdx < review.rating
                          ? _accentOrange
                          : _textMuted,
                      size: 16,
                    );
                  }),
                  const SizedBox(width: 8),
                  Text(
                    '${review.platform} • ${review.date}',
                    style: const TextStyle(color: _textMuted, fontSize: 12),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                review.reviewText,
                style: const TextStyle(
                  color: Color(0xFFD1D5DB),
                  fontSize: 13,
                  height: 1.35,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBacklogTab() {
    if (_backlog.isEmpty) {
      return const Center(
        child: Text(
          'Seu backlog está zerado! 🎉',
          style: TextStyle(color: _textMuted),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _backlog.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, index) {
        final game = _backlog[index];
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: _cardDark,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: _borderDark),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 56,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: game.gradient,
                  ),
                ),
                child: const Icon(
                  Icons.sports_esports,
                  color: Colors.white70,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      game.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      game.genre,
                      style: const TextStyle(color: _textMuted, fontSize: 12),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => _removeFromBacklog(index),
                tooltip: 'Remover do backlog',
                icon: const Icon(
                  Icons.delete_outline,
                  color: _textMuted,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildListsTab() {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _customLists.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, index) {
        final list = _customLists[index];
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: _cardDark,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: _borderDark),
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: _accentBlue.withAlpha(30),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(list.icon, color: _accentBlue),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      list.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      list.subtitle,
                      style: const TextStyle(color: _textMuted, fontSize: 12),
                    ),
                  ],
                ),
              ),
              Text(
                '${list.gameCount} jogos',
                style: const TextStyle(
                  color: _accentOrange,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color iconColor;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF181B22),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF262B36)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: iconColor),
              const SizedBox(width: 4),
              Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF9CA3AF),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _TabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;
  final Color backgroundColor;

  _TabBarDelegate({required this.tabBar, required this.backgroundColor});

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      color: backgroundColor,
      child: tabBar,
    );
  }

  @override
  bool shouldRebuild(covariant _TabBarDelegate oldDelegate) => false;
}

class _ProfileGame {
  final String title;
  final String genre;
  final List<Color> gradient;

  const _ProfileGame({
    required this.title,
    required this.genre,
    required this.gradient,
  });
}

class _UserReview {
  final String gameTitle;
  final int rating;
  final String status;
  final String platform;
  final String reviewText;
  final String date;

  const _UserReview({
    required this.gameTitle,
    required this.rating,
    required this.status,
    required this.platform,
    required this.reviewText,
    required this.date,
  });
}

class _CustomGameList {
  final String title;
  final String subtitle;
  final int gameCount;
  final IconData icon;

  const _CustomGameList({
    required this.title,
    required this.subtitle,
    required this.gameCount,
    required this.icon,
  });
}
