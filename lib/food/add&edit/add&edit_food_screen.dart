import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../common/widgets.dart';
import 'food_adding_session_viewmodel.dart';
import 'discard_dialog.dart';
import 'food_draft.dart';
import '../main/food_viewmodel.dart';

/// Ekran dodawania wielu produktów (po detekcji / ręcznie) albo edycji jednego.
/// Dane trzyma AddFoodSessionViewModel; formularz edytuje aktualny FoodDraft.
class AddEditFoodScreen extends StatelessWidget {
  const AddEditFoodScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<FoodAddingSessionViewModel>();
    final draft = session.current;

    return PopScope(
      canPop: session.isEditing,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final s = context.read<FoodAddingSessionViewModel>();
        if (!s.hasUnsavedData || await showDiscardDialog(context)) {
          if (context.mounted) Navigator.pop(context);
        }
      },
      child: Scaffold(
        appBar: secondaryScreenAppBar(
          context,
          session.isEditing ? 'Edytuj produkt' : 'Dodaj produkty',
        ),
        body: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
          child: SizedBox.expand(
            child: NotificationListener<ScrollUpdateNotification>(
              onNotification: (notification) {
                if (notification.dragDetails != null && notification.depth == 0) {
                  FocusManager.instance.primaryFocus?.unfocus();
                }
                return false;
              },
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (!session.isEditing) _header(session),
                    // ValueKey => przy zmianie produktu State formularza tworzy się od nowa
                    _FoodDraftForm(key: ValueKey(draft.uid), draft: draft),
                    const SizedBox(height: 24),
                    if (!session.isEditing) ...[
                      _navRow(session),
                      const SizedBox(height: 16),
                    ],
                    _saveAllButton(context, session),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(FoodAddingSessionViewModel s) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          children: [
            Text(
              'Produkt ${s.index + 1} z ${s.count}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const Spacer(),
            if (s.count > 1)
              IconButton(
                tooltip: 'Usuń ten produkt',
                icon: const Icon(Icons.delete_outline),
                onPressed: s.removeCurrent,
              ),
          ],
        ),
      );

  Widget _navRow(FoodAddingSessionViewModel s) {
    final style = OutlinedButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
    );
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            style: style,
            onPressed: s.hasPrevious
                ? () {
                    FocusManager.instance.primaryFocus?.unfocus();
                    s.goPrevious();
                  }
                : null,
            icon: const Icon(Icons.arrow_back, size: 18),
            label: const Text('Poprzedni produkt', textAlign: TextAlign.center),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton.icon(
            style: style,
            onPressed: () {
              FocusManager.instance.primaryFocus?.unfocus();
              s.goNext(); // na ostatnim tworzy nowy pusty produkt
            },
            icon: Icon(s.isLast ? Icons.add : Icons.arrow_forward, size: 18),
            label: const Text('Następny produkt', textAlign: TextAlign.center),
          ),
        ),
      ],
    );
  }

  Widget _saveAllButton(BuildContext context, FoodAddingSessionViewModel s) {
    return foodSaverGradientContainer(
      borderRadius: 30,
      child: FilledButton.icon(
        onPressed: s.isSaving ? null : () => _saveAll(context),
        icon: const Icon(Icons.save),
        label: Text(
          s.count > 1 ? 'Zapisz wszystkie (${s.count})' : 'Zapisz',
          style: const TextStyle(fontSize: 16),
        ),
        style: FilledButton.styleFrom(
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          disabledBackgroundColor: Colors.transparent,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        ),
      ),
    );
  }

  Future<void> _saveAll(BuildContext context) async {
    final session = context.read<FoodAddingSessionViewModel>();
    final foodVm = context.read<FoodViewModel>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    if (session.isSaving) return;

    final bad = session.validateForSave();
    if (bad != null) {
      messenger.showSnackBar(SnackBar(
        content: Text(
          session.count > 1
              ? 'Uzupełnij dane produktu ${bad + 1} (nazwa i termin ważności)'
              : 'Uzupełnij nazwę i termin ważności',
        ),
      ));
      return;
    }

    session.setSaving(true);
    try {
      await foodVm.addFoods(session.drafts);
    } catch (e) {
      session.setSaving(false);
      messenger.showSnackBar(SnackBar(content: Text('Nie udało się zapisać: $e')));
      return;
    }

    messenger.showSnackBar(SnackBar(
      content: Text(session.count == 1
          ? 'Zapisano produkt!'
          : 'Zapisano produkty: ${session.count}'),
    ));
    navigator.pop();
  }
}

// =============================================================================
// Formularz jednego produktu (edytuje FoodDraft)
// =============================================================================
class _FoodDraftForm extends StatefulWidget {
  const _FoodDraftForm({super.key, required this.draft});

  final FoodDraft draft;

  @override
  State<_FoodDraftForm> createState() => _FoodDraftFormState();
}

class _FoodDraftFormState extends State<_FoodDraftForm> {
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;

  FoodDraft get draft => widget.draft;

