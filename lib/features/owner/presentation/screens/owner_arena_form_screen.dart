import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:your_arena/core/routes/app_routes.dart';
import 'package:your_arena/core/theme/app_colors.dart';
import 'package:your_arena/core/utils/sport_utils.dart';
import 'package:your_arena/features/owner/presentation/controllers/owner_controller.dart';
import 'package:your_arena/shared/mock/mock_data.dart' hide sportIcon;
import 'package:your_arena/shared/widgets/app_button.dart';

/// Multi-step arena registration form.
/// Step 0: Basic Info  |  Step 1: Photos  |  Step 2: Courts  |  Step 3: Payment  |  Step 4: Review
class OwnerArenaFormScreen extends StatefulWidget {
  const OwnerArenaFormScreen({super.key});

  @override
  State<OwnerArenaFormScreen> createState() => _OwnerArenaFormScreenState();
}

class _OwnerArenaFormScreenState extends State<OwnerArenaFormScreen> {
  late final OwnerController _ctrl;
  int _step = 0;
  bool _submitted = false;

  // Step 0 controllers
  final _nameCtrl = TextEditingController();
  final _areaCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  String _city = 'Karachi';
  int _openHour = 6;
  int _closeHour = 22;

  // Step 1 — arena photos (min 3, max 10)
  final _images = <XFile>[];
  final _imagePicker = ImagePicker();

  // Step 2 — courts being added
  final _courtNameCtrl = TextEditingController();
  String _courtSport = 'Cricket';
  String _courtSurface = 'Artificial Turf';
  final _courtPriceCtrl = TextEditingController();
  final _courtCapCtrl = TextEditingController();
  bool _courtIndoor = false;
  final _courts = <MockCourt>[];

  // Step 3 — payment
  final _jazzCtrl = TextEditingController();
  final _accountCtrl = TextEditingController();

  static const _cities = [
    'Karachi',
    'Lahore',
    'Islamabad',
    'Faisalabad',
    'Rawalpindi',
    'Multan',
    'Peshawar',
    'Quetta'
  ];
  static const _sports = [
    'Cricket',
    'Football',
    'Padel',
    'Badminton',
    'Squash',
    'Basketball',
    'Volleyball'
  ];
  static const _surfaces = [
    'Artificial Turf',
    'Grass',
    'Hardwood',
    'Concrete',
    'Clay'
  ];
  static const _facilities = [
    'Parking',
    'Changing Rooms',
    'Cafeteria',
    'Floodlights',
    'AC',
    'First Aid',
    'Scoreboard',
    'Coaching',
    'Drinking Water'
  ];

  final _selectedFacilities = <String>{};

  @override
  void initState() {
    super.initState();
    _ctrl = Get.find<OwnerController>();
  }

