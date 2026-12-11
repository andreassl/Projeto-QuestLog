import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../data/mock_data.dart';
import '../models/activity.dart';
import '../models/game.dart';
import '../state/questlog_store.dart';

class LogEntryModal extends StatefulWidget {
  const LogEntryModal({super.key, this.initialGame});

  final Game? initialGame;

  @override
  State<LogEntryModal> createState() => _LogEntryModalState();
}

Future<void> showLogEntryModal(
  BuildContext context, {
  Game? initialGame,
}) async {
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => LogEntryModal(initialGame: initialGame),
  );

  if (saved != true || !context.mounted) return;

  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      const SnackBar(content: Text('Registro salvo com sucesso!')),
    );
}

class _LogEntryModalState extends State<LogEntryModal> {
  final _formKey = GlobalKey<FormState>();
  final _reviewController = TextEditingController();

  static const _statuses = ['Jogando', 'Zerado', 'Platinado', 'Abandonado'];
  static const _platforms = ['PC', 'PlayStation', 'Xbox', 'Switch', 'Mobile'];

  String? _selectedGame;
  String _selectedStatus = _statuses.first;
  String _selectedPlatform = _platforms.first;
  DateTime _selectedDate = DateTime.now();
  int _rating = 0;
  String? _ratingError;

  @override
  void initState() {
    super.initState();
    _selectedGame = widget.initialGame?.title;
  }

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme
                .copyWith(primary: kOrange, surface: kCard),
          ),
          child: child!,
        );
      },
    );

    if (selectedDate != null) {
      setState(() => _selectedDate = selectedDate);
    }
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  InputDecoration _fieldDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: kTextMuted),
      filled: true,
      fillColor: kBg,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: kBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: kBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: kOrange),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
    );
  }

  Future<void> _saveEntry() async {
    if (!_formKey.currentState!.validate()) return;

    final game = _selectedGame;
    if (game == null) return;
    if (_rating == 0) {
      setState(() => _ratingError = 'Escolha uma nota de 1 a 5 estrelas');
      return;
    }

    final review = _reviewController.text.trim();
    final starLabel = _rating == 1 ? 'estrela' : 'estrelas';
    final message = review.isEmpty
        ? 'Você deu $_rating $starLabel para $game'
        : 'Você deu $_rating $starLabel para $game: $review';

    await questLogStore.addLogEntry(
      GameLogEntry(
        gameTitle: game,
        status: _selectedStatus,
        platform: _selectedPlatform,
        rating: _rating,
        reviewText: review,
        date: _selectedDate,
      ),
      Activity(message, 'agora mesmo', kOrange),
    );

    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final availableGames = [...allGames]
      ..sort((a, b) => a.title.compareTo(b.title));
    final initialGame = widget.initialGame;
    if (initialGame != null &&
        !availableGames.any((game) => game.title == initialGame.title)) {
      availableGames.insert(0, initialGame);
    }

    return Container(
      decoration: const BoxDecoration(
        color: kCard,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            20 + MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Registrar Jogo',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Fechar',
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: const Icon(Icons.close, color: kTextMuted),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _selectedGame,
                  isExpanded: true,
                  decoration: _fieldDecoration('Escolher jogo'),
                  hint: const Text('Selecione um jogo'),
                  items: [
                    for (final game in availableGames)
                      DropdownMenuItem(
                        value: game.title,
                        child: Text(
                          game.title,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  validator: (value) =>
                      value == null ? 'Escolha um jogo para continuar' : null,
                  onChanged: (value) => setState(() => _selectedGame = value),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Status',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final status in _statuses)
                      ChoiceChip(
                        label: Text(status),
                        selected: _selectedStatus == status,
                        selectedColor: kOrange,
                        backgroundColor: kBg,
                        side: const BorderSide(color: kBorder),
                        labelStyle: TextStyle(
                          color: _selectedStatus == status
                              ? Colors.white
                              : kTextMuted,
                        ),
                        onSelected: (_) =>
                            setState(() => _selectedStatus = status),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _selectedPlatform,
                        isExpanded: true,
                        decoration: _fieldDecoration('Plataforma'),
                        items: [
                          for (final platform in _platforms)
                            DropdownMenuItem(
                              value: platform,
                              child: Text(
                                platform,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _selectedPlatform = value);
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Data',
                            style: TextStyle(color: kTextMuted, fontSize: 12),
                          ),
                          const SizedBox(height: 6),
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: OutlinedButton.icon(
                              onPressed: _selectDate,
                              icon: const Icon(
                                Icons.calendar_today_outlined,
                                size: 16,
                              ),
                              label: Text(_formatDate(_selectedDate)),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                side: const BorderSide(color: kBorder),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Center(
                  child: Text(
                    'Avaliação',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) {
                    final starNumber = index + 1;
                    final isSelected = starNumber <= _rating;

                    return IconButton(
                      tooltip:
                          '$starNumber ${starNumber == 1 ? 'estrela' : 'estrelas'}',
                      onPressed: () => setState(() {
                        _rating = starNumber;
                        _ratingError = null;
                      }),
                      icon: Icon(
                        isSelected ? Icons.star : Icons.star_border,
                        color: isSelected ? kOrange : kTextMuted,
                        size: 32,
                      ),
                    );
                  }),
                ),
                if (_ratingError != null)
                  Center(
                    child: Text(
                      _ratingError!,
                      style: const TextStyle(color: Colors.redAccent),
                    ),
                  ),
                const SizedBox(height: 8),
                TextField(
                  controller: _reviewController,
                  minLines: 4,
                  maxLines: 4,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: _fieldDecoration('Review').copyWith(
                    hintText: 'Escreva sua review...',
                    labelText: null,
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _saveEntry,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kOrange,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Salvar',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}