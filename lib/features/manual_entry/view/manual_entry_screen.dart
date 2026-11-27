import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_assets.dart';
import '../../../data/models/car_model.dart';
import '../../garage/controller/garage_controller.dart';
import '../../main_navigation/view/main_navigation_screen.dart';

class ManualEntryScreen extends StatefulWidget {
  final CarModel? initialCar;

  const ManualEntryScreen({
    super.key,
    this.initialCar,
  });

  @override
  State<ManualEntryScreen> createState() => _ManualEntryScreenState();
}

class _ManualEntryScreenState extends State<ManualEntryScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _manufacturerController;
  late TextEditingController _castingController;
  late TextEditingController _seriesController;
  late TextEditingController _seriesNumberController;
  late TextEditingController _yearController;
  late TextEditingController _collectorNumController;
  late TextEditingController _colorController;
  late TextEditingController _notesController;

  String _category = 'Mainline';
  int _quantity = 1;
  String _condition = 'Mint';
  String _packaging = 'Carded';
  String _imagePath = AppAssets.car01;

  @override
  void initState() {
    super.initState();
    final car = widget.initialCar;
    _nameController = TextEditingController(text: car?.name ?? '');
    _manufacturerController = TextEditingController(text: car?.manufacturer ?? '');
    _castingController = TextEditingController(text: car?.casting ?? '');
    _seriesController = TextEditingController(text: car?.series ?? '');
    _seriesNumberController = TextEditingController(text: car?.seriesNumber ?? '1/10');
    _yearController = TextEditingController(text: car?.year.toString() ?? '2025');
    _collectorNumController = TextEditingController(text: car?.collectorNumber ?? '');
    _colorController = TextEditingController(text: car?.color ?? '');
    _notesController = TextEditingController(text: car?.notes ?? '');

    if (car != null) {
      _category = car.category;
      _quantity = car.quantity;
      _condition = car.condition;
      _packaging = car.packaging;
      _imagePath = car.imagePath;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _manufacturerController.dispose();
    _castingController.dispose();
    _seriesController.dispose();
    _seriesNumberController.dispose();
    _yearController.dispose();
    _collectorNumController.dispose();
    _colorController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _imagePath = image.path;
      });
    }
  }

  void _saveCar() {
    if (_formKey.currentState!.validate()) {
      final car = CarModel(
        id: widget.initialCar?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        name: _nameController.text.trim(),
        manufacturer: _manufacturerController.text.trim(),
        casting: _castingController.text.trim().isEmpty ? _nameController.text.trim() : _castingController.text.trim(),
        series: _seriesController.text.trim(),
        seriesNumber: _seriesNumberController.text.trim(),
        year: int.tryParse(_yearController.text.trim()) ?? 2025,
        collectorNumber: _collectorNumController.text.trim(),
        color: _colorController.text.trim(),
        category: _category,
        quantity: _quantity,
        condition: _condition,
        packaging: _packaging,
        imagePath: _imagePath,
        notes: _notesController.text.trim(),
      );

      Get.find<GarageController>().addCar(car);
      Get.offAll(() => const MainNavigationScreen(initialIndex: 0));
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isFile = _imagePath.startsWith('/') || _imagePath.startsWith('file:');

    return Scaffold(
      backgroundColor: HwGarageColors.background,
      appBar: AppBar(
        title: Text(widget.initialCar != null ? "Edit Details" : "Add Car Manually"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: _pickImage,
                  child: Container(
                    height: 160,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: HwGarageColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: HwGarageColors.cardBorder),
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        if (_imagePath.isNotEmpty)
                          Positioned.fill(
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: isFile
                                  ? Image.file(File(_imagePath), fit: BoxFit.contain)
                                  : Image.asset(_imagePath, fit: BoxFit.contain),
                            ),
                          ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.6),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.camera_alt, color: Colors.white, size: 18),
                              SizedBox(width: 8),
                              Text(
                                "Add Photo",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                _buildTextField(
                  controller: _nameController,
                  label: "Car Name *",
                  hint: "e.g. Porsche 911 GT3",
                  required: true,
                ),

                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: _buildTextField(
                        controller: _manufacturerController,
                        label: "Manufacturer",
                        hint: "e.g. Porsche",
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildTextField(
                        controller: _castingController,
                        label: "Casting Name",
                        hint: "e.g. 911 GT3",
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: _buildTextField(
                        controller: _seriesController,
                        label: "Series",
                        hint: "e.g. HW Race Day",
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Category",
                            style: TextStyle(
                              color: HwGarageColors.textSecondary,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 6),
                          DropdownButtonFormField<String>(
                            initialValue: _category,
                            dropdownColor: HwGarageColors.surface,
                            style: const TextStyle(color: Colors.white),
                            items: ['Mainline', 'Premium', 'TH', 'Exotics']
                                .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                                .toList(),
                            onChanged: (val) {
                              if (val != null) setState(() => _category = val);
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: _buildTextField(
                        controller: _yearController,
                        label: "Year",
                        hint: "2025",
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildTextField(
                        controller: _collectorNumController,
                        label: "Collector #",
                        hint: "2025",
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                _buildTextField(
                  controller: _colorController,
                  label: "Color",
                  hint: "e.g. Metallic Blue",
                ),

                const SizedBox(height: 20),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Quantity in Collection",
                      style: TextStyle(
                        color: HwGarageColors.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: HwGarageColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: HwGarageColors.cardBorder),
                      ),
                      child: Row(
                        children: [
                          IconButton(
                            onPressed: _quantity > 1 ? () => setState(() => _quantity--) : null,
                            icon: const Icon(Icons.remove, size: 18),
                            color: HwGarageColors.primary,
                          ),
                          Text(
                            "$_quantity",
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          IconButton(
                            onPressed: () => setState(() => _quantity++),
                            icon: const Icon(Icons.add, size: 18),
                            color: HwGarageColors.primary,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                const Text(
                  "Condition",
                  style: TextStyle(
                    color: HwGarageColors.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: ['Mint', 'Good', 'Played'].map((cond) {
                    final isSel = _condition == cond;
                    return Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: ChoiceChip(
                        label: Text(cond),
                        selected: isSel,
                        onSelected: (sel) {
                          if (sel) setState(() => _condition = cond);
                        },
                        selectedColor: HwGarageColors.primary,
                        backgroundColor: HwGarageColors.surface,
                        labelStyle: TextStyle(
                          color: isSel ? Colors.white : HwGarageColors.textSecondary,
                          fontWeight: isSel ? FontWeight.bold : FontWeight.normal,
                        ),
                        showCheckmark: false,
                      ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 16),

                const Text(
                  "Packaging",
                  style: TextStyle(
                    color: HwGarageColors.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: ['Carded', 'Loose'].map((pkg) {
                    final isSel = _packaging == pkg;
                    return Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: ChoiceChip(
                        label: Text(pkg),
                        selected: isSel,
                        onSelected: (sel) {
                          if (sel) setState(() => _packaging = pkg);
                        },
                        selectedColor: HwGarageColors.primary,
                        backgroundColor: HwGarageColors.surface,
                        labelStyle: TextStyle(
                          color: isSel ? Colors.white : HwGarageColors.textSecondary,
                          fontWeight: isSel ? FontWeight.bold : FontWeight.normal,
                        ),
                        showCheckmark: false,
                      ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 32),

                SizedBox(
                  width: double.infinity,
                  height: 52.0,
                  child: ElevatedButton(
                    onPressed: _saveCar,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: HwGarageColors.primary,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14.0),
                      ),
                    ),
                    child: const Text(
                      "Add to My Garage",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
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

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    bool required = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: HwGarageColors.textSecondary,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          style: const TextStyle(color: Colors.white),
          validator: required
              ? (val) => (val == null || val.trim().isEmpty) ? "Field is required" : null
              : null,
          decoration: InputDecoration(
            hintText: hint,
          ),
        ),
      ],
    );
  }
}