  @override
  void dispose() {
    for (final c in [
      _nameCtrl,
      _areaCtrl,
      _addressCtrl,
      _descCtrl,
      _courtNameCtrl,
      _courtPriceCtrl,
      _courtCapCtrl,
      _jazzCtrl,
      _accountCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_submitted) return _buildSuccessScreen(context);
    return _buildFormScaffold(context);
  }

  // ── Success screen (replaces form after submission) ───────────────────────

  Widget _buildSuccessScreen(BuildContext context) => Scaffold(
        backgroundColor: AppColors.darkBg,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Spacer(),

                // Icon
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColors.primary.withValues(alpha: 0.2),
                        AppColors.accent.withValues(alpha: 0.2),
                      ],
                    ),
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.4),
                        width: 2),
                  ),
                  child: const Icon(Icons.pending_actions_rounded,
                      color: AppColors.primary, size: 48),
                ),
                const SizedBox(height: 28),

                const Text(
                  'Arena Submitted!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: AppColors.darkTextPrimary),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Your arena is now under review.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Our admin team will verify your details and approve your listing within 24 hours. '
                  "You'll receive a notification once it's live.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      color: AppColors.darkTextSecondary,
                      height: 1.6),
                ),
                const SizedBox(height: 32),

                // What happens next
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.darkCard,
                    borderRadius: BorderRadius.circular(16),
                    border:
                        Border.all(color: AppColors.darkBorder, width: 0.5),
                  ),
                  child: Column(children: [
                    _StatusStep(
                      icon: Icons.check_circle_rounded,
                      color: const Color(0xFF10B981),
                      label: 'Submitted',
                      sublabel: 'Just now',
                      done: true,
                    ),
                    _StatusStep(
                      icon: Icons.manage_search_rounded,
                      color: AppColors.warning,
                      label: 'Under Review',
                      sublabel: 'Admin is verifying your details',
                      done: false,
                    ),
                    _StatusStep(
                      icon: Icons.rocket_launch_rounded,
                      color: AppColors.primary,
                      label: 'Go Live',
                      sublabel: 'Customers can book your courts',
                      done: false,
                      isLast: true,
                    ),
                  ]),
                ),

                const Spacer(),

                // CTA
                AppButton(
                  label: 'Back to Dashboard',
                  onTap: () => Get.until(
                      (route) => route.settings.name == AppRoutes.ownerMain),
                  icon: Icons.dashboard_rounded,
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      );

  Widget _buildFormScaffold(BuildContext context) => Scaffold(
        backgroundColor: AppColors.darkBg,
        appBar: AppBar(
          backgroundColor: AppColors.darkBg,
          title: Text(_stepTitle),
          leading: GestureDetector(
            onTap: _step == 0 ? Get.back : () => setState(() => _step--),
            child: const Icon(Icons.arrow_back_rounded),
          ),
        ),
        body: Column(
          children: [
            _ProgressBar(step: _step, total: 5),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: KeyedSubtree(
                    key: ValueKey(_step),
                    child: _buildStep(),
                  ),
                ),
              ),
            ),

            // Next / Submit button
            Container(
              padding: EdgeInsets.fromLTRB(
                  16, 12, 16, MediaQuery.of(context).padding.bottom + 12),
              decoration: const BoxDecoration(
                color: AppColors.darkNavBar,
                border: Border(
                    top: BorderSide(color: AppColors.darkBorder, width: 0.5)),
              ),
              child: Obx(() => AppButton(
                    label: _step < 4 ? 'Next' : 'Submit for Approval',
                    onTap: _step < 4 ? _nextStep : _submit,
                    isLoading: _ctrl.isSubmittingArena.value,
                    icon: _step < 4
                        ? Icons.arrow_forward_rounded
                        : Icons.send_rounded,
                  )),
            ),
          ],
        ),
      );

  String get _stepTitle {
    switch (_step) {
      case 0:
        return 'Basic Info';
      case 1:
        return 'Arena Photos';
      case 2:
        return 'Add Courts';
      case 3:
        return 'Payment Details';
      default:
        return 'Review & Submit';
    }
  }

  Widget _buildStep() {
    switch (_step) {
      case 0:
        return _buildBasicInfo();
      case 1:
        return _buildPhotos();
      case 2:
        return _buildCourts();
      case 3:
        return _buildPayment();
      default:
        return _buildReview();
    }
  }

  // ── Step 0: Basic info ────────────────────────────────────────────────────

  Widget _buildBasicInfo() =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _label('Arena Name *'),
        _field(_nameCtrl, 'e.g. Champions Cricket Ground'),
        const SizedBox(height: 16),
        _label('City *'),
        _Dropdown(
          value: _city,
          items: _cities,
          onChanged: (v) => setState(() => _city = v),
        ),
        const SizedBox(height: 16),
        _label('Area / Locality *'),
        _field(_areaCtrl, 'e.g. DHA Phase 5'),
        const SizedBox(height: 16),
        _label('Full Address'),
        _field(_addressCtrl, 'Street, sector, landmark...'),
        const SizedBox(height: 16),
        _label('Description'),
        TextField(
          controller: _descCtrl,
          maxLines: 4,
          style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 13,
              color: AppColors.darkTextPrimary),
          decoration: _inputDec('Tell customers about your arena...'),
        ),
        const SizedBox(height: 16),
        _label('Operating Hours'),
        Row(children: [
          Expanded(
              child: _HourPicker(
            label: 'Open',
            value: _openHour,
            onChanged: (v) => setState(() => _openHour = v),
          )),
          const SizedBox(width: 12),
          Expanded(
              child: _HourPicker(
            label: 'Close',
            value: _closeHour,
            onChanged: (v) => setState(() => _closeHour = v),
          )),
        ]),
        const SizedBox(height: 16),
        _label('Facilities'),
        Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _facilities.map((f) {
              final sel = _selectedFacilities.contains(f);
              return GestureDetector(
                onTap: () => setState(() => sel
                    ? _selectedFacilities.remove(f)
                    : _selectedFacilities.add(f)),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: sel
                        ? AppColors.accent.withValues(alpha: 0.15)
                        : AppColors.darkCard,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: sel ? AppColors.accent : AppColors.darkBorder),
                  ),
                  child: Text(f,
                      style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 12,
                          color: sel
                              ? AppColors.accent
                              : AppColors.darkTextSecondary,
                          fontWeight: sel ? FontWeight.w600 : FontWeight.w400)),
                ),
              );
            }).toList()),
      ]);

  // ── Step 1: Photos ────────────────────────────────────────────────────────

  Widget _buildPhotos() =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
          ),
          child: const Row(children: [
            Icon(Icons.photo_library_rounded,
                color: AppColors.primary, size: 18),
            SizedBox(width: 10),
            Expanded(
                child: Text(
              'Upload 3–10 photos of your arena. These are shown to customers on your listing.',
              style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  color: AppColors.darkTextSecondary,
                  height: 1.5),
            )),
          ]),
        ),
        const SizedBox(height: 20),
        Row(children: [
          Text('Photos (${_images.length}/10)',
              style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.darkTextPrimary)),
          const Spacer(),
          if (_images.isEmpty)
            const Text('* Min 3 required',
                style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 11,
                    color: AppColors.error))
          else if (_images.length < 3)
            Text('* Add ${3 - _images.length} more',
                style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 11,
                    color: AppColors.error))
          else
            Row(children: [
              const Icon(Icons.check_circle_rounded,
                  size: 14, color: Color(0xFF10B981)),
              const SizedBox(width: 4),
              Text(
                  '${_images.length} photo${_images.length == 1 ? '' : 's'} added',
                  style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11,
                      color: Color(0xFF10B981))),
            ]),
        ]),
        const SizedBox(height: 12),
        if (_images.isNotEmpty) ...[
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 1,
            ),
            itemCount: _images.length,
            itemBuilder: (_, i) => Stack(
              fit: StackFit.expand,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.file(File(_images[i].path), fit: BoxFit.cover),
                ),
                // Cover badge on first image
                if (i == 0)
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.85),
                        borderRadius: const BorderRadius.only(
                          bottomLeft: Radius.circular(10),
                          bottomRight: Radius.circular(10),
                        ),
                      ),
                      child: const Text('Cover',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: Colors.white)),
                    ),
                  ),
                // Remove button
                Positioned(
                  top: 4,
                  right: 4,
                  child: GestureDetector(
                    onTap: () => setState(() => _images.removeAt(i)),
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        color: AppColors.error,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.close_rounded,
                          size: 13, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          const Text('Tip: First photo is used as the cover image.',
              style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 11,
                  color: AppColors.darkTextHint)),
          const SizedBox(height: 16),
        ],
        if (_images.length < 10)
          OutlinedButton.icon(
            onPressed: _pickImages,
            icon: const Icon(Icons.add_photo_alternate_rounded),
            label: Text(_images.isEmpty ? 'Add Photos' : 'Add More Photos',
                style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    fontWeight: FontWeight.w600)),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.accent,
              side: const BorderSide(color: AppColors.accent),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              minimumSize: const Size(double.infinity, 48),
            ),
          ),
      ]);

  Future<void> _pickImages() async {
    final remaining = 10 - _images.length;
    final picked = await _imagePicker.pickMultiImage(limit: remaining);
    if (picked.isNotEmpty) {
      setState(() => _images.addAll(picked.take(remaining)));
    }
  }

  // ── Step 2: Courts ────────────────────────────────────────────────────────

  Widget _buildCourts() =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (_courts.isNotEmpty) ...[
          const Text('Added Courts',
              style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.darkTextPrimary)),
          const SizedBox(height: 10),
          ..._courts.asMap().entries.map((e) => _AddedCourtTile(
                court: e.value,
                onRemove: () => setState(() => _courts.removeAt(e.key)),
              )),
          const SizedBox(height: 20),
          const Divider(color: AppColors.darkBorder),
          const SizedBox(height: 16),
        ],
        const Text('Add a Court',
            style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.darkTextPrimary)),
        const SizedBox(height: 12),
        _label('Court Name *'),
        _field(_courtNameCtrl, 'e.g. Main Ground, Padel Court A'),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                _label('Sport *'),
                _Dropdown(
                    value: _courtSport,
                    items: _sports,
                    onChanged: (v) => setState(() => _courtSport = v)),
              ])),
          const SizedBox(width: 12),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                _label('Surface *'),
                _Dropdown(
                    value: _courtSurface,
                    items: _surfaces,
                    onChanged: (v) => setState(() => _courtSurface = v)),
              ])),
        ]),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                _label('Price / hr (PKR) *'),
                _field(_courtPriceCtrl, '2500', number: true),
              ])),
          const SizedBox(width: 12),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                _label('Max Players *'),
                _field(_courtCapCtrl, '10', number: true),
              ])),
        ]),
        const SizedBox(height: 16),
        Row(children: [
          Switch(
            value: _courtIndoor,
            activeColor: AppColors.accent,
            onChanged: (v) => setState(() => _courtIndoor = v),
          ),
          const SizedBox(width: 8),
          Text(_courtIndoor ? 'Indoor Court' : 'Outdoor Court',
              style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  color: AppColors.darkTextSecondary)),
        ]),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          onPressed: _addCourt,
          icon: const Icon(Icons.add_rounded),
          label: const Text('Add This Court',
              style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  fontWeight: FontWeight.w600)),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.accent,
            side: const BorderSide(color: AppColors.accent),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            minimumSize: const Size(double.infinity, 48),
          ),
        ),
        if (_courts.isEmpty) ...[
          const SizedBox(height: 12),
          const Text('* At least one court is required',
              style: TextStyle(
                  fontFamily: 'Poppins', fontSize: 11, color: AppColors.error)),
        ],
      ]);

  void _addCourt() {
    if (_courtNameCtrl.text.trim().isEmpty) {
      _snack('Enter court name');
      return;
    }
    final price = double.tryParse(_courtPriceCtrl.text) ?? 0;
    if (price <= 0) {
      _snack('Enter valid price');
      return;
    }
    setState(() {
      _courts.add(MockCourt(
        id: 'new_${DateTime.now().millisecondsSinceEpoch}',
        name: _courtNameCtrl.text.trim(),
        sport: _courtSport,
        pricePerHour: price,
        capacity: int.tryParse(_courtCapCtrl.text) ?? 10,
        surface: _courtSurface,
        isIndoor: _courtIndoor,
      ));
      _courtNameCtrl.clear();
      _courtPriceCtrl.clear();
      _courtCapCtrl.clear();
    });
  }

  // ── Step 3: Payment ───────────────────────────────────────────────────────

  Widget _buildPayment() =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
          ),
          child: const Text(
            'Customers pay 40% advance via JazzCash to this number. '
            'Provide the number where you want to receive payments.',
            style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12,
                color: AppColors.darkTextSecondary,
                height: 1.5),
          ),
        ),
        const SizedBox(height: 20),
        _label('JazzCash / EasyPaisa Number *'),
        _field(_jazzCtrl, '03XX-XXXXXXX', number: true),
        const SizedBox(height: 16),
        _label('Account Title *'),
        _field(_accountCtrl, 'Name on the account'),
      ]);

  // ── Step 4: Review ────────────────────────────────────────────────────────

  Widget _buildReview() =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _ReviewSection(
          title: 'Arena',
          rows: [
            ('Name', _nameCtrl.text),
            ('Location', '${_areaCtrl.text}, $_city'),
            ('Hours', '${_openHour}:00 – ${_closeHour}:00'),
            (
              'Facilities',
              _selectedFacilities.isEmpty
                  ? 'None selected'
                  : _selectedFacilities.join(', ')
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Photo preview strip
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.darkCard,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.darkBorder, width: 0.5),
          ),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('PHOTOS',
                style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkTextHint,
                    letterSpacing: 0.5)),
            const SizedBox(height: 10),
            SizedBox(
              height: 72,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _images.length,
                itemBuilder: (_, i) => Container(
                  margin: const EdgeInsets.only(right: 8),
                  width: 72,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    image: DecorationImage(
                      image: FileImage(File(_images[i].path)),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text('${_images.length} photo${_images.length == 1 ? '' : 's'}',
                style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.darkTextPrimary)),
          ]),
        ),
        const SizedBox(height: 12),

        _ReviewSection(
          title: 'Courts (${_courts.length})',
          rows: _courts
              .map((c) => (
                    '${c.name}',
                    '${c.sport} · PKR ${c.pricePerHour.toStringAsFixed(0)}/hr'
                  ))
              .toList(),
        ),
        const SizedBox(height: 12),
        _ReviewSection(
          title: 'Payment',
          rows: [
            ('JazzCash', _jazzCtrl.text),
            ('Account', _accountCtrl.text),
          ],
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.warning.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(12),
            border:
                Border.all(color: AppColors.warning.withValues(alpha: 0.25)),
          ),
          child: const Row(children: [
            Icon(Icons.info_outline_rounded,
                color: AppColors.warning, size: 16),
            SizedBox(width: 8),
            Expanded(
                child: Text(
              'After submission, admin will review and approve your arena within 24 hours.',
              style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 11,
                  color: AppColors.darkTextSecondary,
                  height: 1.4),
            )),
          ]),
        ),
      ]);

  // ── Navigation helpers ────────────────────────────────────────────────────

  void _nextStep() {
    if (_step == 0) {
      if (_nameCtrl.text.trim().isEmpty) {
        _snack('Arena name required');
        return;
      }
      if (_areaCtrl.text.trim().isEmpty) {
        _snack('Area required');
        return;
      }
      _ctrl.newArenaName.value = _nameCtrl.text.trim();
      _ctrl.newArenaCity.value = _city;
      _ctrl.newArenaArea.value = _areaCtrl.text.trim();
      _ctrl.newArenaAddress.value = _addressCtrl.text.trim();
      _ctrl.newArenaDesc.value = _descCtrl.text.trim();
      _ctrl.newArenaOpenHour.value = _openHour;
      _ctrl.newArenaCloseHour.value = _closeHour;
    }
    if (_step == 1 && _images.length < 3) {
      _snack('Upload at least 3 photos');
      return;
    }
    if (_step == 2 && _courts.isEmpty) {
      _snack('Add at least one court');
      return;
    }
    if (_step == 3) {
      if (_jazzCtrl.text.trim().isEmpty) {
        _snack('JazzCash number required');
        return;
      }
      if (_accountCtrl.text.trim().isEmpty) {
        _snack('Account title required');
        return;
      }
      // Sync to controller so submitArenaRegistration can use them
      _ctrl.newArenaJazzcash.value = _jazzCtrl.text.trim();
      _ctrl.newArenaAccount.value  = _accountCtrl.text.trim();
    }
    setState(() => _step++);
  }

  // FIX: pass local _courts and _images directly — no more pendingCourts mismatch
  Future<void> _submit() async {
    final success = await _ctrl.submitArenaRegistration(
      courts: _courts,
      imagePaths: _images.map((x) => x.path).toList(),
    );
    if (success && mounted) setState(() => _submitted = true);
  }

  void _snack(String msg) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(msg, style: const TextStyle(fontFamily: 'Poppins'))),
      );

  // ── Shared widgets ────────────────────────────────────────────────────────

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text,
            style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.darkTextSecondary)),
      );

  Widget _field(TextEditingController ctrl, String hint,
          {bool number = false}) =>
      TextField(
        controller: ctrl,
        keyboardType: number ? TextInputType.number : TextInputType.text,
        style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 13,
            color: AppColors.darkTextPrimary),
        decoration: _inputDec(hint),
      );

  InputDecoration _inputDec(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
            fontFamily: 'Poppins', fontSize: 12, color: AppColors.darkTextHint),
        filled: true,
        fillColor: AppColors.darkCard,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.darkBorder)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.darkBorder)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.accent, width: 1.5)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      );
}

