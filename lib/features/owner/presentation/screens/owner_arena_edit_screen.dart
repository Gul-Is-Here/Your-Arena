import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:your_arena/core/theme/app_colors.dart';
import 'package:your_arena/core/utils/sport_utils.dart';
import 'package:your_arena/features/owner/presentation/controllers/owner_controller.dart';
import 'package:your_arena/shared/models/arena_model.dart';
import 'package:your_arena/shared/models/court_model.dart';
import 'package:your_arena/shared/widgets/app_button.dart';

/// Pre-populated 3-step form for editing an existing arena.
/// Step 0: Basic Info  |  Step 1: Courts  |  Step 2: Payment
///
/// Accepts [ArenaModel] via [Get.arguments].
class OwnerArenaEditScreen extends StatefulWidget {
  const OwnerArenaEditScreen({super.key});

  @override
  State<OwnerArenaEditScreen> createState() => _OwnerArenaEditScreenState();
}

class _OwnerArenaEditScreenState extends State<OwnerArenaEditScreen> {
  late final OwnerController _ctrl;
  late final ArenaModel _original;
  int _step = 0;

  // Step 0
  late final TextEditingController _nameCtrl;
  late final TextEditingController _areaCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _descCtrl;
  late String _city;
  late int _openHour;
  late int _closeHour;
  late Set<String> _selectedFacilities;

  // Step 1 — courts (editable copy of arena.courts)
  late List<CourtModel> _courts;

  // Add-court form fields
  final _courtNameCtrl  = TextEditingController();
  String _courtSport    = 'Cricket';
  String _courtSurface  = 'Artificial Turf';
  final _courtPriceCtrl = TextEditingController();
  final _courtCapCtrl   = TextEditingController();
  bool _courtIndoor     = false;

  // Step 2
  late final TextEditingController _jazzCtrl;
  late final TextEditingController _accountCtrl;

  static const _cities = ['Karachi', 'Lahore', 'Islamabad', 'Faisalabad',
    'Rawalpindi', 'Multan', 'Peshawar', 'Quetta'];
  static const _sports = ['Cricket', 'Football', 'Padel', 'Badminton',
    'Squash', 'Basketball', 'Volleyball'];
  static const _surfaces = ['Artificial Turf', 'Grass', 'Hardwood',
    'Concrete', 'Clay'];
  static const _facilities = ['Parking', 'Changing Rooms', 'Cafeteria',
    'Floodlights', 'AC', 'First Aid', 'Scoreboard', 'Coaching', 'Drinking Water'];

  @override
  void initState() {
    super.initState();
    _ctrl     = Get.find<OwnerController>();
    _original = Get.arguments as ArenaModel;

    // Pre-populate from the arena
    _nameCtrl    = TextEditingController(text: _original.name);
    _areaCtrl    = TextEditingController(text: _original.area);
    _addressCtrl = TextEditingController(text: _original.address);
    _descCtrl    = TextEditingController(text: _original.description);
    _city        = _cities.contains(_original.city) ? _original.city : 'Karachi';
    _openHour    = _original.openHour;
    _closeHour   = _original.closeHour;
    _selectedFacilities = Set<String>.from(_original.facilities);
    _courts      = List<CourtModel>.from(_original.courts);
    _jazzCtrl    = TextEditingController(text: _original.jazzcashNumber);
    _accountCtrl = TextEditingController(text: _original.accountTitle);
  }

  @override
  void dispose() {
    for (final c in [
      _nameCtrl, _areaCtrl, _addressCtrl, _descCtrl,
      _courtNameCtrl, _courtPriceCtrl, _courtCapCtrl,
      _jazzCtrl, _accountCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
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
            _EditProgressBar(step: _step),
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
            Container(
              padding: EdgeInsets.fromLTRB(16, 12, 16,
                  MediaQuery.of(context).padding.bottom + 12),
              decoration: const BoxDecoration(
                color: AppColors.darkNavBar,
                border: Border(
                    top: BorderSide(color: AppColors.darkBorder, width: 0.5)),
              ),
              child: Obx(() => AppButton(
                    label: _step < 2 ? 'Next' : 'Save Changes',
                    onTap: _step < 2 ? _nextStep : _save,
                    isLoading: _ctrl.isUpdatingArena.value,
                    icon: _step < 2
                        ? Icons.arrow_forward_rounded
                        : Icons.save_rounded,
                  )),
            ),
          ],
        ),
      );

