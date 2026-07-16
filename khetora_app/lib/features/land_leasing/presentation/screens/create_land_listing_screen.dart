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
import '../../providers/land_provider.dart';

class CreateLandListingScreen extends ConsumerStatefulWidget {
  const CreateLandListingScreen({super.key});

  @override
  ConsumerState<CreateLandListingScreen> createState() => _CreateLandListingScreenState();
}

class _CreateLandListingScreenState extends ConsumerState<CreateLandListingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _villageController = TextEditingController();
  final _districtController = TextEditingController();
  final _stateController = TextEditingController();
  final _areaController = TextEditingController();
  final _rentController = TextEditingController();
  final _durationController = TextEditingController(text: '1');
  final _previousCropController = TextEditingController();

  String _durationUnit = 'years';
  String _irrigationType = 'irrigated';
  String _waterSource = 'borewell';
  String _soilType = 'loamy';
  bool _hasRoadAccess = true;
  double? _latitude;
  double? _longitude;
  final List<File> _images = [];

  Future<void> _pickImages() async {
    final picked = await ImagePicker().pickMultiImage(imageQuality: 80);
    if (picked.isNotEmpty) {
      setState(() => _images.addAll(picked.map((x) => File(x.path))));
    }
  }

  Future<void> _detectLocation() async {
    try {
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        await Geolocator.requestPermission();
      }
      final position = await Geolocator.getCurrentPosition();
      setState(() {
        _latitude = position.latitude;
        _longitude = position.longitude;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Location captured successfully.')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not fetch location. Please enable GPS.')));
      }
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_images.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please add at least one photo.'), backgroundColor: AppColors.error));
      return;
    }
    if (_latitude == null || _longitude == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please capture the field GPS location.'), backgroundColor: AppColors.error));
      return;
    }

    final fields = {
      'title': _titleController.text.trim(),
      'description': _descriptionController.text.trim(),
      'village': _villageController.text.trim(),
      'district': _districtController.text.trim(),
      'state': _stateController.text.trim(),
      'latitude': _latitude,
      'longitude': _longitude,
      'area_in_acres': _areaController.text.trim(),
      'lease_duration_value': int.parse(_durationController.text.trim()),
      'lease_duration_unit': _durationUnit,
      'expected_rent_per_acre': _rentController.text.trim(),
      'irrigation_type': _irrigationType,
      'water_source': _waterSource,
      'soil_type': _soilType,
      'has_road_access': _hasRoadAccess,
      'previous_crop': _previousCropController.text.trim(),
    };

    final success = await ref.read(createLandListingProvider.notifier).submit(fields: fields, images: _images);
    if (!mounted) return;

    if (success) {
      ref.invalidate(landListProvider);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Listing created successfully!'), backgroundColor: AppColors.success));
      context.pop();
    } else {
      final error = ref.read(createLandListingProvider).errorMessage;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error ?? 'Failed to create listing.'), backgroundColor: AppColors.error));
    }
  }

  @override
  void dispose() {
    for (final c in [_titleController, _descriptionController, _villageController, _districtController, _stateController, _areaController, _rentController, _durationController, _previousCropController]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isSubmitting = ref.watch(createLandListingProvider).isSubmitting;

    return Scaffold(
      appBar: AppBar(title: const Text('List Your Land')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _sectionLabel('Photos'),
            _photoPicker(),
            const SizedBox(height: 20),
            CustomTextField(controller: _titleController, label: 'Listing Title', validator: (v) => FormValidators.required(v)),
            const SizedBox(height: 14),
            CustomTextField(controller: _descriptionController, label: 'Description', maxLines: 4, validator: (v) => FormValidators.required(v)),
            const SizedBox(height: 14),
            CustomTextField(controller: _villageController, label: 'Village', validator: (v) => FormValidators.required(v)),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(child: CustomTextField(controller: _districtController, label: 'District', validator: (v) => FormValidators.required(v))),
              const SizedBox(width: 12),
              Expanded(child: CustomTextField(controller: _stateController, label: 'State', validator: (v) => FormValidators.required(v))),
            ]),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: _detectLocation,
              icon: const Icon(Icons.my_location),
              label: Text(_latitude == null ? 'Capture GPS Location' : 'Location captured ✓'),
            ),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(child: CustomTextField(controller: _areaController, label: 'Area (acres)', keyboardType: TextInputType.number, validator: (v) => FormValidators.positiveNumber(v))),
              const SizedBox(width: 12),
              Expanded(child: CustomTextField(controller: _rentController, label: 'Rent / Acre (₹)', keyboardType: TextInputType.number, validator: (v) => FormValidators.positiveNumber(v))),
            ]),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(child: CustomTextField(controller: _durationController, label: 'Lease Duration', keyboardType: TextInputType.number, validator: (v) => FormValidators.required(v))),
              const SizedBox(width: 12),
              Expanded(child: _dropdown('Unit', _durationUnit, ['months', 'years', 'season'], (v) => setState(() => _durationUnit = v!))),
            ]),
            const SizedBox(height: 14),
            _dropdown('Irrigation', _irrigationType, ['irrigated', 'rainfed', 'partial'], (v) => setState(() => _irrigationType = v!)),
            const SizedBox(height: 14),
            _dropdown('Water Source', _waterSource, ['borewell', 'canal', 'river', 'pond', 'rainwater', 'none'], (v) => setState(() => _waterSource = v!)),
            const SizedBox(height: 14),
            _dropdown('Soil Type', _soilType, ['alluvial', 'black', 'red', 'laterite', 'sandy', 'loamy', 'clay'], (v) => setState(() => _soilType = v!)),
            const SizedBox(height: 14),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Road Access'),
              value: _hasRoadAccess,
              onChanged: (v) => setState(() => _hasRoadAccess = v),
            ),
            const SizedBox(height: 14),
            CustomTextField(controller: _previousCropController, label: 'Previous Crop (optional)'),
            const SizedBox(height: 30),
            PrimaryButton(label: 'Submit Listing', isLoading: isSubmitting, onPressed: _submit),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(String text) => Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(text, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)));

  Widget _photoPicker() {
    return SizedBox(
      height: 90,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          ..._images.map((file) => Padding(
                padding: const EdgeInsets.only(right: 10),
                child: ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.file(file, width: 90, height: 90, fit: BoxFit.cover)),
              )),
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

  Widget _dropdown(String label, String value, List<String> options, void Function(String?) onChanged) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(labelText: label),
      items: options.map((o) => DropdownMenuItem(value: o, child: Text(o[0].toUpperCase() + o.substring(1)))).toList(),
      onChanged: onChanged,
    );
  }
}
