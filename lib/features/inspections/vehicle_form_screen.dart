import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/validators.dart';
import '../../models/vehicle_info.dart';
import '../../state/app_state.dart';
import 'inspection_hub_screen.dart';

class VehicleFormScreen extends StatefulWidget {
  const VehicleFormScreen({
    super.key,
    required this.appState,
  });

  final AppState appState;

  @override
  State<VehicleFormScreen> createState() => _VehicleFormScreenState();
}

class _VehicleFormScreenState extends State<VehicleFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _brandCtrl = TextEditingController();
  final _modelCtrl = TextEditingController();
  final _yearCtrl = TextEditingController();
  final _regCtrl = TextEditingController();
  final _vinCtrl = TextEditingController();
  final _odometerCtrl = TextEditingController();
  final _sellerNameCtrl = TextEditingController();
  final _sellerPhoneCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();

  String _fuelType = AppConstants.fuelTypes.first;
  String _transmission = AppConstants.transmissions.first;
  bool _saving = false;

  @override
  void dispose() {
    _brandCtrl.dispose();
    _modelCtrl.dispose();
    _yearCtrl.dispose();
    _regCtrl.dispose();
    _vinCtrl.dispose();
    _odometerCtrl.dispose();
    _sellerNameCtrl.dispose();
    _sellerPhoneCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final now = DateTime.now();
    final vehicle = VehicleInfo(
      id: 'veh_${now.microsecondsSinceEpoch}',
      brand: _brandCtrl.text.trim(),
      model: _modelCtrl.text.trim(),
      year: int.parse(_yearCtrl.text.trim()),
      regNumber: _regCtrl.text.trim().toUpperCase(),
      vin: _vinCtrl.text.trim().toUpperCase(),
      fuelType: _fuelType,
      transmission: _transmission,
      odometerKm: int.parse(_odometerCtrl.text.trim()),
      sellerName: _sellerNameCtrl.text.trim(),
      sellerPhone: _sellerPhoneCtrl.text.trim(),
      askingPrice: double.parse(_priceCtrl.text.trim()),
    );
    await widget.appState.createInspection(vehicle);
    if (!mounted) return;
    setState(() => _saving = false);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => InspectionHubScreen(appState: widget.appState),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Vehicle Information')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Vehicle Details',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _brandCtrl,
                  decoration: const InputDecoration(labelText: 'Brand / Make *'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Enter vehicle brand' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _modelCtrl,
                  decoration: const InputDecoration(labelText: 'Model / Variant *'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Enter vehicle model' : null,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _yearCtrl,
                        keyboardType: TextInputType.number,
                        decoration:
                            const InputDecoration(labelText: 'Mfg Year *'),
                        validator: (v) {
                          final year = int.tryParse(v?.trim() ?? '');
                          if (year == null || !Validators.isValidYear(year)) {
                            return 'Enter valid year';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _odometerCtrl,
                        keyboardType: TextInputType.number,
                        decoration:
                            const InputDecoration(labelText: 'Odometer (km) *'),
                        validator: (v) {
                          final km = int.tryParse(v?.trim() ?? '');
                          if (km == null || km < 0) return 'Enter valid km';
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _regCtrl,
                  textCapitalization: TextCapitalization.characters,
                  decoration:
                      const InputDecoration(labelText: 'Registration Number *'),
                  validator: (v) => (v == null || v.trim().length < 5)
                      ? 'Enter registration number'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _vinCtrl,
                  textCapitalization: TextCapitalization.characters,
                  maxLength: 17,
                  decoration:
                      const InputDecoration(labelText: 'VIN / Chassis Number (17 chars)'),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return null;
                    return Validators.isValidVin(v)
                        ? null
                        : 'VIN must be 17 valid characters (no I, O, Q)';
                  },
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _fuelType,
                        decoration:
                            const InputDecoration(labelText: 'Fuel Type'),
                        items: AppConstants.fuelTypes
                            .map((f) => DropdownMenuItem(value: f, child: Text(f)))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _fuelType = v);
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _transmission,
                        decoration:
                            const InputDecoration(labelText: 'Transmission'),
                        items: AppConstants.transmissions
                            .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _transmission = v);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  'Seller & Pricing',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _sellerNameCtrl,
                  decoration: const InputDecoration(labelText: 'Seller Name *'),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Enter seller name'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _sellerPhoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration:
                      const InputDecoration(labelText: 'Seller Phone *'),
                  validator: (v) => (v == null || !Validators.isValidPhone(v))
                      ? 'Enter a valid phone number'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _priceCtrl,
                  keyboardType: TextInputType.number,
                  decoration:
                      const InputDecoration(labelText: 'Asking Price (INR) *'),
                  validator: (v) {
                    final price = double.tryParse(v?.trim() ?? '');
                    if (price == null || price <= 0) {
                      return 'Enter a valid asking price';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: _saving ? null : _submit,
                  icon: const Icon(Icons.save_outlined),
                  label: Text(
                    _saving ? 'Saving Draft...' : 'Save & Start Inspection',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
