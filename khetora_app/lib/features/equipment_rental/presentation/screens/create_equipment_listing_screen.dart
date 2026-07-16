import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../providers/equipment_provider.dart';

class CreateEquipmentListingScreen extends ConsumerStatefulWidget {
  const CreateEquipmentListingScreen({super.key});

  @override
  ConsumerState<CreateEquipmentListingScreen> createState() => _CreateEquipmentListingScreenState();
}

class _CreateEquipmentListingScreenState extends ConsumerState<CreateEquipmentListingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _brandController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _villageController = TextEditingController();
  final _districtController = TextEditingController();
  final _stateController = TextEditingController();
  final _phoneController = TextEditingController();

  String _category = 'tractor';
  String _pricingUnit = 'per_hour';
  double? _latitude;
  double? _longitude;
  final List<File> _images = [];

  static const _categories = ['tractor', 'rotavator', 'harvester', 'seeder', 'sprayer', 'cultivator', 'laser_leveller', 'thresher'];

  Future<void> _pickImages() async {
    final picked = await ImagePicker().pickMultiImage(imageQuality: 80);
    if (picked.isNotEmpty) setState(() => _images.addAll(picked.map((x) => File(x.path))));
  }

  Future<void> _detectLocation() async {
    try {
      if (await Geolocator.checkPermission() == LocationPermission.denied) await Geolocator.requestPermission();
      final position = await Geolocator.getCurrentPosition();
      setState(() {
        _latitude = position.latitude;
        _longitude = position.longitude;
      });
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not fetch location. Please enable GPS.')));
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_images.isEmpty || _latitude == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please add a photo and capture GPS location.'), backgroundColor: AppColors.error));
      return;
    }

    final fields = {
      'category': _category,
      'brand_model': _brandController.text.trim(),
      'title': _titleController.text.trim(),
      'description': _descriptionController.text.trim(),
      'price': _priceController.text.trim(),
      'pricing_unit': _pricingUnit,
      'village': _villageController.text.trim(),
      'district': _districtController.text.trim(),
      'state': _stateController.text.trim(),
      'latitude': _latitude,
      'longitude': _longitude,
      'contact_phone': _phoneController.text.trim(),
    };

    final success = await ref.read(createEquipmentProvider.notifier).submit(fields: fields, images: _images);
    if (!mounted) return;
    if (success) {
      ref.invalidate(equipmentListProvider);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Equipment listed successfully!'), backgroundColor: AppColors.success));
      context.pop();
    } else {
      final error = ref.read(createEquipmentProvider).errorMessage;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error ?? 'Failed to create listing.'), backgroundColor: AppColors.error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSubmitting = ref.watch(createEquipmentProvider).isSubmitting;

    return Scaffold(
      appBar: AppBar(title: const Text('List Equipment')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _photoPicker(),
            const SizedBox(height: 20),
            DropdownButtonFormField<String>(
              value: _category,
              decoration: const InputDecoration(labelText: 'Category'),
              items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c.replaceAll('_', ' ')))).toList(),
              onChanged: (v) => setState(() => _category = v!),
            ),
            const SizedBox(height: 14),
            CustomTextField(controller: _titleController, label: 'Listing Title', validator: (v) => FormValidators.required(v)),
            const SizedBox(height: 14),
            CustomTextField(controller: _brandController, label: 'Brand / Model (optional)'),
            const SizedBox(height: 14),
            CustomTextField(controller: _descriptionController, label: 'Description', maxLines: 4, validator: (v) => FormValidators.required(v)),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(child: CustomTextField(controller: _priceController, label: 'Price (₹)', keyboardType: TextInputType.number, validator: (v) => FormValidators.positiveNumber(v))),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _pricingUnit,
                  decoration: const InputDecoration(labelText: 'Unit'),
                  items: const [
                    DropdownMenuItem(value: 'per_hour', child: Text('Per Hour')),
                    DropdownMenuItem(value: 'per_acre', child: Text('Per Acre')),
                    DropdownMenuItem(value: 'per_day', child: Text('Per Day')),
                  ],
                  onChanged: (v) => setState(() => _pricingUnit = v!),
                ),
              ),
            ]),
            const SizedBox(height: 14),
            CustomTextField(controller: _villageController, label: 'Village', validator: (v) => FormValidators.required(v)),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(child: CustomTextField(controller: _districtController, label: 'District', validator: (v) => FormValidators.required(v))),
              const SizedBox(width: 12),
              Expanded(child: CustomTextField(controller: _stateController, label: 'State', validator: (v) => FormValidators.required(v))),
            ]),
            const SizedBox(height: 14),
            OutlinedButton.icon(onPressed: _detectLocation, icon: const Icon(Icons.my_location), label: Text(_latitude == null ? 'Capture GPS Location' : 'Location captured ✓')),
            const SizedBox(height: 14),
            CustomTextField(controller: _phoneController, label: 'Contact Number', keyboardType: TextInputType.phone, validator: FormValidators.phoneNumber),
            const SizedBox(height: 30),
            PrimaryButton(label: 'Submit Listing', isLoading: isSubmitting, onPressed: _submit),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _photoPicker() {
    return SizedBox(
      height: 90,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          ..._images.map((file) => Padding(padding: const EdgeInsets.only(right: 10), child: ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.file(file, width: 90, height: 90, fit: BoxFit.cover)))),
          InkWell(
            onTap: _pickImages,
            child: Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.cardBorder)),
              child: const Icon(Icons.add_a_photo_outlined, color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}