// ─────────────────────────────────────────────────────────────────────────────
//  Sub-widgets
// ─────────────────────────────────────────────────────────────────────────────

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.step, required this.total});
  final int step;
  final int total;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text('Step ${step + 1} of $total',
                style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    color: AppColors.darkTextHint)),
            const Spacer(),
            Text(['Basic Info', 'Photos', 'Courts', 'Payment', 'Review'][step],
                style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.accent)),
          ]),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (step + 1) / total,
              backgroundColor: AppColors.darkCard,
              valueColor: const AlwaysStoppedAnimation(AppColors.accent),
              minHeight: 4,
            ),
          ),
        ]),
      );
}

class _Dropdown extends StatelessWidget {
  const _Dropdown({
    required this.value,
    required this.items,
    required this.onChanged,
  });
  final String value;
  final List<String> items;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: AppColors.darkCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.darkBorder),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: value,
            isExpanded: true,
            dropdownColor: AppColors.darkCard,
            style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 13,
                color: AppColors.darkTextPrimary),
            items: items
                .map((item) => DropdownMenuItem(
                      value: item,
                      child: Text(item),
                    ))
                .toList(),
            onChanged: (v) {
              if (v != null) onChanged(v);
            },
          ),
        ),
      );
}

class _HourPicker extends StatelessWidget {
  const _HourPicker({
    required this.label,
    required this.value,
    required this.onChanged,
  });
  final String label;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label,
            style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12,
                color: AppColors.darkTextHint)),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: AppColors.darkCard,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.darkBorder),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<int>(
              value: value,
              isExpanded: true,
              dropdownColor: AppColors.darkCard,
              style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  color: AppColors.darkTextPrimary),
              items: List.generate(
                  24,
                  (i) => DropdownMenuItem(
                        value: i,
                        child: Text('${i.toString().padLeft(2, '0')}:00'),
                      )),
              onChanged: (v) {
                if (v != null) onChanged(v);
              },
            ),
          ),
        ),
      ]);
}

