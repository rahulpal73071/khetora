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
import '../../providers/marketplace_provider.dart';

class CreateCropListingScreen extends ConsumerStatefulWidget {
  const CreateCropListingScreen({super.key});

  @override
  ConsumerState<CreateCropListingScreen> createState() => _CreateCropListingScreenState();
}

class _CreateCropListingScreenState extends ConsumerState<CreateCropListingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _cropNameController = TextEditingController();
  final _varietyController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _quantityController = TextEditingController();
  final _priceController = TextEditingController();
  final _villageController = TextEditingController();
  final _districtController = TextEditingController();
  final _stateController = TextEditingController();

  String _quantityUnit = 'quintal';
  DateTime? _harvestDate;
  double? _latitude;
  double? _longitude;
  final List<File> _images = [];

  Future<void> _pickImages() async {
    final picked = await ImagePicker().pickMultiImage(imageQuality: 80);
    if (picked.isNotEmpty) setState(() => _images.addAll(picked.map((x) => File(x.path))));
  }

  Future<void> _pickHarvestDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) setState(() => _harvestDate = date);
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
    if (_images.isEmpty || _latitude == null || _harvestDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please add a photo, harvest date, and GPS location.'), backgroundColor: AppColors.error));
      return;
    }

    final fields = {
      'crop_name': _cropNameController.text.trim(),
      'variety': _varietyController.text.trim(),
      'description': _descriptionController.text.trim(),
      'quantity': _quantityController.text.trim(),
      'quantity_unit': _quantityUnit,
      'expected_price_per_unit': _priceController.text.trim(),
      'harvest_date': _harvestDate!.toIso8601String().split('T').first,
      'village': _villageController.text.trim(),
      'district': _districtController.text.trim(),
      'state': _stateController.text.trim(),
      'latitude': _latitude,
      'longitude': _longitude,
    };

    final success = await ref.read(createCropProvider.notifier).submit(fields: fields, images: _images);
    if (!mounted) return;
    if (success) {
      ref.invalidate(cropListProvider);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Crop listed successfully!'), backgroundColor: AppColors.success));
      context.pop();
    } else {
      final error = ref.read(createCropProvider).errorMessage;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error ?? 'Failed to create listing.'), backgroundColor: AppColors.error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSubmitting = ref.watch(createCropProvider).isSubmitting;

    return Scaffold(
      appBar: AppBar(title: const Text('Sell Your Crop')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _photoPicker(),
            const SizedBox(height: 20),
            CustomTextField(controller: _cropNameController, label: 'Crop Name', validator: (v) => FormValidators.required(v)),
            const SizedBox(height: 14),
            CustomTextField(controller: _varietyController, label: 'Variety (optional)'),
            const SizedBox(height: 14),
            CustomTextField(controller: _descriptionController, label: 'Description (optional)', maxLines: 3),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(child: CustomTextField(controller: _quantityController, label: 'Quantity', keyboardType: TextInputType.number, validator: (v) => FormValidators.positiveNumber(v))),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _quantityUnit,
                  decoration: const InputDecoration(labelText: 'Unit'),
                  items: const [
                    DropdownMenuItem(value: 'quintal', child: Text('Quintal')),
                    DropdownMenuItem(value: 'kg', child: Text('Kilogram')),
                    DropdownMenuItem(value: 'tonne', child: Text('Tonne')),
                  ],
                  onChanged: (v) => setState(() => _quantityUnit = v!),
                ),
              ),
            ]),
            const SizedBox(height: 14),
            CustomTextField(controller: _priceController, label: 'Expected Price per Unit (₹)', keyboardType: TextInputType.number, validator: (v) => FormValidators.positiveNumber(v)),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: _pickHarvestDate,
              icon: const Icon(Icons.calendar_today_outlined),
              label: Text(_harvestDate == null ? 'Select Harvest Date' : '${_harvestDate!.day}/${_harvestDate!.month}/${_harvestDate!.year}'),
            ),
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
