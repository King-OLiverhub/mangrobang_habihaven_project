import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'Cart_Page.dart';
import 'Favorite_Page.dart';
import 'crud.dart';

const purple = Color(0xFF49266F);
const violet = Color(0xFF7650A8);

class AlterationsPage extends StatefulWidget {
  const AlterationsPage({super.key});

  @override
  State<AlterationsPage> createState() => _AlterationsPageState();
}

class _AlterationsPageState extends State<AlterationsPage> {
  static const purple = Color(0xFF49266F);
  static const violet = Color(0xFF7650A8);
  static const background = Color(0xFFFFF8FC);

  final _customerFormKey = GlobalKey<FormState>();
  final _measurementFormKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _searchController = TextEditingController();
  final _couponController = TextEditingController();

  int _section = 0;
  String _gender = 'Female';
  String _clothingCategory = 'Shirt';
  final Set<String> _selectedCategories = {'Shirt'};
  String _measurementUnit = 'in';
  String _searchQuery = '';
  String? _orderId;
  bool _savingOrder = false;
  bool _couponApplied = false;

  final Map<String, Map<String, TextEditingController>> _measurements = {};
  final Map<String, Set<String>> _savedMeasurements = {};
  final Map<String, int> _quantities = {};

  static const Map<String, List<String>> _measurementFields = {
    'Shirt': [
      'Neck',
      'Shoulder',
      'Chest',
      'Waist',
      'Hip',
      'Sleeve Length',
      'Shirt Length',
      'Armhole',
      'Cuff',
    ],
    'Pants': [
      'Waist',
      'Hip',
      'Thigh',
      'Knee',
      'Leg Opening',
      'Inseam',
      'Outseam',
      'Pants Length',
    ],
    'Punjabi': [
      'Chest',
      'Waist',
      'Hip',
      'Shoulder',
      'Sleeve Length',
      'Neck',
      'Body Length',
    ],
    'Pajama': ['Waist', 'Hip', 'Thigh', 'Inseam', 'Outseam', 'Pajama Length'],
    'Fotua': [
      'Chest',
      'Shoulder',
      'Waist',
      'Neck',
      'Sleeve Length',
      'Body Length',
    ],
  };

  static const List<_AlterationService> _services = [
    _AlterationService(
      name: 'Shorten Dress',
      description: 'Adjust the hem for your perfect length.',
      material: 'Dress fabric',
      price: 250,
      icon: Icons.content_cut,
      color: Color(0xFFEAC9E9),
    ),
    _AlterationService(
      name: 'Lengthen Dress',
      description: 'Add length using a matching fabric panel.',
      material: 'Matching fabric',
      price: 420,
      icon: Icons.straighten,
      color: Color(0xFFE6D9F3),
    ),
    _AlterationService(
      name: 'Adjust Waist',
      description: 'Take in or let out the waist for a better fit.',
      material: 'Dress fabric',
      price: 300,
      icon: Icons.accessibility_new,
      color: Color(0xFFF2DDE8),
    ),
    _AlterationService(
      name: 'Adjust Bust',
      description: 'Refine the bust fit and shaping.',
      material: 'Lining included',
      price: 350,
      icon: Icons.checkroom,
      color: Color(0xFFE2DDF4),
    ),
    _AlterationService(
      name: 'Adjust Hips',
      description: 'Improve comfort and fit around the hips.',
      material: 'Dress fabric',
      price: 320,
      icon: Icons.woman,
      color: Color(0xFFF0DCE2),
    ),
    _AlterationService(
      name: 'Resize Dress',
      description: 'A complete fit adjustment for your garment.',
      material: 'Dress fabric',
      price: 650,
      icon: Icons.design_services,
      color: Color(0xFFE8DDF2),
    ),
    _AlterationService(
      name: 'Sleeve Adjustment',
      description: 'Adjust sleeve length, width, or fit.',
      material: 'Dress fabric',
      price: 280,
      icon: Icons.dry_cleaning,
      color: Color(0xFFF2E0E9),
    ),
    _AlterationService(
      name: 'Neckline Adjustment',
      description: 'Reshape or refine your neckline.',
      material: 'Lining included',
      price: 380,
      icon: Icons.face_3_outlined,
      color: Color(0xFFE6DFF3),
    ),
    _AlterationService(
      name: 'Zipper Repair',
      description: 'Repair or replace a broken zipper.',
      material: 'Zipper included',
      price: 220,
      icon: Icons.linear_scale,
      color: Color(0xFFF0DCE9),
    ),
    _AlterationService(
      name: 'Button Replacement',
      description: 'Replace missing or damaged buttons.',
      material: 'Basic buttons included',
      price: 120,
      icon: Icons.radio_button_checked,
      color: Color(0xFFE6DDF1),
    ),
    _AlterationService(
      name: 'Fabric Repair',
      description: 'Mend small tears and damaged seams.',
      material: 'Matching thread',
      price: 180,
      icon: Icons.healing_outlined,
      color: Color(0xFFF0DDE8),
    ),
    _AlterationService(
      name: 'Custom Alteration',
      description: 'Tell us what your garment needs.',
      material: 'Quoted after review',
      price: 500,
      icon: Icons.auto_awesome,
      color: Color(0xFFE8DFF5),
    ),
  ];

