import 'package:flutter/material.dart';

import '../models/activity.dart';
import '../models/game.dart';
import '../models/user_profile.dart';
import '../state/questlog_store.dart';
import '../widgets/game_cover.dart';
import '../widgets/log_entry_modal.dart';

class GameDetailsScreen extends StatelessWidget {
  final Game game;

  const GameDetailsScreen({super.key, required this.game});

  static const Color _bgDark = Color(0xFF0F1115);
  static const Color _cardDark = Color(0xFF181B22);
  static const Color _borderDark = Color(0xFF262B36);
  static const Color _accentOrange = Color(0xFFFF7A2F);
  static const Color _accentBlue = Color(0xFF38BDF8);
  static const Color _textMuted = Color(0xFF9CA3AF);

  void _openLogModal(BuildContext context) {
    showLogEntryModal(context, initialGame: game);
  }

  void _openAddToListSheet(BuildContext context) {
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
            child: ListenableBuilder(
              listenable: questLogStore,
              builder: (context, _) {
                final lists = questLogStore.customLists;
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Salvar "${game.title}" em lista',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (lists.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Text(
                          'Você ainda não tem listas. Crie uma na aba Perfil > Listas.',
                          style: TextStyle(color: _textMuted),
                        ),
                      )
                    else
                      Flexible(
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: lists.length,
                          separatorBuilder: (context, index) =>
                              const Divider(color: _borderDark, height: 1),
                          itemBuilder: (context, index) {
                            final list = lists[index];
                            final contains = list.gameTitles.contains(
                              game.title,
                            );
                            return CheckboxListTile(
                              contentPadding: EdgeInsets.zero,
                              activeColor: _accentOrange,
                              checkColor: Colors.white,
                              secondary: Icon(list.icon, color: _accentBlue),
                              title: Text(
                                list.title,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Text(
                                '${list.gameTitles.length} jogos',
                                style: const TextStyle(
                                  color: _textMuted,
                                  fontSize: 12,
                                ),
                              ),
                              value: contains,
                              onChanged: (_) {
                                if (list.id != null) {
                                  questLogStore.toggleGameInList(
                                    list.id!,
                                    game.title,
                                  );
                                }
                              },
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

  @override
  Widget build(BuildContext context) {
    final communityReviews = _getCommunityReviews(game.title);

    return Scaffold(
      backgroundColor: _bgDark,
      body: CustomScrollView(
        slivers: [
          _buildHeroAppBar(context),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeaderInfo(),
                  const SizedBox(height: 18),
                  _buildActionButtons(context),
                  const SizedBox(height: 24),
                  _buildSectionTitle('Sinopse'),
                  const SizedBox(height: 8),
                  Text(
                    game.synopsis,
                    style: const TextStyle(
                      color: Color(0xFFD1D5DB),
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 22),
                  _buildSectionTitle('Plataformas'),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: game.platforms
                        .map(
                          (platform) => Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: _cardDark,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: _borderDark),
                            ),
                            child: Text(
                              platform,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 26),
                  ListenableBuilder(
                    listenable: questLogStore,
                    builder: (context, _) {
                      final myReviews = questLogStore.reviewsForGame(game.title);
                      final profile = questLogStore.userProfile;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (myReviews.isNotEmpty) ...[
                            _buildSectionTitle('Suas reviews'),
                            const SizedBox(height: 12),
                            ...myReviews.map(
                              (entry) => _buildUserReviewCard(
                                context,
                                entry,
                                profile,
                              ),
                            ),
                            const SizedBox(height: 14),
                          ],
                          _buildSectionTitle('Reviews da comunidade'),
                          const SizedBox(height: 12),
                          ...communityReviews.map(_buildReviewCard),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroAppBar(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 240,
      pinned: true,
      backgroundColor: _bgDark,
      leading: Padding(
        padding: const EdgeInsets.all(8),
        child: CircleAvatar(
          backgroundColor: Colors.black.withAlpha(130),
          child: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.all(8),
          child: CircleAvatar(
            backgroundColor: Colors.black.withAlpha(130),
            child: IconButton(
              tooltip: 'Adicionar a uma lista',
              icon: const Icon(Icons.playlist_add, color: Colors.white),
              onPressed: () => _openAddToListSheet(context),
            ),
          ),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                game.color,
                game.color.withAlpha(170),
                _bgDark,
              ],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 48, 20, 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    width: 102,
                    height: 142,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.white.withAlpha(45),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(120),
                          blurRadius: 16,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(11),
                      child: GameCover(game: game, iconSize: 40),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (game.trending)
                          Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: _accentOrange,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'EM ALTA',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.6,
                              ),
                            ),
                          ),
                        Text(
                          game.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            height: 1.15,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${game.studio} • ${game.releaseYear}',
                          style: const TextStyle(
                            color: Color(0xFFD1D5DB),
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderInfo() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
      decoration: BoxDecoration(
        color: _cardDark,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _borderDark),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _MetricItem(
            icon: Icons.star_rounded,
            iconColor: _accentOrange,
            value: game.rating.toStringAsFixed(1),
            label: 'Nota média',
          ),
          Container(width: 1, height: 28, color: _borderDark),
          _MetricItem(
            icon: Icons.category_outlined,
            iconColor: _accentBlue,
            value: game.genre,
            label: 'Gênero',
          ),
          Container(width: 1, height: 28, color: _borderDark),
          _MetricItem(
            icon: Icons.calendar_today_outlined,
            iconColor: _textMuted,
            value: '${game.releaseYear}',
            label: 'Lançamento',
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: SizedBox(
            height: 48,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: _accentOrange,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () => _openLogModal(context),
              icon: const Icon(Icons.add_circle_outline, size: 20),
              label: const Text(
                'Registrar Jogo',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          flex: 2,
          child: ListenableBuilder(
            listenable: questLogStore,
            builder: (context, _) {
              final saved = questLogStore.isInBacklog(game.title);
              return SizedBox(
                height: 48,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: saved ? _accentBlue : Colors.white,
                    backgroundColor:
                        saved ? _accentBlue.withAlpha(28) : _cardDark,
                    side: BorderSide(
                      color: saved ? _accentBlue : _borderDark,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () async {
                    await questLogStore.toggleBacklog(game);
                    if (!context.mounted) return;
                    final nowSaved = questLogStore.isInBacklog(game.title);
                    ScaffoldMessenger.of(context).clearSnackBars();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          nowSaved
                              ? '${game.title} adicionado ao backlog'
                              : '${game.title} removido do backlog',
                        ),
                      ),
                    );
                  },
                  icon: Icon(
                    saved ? Icons.bookmark : Icons.bookmark_border,
                    size: 19,
                  ),
                  label: Text(
                    saved ? 'Salvo' : 'Backlog',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 16,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildUserReviewCard(
    BuildContext context,
    GameLogEntry entry,
    UserProfile profile,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _cardDark,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _accentOrange.withAlpha(110)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ProfileAvatar(
                avatarId: profile.avatarId,
                avatarPath: profile.avatarPath,
                radius: 15,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      '${entry.status} • ${entry.platform}',
                      style: const TextStyle(color: _textMuted, fontSize: 11),
                    ),
                  ],
                ),
              ),
              Row(
                children: List.generate(
                  5,
                  (i) => Icon(
                    i < entry.rating
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    size: 15,
                    color: i < entry.rating ? _accentOrange : _textMuted,
                  ),
                ),
              ),
              if (entry.id != null)
                IconButton(
                  tooltip: 'Excluir review',
                  visualDensity: VisualDensity.compact,
                  onPressed: () {
                    questLogStore.deleteLogEntry(entry.id!);
                    ScaffoldMessenger.of(context).clearSnackBars();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Review removida')),
                    );
                  },
                  icon: const Icon(
                    Icons.delete_outline,
                    size: 18,
                    color: _textMuted,
                  ),
                ),
            ],
          ),
          if (entry.reviewText.trim().isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              entry.reviewText,
              style: const TextStyle(
                color: Color(0xFFD1D5DB),
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildReviewCard(_CommunityReview review) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
              CircleAvatar(
                radius: 15,
                backgroundColor: _accentBlue.withAlpha(45),
                child: Text(
                  review.author[0].toUpperCase(),
                  style: const TextStyle(
                    color: _accentBlue,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  review.author,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ),
              Row(
                children: List.generate(
                  5,
                  (i) => Icon(
                    i < review.rating
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    size: 15,
                    color: i < review.rating ? _accentOrange : _textMuted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            review.comment,
            style: const TextStyle(
              color: Color(0xFFD1D5DB),
              fontSize: 13,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  List<_CommunityReview> _getCommunityReviews(String title) {
    final lower = title.toLowerCase();
    if (lower.contains('hades')) {
      return const [
        _CommunityReview(
          author: 'Alice',
          rating: 5,
          comment: 'Sistema de combate impecável e trilha sonora viciante.',
        ),
        _CommunityReview(
          author: 'Guilherme',
          rating: 5,
          comment: 'Mais conteúdo e variedade de builds que o primeiro jogo.',
        ),
      ];
    }
    if (lower.contains('elden')) {
      return const [
        _CommunityReview(
          author: 'André',
          rating: 5,
          comment: 'A sensação de descoberta desse mapa é insuperável.',
        ),
      ];
    }
    if (lower.contains('clair')) {
      return const [
        _CommunityReview(
          author: 'Robin',
          rating: 5,
          comment: 'Combate por turnos com parry em tempo real é genial.',
        ),
      ];
    }
    return [
      _CommunityReview(
        author: 'Comunidade QuestLog',
        rating: 5,
        comment:
            '$title é um ótimo título para registrar no diário e discutir com a galera.',
      ),
    ];
  }
}

class _MetricItem extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;

  const _MetricItem({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: iconColor),
            const SizedBox(width: 4),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 3),
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF9CA3AF),
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}

class _CommunityReview {
  final String author;
  final int rating;
  final String comment;

  const _CommunityReview({
    required this.author,
    required this.rating,
    required this.comment,
  });
}