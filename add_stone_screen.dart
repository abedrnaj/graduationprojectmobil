import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../models/stone.dart';
import '../providers/stones_provider.dart';
import '../localization/app_localization.dart';
import '../theme/app_theme.dart';

class AddStoneScreen extends StatefulWidget {
  final Stone? stoneToEdit;

  const AddStoneScreen({super.key, this.stoneToEdit});

  @override
  State<AddStoneScreen> createState() => _AddStoneScreenState();
}

class _AddStoneScreenState extends State<AddStoneScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _originController;
  late TextEditingController _usageController;
  late TextEditingController _colorController;
  late TextEditingController _priceController;
  String? _selectedCategory;
  String? _imageUrl;

  @override
  void initState() {
    super.initState();
    final stone = widget.stoneToEdit;
    _nameController = TextEditingController(text: stone?.name ?? '');
    _descriptionController = TextEditingController(text: stone?.description ?? '');
    _originController = TextEditingController(text: stone?.origin ?? '');
    _usageController = TextEditingController(text: stone?.usage ?? '');
    _colorController = TextEditingController(text: stone?.color ?? '');
    _priceController = TextEditingController(text: stone?.pricePerMeter.toString() ?? '0.0');
    _selectedCategory = stone?.category;
    _imageUrl = stone?.imageUrl;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _originController.dispose();
    _usageController.dispose();
    _colorController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      setState(() {
        _imageUrl = image.path;
      });
    }
  }

  void _saveForm() {
    if (!_formKey.currentState!.validate()) return;
    if (_imageUrl == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('please_select_image'))),
      );
      return;
    }
    if (_selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('please_select_category'))),
      );
      return;
    }

    final stonesProvider = Provider.of<StonesProvider>(context, listen: false);
    
    final newStone = Stone(
      id: widget.stoneToEdit?.id ?? const Uuid().v4(),
      name: _nameController.text,
      description: _descriptionController.text,
      imageUrl: _imageUrl!,
      origin: _originController.text,
      usage: _usageController.text,
      color: _colorController.text,
      category: _selectedCategory!,
      pricePerMeter: double.tryParse(_priceController.text) ?? 0.0,
    );

    if (widget.stoneToEdit != null) {
      stonesProvider.updateStone(newStone);
    } else {
      stonesProvider.addStone(newStone);
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final categories = Provider.of<StonesProvider>(context).categories.where((c) => c != 'All').toList();

    return Scaffold(
      backgroundColor: AppTheme.darkBackground,
      appBar: AppBar(
        title: Text(widget.stoneToEdit != null ? context.tr('edit_stone') : context.tr('add_new_stone')),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: _saveForm,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 200,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppTheme.darkGrey,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.primaryGold.withOpacity(0.5)),
                  ),
                  child: _imageUrl != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: _imageUrl!.startsWith('http')
                              ? Image.network(_imageUrl!, fit: BoxFit.cover)
                              : Image.file(File(_imageUrl!), fit: BoxFit.cover),
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_a_photo, color: AppTheme.primaryGold, size: 40),
                            const SizedBox(height: 8),
                            Text(context.tr('tap_to_add_image'), style: const TextStyle(color: Colors.white70)),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 24),
              _buildTextField(context.tr('stone_name_label'), _nameController),
              const SizedBox(height: 16),
              _buildCategoryDropdown(categories),
              const SizedBox(height: 16),
              _buildColorDropdown(Provider.of<StonesProvider>(context).colors.where((c) => c != 'All').toList()),
              const SizedBox(height: 16),
              _buildTextField(context.tr('price_per_meter'), _priceController, keyboardType: TextInputType.number),
              const SizedBox(height: 16),
              _buildTextField(context.tr('description_label'), _descriptionController, maxLines: 3),
              const SizedBox(height: 16),
              _buildTextField(context.tr('origin_label'), _originController),
              const SizedBox(height: 16),
              _buildTextField(context.tr('usage_label'), _usageController),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveForm,
                  child: Text(widget.stoneToEdit != null ? context.tr('update_stone') : context.tr('add_stone_button')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, {int maxLines = 1, TextInputType? keyboardType}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: AppTheme.primaryGold, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: '${context.tr('enter')} $label',
            hintStyle: const TextStyle(color: Colors.white24),
            filled: true,
            fillColor: AppTheme.darkGrey,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          ),
          validator: (value) => value == null || value.isEmpty ? context.tr('field_required') : null,
        ),
      ],
    );
  }

  Widget _buildColorDropdown(List<String> colors) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.tr('color_label'), style: const TextStyle(color: AppTheme.primaryGold, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: colors.contains(_colorController.text) ? _colorController.text : null,
          dropdownColor: AppTheme.darkGrey,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            filled: true,
            fillColor: AppTheme.darkGrey,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          ),
          items: colors.map((color) {
            return DropdownMenuItem(
              value: color,
              child: Text(context.trColor(color)),
            );
          }).toList(),
          onChanged: (value) => setState(() => _colorController.text = value ?? ''),
          validator: (value) => value == null || value.isEmpty ? context.tr('please_select_color') : null,
        ),
      ],
    );
  }

  Widget _buildCategoryDropdown(List<String> categories) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.tr('categories'), style: const TextStyle(color: AppTheme.primaryGold, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: _selectedCategory,
          dropdownColor: AppTheme.darkGrey,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            filled: true,
            fillColor: AppTheme.darkGrey,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          ),
          items: categories.map((category) {
            return DropdownMenuItem(
              value: category,
              child: Text(context.trCategory(category)),
            );
          }).toList(),
          onChanged: (value) => setState(() => _selectedCategory = value),
          validator: (value) => value == null ? context.tr('please_select_category') : null,
        ),
      ],
    );
  }
}