  static String _capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: _capitalize(draft.name))
      ..addListener(_onNameChanged);
    _descriptionController = TextEditingController(text: draft.description)
      ..addListener(() => draft.description = _descriptionController.text);
  }

  void _onNameChanged() {
    final lower = _nameController.text.toLowerCase();
    if (lower == draft.name) return; // listener odpala też przy ruchu kursora
    draft.name = lower;
    // zmiana nazwy może zmienić ikonę kategorii, o ile nie ma zdjęcia
    if (draft.imageFile == null && mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.read<FoodViewModel>();

    return Form(
      autovalidateMode:
          draft.showErrors ? AutovalidateMode.always : AutovalidateMode.disabled,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _imagePicker(viewModel),
          const SizedBox(height: 20),
          _nameSelector(viewModel),
          const SizedBox(height: 20),
          TextFormField(
            controller: _descriptionController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Opis (opcjonalnie)',
              prefixIcon: Icon(Icons.notes),
            ),
          ),
          const SizedBox(height: 24),
          _dateSelectorsRow(),
        ],
      ),
    );
  }

  Widget _nameSelector(FoodViewModel viewModel) {
    return TypeAheadField<String>(
      direction: VerticalDirection.up,
      constraints: const BoxConstraints(maxHeight: 240),
      controller: _nameController,
      offset: const Offset(0, 10),
      builder: (context, controller, focusNode) {
        return TextFormField(
          controller: controller,
          focusNode: focusNode,
          validator: (v) => (v ?? '').trim().isEmpty ? 'Wpisz nazwę produktu' : null,
          decoration: const InputDecoration(
            labelText: 'Nazwa produktu',
            prefixIcon: Icon(Icons.fastfood_outlined),
          ),
          onEditingComplete: () => FocusManager.instance.primaryFocus?.unfocus(),
        );
      },
      itemBuilder: (context, suggestion) => ListTile(
        dense: true,
        title: Text(_capitalize(suggestion), style: const TextStyle(fontSize: 16)),
      ),
      emptyBuilder: (context) => const Padding(
        padding: EdgeInsets.all(16.0),
        child: Text(
          'Brak wyników',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.grey,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      suggestionsCallback: (pattern) => viewModel.availableFoodPresets
          .map((e) => e.name)
          .where((c) => c.toLowerCase().contains(pattern.toLowerCase()))
          .take(10)
          .toList(),
      onSelected: (String suggestion) {
        _nameController.text = _capitalize(suggestion); // listener zaktualizuje draft
        FocusManager.instance.primaryFocus?.unfocus();
      },
    );
  }

  Widget _dateSelectorsRow() {
    return Row(
      children: [
        Expanded(
          child: _buildDateSelector(
            label: 'Data zakupu',
            date: draft.addedDate,
            icon: Icons.shopping_cart_outlined,
            onTap: () {
              FocusManager.instance.primaryFocus?.unfocus();
              _selectDate(false);
            },
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildDateSelector(
            label: 'Termin ważności',
            date: draft.expirationDate,
            icon: Icons.event_busy_outlined,
            isError: draft.expirationDate == null && draft.showErrors,
            onTap: () {
              FocusManager.instance.primaryFocus?.unfocus();
              _selectDate(true);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildDateSelector({
    required String label,
    required DateTime? date,
    required IconData icon,
    required VoidCallback onTap,
    bool isError = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(30),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: isError ? Colors.red : Colors.grey[300]!),
          borderRadius: BorderRadius.circular(30),
          color: isError ? Colors.red[50] : Colors.transparent,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[700],
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 20),
                const SizedBox(width: 8),
                Text(
                  date != null ? DateFormat('dd.MM.yyyy').format(date) : 'Wybierz',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectDate(bool isExpiration) async {
    final now = DateTime.now();
    final initial = isExpiration
        ? (draft.expirationDate ?? now.add(const Duration(days: 3)))
        : draft.addedDate;

    // initialDate nie może być przed firstDate (przy edycji przeterminowanego
    // produktu poprzednia wersja rzucała tu assertion).
    final first = isExpiration ? (initial.isBefore(now) ? initial : now) : DateTime(2020);
    final last = DateTime(now.year + 10);

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first,
      lastDate: last.isBefore(initial) ? initial : last,
    );

    if (picked != null && mounted) {
      setState(() {
        if (isExpiration) {
          draft.expirationDate = picked;
        } else {
          draft.addedDate = picked;
        }
      });
    }
  }

  Future<void> _pickImage() async {
    final file = await context.read<FoodViewModel>().pickImage();
    if (file != null && mounted) {
      setState(() {
        draft.imageFile = file;
        draft.isNewImage = true;
      });
    }
  }

  Widget _imagePicker(FoodViewModel viewModel) {
    final file = draft.imageFile;
    final categoryPath = viewModel.categoryAssetPathFor(draft.name);
    final state = (hasImage: file != null, hasCategory: categoryPath != null);

    Widget editOverlay() => Container(
          color: Colors.black.withOpacity(0.2),
          child: const Center(
            child: Icon(Icons.edit, color: Colors.white70, size: 40),
          ),
        );

    return GestureDetector(
      onTap: _pickImage,
      child: Container(
        height: 180,
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: Colors.grey[400]!, style: BorderStyle.solid),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(15),
          child: switch (state) {
            (hasImage: true, hasCategory: _) => Stack(
                fit: StackFit.expand,
                children: [
                  Image.file(
                    file!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Center(
                      child: Icon(Icons.broken_image_outlined,
                          size: 48, color: Colors.grey),
                    ),
                  ),
                  editOverlay(),
                ],
              ),
            (hasImage: false, hasCategory: true) => Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(categoryPath!, fit: BoxFit.cover),
                  editOverlay(),
                ],
              ),
            _ => const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.camera_alt_outlined, size: 48, color: Colors.grey),
                  SizedBox(height: 8),
                  Text(
                    'Zrób zdjęcie produktu',
                    style: TextStyle(
                      color: Colors.grey,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
          },
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
}
