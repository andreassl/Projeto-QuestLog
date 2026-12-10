import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../data/mock_data.dart';
import '../models/game.dart';
import '../widgets/log_entry_modal.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  static const _categories = [
    'Todos',
    'RPG',
    'Ação',
    'Indie',
    'Aventura',
    'Estratégia',
  ];

  static const _gameCategories = <String, Set<String>>{
    'Hades II': {'RPG', 'Ação', 'Indie'},
    'Blue Prince': {'Indie', 'Aventura', 'Estratégia'},
    'Neva': {'Indie', 'Aventura'},
    'Clair Obscur': {'RPG', 'Aventura'},
  };

  final _searchController = TextEditingController();
  String _selectedCategory = 'Todos';
  String _query = '';

  List<Game> get _filteredGames {
    final normalizedQuery = _query.trim().toLowerCase();

    return trendingGames.where((game) {
      final matchesQuery = game.title.toLowerCase().contains(normalizedQuery);
      final matchesCategory =
          _selectedCategory == 'Todos' ||
          (_gameCategories[game.title] ?? const <String>{}).contains(
            _selectedCategory,
          );
      return matchesQuery && matchesCategory;
    }).toList();
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _query = '';
      _selectedCategory = 'Todos';
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final games = _filteredGames;

    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Explorar',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _query = value),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Buscar jogos...',
                  hintStyle: const TextStyle(color: kTextMuted),
                  prefixIcon: const Icon(Icons.search, color: kTextMuted),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Limpar busca',
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                          icon: const Icon(Icons.close, color: kTextMuted),
                        ),
                  filled: true,
                  fillColor: kCard,
                  contentPadding: const EdgeInsets.symmetric(vertical: 16),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: kBorder),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: kOrange),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Categorias',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _categories.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final category = _categories[index];
                    final selected = category == _selectedCategory;

                    return ChoiceChip(
                      label: Text(category),
                      selected: selected,
                      showCheckmark: false,
                      onSelected: (_) =>
                          setState(() => _selectedCategory = category),
                      backgroundColor: kCard,
                      selectedColor: kOrange,
                      side: BorderSide(color: selected ? kOrange : kBorder),
                      labelStyle: TextStyle(
                        color: selected ? Colors.white : kTextMuted,
                        fontWeight: selected
                            ? FontWeight.w600
                            : FontWeight.normal,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Jogos',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                  Text(
                    '${games.length}',
                    style: const TextStyle(color: kTextMuted),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: games.isEmpty
                    ? _buildEmptyState()
                    : ListView.separated(
                        padding: const EdgeInsets.only(bottom: 20),
                        itemCount: games.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) =>
                            _buildGameCard(context, games[index]),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGameCard(BuildContext context, Game game) {
    final categories = _gameCategories[game.title] ?? const <String>{};

    return Material(
      color: kCard,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text('${game.title} selecionado'),
                behavior: SnackBarBehavior.floating,
                backgroundColor: kCard,
                duration: const Duration(seconds: 4),
                action: SnackBarAction(
                  label: 'Registrar',
                  textColor: kOrange,
                  onPressed: () =>
                      showLogEntryModal(context, initialGame: game),
                ),
              ),
            );
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 68,
                height: 84,
                decoration: BoxDecoration(
                  color: game.color,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.videogame_asset_outlined,
                  color: Colors.white70,
                  size: 30,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      game.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: categories
                          .map((category) => _CategoryLabel(category: category))
                          .toList(),
                    ),
                    if (game.trending) ...[
                      const SizedBox(height: 8),
                      const Row(
                        children: [
                          Icon(Icons.trending_up, size: 16, color: kBlue),
                          SizedBox(width: 4),
                          Text(
                            'Em alta',
                            style: TextStyle(color: kBlue, fontSize: 12),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: kTextMuted),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.search_off, size: 48, color: kTextMuted),
          const SizedBox(height: 12),
          const Text(
            'Nenhum jogo encontrado',
            style: TextStyle(color: kTextMuted, fontSize: 16),
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: _clearFilters,
            style: TextButton.styleFrom(foregroundColor: kOrange),
            child: const Text('Limpar filtros'),
          ),
        ],
      ),
    );
  }
}

class _CategoryLabel extends StatelessWidget {
  const _CategoryLabel({required this.category});

  final String category;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: kBg,
        border: Border.all(color: kBorder),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        category,
        style: const TextStyle(color: kTextMuted, fontSize: 11),
      ),
    );
  }
}
