import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/validators.dart';
import '../../../domain/models/models.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/state_views.dart';

class SavedAddressesScreen extends StatelessWidget {
  const SavedAddressesScreen({super.key});

  IconData _iconForLabel(String label) {
    switch (label.toLowerCase()) {
      case 'home':
        return Icons.home_outlined;
      case 'office':
        return Icons.work_outline;
      default:
        return Icons.location_on_outlined;
    }
  }

  void _showAddressForm(BuildContext context, {Address? existing}) {
    final auth = context.read<AuthProvider>();
    final formKey = GlobalKey<FormState>();
    final labelController = TextEditingController(text: existing?.label ?? 'Home');
    final nameController = TextEditingController(
      text: existing?.fullName ?? auth.currentUser?.fullName ?? '',
    );
    final phoneController = TextEditingController(
      text: existing?.phone ?? auth.currentUser?.phone ?? '0300-1234567',
    );
    final streetController = TextEditingController(
      text: existing?.streetAddress ?? '',
    );
    final landmarkController = TextEditingController(
      text: existing?.landmark ?? '',
    );

    String selectedCity = existing?.city ?? AppConstants.supportedCities.first;
    String selectedArea = existing?.area ??
        AppConstants.areasForCity(selectedCity).first;
    bool isDefault = existing?.isDefault ?? false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) {
          final areas = AppConstants.areasForCity(selectedCity);
          if (!areas.contains(selectedArea)) {
            selectedArea = areas.first;
          }
          return Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              0,
              16,
              MediaQuery.of(sheetContext).viewInsets.bottom + 20,
            ),
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      existing == null ? 'Add New Address' : 'Edit Address',
                      style: Theme.of(sheetContext).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: labelController,
                      decoration: const InputDecoration(
                        labelText: 'Label (e.g., Home, Office)',
                      ),
                      validator: (v) => Validators.validateRequired(v, 'Label'),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: nameController,
                      decoration: const InputDecoration(labelText: 'Full Name'),
                      validator: (v) =>
                          Validators.validateRequired(v, 'Full name'),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Pakistani Mobile Number',
                      ),
                      validator: Validators.validatePakistaniPhone,
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      initialValue: selectedCity,
                      decoration: const InputDecoration(labelText: 'City'),
                      items: AppConstants.supportedCities
                          .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                          .toList(),
                      onChanged: (value) {
                        if (value == null) return;
                        setSheetState(() {
                          selectedCity = value;
                          selectedArea = AppConstants.areasForCity(value).first;
                        });
                      },
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      initialValue: selectedArea,
                      decoration: const InputDecoration(labelText: 'Area'),
                      items: areas
                          .map((a) => DropdownMenuItem(value: a, child: Text(a)))
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setSheetState(() => selectedArea = value);
                        }
                      },
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: streetController,
                      decoration: const InputDecoration(
                        labelText: 'Street Address',
                      ),
                      validator: (v) =>
                          Validators.validateRequired(v, 'Street address'),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: landmarkController,
                      decoration: const InputDecoration(
                        labelText: 'Landmark (Optional)',
                      ),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Set as Default Address'),
                      value: isDefault,
                      onChanged: (val) => setSheetState(() => isDefault = val),
                    ),
                    const SizedBox(height: 10),
                    FilledButton(
                      onPressed: () async {
                        if (!(formKey.currentState?.validate() ?? false)) return;
                        final address = Address(
                          id: existing?.id ??
                              'addr_${DateTime.now().millisecondsSinceEpoch}',
                          label: labelController.text.trim(),
                          fullName: nameController.text.trim(),
                          phone: phoneController.text.trim(),
                          city: selectedCity,
                          area: selectedArea,
                          streetAddress: streetController.text.trim(),
                          landmark: landmarkController.text.trim(),
                          isDefault: isDefault,
                        );
                        if (existing == null) {
                          await auth.addAddress(address);
                        } else {
                          await auth.updateAddress(address);
                        }
                        if (sheetContext.mounted) Navigator.pop(sheetContext);
                      },
                      child: const Text('Save Address'),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final auth = context.watch<AuthProvider>();
    final addresses = auth.addresses;
    final activeId = auth.selectedAddress?.id;

    return Scaffold(
      appBar: AppBar(title: const Text('Saved Addresses')),
      body: addresses.isEmpty
          ? EmptyStateView(
              icon: Icons.location_off_outlined,
              title: 'No saved addresses',
              subtitle: 'Add a delivery address in Karachi, Lahore, or Islamabad.',
              actionLabel: 'Add Address',
              onAction: () => _showAddressForm(context),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
              itemCount: addresses.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final addr = addresses[index];
                final isActive = addr.id == activeId;
                return Card(
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(
                      color: isActive
                          ? AppColors.primary
                          : theme.colorScheme.outline,
                      width: isActive ? 1.5 : 1,
                    ),
                  ),
                  child: InkWell(
                    onTap: () => auth.selectAddress(addr.id),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            _iconForLabel(addr.label),
                            color: isActive
                                ? AppColors.primary
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      addr.label,
                                      style: theme.textTheme.titleSmall
                                          ?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    if (isActive) ...[
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.primaryContainer,
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          'Active',
                                          style: theme.textTheme.labelSmall
                                              ?.copyWith(
                                            color: AppColors.primaryDark,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ],
                                    if (addr.isDefault) ...[
                                      const SizedBox(width: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: theme.colorScheme
                                              .surfaceContainerHighest,
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          'Default',
                                          style: theme.textTheme.labelSmall,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${addr.fullName} • ${addr.phone}',
                                  style: theme.textTheme.bodySmall,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  addr.formattedSummary,
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          PopupMenuButton<String>(
                            onSelected: (value) async {
                              if (value == 'default') {
                                await auth.updateAddress(
                                  addr.copyWith(isDefault: true),
                                );
                              } else if (value == 'edit') {
                                _showAddressForm(context, existing: addr);
                              } else if (value == 'delete') {
                                if (addresses.length <= 1) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'At least one delivery address is required.',
                                      ),
                                    ),
                                  );
                                  return;
                                }
                                await auth.deleteAddress(addr.id);
                              }
                            },
                            itemBuilder: (context) => const [
                              PopupMenuItem(
                                value: 'default',
                                child: Text('Set as Default'),
                              ),
                              PopupMenuItem(
                                value: 'edit',
                                child: Text('Edit'),
                              ),
                              PopupMenuItem(
                                value: 'delete',
                                child: Text('Delete'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddressForm(context),
        icon: const Icon(Icons.add_location_alt_outlined),
        label: const Text('Add New Address'),
      ),
    );
  }
}