  List<String> get _categories => _measurementFields.keys.toList();

  Map<String, TextEditingController> get _currentMeasurementControllers =>
      _measurements[_clothingCategory]!;

  List<_AlterationService> get _filteredServices {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return _services;
    return _services
        .where(
          (service) =>
              service.name.toLowerCase().contains(query) ||
              service.description.toLowerCase().contains(query) ||
              service.material.toLowerCase().contains(query),
        )
        .toList();
  }

  double get _subtotal {
    var total = 0.0;
    for (final service in _services) {
      total += service.price * (_quantities[service.name] ?? 0);
    }
    return total;
  }

  double get _additionalCharge => _subtotal > 0 ? 50 : 0;
  double get _discount => _couponApplied ? _subtotal * 0.1 : 0;
  double get _total => _subtotal + _additionalCharge - _discount;
  int get _selectedServiceCount =>
      _quantities.values.fold(0, (total, quantity) => total + quantity);

  @override
  void initState() {
    super.initState();
    for (final entry in _measurementFields.entries) {
      _measurements[entry.key] = {
        for (final field in entry.value) field: TextEditingController(),
      };
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _searchController.dispose();
    _couponController.dispose();
    for (final category in _measurements.values) {
      for (final controller in category.values) {
        controller.dispose();
      }
    }
    super.dispose();
  }

  String _money(double amount) => '₱${amount.toStringAsFixed(2)}';

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  void _toggleClothingCategory(String category) {
    if (_selectedCategories.contains(category) &&
        _selectedCategories.length == 1) {
      _showMessage('Select at least one clothing type');
      return;
    }
    setState(() {
      if (_selectedCategories.contains(category)) {
        _selectedCategories.remove(category);
        if (_clothingCategory == category) {
          _clothingCategory = _selectedCategories.first;
        }
      } else {
        _selectedCategories.add(category);
      }
      _savedMeasurements.putIfAbsent(category, () => <String>{});
    });
  }

  void _setActiveCategory(String category) {
    setState(() => _clothingCategory = category);
  }

  void _saveMeasurement() {
    if (!(_measurementFormKey.currentState?.validate() ?? false)) return;
    setState(() {
      _savedMeasurements[_clothingCategory] =
          _measurementFields[_clothingCategory]!.toSet();
    });
    _showMessage('$_clothingCategory measurements saved');
  }

  bool _validateCustomer() {
    return _customerFormKey.currentState?.validate() ?? false;
  }

  void _continueToMeasurements() {
    if (!_validateCustomer()) return;
    if (_selectedCategories.isEmpty) {
      _showMessage('Select at least one clothing type');
      return;
    }
    setState(() => _section = 1);
  }

  void _continueToServices() {
    for (final category in _selectedCategories) {
      final fields = _measurementFields[category]!;
      final saved = _savedMeasurements[category] ?? <String>{};
      if (!saved.containsAll(fields)) {
        setState(() => _clothingCategory = category);
        _showMessage('Complete and save your $category measurements');
        return;
      }
    }
    setState(() => _section = 2);
  }

  void _applyCoupon() {
    final code = _couponController.text.trim().toUpperCase();
    if (code == 'HABI10') {
      setState(() => _couponApplied = true);
      _showMessage('Coupon applied: 10% off services');
    } else {
      setState(() => _couponApplied = false);
      _showMessage('That coupon code is not valid');
    }
  }

  Future<void> _placeOrder() async {
    if (_selectedServiceCount == 0) {
      _showMessage('Select at least one alteration service');
      return;
    }
    if (_nameController.text.trim().isEmpty ||
        _phoneController.text.trim().isEmpty ||
        _addressController.text.trim().isEmpty) {
      setState(() => _section = 0);
      _showMessage('Complete your name, phone, and address before ordering');
      return;
    }
    for (final category in _selectedCategories) {
      final saved = _savedMeasurements[category] ?? <String>{};
      if (!saved.containsAll(_measurementFields[category]!)) {
        _showMessage('Save your $category measurements before ordering');
        setState(() {
          _clothingCategory = category;
          _section = 1;
        });
        return;
      }
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _showMessage('Please sign in before placing your alteration order');
      return;
    }

    setState(() => _savingOrder = true);
    try {
      final measurementValues = <String, Map<String, String>>{
        for (final category in _selectedCategories)
          category: {
            for (final entry in _measurements[category]!.entries)
              entry.key: entry.value.text.trim(),
          },
      };
      final selectedServices = _services
          .where((service) => (_quantities[service.name] ?? 0) > 0)
          .map(
            (service) => {
              'name': service.name,
              'quantity': _quantities[service.name],
              'unitPrice': service.price,
              'lineTotal': service.price * _quantities[service.name]!,
              'material': service.material,
            },
          )
          .toList();

      final id = await CrudService('alteration_orders').create({
        'userId': user.uid,
        'customerName': _nameController.text.trim(),
        'gender': _gender,
        'clothingType': _selectedCategories.join(', '),
        'clothingTypes': _selectedCategories.toList(),
        'phone': _phoneController.text.trim(),
        'address': _addressController.text.trim(),
        'measurementUnit': _measurementUnit,
        'measurements': measurementValues,
        'services': selectedServices,
        'couponCode': _couponApplied ? _couponController.text.trim() : '',
        'subtotal': _subtotal,
        'additionalCharges': _additionalCharge,
        'discount': _discount,
        'total': _total,
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      setState(() {
        _orderId = id;
        _section = 3;
      });
    } on FirebaseException catch (error) {
      _showMessage('Could not save your order: ${error.message ?? error.code}');
    } finally {
      if (mounted) setState(() => _savingOrder = false);
    }
  }

  void _showOrderDetails() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Order Details',
              style: TextStyle(
                color: purple,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            _detailRow('Order ID', _orderId ?? '-'),
            _detailRow('Customer', _nameController.text.trim()),
            _detailRow('Phone', _phoneController.text.trim()),
            _detailRow('Address', _addressController.text.trim()),
            _detailRow('Clothing type', _selectedCategories.join(', ')),
            _detailRow('Services', '$_selectedServiceCount item(s)'),
            _detailRow('Total amount', _money(_total)),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: Text(label, style: const TextStyle(color: Colors.grey)),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: purple,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Column(
          children: [
            _PageHeader(section: _section, onBack: _handleBack),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: _buildSection(),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavigation(),
    );
  }

  void _handleBack() {
    if (_section > 0 && _section < 3) {
      setState(() => _section--);
    } else if (_section == 0) {
      Navigator.pop(context);
    }
  }

  Widget _buildSection() {
    switch (_section) {
      case 0:
        return _buildCustomerSection();
      case 1:
        return _buildMeasurementSection();
      case 2:
        return _buildServicesSection();
      default:
        return _buildConfirmationSection();
    }
  }

  Widget _buildCustomerSection() {
    return Form(
      key: _customerFormKey,
      child: ListView(
        key: const ValueKey('customer-section'),
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 22),
        children: [
          const _SectionHeading(
            title: 'Customer Details',
            subtitle: 'Tell us a little about yourself.',
            icon: Icons.person_outline,
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF3EAF7),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFE7D8EC)),
            ),
            child: Column(
              children: [
                _CustomerField(
                  controller: _nameController,
                  label: 'Customer Name',
                  icon: Icons.person_outline,
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Enter your name'
                      : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _gender,
                  decoration: _inputDecoration(
                    label: 'Gender',
                    icon: Icons.wc_outlined,
                  ),
                  items: const [
                    DropdownMenuItem(value: 'Female', child: Text('Female')),
                    DropdownMenuItem(value: 'Male', child: Text('Male')),
                    DropdownMenuItem(
                      value: 'Prefer not to say',
                      child: Text('Prefer not to say'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => _gender = value);
                  },
                ),
                const SizedBox(height: 12),
                InputDecorator(
                  decoration: _inputDecoration(
                    label: 'Dress or Clothing Type',
                    icon: Icons.checkroom_outlined,
                  ),
                  child: Wrap(
                    spacing: 7,
                    runSpacing: 4,
                    children: [
                      for (final category in _categories)
                        FilterChip(
                          label: Text(category),
                          selected: _selectedCategories.contains(category),
                          onSelected: (_) => _toggleClothingCategory(category),
                          selectedColor: const Color(0xFFE7D8EC),
                          checkmarkColor: purple,
                          side: BorderSide(
                            color: _selectedCategories.contains(category)
                                ? purple
                                : const Color(0xFFE4D9E8),
                          ),
                          labelStyle: TextStyle(
                            color: _selectedCategories.contains(category)
                                ? purple
                                : Colors.black54,
                            fontSize: 11,
                            fontWeight: _selectedCategories.contains(category)
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                _CustomerField(
                  controller: _phoneController,
                  label: 'Customer Phone',
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Enter your phone number'
                      : null,
                ),
                const SizedBox(height: 12),
                _CustomerField(
                  controller: _addressController,
                  label: 'Customer Address',
                  icon: Icons.location_on_outlined,
                  maxLines: 2,
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Enter your address'
                      : null,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const _SectionHeading(
            title: 'Measurement',
            subtitle:
                'Your selected clothing types determine the measurements.',
            icon: Icons.straighten,
          ),
          const SizedBox(height: 14),
          _BodyIllustration(category: _clothingCategory),
          const SizedBox(height: 14),
          _PrimaryActionButton(
            label: 'Next: Measurements',
            icon: Icons.arrow_forward,
            onPressed: _continueToMeasurements,
          ),
        ],
      ),
    );
  }

  Widget _buildMeasurementSection() {
    final fields = _measurementFields[_clothingCategory]!;
    return Form(
      key: _measurementFormKey,
      child: ListView(
        key: const ValueKey('measurement-section'),
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 22),
        children: [
          const _SectionHeading(
            title: 'Body Measurements',
            subtitle: 'Enter each measurement carefully.',
            icon: Icons.straighten,
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _selectedCategories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = _selectedCategories.elementAt(index);
                final selected = category == _clothingCategory;
                final isSaved =
                    (_savedMeasurements[category] ?? {}).length ==
                    _measurementFields[category]!.length;
                return ChoiceChip(
                  label: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(category),
                      if (isSaved) ...[
                        const SizedBox(width: 4),
                        const Icon(Icons.check_circle, size: 14),
                      ],
                    ],
                  ),
                  selected: selected,
                  onSelected: (_) => _setActiveCategory(category),
                  selectedColor: purple,
                  backgroundColor: Colors.white,
                  side: BorderSide(
                    color: selected ? purple : const Color(0xFFE4D9E8),
                  ),
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : purple,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                  showCheckmark: false,
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          _BodyIllustration(category: _clothingCategory),
          const SizedBox(height: 12),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Enter measurements',
                  style: TextStyle(color: purple, fontWeight: FontWeight.bold),
                ),
              ),
              const Text(
                'Unit',
                style: TextStyle(color: Colors.black54, fontSize: 12),
              ),
              const SizedBox(width: 8),
              DropdownButton<String>(
                value: _measurementUnit,
                underline: const SizedBox.shrink(),
                items: const [
                  DropdownMenuItem(value: 'in', child: Text('inches')),
                  DropdownMenuItem(value: 'cm', child: Text('cm')),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _measurementUnit = value);
                },
              ),
            ],
          ),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: fields.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 2,
              mainAxisExtent: 82,
            ),
            itemBuilder: (context, index) {
              final field = fields[index];
              return TextFormField(
                controller: _currentMeasurementControllers[field],
                onChanged: (_) {
                  if (_savedMeasurements[_clothingCategory]?.isNotEmpty ??
                      false) {
                    setState(() {
                      _savedMeasurements.remove(_clothingCategory);
                    });
                  }
                },
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                ],
                decoration: _inputDecoration(
                  label: field,
                  suffix: _measurementUnit,
                ),
                validator: (value) {
                  final text = value?.trim() ?? '';
                  if (text.isEmpty) return 'Required';
                  final number = double.tryParse(text);
                  if (number == null || number <= 0) {
                    return 'Enter a valid size';
                  }
                  return null;
                },
              );
            },
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _saveMeasurement,
            icon: const Icon(Icons.save_outlined),
            label: const Text('Save Measurement'),
            style: OutlinedButton.styleFrom(
              foregroundColor: purple,
              side: const BorderSide(color: purple),
              minimumSize: const Size.fromHeight(46),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _OutlinedActionButton(
                  label: 'Back',
                  icon: Icons.arrow_back,
                  onPressed: () => setState(() => _section = 0),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: _PrimaryActionButton(
                  label: 'Next',
                  icon: Icons.arrow_forward,
                  onPressed: _continueToServices,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildServicesSection() {
    final filteredServices = _filteredServices;
    return ListView(
      key: const ValueKey('services-section'),
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 22),
      children: [
        const _SectionHeading(
          title: 'Alteration Services',
          subtitle: 'Choose the services your garment needs.',
          icon: Icons.design_services_outlined,
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _searchController,
          onChanged: (value) => setState(() => _searchQuery = value),
          decoration: _inputDecoration(
            label: 'Search alteration services',
            icon: Icons.search,
          ).copyWith(hintText: 'Search services or materials'),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            color: const Color(0xFFF3EAF7),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              const Icon(Icons.straighten, color: purple, size: 18),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  '${_selectedCategories.join(', ')} measurements are selected',
                  style: const TextStyle(
                    color: purple,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => setState(() => _section = 1),
                child: const Text('Edit Measurement'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        if (filteredServices.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'No services match your search.',
              textAlign: TextAlign.center,
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: filteredServices.length,
            itemBuilder: (context, index) {
              final service = filteredServices[index];
              return _ServiceCard(
                service: service,
                quantity: _quantities[service.name] ?? 0,
                onAdd: () => setState(() {
                  _quantities[service.name] =
                      (_quantities[service.name] ?? 0) + 1;
                }),
                onRemove: () => setState(() {
                  final quantity = _quantities[service.name] ?? 0;
                  if (quantity <= 1) {
                    _quantities.remove(service.name);
                  } else {
                    _quantities[service.name] = quantity - 1;
                  }
                }),
              );
            },
          ),
        const SizedBox(height: 8),
        _buildOrderSummary(),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _OutlinedActionButton(
                label: 'Back',
                icon: Icons.arrow_back,
                onPressed: () => setState(() => _section = 1),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: _PrimaryActionButton(
                label: _savingOrder ? 'Saving...' : 'Order Place',
                icon: Icons.shopping_bag_outlined,
                onPressed: _savingOrder ? null : _placeOrder,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildOrderSummary() {
    final selected = _services
        .where((service) => (_quantities[service.name] ?? 0) > 0)
        .toList();
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [BoxShadow(color: Color(0x10000000), blurRadius: 8)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Order Summary',
            style: TextStyle(
              color: purple,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          if (selected.isEmpty)
            const Text(
              'No alteration services selected yet.',
              style: TextStyle(color: Colors.black54, fontSize: 12),
            ),
          for (final service in selected)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${service.name} × ${_quantities[service.name]}',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                  Text(
                    _money(service.price * _quantities[service.name]!),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          const Divider(height: 18),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _couponController,
                  textCapitalization: TextCapitalization.characters,
                  decoration: _inputDecoration(
                    label: 'Coupon code',
                    icon: Icons.sell_outlined,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: _applyCoupon,
                child: Text(_couponApplied ? 'Applied' : 'I Have Coupon'),
              ),
            ],
          ),
          if (_couponApplied)
            const Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: EdgeInsets.only(top: 5),
                child: Text(
                  'HABI10 discount applied',
                  style: TextStyle(color: Colors.green, fontSize: 11),
                ),
              ),
            ),
          const SizedBox(height: 8),
          _summaryLine('Subtotal', _money(_subtotal)),
          _summaryLine('Additional charges', _money(_additionalCharge)),
          if (_couponApplied)
            _summaryLine('Coupon discount', '-${_money(_discount)}'),
          const Divider(height: 16),
          _summaryLine('Total Price', _money(_total), bold: true),
        ],
      ),
    );
  }

  Widget _summaryLine(String label, String amount, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: bold ? purple : Colors.black54,
                fontWeight: bold ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
          Text(
            amount,
            style: TextStyle(
              color: bold ? purple : Colors.black87,
              fontWeight: bold ? FontWeight.bold : FontWeight.w500,
              fontSize: bold ? 16 : 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConfirmationSection() {
    final orderId = _orderId;
    if (orderId == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return ListView(
      key: const ValueKey('confirmation-section'),
      padding: const EdgeInsets.fromLTRB(20, 32, 20, 24),
      children: [
        Center(
          child: Container(
            width: 92,
            height: 92,
            decoration: const BoxDecoration(
              color: Color(0xFFE9DDF1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check_circle, color: violet, size: 70),
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'Thank You!',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: purple,
            fontSize: 26,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Thank you so much for your purchase. You will soon be notified when we process your order.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.black54, height: 1.5),
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFFF3EAF7),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE7D8EC)),
          ),
          child: Column(
            children: [
              _confirmationLine('Order ID', orderId),
              _confirmationLine('Customer Phone', _phoneController.text.trim()),
              _confirmationLine('Total Amount', _money(_total)),
              _confirmationLine(
                'Customer Address',
                _addressController.text.trim(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _OutlinedActionButton(
          label: 'View Order Details',
          icon: Icons.receipt_long_outlined,
          onPressed: _showOrderDetails,
        ),
        const SizedBox(height: 10),
        _PrimaryActionButton(
          label: 'Shop Again',
          icon: Icons.shopping_bag_outlined,
          onPressed: () =>
              Navigator.popUntil(context, (route) => route.isFirst),
        ),
      ],
    );
  }

  Widget _confirmationLine(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(label, style: const TextStyle(color: Colors.black54)),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: purple,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavigation() {
    return NavigationBar(
      height: 68,
      selectedIndex: _section == 3 ? 0 : 1,
      backgroundColor: Colors.white,
      indicatorColor: const Color(0xFFEDE1F1),
      onDestinationSelected: (index) {
        if (index == 0) {
          Navigator.popUntil(context, (route) => route.isFirst);
        } else if (index == 2) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const FavoritePage()),
          );
        } else if (index == 3) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CartPage()),
          );
        }
      },
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home, color: purple),
          label: 'Home',
        ),
        NavigationDestination(
          icon: Icon(Icons.content_cut_outlined),
          selectedIcon: Icon(Icons.content_cut, color: purple),
          label: 'Tailor',
        ),
        NavigationDestination(
          icon: Icon(Icons.chat_bubble_outline),
          label: 'Chat',
        ),
        NavigationDestination(
          icon: Icon(Icons.shopping_cart_outlined),
          selectedIcon: Icon(Icons.shopping_cart, color: purple),
          label: 'Cart',
        ),
      ],
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    IconData? icon,
    String? suffix,
  }) {
    return InputDecoration(
      labelText: label,
      prefixIcon: icon == null ? null : Icon(icon, color: violet),
      suffixText: suffix,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE4D9E8)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE4D9E8)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: violet, width: 1.5),
      ),
    );
  }
}

class _PageHeader extends StatelessWidget {
  const _PageHeader({required this.section, required this.onBack});

  final int section;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    const labels = ['Customer', 'Measurements', 'Services', 'Complete'];
    return Container(
      color: const Color(0xFFFFF8FC),
      padding: const EdgeInsets.fromLTRB(12, 4, 16, 10),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: onBack,
                icon: const Icon(Icons.arrow_back_ios_new, color: purple),
              ),
              const Expanded(
                child: Text(
                  'Dress Alterations',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: purple,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 48),
            ],
          ),
          Row(
            children: List.generate(labels.length, (index) {
              final active = section == index;
              final completed = section > index;
              final color = active || completed
                  ? violet
                  : const Color(0xFFC7BACD);
              return Expanded(
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 12,
                      backgroundColor: color,
                      child: Text(
                        completed ? '✓' : '${index + 1}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      labels[index],
                      style: TextStyle(
                        color: color,
                        fontSize: 9,
                        fontWeight: active
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _AlterationService {
  const _AlterationService({
    required this.name,
    required this.description,
    required this.material,
    required this.price,
    required this.icon,
    required this.color,
  });

  final String name;
  final String description;
  final String material;
  final double price;
  final IconData icon;
  final Color color;
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: const Color(0xFFEDE3F3),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: const Color(0xFF60409B)),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Color(0xFF49266F),
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(color: Colors.black54, fontSize: 12),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CustomerField extends StatelessWidget {
  const _CustomerField({
    required this.controller,
    required this.label,
    required this.icon,
    required this.validator,
    this.keyboardType,
    this.maxLines = 1,
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final String? Function(String?) validator;
  final TextInputType? keyboardType;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color(0xFF7650A8)),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

class _BodyIllustration extends StatelessWidget {
  const _BodyIllustration({required this.category});

  final String category;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 170,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFECE3EF)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Icon(
                  Icons.accessibility_new_rounded,
                  size: 145,
                  color: Color(0xFFE6CFC8),
                ),
                Positioned(
                  top: 54,
                  child: Container(
                    width: 72,
                    height: 2,
                    color: const Color(0xFF9464AC),
                  ),
                ),
                Positioned(
                  top: 78,
                  child: Container(
                    width: 86,
                    height: 2,
                    color: const Color(0xFFBD6A9B),
                  ),
                ),
                Positioned(
                  top: 104,
                  child: Container(
                    width: 69,
                    height: 2,
                    color: const Color(0xFF9464AC),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$category measuring guide',
                  style: const TextStyle(
                    color: Color(0xFF49266F),
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Keep the tape comfortably snug. Measure around the body without pulling tight.',
                  style: TextStyle(
                    color: Colors.black54,
                    height: 1.3,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Chest  ·  Waist  ·  Hip',
                  style: TextStyle(
                    color: Color(0xFF7650A8),
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({
    required this.service,
    required this.quantity,
    required this.onAdd,
    required this.onRemove,
  });

  final _AlterationService service;
  final int quantity;
  final VoidCallback onAdd;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: quantity > 0
              ? const Color(0xFFBFA6CE)
              : const Color(0xFFECE3EF),
        ),
        boxShadow: const [BoxShadow(color: Color(0x0C000000), blurRadius: 6)],
      ),
      child: Row(
        children: [
          Container(
            width: 66,
            height: 66,
            decoration: BoxDecoration(
              color: service.color,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(service.icon, size: 31, color: purple),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  service.name,
                  style: const TextStyle(
                    color: purple,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  service.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.black54, fontSize: 10),
                ),
                const SizedBox(height: 3),
                Text(
                  service.material,
                  style: const TextStyle(
                    color: Color(0xFF8A698E),
                    fontSize: 10,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '₱${service.price.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: purple,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 5),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                onPressed: onAdd,
                icon: const Icon(Icons.add_circle_outline),
                color: violet,
                visualDensity: VisualDensity.compact,
                tooltip: 'Add service',
              ),
              if (quantity > 0)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    InkWell(
                      onTap: onRemove,
                      child: const Icon(
                        Icons.remove_circle_outline,
                        size: 18,
                        color: violet,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: Text(
                        '$quantity',
                        style: const TextStyle(
                          color: purple,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: onAdd,
                      child: const Icon(
                        Icons.add_circle_outline,
                        size: 18,
                        color: violet,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PrimaryActionButton extends StatelessWidget {
  const _PrimaryActionButton({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: FilledButton.icon(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: const Color(0xFF70418A),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        icon: Icon(icon, size: 18),
        label: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }
}

class _OutlinedActionButton extends StatelessWidget {
  const _OutlinedActionButton({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFF70418A),
          side: const BorderSide(color: Color(0xFF70418A)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        icon: Icon(icon, size: 17),
        label: Text(label, overflow: TextOverflow.ellipsis),
      ),
    );
  }
}
