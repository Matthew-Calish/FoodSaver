import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'food_screen_viewmodel.dart';
import 'package:provider/provider.dart';

class AddEditFoodScreen extends StatefulWidget {
  const AddEditFoodScreen({super.key});

  @override
  State<AddEditFoodScreen> createState() => _AddEditFoodScreen();
}

class _AddEditFoodScreen extends State<AddEditFoodScreen> {
  final _formKey = GlobalKey<FormState>();

  // Kontrolery tekstu
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();

  String? _selectedCategory;
  DateTime _purchaseDate = DateTime.now();
  DateTime? _expirationDate;
  File? _imageFile;

  final List<String> _categories = [
    'Nabiał',
    'Mięso',
    'Warzywa',
    'Owoce',
    'Pieczywo',
    'Napoje',
    'Słodycze',
  ];

  // @override
  // Widget build(BuildContext context) {
  //   final viewModel = context.watch<FoodViewModel>();
  //
  //   return Scaffold(
  //     appBar: AppBar(
  //       title: const Text(
  //         'Dodaj produkt',
  //         style: TextStyle(
  //           fontSize: 22,
  //           fontWeight: FontWeight.w600,
  //           color: Colors.white,
  //         ),
  //       ),
  //       iconTheme: IconThemeData(color: Colors.white),
  //       backgroundColor: Colors.transparent,
  //       flexibleSpace: Container(
  //         decoration: const BoxDecoration(
  //           gradient: LinearGradient(
  //             colors: [Color(0xFF66BB6A), Color(0xFF2E7D32)],
  //             begin: Alignment.topLeft,
  //             end: Alignment.bottomRight,
  //           ),
  //         ),
  //       ),
  //     ),
  //
  //     body: _buildBody(viewModel),
  //   );
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Dodaj produkt',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildImagePicker(),
              const SizedBox(height: 24),

              _buildTextField(
                controller: _nameController,
                label: 'Nazwa produktu',
                icon: Icons.fastfood_outlined,
                validator: (value) => value!.isEmpty ? 'Podaj nazwę' : null,
              ),

              const SizedBox(height: 16),

              LayoutBuilder(
                builder: (context, constraints) {
                  return DropdownMenu<String>(
                    width: constraints.maxWidth,
                    label: const Text('Kategoria'),
                    leadingIcon: const Icon(Icons.category_outlined),
                    enableFilter: true,
                    requestFocusOnTap: true,
                    onSelected: (String? value) {
                      setState(() {
                        _selectedCategory = value;
                      });
                    },
                    dropdownMenuEntries: _categories
                        .map<DropdownMenuEntry<String>>((String value) {
                          return DropdownMenuEntry<String>(
                            value: value,
                            label: value,
                          );
                        })
                        .toList(),
                  );
                },
              ),

              const SizedBox(height: 16),

              _buildTextField(
                controller: _descriptionController,
                label: 'Opis (opcjonalnie)',
                icon: Icons.notes,
                maxLines: 3,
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
                      onTap: () => _selectDate(context, false),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildDateSelector(
                      label: 'Termin ważności',
                      date: _expirationDate,
                      icon: Icons.event_busy_outlined,
                      isError:
                          _expirationDate ==
                          null, // Podświetla na czerwono jeśli brak
                      onTap: () => _selectDate(context, true),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // Przycisk Zapisu
              FilledButton.icon(
                onPressed: () {
                  if (_formKey.currentState!.validate() &&
                      _expirationDate != null) {
                    // viewModel.addFood(name, desc, category, date...);

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Dodano produkt!')),
                    );
                    Navigator.pop(context);
                  } else if (_expirationDate == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Wybierz termin ważności!')),
                    );
                  }
                },
                icon: const Icon(Icons.save),
                label: const Text('Zapisz', style: TextStyle(fontSize: 16)),
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImagePicker() {
    return GestureDetector(
      onTap: _takePicture,
      child: Container(
        height: 180,
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.grey[400]!,
            style: BorderStyle.solid,
          ),
        ),
        child: _imageFile != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.file(_imageFile!, fit: BoxFit.cover),
              )
            : const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.camera_alt_outlined, size: 48, color: Colors.grey),
                  SizedBox(height: 8),
                  Text(
                    'Zrób zdjęcie produktu',
                    style: TextStyle(
                      color: Colors.grey,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        floatingLabelStyle: TextStyle(
          color: Colors.green[600],
          fontWeight: FontWeight.w600,
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.green, width: 2),
        ),
      ),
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
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(icon, size: 20, color: Colors.green),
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
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Colors.green, // Używamy zielonego motywu FoodSaver
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        if (isExpiration) {
          _expirationDate = picked;
        } else {
          _purchaseDate = picked;
        }
      });
    }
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

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
}
