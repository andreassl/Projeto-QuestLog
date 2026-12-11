import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../data/mock_data.dart';
import '../models/custom_list.dart';
import '../models/game.dart';
import '../models/user_profile.dart';
import '../state/questlog_store.dart';
import '../widgets/game_cover.dart';
import 'game_details_screen.dart';

class ProfileScreen extends StatefulWidget {
  final VoidCallback? onLogout;

  const ProfileScreen({super.key, this.onLogout});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const Color _bgDark = Color(0xFF0F1115);
  static const Color _cardDark = Color(0xFF181B22);
  static const Color _borderDark = Color(0xFF262B36);
  static const Color _accentOrange = Color(0xFFFF7A2F);
  static const Color _accentBlue = Color(0xFF38BDF8);
  static const Color _textMuted = Color(0xFF9CA3AF);

  final List<_UserReview> _seedReviews = [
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
      gameTitle: 'Clair Obscur: Expedition 33',
      rating: 4,
      status: 'Jogando',
      platform: 'PC',
      reviewText:
          'Direção de arte incrível e combate por turnos super dinâmico.',
      date: 'Há 1 semana',
    ),
  ];

  int get _finishedCount => _allReviews
      .where((r) => r.status == 'Zerado' || r.status == 'Platinado')
      .length;

  List<_UserReview> get _allReviews => [
    for (final entry in questLogStore.logEntries)
      _UserReview(
        id: entry.id,
        gameTitle: entry.gameTitle,
        rating: entry.rating,
        status: entry.status,
        platform: entry.platform,
        reviewText: entry.reviewText,
        date: _formatReviewDate(entry.date),
      ),
    ..._seedReviews,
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

  void _openEditProfileSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _cardDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _EditProfileSheet(
        initialProfile: questLogStore.userProfile,
        onSave: (updated) async {
          await questLogStore.updateUserProfile(updated);
          if (!mounted) return;
          ScaffoldMessenger.of(context).clearSnackBars();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Perfil atualizado!')),
          );
        },
      ),
    );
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
              onPressed: () async {
                Navigator.of(dialogContext).pop();
                await questLogStore.logout();
                widget.onLogout?.call();
              },
              child: const Text('Sair'),
            ),
          ],
        );
      },
    );
  }

  void _openChangeFavoriteSheet(int slotIndex) {
    final currentFavorite = questLogStore.favorites[slotIndex];

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: _cardDark,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: SizedBox(
            height: MediaQuery.of(sheetContext).size.height * 0.65,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              child: Column(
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
                  Expanded(
                    child: ListView.separated(
                      itemCount: allGames.length,
                      separatorBuilder: (context, index) =>
                          const Divider(color: _borderDark, height: 1),
                      itemBuilder: (context, index) {
                        final game = allGames[index];
                        final isSelected = currentFavorite.title == game.title;
                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 4,
                          ),
                          leading: SizedBox(
                            width: 38,
                            height: 52,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: GameCover(game: game, iconSize: 18),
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
                            '${game.genre} • ${game.releaseYear}',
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
                            questLogStore.setFavorite(slotIndex, game);
                            Navigator.of(sheetContext).pop();
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _openCreateListSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _cardDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _CreateListSheet(
        onCreate: (title, subtitle, iconKey) async {
          await questLogStore.createCustomList(
            title: title,
            subtitle: subtitle,
            iconKey: iconKey,
          );
          if (!mounted) return;
          ScaffoldMessenger.of(context).clearSnackBars();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Lista "$title" criada!')),
          );
        },
      ),
    );
  }

  void _openListDetailsSheet(int listId) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _cardDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: SizedBox(
            height: MediaQuery.of(sheetContext).size.height * 0.78,
            child: ListenableBuilder(
              listenable: questLogStore,
              builder: (context, _) {
                CustomGameList? current;
                for (final item in questLogStore.customLists) {
                  if (item.id == listId) {
                    current = item;
                    break;
                  }
                }
                if (current == null) {
                  return const Center(
                    child: Text(
                      'Lista removida.',
                      style: TextStyle(color: _textMuted),
                    ),
                  );
                }

                final list = current;
                final gamesInList = list.gameTitles
                    .map((t) => questLogStore.findGameByTitle(t))
                    .whereType<Game>()
                    .toList();

                return Column(
                  children: [
                    const SizedBox(height: 10),
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: _borderDark,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: _accentBlue.withAlpha(30),
                              borderRadius: BorderRadius.circular(10),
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
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  list.subtitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: _textMuted,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Excluir lista',
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Colors.redAccent,
                            ),
                            onPressed: () async {
                              await questLogStore.deleteCustomList(listId);
                              if (sheetContext.mounted) {
                                Navigator.of(sheetContext).pop();
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      child: SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: _accentOrange,
                            side: const BorderSide(color: _accentOrange),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: () => _openAddGamesToListSheet(listId),
                          icon: const Icon(Icons.add, size: 18),
                          label: const Text('Adicionar ou remover jogos'),
                        ),
                      ),
                    ),
                    const Divider(color: _borderDark, height: 12),
                    Expanded(
                      child: gamesInList.isEmpty
                          ? const Center(
                              child: Padding(
                                padding: EdgeInsets.symmetric(horizontal: 28),
                                child: Text(
                                  'Nenhum jogo nesta lista ainda.\nToque no botão acima para escolher jogos.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: _textMuted,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.all(16),
                              itemCount: gamesInList.length,
                              separatorBuilder: (context, index) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (context, index) {
                                final game = gamesInList[index];
                                return GestureDetector(
                                  onTap: () {
                                    Navigator.of(sheetContext).pop();
                                    Navigator.of(this.context).push(
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            GameDetailsScreen(game: game),
                                      ),
                                    );
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: _bgDark,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: _borderDark),
                                    ),
                                    child: Row(
                                      children: [
                                        SizedBox(
                                          width: 42,
                                          height: 58,
                                          child: ClipRRect(
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                            child: GameCover(
                                              game: game,
                                              iconSize: 18,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                game.title,
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                              const SizedBox(height: 3),
                                              Text(
                                                '${game.genre} • ${game.releaseYear}',
                                                style: const TextStyle(
                                                  color: _textMuted,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        IconButton(
                                          tooltip: 'Remover da lista',
                                          onPressed: () =>
                                              questLogStore.toggleGameInList(
                                            listId,
                                            game.title,
                                          ),
                                          icon: const Icon(
                                            Icons.remove_circle_outline,
                                            color: _textMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  void _openAddGamesToListSheet(int listId) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _cardDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: SizedBox(
            height: MediaQuery.of(sheetContext).size.height * 0.7,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              child: ListenableBuilder(
                listenable: questLogStore,
                builder: (context, _) {
                  CustomGameList? list;
                  for (final item in questLogStore.customLists) {
                    if (item.id == listId) {
                      list = item;
                      break;
                    }
                  }
                  if (list == null) return const SizedBox.shrink();

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Jogos em "${list.title}"',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          TextButton(
                            onPressed: () => Navigator.of(sheetContext).pop(),
                            child: const Text(
                              'Concluir',
                              style: TextStyle(color: _accentOrange),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: ListView.separated(
                          itemCount: allGames.length,
                          separatorBuilder: (context, index) =>
                              const Divider(color: _borderDark, height: 1),
                          itemBuilder: (context, index) {
                            final game = allGames[index];
                            final selected = list!.gameTitles.contains(
                              game.title,
                            );
                            return CheckboxListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 2,
                              ),
                              activeColor: _accentOrange,
                              checkColor: Colors.white,
                              secondary: SizedBox(
                                width: 34,
                                height: 48,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(5),
                                  child: GameCover(game: game, iconSize: 16),
                                ),
                              ),
                              title: Text(
                                game.title,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              subtitle: Text(
                                '${game.genre} • ${game.releaseYear}',
                                style: const TextStyle(
                                  color: _textMuted,
                                  fontSize: 12,
                                ),
                              ),
                              value: selected,
                              onChanged: (_) => questLogStore.toggleGameInList(
                                listId,
                                game.title,
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  void _removeFromBacklog(Game game) {
    questLogStore.toggleBacklog(game);

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${game.title} removido do backlog'),
        action: SnackBarAction(
          label: 'Desfazer',
          textColor: _accentOrange,
          onPressed: () {
            if (!questLogStore.isInBacklog(game.title)) {
              questLogStore.toggleBacklog(game);
            }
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
        child: ListenableBuilder(
          listenable: questLogStore,
          builder: (context, _) {
            final profile = questLogStore.userProfile;
            final backlogGames = questLogStore.backlog;
            final favorites = questLogStore.favorites;
            final customLists = questLogStore.customLists;

            return DefaultTabController(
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
                            _buildProfileHeader(profile),
                            const SizedBox(height: 18),
                            _buildStatsRow(backlogGames.length),
                            const SizedBox(height: 22),
                            _buildTopFavoritesSection(favorites),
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
                    _buildBacklogTab(backlogGames),
                    _buildListsTab(customLists),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildProfileHeader(UserProfile profile) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: _openEditProfileSheet,
          child: Stack(
            children: [
              Container(
                padding: const EdgeInsets.all(2.5),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [_accentOrange, _accentBlue],
                  ),
                ),
                child: ProfileAvatar(
                  avatarId: profile.avatarId,
                  avatarPath: profile.avatarPath,
                  radius: 32,
                ),
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: _accentOrange,
                    shape: BoxShape.circle,
                    border: Border.all(color: _bgDark, width: 2),
                  ),
                  child: const Icon(
                    Icons.camera_alt,
                    size: 12,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                profile.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                profile.username,
                style: const TextStyle(
                  color: _accentBlue,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                profile.bio,
                style: const TextStyle(
                  color: _textMuted,
                  fontSize: 13,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
        Column(
          children: [
            IconButton(
              onPressed: _openEditProfileSheet,
              tooltip: 'Personalizar perfil',
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.edit_outlined, color: _textMuted),
            ),
            IconButton(
              onPressed: _confirmLogout,
              tooltip: 'Sair da conta',
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.logout, color: Colors.redAccent),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatsRow(int backlogCount) {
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
            value: '$backlogCount',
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

  Widget _buildTopFavoritesSection(List<Game> favorites) {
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
          children: [
            for (int index = 0; index < favorites.length; index++) ...[
              if (index > 0) const SizedBox(width: 8),
              Expanded(
                child: GestureDetector(
                  onTap: () => _openChangeFavoriteSheet(index),
                  child: AspectRatio(
                    aspectRatio: 0.7,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: _borderDark),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(9),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            GameCover(
                              game: favorites[index],
                              showFallbackIcon: false,
                            ),
                            const DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  stops: [0.4, 1.0],
                                  colors: [
                                    Colors.transparent,
                                    Colors.black87,
                                  ],
                                ),
                              ),
                            ),
                            Positioned(
                              top: 6,
                              right: 6,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: Colors.black.withAlpha(140),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Icon(
                                  Icons.edit,
                                  size: 11,
                                  color: Colors.white70,
                                ),
                              ),
                            ),
                            Positioned(
                              left: 6,
                              right: 6,
                              bottom: 6,
                              child: Text(
                                favorites[index].title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  height: 1.15,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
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
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final review = reviews[index];
        final linkedGame = questLogStore.findGameByTitle(review.gameTitle);

        return GestureDetector(
          onTap: linkedGame == null
              ? null
              : () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => GameDetailsScreen(game: linkedGame),
                    ),
                  ),
          child: Container(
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
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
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
                    if (review.id != null) ...[
                      const SizedBox(width: 4),
                      IconButton(
                        tooltip: 'Excluir review',
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onPressed: () {
                          questLogStore.deleteLogEntry(review.id!);
                          ScaffoldMessenger.of(context).clearSnackBars();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Review de ${review.gameTitle} removida',
                              ),
                            ),
                          );
                        },
                        icon: const Icon(
                          Icons.delete_outline,
                          size: 19,
                          color: _textMuted,
                        ),
                      ),
                    ],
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
                if (review.reviewText.trim().isNotEmpty) ...[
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
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBacklogTab(List<Game> backlogGames) {
    if (backlogGames.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 32),
          child: Text(
            'Seu backlog está vazio.\nToque em qualquer jogo e clique em "Backlog" para salvar aqui.',
            textAlign: TextAlign.center,
            style: TextStyle(color: _textMuted, height: 1.4),
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: backlogGames.length,
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final game = backlogGames[index];
        return GestureDetector(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => GameDetailsScreen(game: game),
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _cardDark,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _borderDark),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 44,
                  height: 60,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: GameCover(game: game, iconSize: 20),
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
                        '${game.genre} • ${game.releaseYear}',
                        style: const TextStyle(color: _textMuted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => _removeFromBacklog(game),
                  tooltip: 'Remover do backlog',
                  icon: const Icon(
                    Icons.delete_outline,
                    color: _textMuted,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildListsTab(List<CustomGameList> customLists) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SizedBox(
          width: double.infinity,
          height: 44,
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: _accentOrange,
              backgroundColor: _accentOrange.withAlpha(20),
              side: const BorderSide(color: _accentOrange),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: _openCreateListSheet,
            icon: const Icon(Icons.add, size: 18),
            label: const Text(
              'Criar nova lista',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ),
        const SizedBox(height: 14),
        if (customLists.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 32),
            child: Center(
              child: Text(
                'Nenhuma lista criada ainda.',
                style: TextStyle(color: _textMuted),
              ),
            ),
          )
        else
          for (final list in customLists) ...[
            GestureDetector(
              onTap: () {
                if (list.id != null) _openListDetailsSheet(list.id!);
              },
              child: Container(
                margin: const EdgeInsets.only(bottom: 12),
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
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: _textMuted,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${list.gameTitles.length} jogos',
                      style: const TextStyle(
                        color: _accentOrange,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.chevron_right, color: _textMuted, size: 18),
                  ],
                ),
              ),
            ),
          ],
      ],
    );
  }
}

class _EditProfileSheet extends StatefulWidget {
  const _EditProfileSheet({
    required this.initialProfile,
    required this.onSave,
  });

  final UserProfile initialProfile;
  final Future<void> Function(UserProfile profile) onSave;

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  static const Color _bgDark = Color(0xFF0F1115);
  static const Color _borderDark = Color(0xFF262B36);
  static const Color _accentOrange = Color(0xFFFF7A2F);
  static const Color _accentBlue = Color(0xFF38BDF8);
  static const Color _textMuted = Color(0xFF9CA3AF);

  late final TextEditingController _nameController;
  late final TextEditingController _usernameController;
  late final TextEditingController _bioController;
  late String _selectedAvatarId;
  String? _selectedAvatarPath;
  bool _pickingImage = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialProfile.name);
    _usernameController = TextEditingController(
      text: widget.initialProfile.username,
    );
    _bioController = TextEditingController(text: widget.initialProfile.bio);
    _selectedAvatarId = widget.initialProfile.avatarId;
    _selectedAvatarPath = widget.initialProfile.avatarPath;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _pickFromGallery() async {
    if (_pickingImage) return;
    setState(() => _pickingImage = true);

    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 600,
        imageQuality: 85,
      );
      if (picked == null) return;

      final docsDir = await getApplicationDocumentsDirectory();
      final ext = p.extension(picked.path).isNotEmpty
          ? p.extension(picked.path)
          : '.jpg';
      final savedFile = File(
        p.join(
          docsDir.path,
          'profile_avatar_${DateTime.now().millisecondsSinceEpoch}$ext',
        ),
      );
      await File(picked.path).copy(savedFile.path);

      if (!mounted) return;
      setState(() {
        _selectedAvatarPath = savedFile.path;
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível abrir a galeria agora.'),
        ),
      );
    } finally {
      if (mounted) setState(() => _pickingImage = false);
    }
  }

  Future<void> _submit() async {
    final name = _nameController.text.trim();
    var username = _usernameController.text.trim();
    final bio = _bioController.text.trim();

    if (name.isEmpty) return;
    if (username.isEmpty) {
      username = '@jogador';
    } else if (!username.startsWith('@')) {
      username = '@$username';
    }

    await widget.onSave(
      UserProfile(
        name: name,
        username: username,
        bio: bio.isEmpty ? 'Jogando no QuestLog.' : bio,
        avatarId: _selectedAvatarId,
        avatarPath: _selectedAvatarPath,
      ),
    );
    if (mounted) Navigator.of(context).pop();
  }

  InputDecoration _fieldDecoration(String label, String hint) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: const TextStyle(color: _textMuted),
      hintStyle: const TextStyle(color: _textMuted),
      filled: true,
      fillColor: _bgDark,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _borderDark),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _accentOrange),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          16,
          20,
          MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Personalizar perfil',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, color: _textMuted),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(2.5),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [_accentOrange, _accentBlue],
                      ),
                    ),
                    child: ProfileAvatar(
                      avatarId: _selectedAvatarId,
                      avatarPath: _selectedAvatarPath,
                      radius: 30,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: _accentBlue),
                        backgroundColor: _accentBlue.withAlpha(24),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: _pickingImage ? null : _pickFromGallery,
                      icon: const Icon(
                        Icons.photo_library_outlined,
                        color: _accentBlue,
                        size: 20,
                      ),
                      label: Text(
                        _pickingImage
                            ? 'Abrindo galeria...'
                            : 'Escolher foto da galeria',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Text(
                'Ou escolha um avatar pronto',
                style: TextStyle(
                  color: _textMuted,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 76,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: kAvatarPresets.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final preset = kAvatarPresets[index];
                    final selected = _selectedAvatarPath == null &&
                        preset.id == _selectedAvatarId;
                    return GestureDetector(
                      onTap: () => setState(() {
                        _selectedAvatarId = preset.id;
                        _selectedAvatarPath = null;
                      }),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(2.5),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: selected ? _accentOrange : _borderDark,
                                width: selected ? 2.5 : 1.5,
                              ),
                            ),
                            child: ProfileAvatar(
                              avatarId: preset.id,
                              radius: 22,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            preset.label,
                            style: TextStyle(
                              color: selected ? _accentOrange : _textMuted,
                              fontSize: 11,
                              fontWeight: selected
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _nameController,
                style: const TextStyle(color: Colors.white),
                decoration: _fieldDecoration('Nome', 'Seu nome de exibição'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _usernameController,
                style: const TextStyle(color: Colors.white),
                decoration: _fieldDecoration('Usuário', '@seuusuario'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _bioController,
                maxLines: 3,
                maxLength: 120,
                style: const TextStyle(color: Colors.white),
                decoration: _fieldDecoration(
                  'Bio',
                  'Conte um pouco do que você gosta de jogar...',
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _accentOrange,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: _submit,
                  child: const Text(
                    'Salvar alterações',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CreateListSheet extends StatefulWidget {
  const _CreateListSheet({required this.onCreate});

  final Future<void> Function(String title, String subtitle, String iconKey)
  onCreate;

  @override
  State<_CreateListSheet> createState() => _CreateListSheetState();
}

class _CreateListSheetState extends State<_CreateListSheet> {
  static const Color _bgDark = Color(0xFF0F1115);
  static const Color _borderDark = Color(0xFF262B36);
  static const Color _accentOrange = Color(0xFFFF7A2F);
  static const Color _textMuted = Color(0xFF9CA3AF);

  final _titleController = TextEditingController();
  final _subtitleController = TextEditingController();
  String _selectedIconKey = 'stars';

  @override
  void dispose() {
    _titleController.dispose();
    _subtitleController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) return;
    final subtitle = _subtitleController.text.trim().isEmpty
        ? 'Coleção personalizada no QuestLog'
        : _subtitleController.text.trim();

    await widget.onCreate(title, subtitle, _selectedIconKey);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          16,
          20,
          MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Nova lista',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _titleController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Nome da lista',
                hintText: 'Ex: RPGs favoritos',
                labelStyle: const TextStyle(color: _textMuted),
                hintStyle: const TextStyle(color: _textMuted),
                filled: true,
                fillColor: _bgDark,
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: _borderDark),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: _accentOrange),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _subtitleController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Descrição (opcional)',
                hintText: 'Ex: Jogos que marcaram minha vida',
                labelStyle: const TextStyle(color: _textMuted),
                hintStyle: const TextStyle(color: _textMuted),
                filled: true,
                fillColor: _bgDark,
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: _borderDark),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: _accentOrange),
                ),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Ícone',
              style: TextStyle(color: _textMuted, fontSize: 12),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: kListIconOptions.map((option) {
                final selected = option.key == _selectedIconKey;
                return ChoiceChip(
                  avatar: Icon(
                    option.icon,
                    size: 16,
                    color: selected ? Colors.white : _textMuted,
                  ),
                  label: Text(option.label),
                  selected: selected,
                  showCheckmark: false,
                  onSelected: (_) =>
                      setState(() => _selectedIconKey = option.key),
                  backgroundColor: _bgDark,
                  selectedColor: _accentOrange,
                  side: BorderSide(
                    color: selected ? _accentOrange : _borderDark,
                  ),
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : _textMuted,
                    fontSize: 12,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _accentOrange,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: _submit,
                child: const Text(
                  'Criar lista',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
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

class _UserReview {
  final int? id;
  final String gameTitle;
  final int rating;
  final String status;
  final String platform;
  final String reviewText;
  final String date;

  const _UserReview({
    this.id,
    required this.gameTitle,
    required this.rating,
    required this.status,
    required this.platform,
    required this.reviewText,
    required this.date,
  });
}