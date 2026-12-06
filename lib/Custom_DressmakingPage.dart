import 'package:cloudinary_public/cloudinary_public.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import 'Cart_Page.dart';
import 'Favorite_Page.dart';
import 'cloudinary_config.dart';

class CustomDressmakingPage extends StatefulWidget {
  const CustomDressmakingPage({super.key});

  @override
  State<CustomDressmakingPage> createState() => _CustomDressmakingPageState();
}

class _CustomDressmakingPageState extends State<CustomDressmakingPage> {
  static const purple = Color(0xFF49266F);
  static const violet = Color(0xFF60409B);
  static const cream = Color(0xFFF8F6FF);

  int currentStep = 0;
  int selectedSample = -1;
  int sleeveIndex = 0;
  int necklineIndex = 0;
  int lengthIndex = 4;
  int fabricIndex = 0;
  int colorIndex = 0;
  bool isUploading = false;
  bool orderSaved = false;
  Uint8List? selectedImageBytes;
  String? dressImageUrl;
  String orderReference = '';
  String fulfillment = 'Delivery';
  int customRed = 118;
  int customGreen = 84;
  int customBlue = 216;

  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();

  final sleeves = const [
    'Sleeveless',
    'Cap Sleeve',
    'Short Sleeve',
    'Long Sleeve',
    'Puff Sleeve',
    'Bell Sleeve',
  ];
  final necklines = const [
    'Sweetheart',
    'V-Neck',
    'Square Neck',
    'Round Neck',
    'Off-Shoulder',
    'Halter Neck',
  ];
  final lengths = const [
    'Mini',
    'Knee Length',
    'Midi',
    'Ankle Length',
    'Floor Length',
  ];
  final fabrics = const [
    'Satin',
    'Silk',
    'Chiffon',
    'Lace',
    'Tulle',
    'Velvet',
    'Organza',
  ];
  final dressColors = const [
    _DressColor('Lavender', Color(0xFF7654D8)),
    _DressColor('Pink', Color(0xFFF3A6C4)),
    _DressColor('White', Color(0xFFF7F5F2)),
    _DressColor('Black', Color(0xFF2C2C3A)),
    _DressColor('Red', Color(0xFFD94B62)),
    _DressColor('Blue', Color(0xFF75C6F2)),
    _DressColor('Green', Color(0xFF71C49B)),
  ];
  final sampleDesigns = const [
    _SampleDesign('Lavender Gown', Color(0xFFB69AE4), Icons.woman_2),
    _SampleDesign('Blue Evening', Color(0xFF7089C9), Icons.woman),
    _SampleDesign('Pink Ballgown', Color(0xFFE7A2B8), Icons.auto_awesome),
    _SampleDesign('White Dress', Color(0xFFECE5DF), Icons.style),
  ];

