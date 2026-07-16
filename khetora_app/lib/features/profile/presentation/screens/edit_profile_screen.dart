import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../auth/data/models/user_model.dart';
import '../../../auth/providers/auth_provider.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _villageController;
  late final TextEditingController _districtController;
  late final TextEditingController _stateController;
  late String _userType;
  bool _isSaving = false;

  static const _userTypes = ['farmer', 'land_owner', 'equipment_owner', 'buyer'];

  @override
  void initState() {
    super.initState();
    final UserModel? user = ref.read(authProvider).user;
    _nameController = TextEditingController(text: user?.fullName ?? '');
    _villageController = TextEditingController(text: user?.village ?? '');
    _districtController = TextEditingController(text: user?.district ?? '');
    _stateController = TextEditingController(text: user?.state ?? '');
    _userType = user?.userType ?? 'farmer';
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    try {
      await ref.read(authProvider.notifier).updateProfile({
        'full_name': _nameController.text.trim(),
        'village': _villageController.text.trim(),
        'district': _districtController.text.trim(),
        'state': _stateController.text.trim(),
        'user_type': _userType,
      });
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to update profile.'), backgroundColor: AppColors.error));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            CustomTextField(controller: _nameController, label: 'Full Name', validator: (v) => FormValidators.required(v)),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              value: _userType,
              decoration: const InputDecoration(labelText: 'I am a'),
              items: _userTypes.map((t) => DropdownMenuItem(value: t, child: Text(t.replaceAll('_', ' ').toUpperCase()))).toList(),
              onChanged: (v) => setState(() => _userType = v!),
            ),
            const SizedBox(height: 14),
            CustomTextField(controller: _villageController, label: 'Village'),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(child: CustomTextField(controller: _districtController, label: 'District')),
              const SizedBox(width: 12),
              Expanded(child: CustomTextField(controller: _stateController, label: 'State')),
            ]),
            const SizedBox(height: 30),
            PrimaryButton(label: 'Save Changes', isLoading: _isSaving, onPressed: _save),
          ],
        ),
      ),
    );
  }
}
