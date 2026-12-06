import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/utils/validators.dart';
import '../../../domain/models/models.dart';
import '../../providers/auth_provider.dart';

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  final _streetController = TextEditingController();

  String _selectedCity = AppConstants.supportedCities.first;
  late String _selectedArea;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().currentUser;
    _nameController = TextEditingController(text: user?.fullName ?? '');
    _phoneController = TextEditingController(text: user?.phone ?? '0300-1234567');
    _selectedArea = AppConstants.areasForCity(_selectedCity).first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _streetController.dispose();
    super.dispose();
  }

  Future<void> _saveAndContinue() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final auth = context.read<AuthProvider>();
    final user = auth.currentUser;
    if (user != null) {
      await auth.updateProfile(
        fullName: _nameController.text,
        email: user.email,
        phone: _phoneController.text,
      );
    }

    final newAddress = Address(
      id: 'addr_${DateTime.now().millisecondsSinceEpoch}',
      label: 'Home',
      fullName: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      city: _selectedCity,
      area: _selectedArea,
      streetAddress: _streetController.text.trim(),
      isDefault: true,
    );
    await auth.addAddress(newAddress);
    if (mounted) {
      context.go(AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final areas = AppConstants.areasForCity(_selectedCity);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Delivery Setup'),
        actions: [
          TextButton(
            onPressed: () => context.go(AppRoutes.home),
            child: const Text('Skip'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Where should we deliver?',
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: 6),
              Text(
                'Confirm your delivery details or skip to use the default Karachi address.',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (v) => Validators.validateRequired(v, 'Full name'),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Mobile Number',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
                validator: Validators.validatePakistaniPhone,
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: _selectedCity,
                decoration: const InputDecoration(
                  labelText: 'City',
                  prefixIcon: Icon(Icons.location_city_outlined),
                ),
                items: AppConstants.supportedCities
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (value) {
                  if (value == null) return;
                  setState(() {
                    _selectedCity = value;
                    _selectedArea = AppConstants.areasForCity(value).first;
                  });
                },
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: _selectedArea,
                decoration: const InputDecoration(
                  labelText: 'Area',
                  prefixIcon: Icon(Icons.map_outlined),
                ),
                items: areas
                    .map((a) => DropdownMenuItem(value: a, child: Text(a)))
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _selectedArea = value);
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _streetController,
                decoration: const InputDecoration(
                  labelText: 'Street Address',
                  hintText: 'House / Flat no., Street, Block',
                  prefixIcon: Icon(Icons.home_outlined),
                ),
                validator: (v) =>
                    Validators.validateRequired(v, 'Street address'),
              ),
              const SizedBox(height: 28),
              FilledButton(
                onPressed: _saveAndContinue,
                child: const Text('Save & Start Shopping'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