  final decorations = <String, bool>{
    'Embroidery': true,
    'Bows': false,
    'Beads': true,
    'Lace Overlay': false,
    'Ribbon Belt': false,
    'Sequins': false,
    'Floral Decorations': false,
  };

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    super.dispose();
  }

  Color get selectedColor {
    if (colorIndex == dressColors.length) {
      return Color.fromARGB(255, customRed, customGreen, customBlue);
    }
    return dressColors[colorIndex].color;
  }

  String get selectedColorName {
    if (colorIndex == dressColors.length) return 'Custom';
    return dressColors[colorIndex].name;
  }

  double get price {
    var total = 149.99;
    if (fabricIndex >= 3) total += 25;
    if (fabricIndex == 5) total += 35;
    if (lengthIndex == 4) total += 20;
    for (final entry in decorations.entries) {
      if (entry.value) {
        switch (entry.key) {
          case 'Embroidery':
            total += 18;
          case 'Bows':
            total += 12;
          case 'Beads':
            total += 15;
          case 'Lace Overlay':
            total += 25;
          case 'Ribbon Belt':
            total += 10;
          case 'Sequins':
            total += 20;
          case 'Floral Decorations':
            total += 22;
        }
      }
    }
    return total;
  }

  String get pesoPrice {
    final amount = (price * 57).round();
    final text = amount.toString();
    final formatted = text.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
    );
    return '₱$formatted';
  }

  List<String> get selectedDecorations => decorations.entries
      .where((entry) => entry.value)
      .map((entry) => entry.key)
      .toList();

  String get completionDate {
    final date = DateTime.now().add(const Duration(days: 21));
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  Future<void> _uploadDressImage() async {
    if (!CloudinaryConfig.isConfigured) {
      _showMessage('Cloudinary is not configured');
      return;
    }

    setState(() => isUploading = true);
    try {
      final image = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 90,
        maxWidth: 1600,
      );
      if (image == null) return;

      final bytes = await image.readAsBytes();
      if (!mounted) return;
      setState(() {
        selectedImageBytes = bytes;
        selectedSample = -1;
      });

      final response =
          await CloudinaryPublic(
            CloudinaryConfig.cloudName,
            CloudinaryConfig.uploadPreset,
          ).uploadFile(
            CloudinaryFile.fromFile(
              image.path,
              identifier:
                  'custom_dress_${DateTime.now().millisecondsSinceEpoch}_${image.name}',
              resourceType: CloudinaryResourceType.Image,
              folder: 'custom_dressmaking',
            ),
          );

      if (!mounted) return;
      setState(() {
        dressImageUrl = response.secureUrl;
        selectedImageBytes = null;
      });
      _showMessage('Dress picture uploaded');
    } on PlatformException catch (error) {
      _showMessage(
        'Could not open the photo picker: ${error.message ?? error.code}',
      );
    } on CloudinaryException catch (error) {
      _showMessage(
        'Cloudinary upload failed: ${error.message ?? error.statusCode}',
      );
    } on DioException catch (error) {
      _showMessage(
        'Could not connect to Cloudinary: ${error.message ?? 'Check your internet connection.'}',
      );
    } finally {
      if (mounted) setState(() => isUploading = false);
    }
  }

  void _removePhoto() {
    setState(() {
      dressImageUrl = null;
      selectedImageBytes = null;
    });
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  void _goNext() {
    if (currentStep == 0 && dressImageUrl == null && selectedSample < 0) {
      _showMessage('Please upload a dress photo or choose a sample design');
      return;
    }
    if (currentStep < 3) setState(() => currentStep++);
  }

  void _saveOrder() {
    if (nameController.text.trim().isEmpty ||
        phoneController.text.trim().isEmpty ||
        (fulfillment == 'Delivery' && addressController.text.trim().isEmpty)) {
      _showMessage('Please complete the order information');
      return;
    }

    try {
      final sampleName = selectedSample >= 0
          ? sampleDesigns[selectedSample].name
          : 'Uploaded custom dress';
      cartStore.addItem(
        CartItem(
          name: 'Custom $sampleName',
          tailor: 'Habi Haven Custom Studio',
          price: price * 57,
          quantity: 1,
          size:
              '${fabrics[fabricIndex]} · ${lengths[lengthIndex]} · $selectedColorName',
          icon: Icons.design_services,
          color: selectedColor,
          imageUrl: dressImageUrl,
        ),
      );

      setState(() {
        orderSaved = true;
        orderReference =
            'HAB-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
      });
    } catch (_) {
      setState(() => orderSaved = false);
      _showMessage('The order could not be saved. Please try again.');
    }
  }

  void _showCustomColorPicker() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final customColor = Color.fromARGB(
              255,
              customRed,
              customGreen,
              customBlue,
            );
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 18,
                bottom: MediaQuery.viewInsetsOf(context).bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Custom Color',
                    style: TextStyle(
                      color: purple,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Center(
                    child: Container(
                      width: 88,
                      height: 88,
                      decoration: BoxDecoration(
                        color: customColor,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 5),
                        boxShadow: const [
                          BoxShadow(color: Color(0x22000000), blurRadius: 8),
                        ],
                      ),
                    ),
                  ),
                  _RgbSlider(
                    label: 'Red',
                    value: customRed,
                    activeColor: Colors.red,
                    onChanged: (value) =>
                        setSheetState(() => customRed = value),
                  ),
                  _RgbSlider(
                    label: 'Green',
                    value: customGreen,
                    activeColor: Colors.green,
                    onChanged: (value) =>
                        setSheetState(() => customGreen = value),
                  ),
                  _RgbSlider(
                    label: 'Blue',
                    value: customBlue,
                    activeColor: Colors.blue,
                    onChanged: (value) =>
                        setSheetState(() => customBlue = value),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: FilledButton(
                      onPressed: () {
                        setState(() => colorIndex = dressColors.length);
                        Navigator.pop(sheetContext);
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: violet,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text('Use Custom Color'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showOrderDetails() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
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
            const SizedBox(height: 14),
            Text('Reference: $orderReference'),
            Text('Name: ${nameController.text.trim()}'),
            Text('Phone: ${phoneController.text.trim()}'),
            Text('Method: $fulfillment'),
            if (fulfillment == 'Delivery')
              Text('Address: ${addressController.text.trim()}'),
            const SizedBox(height: 10),
            Text('Fabric: ${fabrics[fabricIndex]}'),
            Text('Sleeves: ${sleeves[sleeveIndex]}'),
            Text('Neckline: ${necklines[necklineIndex]}'),
            Text('Length: ${lengths[lengthIndex]}'),
            Text('Color: $selectedColorName'),
            Text(
              'Decorations: ${selectedDecorations.isEmpty ? 'None' : selectedDecorations.join(', ')}',
            ),
            const SizedBox(height: 10),
            Text(
              'Estimated total: $pesoPrice',
              style: const TextStyle(
                color: violet,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      body: SafeArea(
        child: Column(
          children: [
            _TopBar(
              currentStep: currentStep,
              onBack: () {
                if (currentStep > 0) {
                  setState(() => currentStep--);
                } else {
                  Navigator.pop(context);
                }
              },
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                switchInCurve: Curves.easeOut,
                child: _buildCurrentStep(),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _BottomNavigation(currentStep: currentStep),
    );
  }

  Widget _buildCurrentStep() {
    switch (currentStep) {
      case 0:
        return _buildDesignStep();
      case 1:
        return _buildCustomizeStep();
      case 2:
        return _buildReviewStep();
      default:
        return _buildOrderStep();
    }
  }

  Widget _buildDesignStep() {
    return SingleChildScrollView(
      key: const ValueKey('design-step'),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _DressPreview(
            imageBytes: selectedImageBytes,
            imageUrl: dressImageUrl,
            isUploading: isUploading,
            onUpload: _uploadDressImage,
            onRemove: _removePhoto,
            height: 290,
          ),
          const SizedBox(height: 14),
          const Text(
            'Or choose a sample design',
            style: TextStyle(
              color: purple,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 112,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: sampleDesigns.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final sample = sampleDesigns[index];
                final selected = selectedSample == index;
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedSample = index;
                      dressImageUrl = null;
                      selectedImageBytes = null;
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 94,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: selected ? const Color(0xFFECE5F7) : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: selected ? violet : const Color(0xFFE7E1EC),
                        width: selected ? 2 : 1,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 64,
                          height: 70,
                          decoration: BoxDecoration(
                            color: sample.color.withValues(alpha: 0.28),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(sample.icon, size: 42, color: violet),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          _DesignSummary(
            dressName: selectedSample >= 0
                ? sampleDesigns[selectedSample].name
                : dressImageUrl != null || selectedImageBytes != null
                ? 'Your Dress'
                : 'No design selected',
            fabric: fabrics[fabricIndex],
            price: pesoPrice,
          ),
          const SizedBox(height: 12),
          _PrimaryButton(
            label: 'Next: Customize',
            icon: Icons.arrow_forward,
            onPressed: _goNext,
          ),
        ],
      ),
    );
  }

  Widget _buildCustomizeStep() {
    return SingleChildScrollView(
      key: const ValueKey('customize-step'),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _DressPreview(
            imageBytes: selectedImageBytes,
            imageUrl: dressImageUrl,
            isUploading: isUploading,
            onUpload: _uploadDressImage,
            onRemove: _removePhoto,
            height: 250,
            sampleDesign: selectedSample >= 0
                ? sampleDesigns[selectedSample]
                : null,
          ),
          const SizedBox(height: 12),
          _CustomizationCard(
            title: 'Sleeves',
            options: sleeves,
            selectedIndex: sleeveIndex,
            iconBuilder: (index) => Icons.accessibility_new,
            onSelected: (index) => setState(() => sleeveIndex = index),
          ),
          const SizedBox(height: 10),
          _CustomizationCard(
            title: 'Neckline',
            options: necklines,
            selectedIndex: necklineIndex,
            iconBuilder: (index) => Icons.face_3,
            onSelected: (index) => setState(() => necklineIndex = index),
          ),
          const SizedBox(height: 10),
          _CustomizationCard(
            title: 'Dress Length',
            options: lengths,
            selectedIndex: lengthIndex,
            iconBuilder: (index) => Icons.straighten,
            onSelected: (index) => setState(() => lengthIndex = index),
          ),
          const SizedBox(height: 10),
          _CustomizationCard(
            title: 'Fabric',
            options: fabrics,
            selectedIndex: fabricIndex,
            iconBuilder: (index) => Icons.texture,
            onSelected: (index) => setState(() => fabricIndex = index),
          ),
          const SizedBox(height: 10),
          _ColorSelector(
            colors: dressColors,
            selectedIndex: colorIndex,
            onSelected: (index) => setState(() => colorIndex = index),
            onCustom: _showCustomColorPicker,
            customColor: Color.fromARGB(
              255,
              customRed,
              customGreen,
              customBlue,
            ),
          ),
          const SizedBox(height: 10),
          _DecorationsCard(
            decorations: decorations,
            onChanged: (name, value) {
              setState(() => decorations[name] = value);
            },
          ),
          const SizedBox(height: 10),
          _PriceSummary(
            fabric: fabrics[fabricIndex],
            color: selectedColorName,
            sleeve: sleeves[sleeveIndex],
            neckline: necklines[necklineIndex],
            length: lengths[lengthIndex],
            decorations: selectedDecorations,
            price: pesoPrice,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _SecondaryButton(
                  label: 'Back',
                  icon: Icons.arrow_back,
                  onPressed: () => setState(() => currentStep--),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: _PrimaryButton(
                  label: 'Next: Review',
                  icon: Icons.arrow_forward,
                  onPressed: _goNext,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReviewStep() {
    return SingleChildScrollView(
      key: const ValueKey('review-step'),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      child: Column(
        children: [
          _DressPreview(
            imageBytes: selectedImageBytes,
            imageUrl: dressImageUrl,
            isUploading: false,
            onUpload: _uploadDressImage,
            onRemove: _removePhoto,
            height: 300,
            sampleDesign: selectedSample >= 0
                ? sampleDesigns[selectedSample]
                : null,
          ),
          const SizedBox(height: 12),
          _PriceSummary(
            fabric: fabrics[fabricIndex],
            color: selectedColorName,
            sleeve: sleeves[sleeveIndex],
            neckline: necklines[necklineIndex],
            length: lengths[lengthIndex],
            decorations: selectedDecorations,
            price: pesoPrice,
            showTitle: true,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _SecondaryButton(
                  label: 'Edit Design',
                  icon: Icons.edit_outlined,
                  onPressed: () => setState(() => currentStep = 0),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: _PrimaryButton(
                  label: 'Proceed to Order',
                  icon: Icons.arrow_forward,
                  onPressed: _goNext,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOrderStep() {
    if (orderSaved) return _buildConfirmationStep();

    return SingleChildScrollView(
      key: const ValueKey('order-step'),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Delivery or pickup',
            style: TextStyle(
              color: purple,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _FulfillmentCard(
                  label: 'Delivery',
                  icon: Icons.local_shipping_outlined,
                  selected: fulfillment == 'Delivery',
                  onTap: () => setState(() => fulfillment = 'Delivery'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _FulfillmentCard(
                  label: 'Pickup',
                  icon: Icons.storefront_outlined,
                  selected: fulfillment == 'Pickup',
                  onTap: () => setState(() => fulfillment = 'Pickup'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _OrderField(
            controller: nameController,
            label: 'Full name',
            icon: Icons.person_outline,
          ),
          const SizedBox(height: 10),
          _OrderField(
            controller: phoneController,
            label: 'Phone number',
            icon: Icons.phone_outlined,
            keyboardType: TextInputType.phone,
          ),
          if (fulfillment == 'Delivery') ...[
            const SizedBox(height: 10),
            _OrderField(
              controller: addressController,
              label: 'Delivery address',
              icon: Icons.location_on_outlined,
              maxLines: 2,
            ),
          ],
          const SizedBox(height: 12),
          _PriceSummary(
            fabric: fabrics[fabricIndex],
            color: selectedColorName,
            sleeve: sleeves[sleeveIndex],
            neckline: necklines[necklineIndex],
            length: lengths[lengthIndex],
            decorations: selectedDecorations,
            price: pesoPrice,
            showTitle: true,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _SecondaryButton(
                  label: 'Back',
                  icon: Icons.arrow_back,
                  onPressed: () => setState(() => currentStep--),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: _PrimaryButton(
                  label: 'Place Order',
                  icon: Icons.check_circle_outline,
                  onPressed: _saveOrder,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildConfirmationStep() {
    return SingleChildScrollView(
      key: const ValueKey('confirmation-step'),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      child: Column(
        children: [
          const SizedBox(height: 8),
          Container(
            width: 92,
            height: 92,
            decoration: const BoxDecoration(
              color: Color(0xFFEDE5FA),
              shape: BoxShape.circle,
            ),
            child: Container(
              margin: const EdgeInsets.all(12),
              decoration: const BoxDecoration(
                color: violet,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_rounded,
                color: Colors.white,
                size: 48,
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Your Order is Confirmed!',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: purple,
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Thank you for choosing custom dressmaking service.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 10),
          Text(
            'Order $orderReference',
            style: const TextStyle(color: violet, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 88,
                  height: 110,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: _ConfirmationImage(
                      imageUrl: dressImageUrl,
                      imageBytes: selectedImageBytes,
                      sampleDesign: selectedSample >= 0
                          ? sampleDesigns[selectedSample]
                          : null,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${fabrics[fabricIndex]} ${lengths[lengthIndex]} dress',
                        style: const TextStyle(
                          color: purple,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${sleeves[sleeveIndex]} · ${necklines[necklineIndex]}',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        selectedDecorations.isEmpty
                            ? 'No decorations'
                            : selectedDecorations.join(', '),
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        pesoPrice,
                        style: const TextStyle(
                          color: violet,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF0EBF9),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_month_outlined, color: violet),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Estimated $fulfillment Date',
                        style: const TextStyle(
                          color: purple,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        completionDate,
                        style: const TextStyle(
                          color: violet,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _SecondaryButton(
                  label: 'View Order Details',
                  icon: Icons.receipt_long_outlined,
                  onPressed: _showOrderDetails,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _PrimaryButton(
                  label: 'Continue Shopping',
                  icon: Icons.shopping_bag_outlined,
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DressColor {
  const _DressColor(this.name, this.color);

  final String name;
  final Color color;
}

class _SampleDesign {
  const _SampleDesign(this.name, this.color, this.icon);

  final String name;
  final Color color;
  final IconData icon;
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.currentStep, required this.onBack});

  final int currentStep;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    const labels = ['Design', 'Customize', 'Review', 'Order'];
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 8, 16, 8),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: onBack,
                icon: const Icon(Icons.arrow_back_ios_new_rounded),
              ),
              const Expanded(
                child: Text(
                  'Custom Dressmaking',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF49375E),
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CartPage()),
                ),
                icon: const Icon(Icons.shopping_cart_outlined),
              ),
            ],
          ),
          const Text(
            'Create your dream dress, your way',
            style: TextStyle(color: Color(0xFF7C6A91), fontSize: 12),
          ),
          const SizedBox(height: 10),
          Row(
            children: List.generate(labels.length, (index) {
              final active = index == currentStep;
              final complete = index < currentStep;
              final color = active || complete
                  ? const Color(0xFF60409B)
                  : const Color(0xFFC0B8CE);
              return Expanded(
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 13,
                      backgroundColor: color,
                      child: Text(
                        complete ? '✓' : '${index + 1}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      labels[index],
                      style: TextStyle(
                        color: color,
                        fontSize: 10,
                        fontWeight: active ? FontWeight.bold : FontWeight.w500,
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

class _DressPreview extends StatelessWidget {
  const _DressPreview({
    required this.imageBytes,
    required this.imageUrl,
    required this.isUploading,
    required this.onUpload,
    required this.onRemove,
    required this.height,
    this.sampleDesign,
  });

  final Uint8List? imageBytes;
  final String? imageUrl;
  final bool isUploading;
  final VoidCallback onUpload;
  final VoidCallback onRemove;
  final double height;
  final _SampleDesign? sampleDesign;

  @override
  Widget build(BuildContext context) {
    final hasImage = imageBytes != null || imageUrl != null;
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFEDEAF7),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white, width: 5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: hasImage
          ? Stack(
              fit: StackFit.expand,
              children: [
                if (imageBytes != null)
                  Image.memory(imageBytes!, fit: BoxFit.contain)
                else
                  Image.network(
                    imageUrl!,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => const Icon(
                      Icons.broken_image_outlined,
                      size: 70,
                      color: Color(0xFF8D8299),
                    ),
                  ),
                Positioned(
                  right: 10,
                  bottom: 10,
                  child: Row(
                    children: [
                      _PreviewAction(
                        icon: Icons.delete_outline,
                        label: 'Remove',
                        onPressed: onRemove,
                      ),
                      const SizedBox(width: 8),
                      _PreviewAction(
                        icon: Icons.swap_horiz,
                        label: isUploading ? 'Uploading...' : 'Replace',
                        onPressed: isUploading ? null : onUpload,
                        loading: isUploading,
                      ),
                    ],
                  ),
                ),
              ],
            )
          : sampleDesign != null
          ? Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 150,
                  height: 160,
                  decoration: BoxDecoration(
                    color: sampleDesign!.color.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Icon(
                    sampleDesign!.icon,
                    size: 104,
                    color: const Color(0xFF60409B),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  sampleDesign!.name,
                  style: const TextStyle(
                    color: Color(0xFF49375E),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            )
          : Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 88,
                  height: 88,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.add_photo_alternate_outlined,
                    size: 44,
                    color: Color(0xFF60409B),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Upload Your Dress Photo',
                  style: TextStyle(
                    color: Color(0xFF49375E),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                FilledButton.icon(
                  onPressed: isUploading ? null : onUpload,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF60409B),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  icon: isUploading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.photo_library_outlined),
                  label: Text(isUploading ? 'Uploading...' : 'Choose Photo'),
                ),
              ],
            ),
    );
  }
}

class _PreviewAction extends StatelessWidget {
  const _PreviewAction({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.loading = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF60409B),
        padding: const EdgeInsets.symmetric(horizontal: 10),
      ),
      icon: loading
          ? const SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Icon(icon, size: 16),
      label: Text(label, style: const TextStyle(fontSize: 11)),
    );
  }
}

class _DesignSummary extends StatelessWidget {
  const _DesignSummary({
    required this.dressName,
    required this.fabric,
    required this.price,
  });

  final String dressName;
  final String fabric;
  final String price;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: const Color(0xFFF0EBF9),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.checkroom, color: Color(0xFF60409B)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Design Summary',
                  style: TextStyle(
                    color: Color(0xFF49375E),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '$dressName · $fabric',
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ),
          Text(
            price,
            style: const TextStyle(
              color: Color(0xFF60409B),
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _CustomizationCard extends StatelessWidget {
  const _CustomizationCard({
    required this.title,
    required this.options,
    required this.selectedIndex,
    required this.iconBuilder,
    required this.onSelected,
  });

  final String title;
  final List<String> options;
  final int selectedIndex;
  final IconData Function(int) iconBuilder;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFF49375E),
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(options.length, (index) {
              final selected = selectedIndex == index;
              return InkWell(
                onTap: () => onSelected(index),
                borderRadius: BorderRadius.circular(12),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? const Color(0xFFECE5F7)
                        : const Color(0xFFF7F5FA),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: selected
                          ? const Color(0xFF60409B)
                          : const Color(0xFFE8E3EE),
                      width: selected ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        iconBuilder(index),
                        size: 16,
                        color: selected ? const Color(0xFF60409B) : Colors.grey,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        options[index],
                        style: TextStyle(
                          color: selected
                              ? const Color(0xFF60409B)
                              : const Color(0xFF77717F),
                          fontSize: 11,
                          fontWeight: selected
                              ? FontWeight.bold
                              : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _ColorSelector extends StatelessWidget {
  const _ColorSelector({
    required this.colors,
    required this.selectedIndex,
    required this.onSelected,
    required this.onCustom,
    required this.customColor,
  });

  final List<_DressColor> colors;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final VoidCallback onCustom;
  final Color customColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Colors',
            style: TextStyle(
              color: Color(0xFF49375E),
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 9,
            runSpacing: 9,
            children: [
              for (var index = 0; index < colors.length; index++)
                GestureDetector(
                  onTap: () => onSelected(index),
                  child: Column(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: colors[index].color,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: selectedIndex == index
                                ? const Color(0xFF60409B)
                                : Colors.white,
                            width: selectedIndex == index ? 3 : 2,
                          ),
                          boxShadow: const [
                            BoxShadow(color: Color(0x22000000), blurRadius: 3),
                          ],
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        colors[index].name,
                        style: const TextStyle(fontSize: 9),
                      ),
                    ],
                  ),
                ),
              GestureDetector(
                onTap: onCustom,
                child: Column(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        gradient: const SweepGradient(
                          colors: [
                            Colors.red,
                            Colors.yellow,
                            Colors.green,
                            Colors.blue,
                            Colors.purple,
                            Colors.red,
                          ],
                        ),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: selectedIndex == colors.length
                              ? const Color(0xFF60409B)
                              : Colors.white,
                          width: selectedIndex == colors.length ? 3 : 2,
                        ),
                      ),
                    ),
                    const SizedBox(height: 3),
                    const Text('Custom', style: TextStyle(fontSize: 9)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DecorationsCard extends StatelessWidget {
  const _DecorationsCard({required this.decorations, required this.onChanged});

  final Map<String, bool> decorations;
  final void Function(String, bool) onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Decorations',
            style: TextStyle(
              color: Color(0xFF49375E),
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          for (final entry in decorations.entries)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              visualDensity: const VisualDensity(vertical: -2),
              value: entry.value,
              onChanged: (value) => onChanged(entry.key, value),
              activeThumbColor: const Color(0xFF60409B),
              title: Text(
                entry.key,
                style: const TextStyle(color: Color(0xFF49375E), fontSize: 12),
              ),
              secondary: Icon(
                _decorationIcon(entry.key),
                size: 18,
                color: const Color(0xFF60409B),
              ),
            ),
        ],
      ),
    );
  }

  IconData _decorationIcon(String name) {
    switch (name) {
      case 'Embroidery':
        return Icons.local_florist_outlined;
      case 'Bows':
        return Icons.card_giftcard;
      case 'Beads':
        return Icons.auto_awesome;
      case 'Lace Overlay':
        return Icons.texture;
      case 'Ribbon Belt':
        return Icons.format_align_center;
      case 'Sequins':
        return Icons.blur_circular;
      default:
        return Icons.filter_vintage_outlined;
    }
  }
}

class _PriceSummary extends StatelessWidget {
  const _PriceSummary({
    required this.fabric,
    required this.color,
    required this.sleeve,
    required this.neckline,
    required this.length,
    required this.decorations,
    required this.price,
    this.showTitle = false,
  });

  final String fabric;
  final String color;
  final String sleeve;
  final String neckline;
  final String length;
  final List<String> decorations;
  final String price;
  final bool showTitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Color(0x10000000), blurRadius: 8)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showTitle)
            const Padding(
              padding: EdgeInsets.only(bottom: 10),
              child: Text(
                'Your Design Review',
                style: TextStyle(
                  color: Color(0xFF49375E),
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          _SummaryRow(icon: Icons.texture, label: 'Fabric', value: fabric),
          _SummaryRow(
            icon: Icons.palette_outlined,
            label: 'Color',
            value: color,
          ),
          _SummaryRow(
            icon: Icons.accessibility_new,
            label: 'Sleeves',
            value: sleeve,
          ),
          _SummaryRow(
            icon: Icons.face_3_outlined,
            label: 'Neckline',
            value: neckline,
          ),
          _SummaryRow(icon: Icons.straighten, label: 'Length', value: length),
          _SummaryRow(
            icon: Icons.auto_awesome,
            label: 'Details',
            value: decorations.isEmpty ? 'None' : decorations.join(', '),
          ),
          const Divider(height: 18),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Estimated Price',
                  style: TextStyle(
                    color: Color(0xFF49375E),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                price,
                style: const TextStyle(
                  color: Color(0xFF60409B),
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 15, color: const Color(0xFF60409B)),
          const SizedBox(width: 7),
          SizedBox(
            width: 72,
            child: Text(
              label,
              style: const TextStyle(color: Color(0xFF77717F), fontSize: 12),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: Color(0xFF49375E),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FulfillmentCard extends StatelessWidget {
  const _FulfillmentCard({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        height: 80,
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFECE5F7) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? const Color(0xFF60409B) : const Color(0xFFE7E1EC),
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: const Color(0xFF60409B)),
            const SizedBox(height: 5),
            Text(
              label,
              style: TextStyle(
                color: selected
                    ? const Color(0xFF60409B)
                    : const Color(0xFF77717F),
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderField extends StatelessWidget {
  const _OrderField({
    required this.controller,
    required this.label,
    required this.icon,
    this.keyboardType,
    this.maxLines = 1,
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final TextInputType? keyboardType;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color(0xFF60409B)),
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

class _RgbSlider extends StatelessWidget {
  const _RgbSlider({
    required this.label,
    required this.value,
    required this.activeColor,
    required this.onChanged,
  });

  final String label;
  final int value;
  final Color activeColor;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 52,
          child: Text('$label $value', style: const TextStyle(fontSize: 12)),
        ),
        Expanded(
          child: Slider(
            value: value.toDouble(),
            min: 0,
            max: 255,
            divisions: 255,
            activeColor: activeColor,
            onChanged: (value) => onChanged(value.round()),
          ),
        ),
      ],
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({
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
      child: FilledButton.icon(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: const Color(0xFF60409B),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
        icon: Icon(icon, size: 18),
        label: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }
}

class _SecondaryButton extends StatelessWidget {
  const _SecondaryButton({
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
          foregroundColor: const Color(0xFF60409B),
          side: const BorderSide(color: Color(0xFF60409B)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
        icon: Icon(icon, size: 18),
        label: Text(
          label,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

class _ConfirmationImage extends StatelessWidget {
  const _ConfirmationImage({
    required this.imageUrl,
    required this.imageBytes,
    required this.sampleDesign,
  });

  final String? imageUrl;
  final Uint8List? imageBytes;
  final _SampleDesign? sampleDesign;

  @override
  Widget build(BuildContext context) {
    if (imageBytes != null) {
      return Image.memory(imageBytes!, fit: BoxFit.cover);
    }
    if (imageUrl != null) {
      return Image.network(
        imageUrl!,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => const Icon(Icons.broken_image_outlined),
      );
    }
    if (sampleDesign != null) {
      return ColoredBox(
        color: sampleDesign!.color.withValues(alpha: 0.35),
        child: Icon(
          sampleDesign!.icon,
          size: 58,
          color: const Color(0xFF60409B),
        ),
      );
    }
    return const ColoredBox(
      color: Color(0xFFF0EBF9),
      child: Icon(Icons.checkroom, color: Color(0xFF60409B)),
    );
  }
}

class _BottomNavigation extends StatelessWidget {
  const _BottomNavigation({required this.currentStep});

  final int currentStep;

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      height: 68,
      selectedIndex: 1,
      backgroundColor: Colors.white,
      indicatorColor: const Color(0xFFEDE1F1),
      onDestinationSelected: (index) {
        if (index == 0) Navigator.pop(context);
        if (index == 2) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const FavoritePage()),
          );
        }
        if (index == 3) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CartPage()),
          );
        }
      },
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home, color: Color(0xFF60409B)),
          label: 'Home',
        ),
        NavigationDestination(
          icon: Icon(Icons.checkroom_outlined),
          selectedIcon: Icon(Icons.checkroom, color: Color(0xFF60409B)),
          label: 'Custom Dress',
        ),
        NavigationDestination(
          icon: Icon(Icons.favorite_border),
          selectedIcon: Icon(Icons.favorite, color: Color(0xFF60409B)),
          label: 'Favorites',
        ),
        NavigationDestination(
          icon: Icon(Icons.shopping_bag_outlined),
          selectedIcon: Icon(Icons.shopping_bag, color: Color(0xFF60409B)),
          label: 'Cart',
        ),
      ],
    );
  }
}
