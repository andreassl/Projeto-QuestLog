import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../data/mock_data.dart';
import '../models/activity.dart';

class LogEntryModal extends StatefulWidget {
  const LogEntryModal({super.key});

  @override
  State<LogEntryModal> createState() => _LogEntryModalState();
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

  void _saveEntry() {
    if (!_formKey.currentState!.validate()) return;

    final game = _selectedGame;
    if (game == null) return;

    Navigator.of(context).pop(
      Activity('Você deu $_rating estrelas para $game', 'agora mesmo', kOrange),
    );
  }

  @override
  Widget build(BuildContext context) {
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
                    for (final game in trendingGames)
                      DropdownMenuItem(
                        value: game.title,
                        child: Text(game.title),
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
                      onPressed: () => setState(() => _rating = starNumber),
                      icon: Icon(
                        isSelected ? Icons.star : Icons.star_border,
                        color: isSelected ? kOrange : kTextMuted,
                        size: 32,
                      ),
                    );
                  }),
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
                      backgroundColor: kBlue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Salvar Registro',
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
