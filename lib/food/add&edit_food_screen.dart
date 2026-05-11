import 'dart:ffi';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../common/categories.dart';
import 'food_screen_viewmodel.dart';
import 'package:provider/provider.dart';
import '../common/widgets.dart';

class AddEditFoodScreen extends StatefulWidget {
  const AddEditFoodScreen({super.key});

  @override
  State<AddEditFoodScreen> createState() => _AddEditFoodScreen();
}

class _AddEditFoodScreen extends State<AddEditFoodScreen> {
  final _formKey = GlobalKey<FormState>();

  final GlobalKey _categoryKey = GlobalKey();
  final FocusNode _categoryFocusNode = FocusNode();

  // Kontrolery tekstu
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _categoryController = TextEditingController();

  Category? _selectedCategory;

  DateTime _purchaseDate = DateTime.now();
  DateTime? _expirationDate;
  bool _expirationDateIsFirstTime = true;

  File? _imageFile;
  String? _imageAsset;

  @override
  Widget build(BuildContext context) {

    final viewModel = context.watch<FoodViewModel>();

    return Scaffold(
      appBar: _buildAppBar(),
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: SizedBox.expand(
          child: NotificationListener(
            onNotification: (ScrollUpdateNotification notification) {
              if (notification.dragDetails != null && notification.depth == 0) {
                FocusManager.instance.primaryFocus?.unfocus();
              }
              return false;
            },
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildImagePicker(),

                    const SizedBox(height: 24),

                    TextFormField(
                      controller: _nameController,
                      maxLines: 1,
                      validator: (value) =>
                          value!.isEmpty ? 'Podaj nazwę produktu' : null,
                      decoration: InputDecoration(
                        labelText: 'Nazwa produktu',
                        prefixIcon: Icon(Icons.fastfood_outlined),
                      ),
                    ),

                    const SizedBox(height: 20),

                    _categorySelector(viewModel),

                    const SizedBox(height: 20),

                    TextFormField(
                      controller: _descriptionController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: 'Opis (opcjonalnie)',
                        prefixIcon: Icon(Icons.notes),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Sekcja Dat
                    Row(
                      children: [
                        Expanded(
                          child: _buildDateSelector(
                            label: 'Data zakupu',
                            date: _purchaseDate,
                            icon: Icons.shopping_cart_outlined,
                            onTap: () => {
                              FocusManager.instance.primaryFocus?.unfocus(),
                              _selectDate(context, false),
                            },
                          ),
                        ),

                        const SizedBox(width: 16),

                        Expanded(
                          child: _buildDateSelector(
                            label: 'Termin ważności',
                            date: _expirationDate,
                            icon: Icons.event_busy_outlined,
                            isError:
                                _expirationDate == null &&
                                !_expirationDateIsFirstTime,
                            onTap: () => {
                              FocusManager.instance.primaryFocus?.unfocus(),
                              _selectDate(context, true),
                            },
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 32),

                    foodSaverGradientContainer(
                      borderRadius: 12,
                      child: FilledButton.icon(
                        onPressed: () {
                          if (_formKey.currentState!.validate() &&
                              _expirationDate != null) {
                            // viewModel.addFood(name, desc, category, date...);

                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Dodano produkt!')),
                            );
                            Navigator.pop(context);
                          } else if (_expirationDate == null) {
                            setState(() {
                              _expirationDateIsFirstTime = false;
                            });
                          }
                        },
                        icon: const Icon(Icons.save),
                        label: const Text(
                          'Zapisz',
                          style: TextStyle(fontSize: 16),
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),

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

  Widget _categorySelector(FoodViewModel viewModel) {
    return TypeAheadField<String>(
      direction: VerticalDirection.up,
      // autoFlipDirection: true,
      constraints: const BoxConstraints(maxHeight: 240),
      controller: _categoryController,
      offset: Offset(0, 10),

      builder: (context, controller, focusNode) {
        return TextFormField(
          controller: controller,
          focusNode: focusNode,
          validator: (value) => value!.isEmpty ? 'Wybierz kategorię' : null,
          decoration: InputDecoration(
            labelText: 'Kategoria',
            prefixIcon: const Icon(Icons.category_outlined),
          ),
        );
      },

      itemBuilder: (context, suggestion) {
        return ListTile(
          dense: true,
          title: Text(suggestion, style: const TextStyle(fontSize: 16)),
        );
      },

      emptyBuilder: (context) {
        return const Padding(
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
        );
      },

      suggestionsCallback: (pattern) {
        return viewModel.availableCategories.map((e) => e.name)
            .where((c) => c.toLowerCase().contains(pattern.toLowerCase()))
            .take(10)
            .toList();
      },

      onSelected: (String suggestion) {
        setState(() {
          _selectedCategory = viewModel.availableCategories.firstWhere((s) => s.name == suggestion);
          _imageAsset = _selectedCategory?.assetPath;
        });


        _categoryController.text = suggestion;
        FocusManager.instance.primaryFocus?.unfocus();
      },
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
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: isError ? Colors.red : Colors.grey[300]!),
          borderRadius: BorderRadius.circular(12),
          color: isError ? Colors.red[50] : Colors.transparent,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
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
              children: [
                Icon(icon, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    date != null
                        ? DateFormat('dd.MM.yyyy').format(date)
                        : 'Wybierz',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectDate(BuildContext context, bool isExpiration) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isExpiration
          ? (_expirationDate ?? DateTime.now().add(const Duration(days: 3)))
          : _purchaseDate,
      firstDate: isExpiration ? DateTime.now() : DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(data: Theme.of(context), child: child!);
      },
    );

    if (picked != null) {
      setState(() {
        if (isExpiration) {
          _expirationDate = picked;
          _expirationDateIsFirstTime = false;
        } else {
          _purchaseDate = picked;
        }
      });
    }
  }

  Widget _buildImagePicker() {
    final state = (
      hasImage: _imageFile != null,
      hasCategory: _selectedCategory != null && _imageAsset != null && _imageAsset!.isNotEmpty,
    );

    return GestureDetector(
      onTap: _takePicture,
      child: Container(
        height: 180,
        // width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.grey[400]!,
            style: BorderStyle.solid,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(15),
          child: switch (state) {
            (hasImage: true, hasCategory: _) => Stack(
              fit: StackFit.expand,
              children: [

                Image.file(_imageFile!, fit: BoxFit.cover),

                Container(
                  color: Colors.black.withOpacity(0.2),
                  child: const Center(
                    child: Icon(
                      Icons.edit,
                      color: Colors.white70,
                      size: 40,
                    ),
                  ),
                ),
              ],
            ),

            (hasImage: false, hasCategory: true) => Stack(
              fit: StackFit.expand,
              children: [

                Image.asset(_imageAsset!, fit: BoxFit.cover),

                Container(
                  color: Colors.black.withOpacity(0.2),
                  child: const Center(
                    child: Icon(
                      Icons.edit,
                      color: Colors.white70,
                      size: 40,
                    ),
                  ),
                ),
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
              ]
            )
          },
        ),
      ),
    );
  }

  Future<void> _takePicture() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.camera);
    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }

  PreferredSizeWidget? _buildAppBar() {
    return AppBar(
      title: GestureDetector(
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: const Text(
          'Dodaj produkt',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
      centerTitle: true,
      backgroundColor: Colors.transparent,
      flexibleSpace: foodSaverGradientContainer(
        borderRadius: 0,
        child: GestureDetector(
          onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _categoryController.dispose();
    _categoryFocusNode.dispose();
    super.dispose();
  }
}