class _AddedCourtTile extends StatelessWidget {
  const _AddedCourtTile({required this.court, required this.onRemove});
  final MockCourt court;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
        ),
        child: Row(children: [
          Icon(sportIcon(court.sport), color: AppColors.primary, size: 18),
          const SizedBox(width: 10),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(court.name,
                    style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.darkTextPrimary)),
                Text(
                    '${court.sport} · PKR ${court.pricePerHour.toStringAsFixed(0)}/hr'
                    ' · ${court.isIndoor ? 'Indoor' : 'Outdoor'}',
                    style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 11,
                        color: AppColors.darkTextHint)),
              ])),
          GestureDetector(
            onTap: onRemove,
            child: const Icon(Icons.remove_circle_rounded,
                color: AppColors.error, size: 20),
          ),
        ]),
      );
}

class _ReviewSection extends StatelessWidget {
  const _ReviewSection({required this.title, required this.rows});
  final String title;
  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.darkCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.darkBorder, width: 0.5),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
              style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.darkTextHint,
                  letterSpacing: 0.5)),
          const SizedBox(height: 10),
          ...rows.map((r) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(children: [
                  Expanded(
                      child: Text(r.$1,
                          style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 12,
                              color: AppColors.darkTextHint))),
                  Flexible(
                      child: Text(r.$2,
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: AppColors.darkTextPrimary))),
                ]),
              )),
        ]),
      );
}

// ─────────────────────────────────────────────────────────────────────────────
//  Status Step (used in success screen)
// ─────────────────────────────────────────────────────────────────────────────

class _StatusStep extends StatelessWidget {
  const _StatusStep({
    required this.icon,
    required this.color,
    required this.label,
    required this.sublabel,
    required this.done,
    this.isLast = false,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String sublabel;
  final bool done;
  final bool isLast;

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color.withValues(alpha: done ? 0.2 : 0.08),
                shape: BoxShape.circle,
                border: Border.all(
                    color: color.withValues(alpha: done ? 0.6 : 0.2)),
              ),
              child: Icon(icon,
                  color: color.withValues(alpha: done ? 1 : 0.4), size: 18),
            ),
            if (!isLast)
              Container(
                width: 1.5,
                height: 28,
                color: AppColors.darkBorder,
                margin: const EdgeInsets.symmetric(vertical: 4),
              ),
          ]),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label,
                        style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: done
                                ? AppColors.darkTextPrimary
                                : AppColors.darkTextSecondary)),
                    Text(sublabel,
                        style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 11,
                            color: AppColors.darkTextHint)),
                    if (!isLast) const SizedBox(height: 12),
                  ]),
            ),
          ),
        ],
      );
}