  String get _stepTitle {
    switch (_step) {
      case 0: return 'Edit Basic Info';
      case 1: return 'Edit Courts';
      default: return 'Edit Payment';
    }
  }

  Widget _buildStep() {
    switch (_step) {
      case 0: return _buildBasicInfo();
      case 1: return _buildCourts();
      default: return _buildPayment();
    }
  }

  // ── Step 0: Basic Info ────────────────────────────────────────────────────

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
              onTap: () => setState(() =>
                  sel ? _selectedFacilities.remove(f) : _selectedFacilities.add(f)),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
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
                        fontWeight:
                            sel ? FontWeight.w600 : FontWeight.w400)),
              ),
            );
          }).toList(),
        ),
      ]);

  // ── Step 1: Courts ────────────────────────────────────────────────────────

  Widget _buildCourts() =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Existing courts
        if (_courts.isNotEmpty) ...[
          const Text('Courts',
              style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.darkTextPrimary)),
          const SizedBox(height: 10),
          ..._courts.asMap().entries.map((e) => _EditCourtTile(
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
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
            minimumSize: const Size(double.infinity, 48),
          ),
        ),
        if (_courts.isEmpty) ...[
          const SizedBox(height: 12),
          const Text('* At least one court is required',
              style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 11,
                  color: AppColors.error)),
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
      _courts.add(CourtModel(
        id: 'court_${DateTime.now().millisecondsSinceEpoch}',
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

  // ── Step 2: Payment ───────────────────────────────────────────────────────

  Widget _buildPayment() =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(12),
            border:
                Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
          ),
          child: const Text(
            'Customers pay 40% advance via JazzCash to this number. '
            'Update if you need to receive payments on a different number.',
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

  // ── Navigation ────────────────────────────────────────────────────────────

  void _nextStep() {
    if (_step == 0) {
      if (_nameCtrl.text.trim().isEmpty) { _snack('Arena name required'); return; }
      if (_areaCtrl.text.trim().isEmpty) { _snack('Area required'); return; }
    }
    if (_step == 1 && _courts.isEmpty) {
      _snack('At least one court is required');
      return;
    }
    setState(() => _step++);
  }

  Future<void> _save() async {
    if (_jazzCtrl.text.trim().isEmpty) { _snack('JazzCash number required'); return; }
    if (_accountCtrl.text.trim().isEmpty) { _snack('Account title required'); return; }

    final updated = _original.copyWith(
      name:           _nameCtrl.text.trim(),
      city:           _city,
      area:           _areaCtrl.text.trim(),
      address:        _addressCtrl.text.trim(),
      description:    _descCtrl.text.trim(),
      openHour:       _openHour,
      closeHour:      _closeHour,
      facilities:     _selectedFacilities.toList(),
      courts:         _courts,
      jazzcashNumber: _jazzCtrl.text.trim(),
      accountTitle:   _accountCtrl.text.trim(),
    );

    final success = await _ctrl.updateArena(updated);
    if (success && mounted) Get.back(result: updated);
  }

  void _snack(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(msg,
                style: const TextStyle(fontFamily: 'Poppins'))),
      );

  // ── Shared helpers ────────────────────────────────────────────────────────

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
//  Sub-widgets (local to this file)
// ─────────────────────────────────────────────────────────────────────────────

class _EditProgressBar extends StatelessWidget {
  const _EditProgressBar({required this.step});
  final int step;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text('Step ${step + 1} of 3',
                style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    color: AppColors.darkTextHint)),
            const Spacer(),
            Text(['Basic Info', 'Courts', 'Payment'][step],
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
              value: (step + 1) / 3,
              backgroundColor: AppColors.darkCard,
              valueColor: const AlwaysStoppedAnimation(AppColors.accent),
              minHeight: 4,
            ),
          ),
        ]),
      );
}

class _Dropdown extends StatelessWidget {
  const _Dropdown(
      {required this.value, required this.items, required this.onChanged});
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
                .map((i) => DropdownMenuItem(value: i, child: Text(i)))
                .toList(),
            onChanged: (v) {
              if (v != null) onChanged(v);
            },
          ),
        ),
      );
}

class _HourPicker extends StatelessWidget {
  const _HourPicker(
      {required this.label, required this.value, required this.onChanged});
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
                      child: Text('${i.toString().padLeft(2, '0')}:00'))),
              onChanged: (v) {
                if (v != null) onChanged(v);
              },
            ),
          ),
        ),
      ]);
}

class _EditCourtTile extends StatelessWidget {
  const _EditCourtTile({required this.court, required this.onRemove});
  final CourtModel court;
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
