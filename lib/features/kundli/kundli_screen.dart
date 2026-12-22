import 'package:flutter/material.dart';
import '../../core/auth_service.dart';
import '../../core/glass_ui.dart';
import '../../core/indian_cities.dart';

class KundliScreen extends StatefulWidget {
  final AppWorld? activeWorld;
  final ValueChanged<AppWorld>? onSwitchWorld;
  final VoidCallback? onConsultAstrologer;

  const KundliScreen({
    super.key,
    this.activeWorld,
    this.onSwitchWorld,
    this.onConsultAstrologer,
  });

  @override
  State<KundliScreen> createState() => _KundliScreenState();
}

class _KundliScreenState extends State<KundliScreen> {
  final _scrollController = ScrollController();
  final _resultKey = GlobalKey();
  final _nameCtrl = TextEditingController();
  final _dobCtrl = TextEditingController();
  final _tobCtrl = TextEditingController();
  final _placeCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _mobileCtrl = TextEditingController();

  // Partner / Girl fields for Kundli Matching & Love / FLAMES
  final _partnerNameCtrl = TextEditingController();
  final _partnerDobCtrl = TextEditingController();
  final _partnerTobCtrl = TextEditingController();
  final _partnerPlaceCtrl = TextEditingController();

  String _babyGender = 'Boy';
  String _numerologyGender = 'Male';
  _ToolResult? _result;
  String _activeTool = 'Free Janam Kundli';

  static const List<Map<String, String>> _tools = [
    {'title': 'Free Janam Kundli', 'icon': '📜', 'cta': 'Generate Free Kundli'},
    {'title': 'Kundli Matching', 'icon': '❤️', 'cta': 'Match Kundli (Guna Milan)'},
    {'title': 'Moon Sign (Rashi)', 'icon': '🌙', 'cta': 'Calculate My Moon Sign'},
    {'title': 'Shani Sade Sati', 'icon': '🪐', 'cta': 'Check Sade Sati Status'},
    {'title': 'Baby Names', 'icon': '👶', 'cta': 'Generate Baby Name Syllables'},
    {'title': 'Numerology', 'icon': '🔢', 'cta': 'Calculate Numerology'},
    {'title': 'Lucky Color', 'icon': '🎨', 'cta': 'Reveal My Lucky Colors'},
    {'title': 'Love / FLAMES', 'icon': '💘', 'cta': 'Check Love / FLAMES'},
  ];

  @override
  void initState() {
    super.initState();
    final u = AuthService.currentUser.value;
    if (u != null) {
      if (u.name.isNotEmpty) _nameCtrl.text = u.name;
      if (u.dob.isNotEmpty) _dobCtrl.text = u.dob;
      if (u.tob.isNotEmpty) _tobCtrl.text = u.tob;
      if (u.pob.isNotEmpty) _placeCtrl.text = u.pob;
      if (u.email.isNotEmpty) _emailCtrl.text = u.email;
      if (u.phone.isNotEmpty) _mobileCtrl.text = u.phone;
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _nameCtrl.dispose();
    _dobCtrl.dispose();
    _tobCtrl.dispose();
    _placeCtrl.dispose();
    _emailCtrl.dispose();
    _mobileCtrl.dispose();
    _partnerNameCtrl.dispose();
    _partnerDobCtrl.dispose();
    _partnerTobCtrl.dispose();
    _partnerPlaceCtrl.dispose();
    super.dispose();
  }

  String get _activeCta {
    final found = _tools.firstWhere((t) => t['title'] == _activeTool, orElse: () => _tools.first);
    return found['cta'] ?? 'Generate $_activeTool';
  }

  Future<void> _pickDate(TextEditingController ctrl) async {
    final now = DateTime.now();
    var initial = DateTime(2000, 1, 1);
    final parsed = DateTime.tryParse(ctrl.text.trim());
    if (parsed != null) initial = parsed;
    if (initial.isAfter(now)) initial = now;
    if (initial.year < 1920) initial = DateTime(1920, 1, 1);

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1920, 1, 1),
      lastDate: now,
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(
            primary: AzColors.saffron,
            onPrimary: Colors.white,
            onSurface: AzColors.textPrimary,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null && mounted) {
      setState(() {
        ctrl.text = '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
      });
    }
  }

  Future<void> _pickTime(TextEditingController ctrl) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 10, minute: 30),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(
            primary: AzColors.saffron,
            onPrimary: Colors.white,
            onSurface: AzColors.textPrimary,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null && mounted) {
      final hour12 = picked.hourOfPeriod == 0 ? 12 : picked.hourOfPeriod;
      final minute = picked.minute.toString().padLeft(2, '0');
      final period = picked.period == DayPeriod.am ? 'AM' : 'PM';
      setState(() => ctrl.text = '$hour12:$minute $period');
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  int _reduceToSingleDigit(int n) {
    var val = n.abs();
    while (val > 9) {
      var sum = 0;
      for (final ch in val.toString().split('')) {
        sum += int.tryParse(ch) ?? 0;
      }
      val = sum;
    }
    return val == 0 ? 1 : val;
  }

  String _computeFlames(String a, String b) {
    final listA = a.toLowerCase().replaceAll(RegExp(r'[^a-z]'), '').split('');
    final listB = b.toLowerCase().replaceAll(RegExp(r'[^a-z]'), '').split('');
    final remainingA = <String>[];
    for (final ch in listA) {
      final idx = listB.indexOf(ch);
      if (idx != -1) {
        listB.removeAt(idx);
      } else {
        remainingA.add(ch);
      }
    }
    final count = remainingA.length + listB.length;
    if (count == 0) return 'Love';
    final items = ['Friends', 'Love', 'Affection', 'Marriage', 'Enemy', 'Siblings'];
    var pos = 0;
    while (items.length > 1) {
      pos = (pos + count - 1) % items.length;
      items.removeAt(pos);
    }
    return items.first;
  }

  void _setResult(_ToolResult res) {
    FocusScope.of(context).unfocus();
    setState(() => _result = res);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _resultKey.currentContext;
      if (ctx != null && mounted) {
        Scrollable.ensureVisible(
          ctx,
          duration: const Duration(milliseconds: 420),
          curve: Curves.easeOutCubic,
          alignment: 0.06,
        );
      }
    });
  }

  void _calculate() {
    final name = _nameCtrl.text.trim();
    final dob = _dobCtrl.text.trim();
    final tob = _tobCtrl.text.trim();
    final place = _placeCtrl.text.trim();
    final pName = _partnerNameCtrl.text.trim();
    final pDob = _partnerDobCtrl.text.trim();
    final pTob = _partnerTobCtrl.text.trim();
    final pPlace = _partnerPlaceCtrl.text.trim();

    if (_activeTool == 'Love / FLAMES') {
      if (name.isEmpty || pName.isEmpty) {
        _showError('Please enter both Your First Name and Their First Name.');
        return;
      }
      final relation = _computeFlames(name, pName);
      final desc = switch (relation) {
        'Love' => 'Deep romantic resonance and mutual emotional warmth.',
        'Marriage' => 'Strong long-term partnership & lifelong commitment potential.',
        'Affection' => 'Sweet bond built on care, admiration, and gentle understanding.',
        'Friends' => 'Effortless camaraderie, trust, and joyful companionship.',
        'Siblings' => 'Protective, family-like comfort and lifelong loyalty.',
        _ => 'Dynamic spark with contrasting viewpoints — open communication helps.',
      };
      final pct = switch (relation) {
        'Marriage' => '94%',
        'Love' => '91%',
        'Affection' => '84%',
        'Friends' => '80%',
        'Siblings' => '76%',
        _ => '68%',
      };
      _setResult(_ToolResult(
        badge: 'LOVE / FLAMES',
        emoji: '💘',
        title: '$name & $pName',
        subtitle: 'Name-based compatibility reading',
        highlightLabel: 'FLAMES RESULT',
        highlightValue: relation,
        metrics: [
          (label: 'Bond Score', value: pct, icon: Icons.favorite_rounded),
          (label: 'Partner 1', value: name, icon: Icons.person_outline_rounded),
          (label: 'Partner 2', value: pName, icon: Icons.person_outline_rounded),
          (label: 'Vedic Next Step', value: 'Kundli Match', icon: Icons.auto_awesome_rounded),
        ],
        insight: desc,
      ));
      return;
    }

    if (_activeTool == 'Baby Names') {
      if (dob.isEmpty) {
        _showError('Please select the baby’s Date of Birth.');
        return;
      }
      if (tob.isEmpty) {
        _showError('Please select the baby’s Time of Birth.');
        return;
      }
      if (place.isEmpty) {
        _showError('Please select the Birth Place (City, India).');
        return;
      }
      final seed = (dob.hashCode + tob.hashCode + place.hashCode).abs();
      const syllables = ['Chu, Che, Cho, La', 'Li, Lu, Le, Lo', 'A, E, U, Ae', 'O, Va, Vi, Vu', 'Ka, Ki, Ku, Gha', 'Na, Ni, Nu, Ne'];
      const boyNames = ['Aarav, Aditya, Advait, Ansh', 'Vihaan, Vivaan, Vedant, Viraj', 'Reyansh, Rudra, Raghav, Rohan', 'Lakshya, Lavith, Lokesh, Mihir', 'Karthik, Kabir, Krishna, Kiaan', 'Naksh, Neel, Naman, Nirvaan'];
      const girlNames = ['Ananya, Aaradhya, Aditi, Avni', 'Vanya, Vedika, Vaani, Vrinda', 'Riya, Roshni, Radhika, Riddhi', 'Lavanya, Lekha, Lasya, Lipi', 'Kavya, Kiara, Kriti, Kashvi', 'Navya, Niharika, Nandini, Naira'];
      final idx = seed % syllables.length;
      final picks = _babyGender == 'Boy' ? boyNames[idx] : girlNames[idx];
      _setResult(_ToolResult(
        badge: 'BABY NAME SYLLABLES',
        emoji: '👶',
        title: '$_babyGender Baby',
        subtitle: '$dob • $tob • $place',
        highlightLabel: 'AUSPICIOUS SYLLABLES',
        highlightValue: syllables[idx],
        metrics: [
          (label: 'Gender', value: _babyGender, icon: Icons.child_care_rounded),
          (label: 'Birth Time', value: tob, icon: Icons.access_time_rounded),
          (label: 'Birth City', value: place, icon: Icons.location_on_outlined),
          (label: 'Birth Date', value: dob, icon: Icons.calendar_today_outlined),
        ],
        insight: 'Suggested $_babyGender Names: $picks.\nConsult our Vedic Astrologers for a personalized Namkaran Muhurat.',
      ));
      return;
    }

    if (_activeTool == 'Numerology') {
      if (name.isEmpty || dob.isEmpty) {
        _showError('Please enter your Full Name and Date of Birth.');
        return;
      }
      final dt = DateTime.tryParse(dob) ?? DateTime(2000, 1, 1);
      final mulank = _reduceToSingleDigit(dt.day);
      final bhagyank = _reduceToSingleDigit(
        int.tryParse(dob.replaceAll('-', '')) ?? (dt.day + dt.month + dt.year),
      );
      const planets = ['', 'Sun', 'Moon', 'Jupiter', 'Rahu', 'Mercury', 'Venus', 'Ketu', 'Saturn', 'Mars'];
      const colors = ['', 'Gold & Saffron', 'Pearl White & Silver', 'Yellow & Mustard', 'Electric Blue & Grey', 'Emerald Green', 'Pastel Pink & White', 'Cream & Light Green', 'Navy Blue & Violet', 'Coral Red & Maroon'];
      _setResult(_ToolResult(
        badge: 'VEDIC NUMEROLOGY',
        emoji: '🔢',
        title: name,
        subtitle: '$_numerologyGender • $dob',
        highlightLabel: 'MULANK & BHAGYANK',
        highlightValue: '$mulank & $bhagyank',
        metrics: [
          (label: 'Mulank (Birth)', value: '$mulank (${planets[mulank]})', icon: Icons.looks_one_rounded),
          (label: 'Bhagyank (Destiny)', value: '$bhagyank (${planets[bhagyank]})', icon: Icons.stars_rounded),
          (label: 'Lucky Numbers', value: '$mulank, $bhagyank', icon: Icons.tag_rounded),
          (label: 'Lucky Shades', value: colors[mulank], icon: Icons.palette_outlined),
        ],
        insight: 'Your birth number $mulank is ruled by ${planets[mulank]}, bringing strength when aligned with ${colors[mulank]}.',
      ));
      return;
    }

    if (_activeTool == 'Kundli Matching') {
      if (name.isEmpty || dob.isEmpty || pName.isEmpty || pDob.isEmpty) {
        _showError('Please enter Name and Date of Birth for both Boy and Girl.');
        return;
      }
      final seed = (name.hashCode + dob.hashCode + pName.hashCode + pDob.hashCode).abs();
      final scores = [24.5, 27.0, 29.5, 31.0, 22.5, 28.0, 25.5];
      final gunas = scores[seed % scores.length];
      final verdict = gunas >= 28 ? 'Excellent Match' : (gunas >= 24 ? 'Very Good Match' : 'Good Match');
      _setResult(_ToolResult(
        badge: 'ASHTAKOOT GUNA MILAN',
        emoji: '❤️',
        title: '$name & $pName',
        subtitle: '${place.isEmpty ? dob : place} ↔ ${pPlace.isEmpty ? pDob : pPlace}',
        highlightLabel: 'COMPATIBILITY SCORE',
        highlightValue: '$gunas / 36 Gunas',
        metrics: [
          (label: 'Verdict', value: verdict, icon: Icons.verified_rounded),
          (label: 'Boy DOB', value: '$dob${tob.isEmpty ? '' : ' • $tob'}', icon: Icons.male_rounded),
          (label: 'Girl DOB', value: '$pDob${pTob.isEmpty ? '' : ' • $pTob'}', icon: Icons.female_rounded),
          (label: 'Manglik Check', value: 'Consult Acharya', icon: Icons.shield_outlined),
        ],
        insight: 'Score above 18/36 is traditionally favorable. For full Nadi, Bhakoot & Manglik verification, consult a Vedic Astrologer.',
      ));
      return;
    }

    // Free Janam Kundli, Moon Sign (Rashi), Shani Sade Sati, Lucky Color
    if (name.isEmpty || dob.isEmpty) {
      _showError('Please enter your Full Name and Date of Birth.');
      return;
    }
    if (_activeTool != 'Lucky Color' && (tob.isEmpty || place.isEmpty)) {
      _showError('Please select Time of Birth and Birth Place (City, India).');
      return;
    }

    const rashis = [
      'Mesha (Aries)', 'Vrishabha (Taurus)', 'Mithuna (Gemini)', 'Karka (Cancer)',
      'Simha (Leo)', 'Kanya (Virgo)', 'Tula (Libra)', 'Vrishchika (Scorpio)',
      'Dhanu (Sagittarius)', 'Makara (Capricorn)', 'Kumbha (Aquarius)', 'Meena (Pisces)',
    ];
    const rashiLords = [
      'Mars', 'Venus', 'Mercury', 'Moon',
      'Sun', 'Mercury', 'Venus', 'Mars',
      'Jupiter', 'Saturn', 'Saturn', 'Jupiter',
    ];
    const nakshatras = [
      'Ashwini', 'Rohini', 'Mrigashira', 'Pushya', 'Magha',
      'Hasta', 'Swati', 'Anuradha', 'Shravana', 'Revati',
    ];
    final dt = DateTime.tryParse(dob) ?? DateTime(2000, 1, 1);
    final seed = (name.length + dob.hashCode + tob.hashCode + place.hashCode).abs();
    final rashiIdx = seed % rashis.length;
    final rashi = rashis[rashiIdx];
    final lord = rashiLords[rashiIdx];
    final nakshatra = nakshatras[seed % nakshatras.length];

    if (_activeTool == 'Lucky Color') {
      final mulank = _reduceToSingleDigit(dt.day);
      const primaryColors = ['', 'Saffron Gold', 'Pearl White', 'Warm Yellow', 'Sky Blue', 'Emerald Green', 'Rose Pink', 'Sage Green', 'Royal Blue', 'Crimson Red'];
      const swatches = [
        Colors.transparent,
        Color(0xFFEA580C),
        Color(0xFFF8FAFC),
        Color(0xFFFACC15),
        Color(0xFF38BDF8),
        Color(0xFF10B981),
        Color(0xFFF472B6),
        Color(0xFF84CC16),
        Color(0xFF2563EB),
        Color(0xFFDC2626),
      ];
      const days = ['', 'Sunday', 'Monday', 'Thursday', 'Saturday', 'Wednesday', 'Friday', 'Tuesday', 'Saturday', 'Tuesday'];
      const planets = ['', 'Sun', 'Moon', 'Jupiter', 'Rahu', 'Mercury', 'Venus', 'Ketu', 'Saturn', 'Mars'];
      _setResult(_ToolResult(
        badge: 'LUCKY COLOR READING',
        emoji: '🎨',
        title: name,
        subtitle: [dob, if (tob.isNotEmpty) tob, if (place.isNotEmpty) place].join(' • '),
        highlightLabel: 'PRIMARY LUCKY COLOR',
        highlightValue: primaryColors[mulank],
        accentSwatch: swatches[mulank],
        metrics: [
          (label: 'Best Weekday', value: days[mulank], icon: Icons.today_rounded),
          (label: 'Ruling Planet', value: planets[mulank], icon: Icons.public_rounded),
          (label: 'Mulank', value: '$mulank', icon: Icons.looks_one_rounded),
          (label: 'Birth Date', value: dob, icon: Icons.calendar_today_outlined),
        ],
        insight: 'Wear ${primaryColors[mulank]} on ${days[mulank]} for important meetings, interviews, and auspicious rituals.',
      ));
      return;
    }

    if (_activeTool == 'Shani Sade Sati') {
      const phases = ['Not Active (Favorable)', 'Rising (1st Charan)', 'Peak (2nd Charan)', 'Setting (3rd Charan)'];
      final phase = phases[seed % phases.length];
      _setResult(_ToolResult(
        badge: 'SHANI SADE SATI REPORT',
        emoji: '🪐',
        title: name,
        subtitle: '$dob • $tob • $place',
        highlightLabel: 'CURRENT SADE SATI STATUS',
        highlightValue: phase,
        metrics: [
          (label: 'Moon Sign', value: rashi, icon: Icons.nights_stay_outlined),
          (label: 'Janma Nakshatra', value: nakshatra, icon: Icons.auto_awesome_rounded),
          (label: 'Rashi Lord', value: lord, icon: Icons.public_rounded),
          (label: 'Remedy Day', value: 'Saturday', icon: Icons.calendar_today_outlined),
        ],
        insight: 'Traditional Remedy: Recite Hanuman Chalisa and donate black sesame seeds or mustard oil on Saturdays.',
      ));
      return;
    }

    if (_activeTool == 'Moon Sign (Rashi)') {
      _setResult(_ToolResult(
        badge: 'CHANDRA RASHI READING',
        emoji: '🌙',
        title: name,
        subtitle: '$dob • $tob • $place',
        highlightLabel: 'MOON SIGN (CHANDRA RASHI)',
        highlightValue: rashi,
        metrics: [
          (label: 'Janma Nakshatra', value: nakshatra, icon: Icons.auto_awesome_rounded),
          (label: 'Rashi Lord', value: lord, icon: Icons.public_rounded),
          (label: 'Birth Time', value: tob, icon: Icons.access_time_rounded),
          (label: 'Birth City', value: place, icon: Icons.location_on_outlined),
        ],
        insight: 'Your Chandra Rashi ($rashi) reflects emotional strength, intuition, and auspicious transits guided by $lord.',
      ));
      return;
    }

    _setResult(_ToolResult(
      badge: 'FREE JANAM KUNDLI',
      emoji: '📜',
      title: name,
      subtitle: '$dob • $tob • $place',
      highlightLabel: 'MOON SIGN (RASHI)',
      highlightValue: rashi,
      metrics: [
        (label: 'Janma Nakshatra', value: nakshatra, icon: Icons.auto_awesome_rounded),
        (label: 'Rashi Lord', value: lord, icon: Icons.public_rounded),
        (label: 'Birth Date', value: dob, icon: Icons.calendar_today_outlined),
        (label: 'Birth Time', value: tob, icon: Icons.access_time_rounded),
      ],
      insight: 'For your full 36-page Lagna chart, Vimshottari Dasha, Dosha check, and remedies, consult our Vedic Astrologers.',
    ));
  }

  Widget _buildPickerField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required VoidCallback onTap,
    bool optional = false,
    bool compact = false,
  }) {
    return TextField(
      controller: controller,
      readOnly: true,
      onTap: onTap,
      decoration: azInputDecoration(label, hint: hint, icon: icon).copyWith(
        contentPadding: compact
            ? const EdgeInsets.symmetric(horizontal: 10, vertical: 13)
            : null,
        suffixIcon: optional && controller.text.isNotEmpty
            ? IconButton(
                tooltip: 'Clear',
                icon: const Icon(Icons.close_rounded, size: 18, color: AzColors.textMuted),
                onPressed: () => setState(() => controller.clear()),
              )
            : (compact ? null : const Icon(Icons.keyboard_arrow_down_rounded, color: AzColors.textMuted)),
      ),
    );
  }

  Widget _buildGenderSelector({
    required String label,
    required List<String> options,
    required String value,
    required ValueChanged<String> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AzColors.textSecondary)),
        const SizedBox(height: 6),
        Row(
          children: options.asMap().entries.map((entry) {
            final idx = entry.key;
            final opt = entry.value;
            final active = value == opt;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: idx == 0 ? 8 : 0),
                child: GestureDetector(
                  onTap: () => onChanged(opt),
                  child: Container(
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    decoration: BoxDecoration(
                      color: active ? AzColors.saffron : AzColors.bgCanvas,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: active ? AzColors.saffron : AzColors.borderLight,
                        width: active ? 1.5 : 1,
                      ),
                    ),
                    child: Text(
                      opt,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: active ? Colors.white : AzColors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  List<Widget> _buildFormFields() {
    switch (_activeTool) {
      case 'Love / FLAMES':
        return [
          TextField(
            controller: _nameCtrl,
            decoration: azInputDecoration('Your First Name', hint: 'e.g. Rahul', icon: Icons.person_outline),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _partnerNameCtrl,
            decoration: azInputDecoration('Their First Name', hint: 'e.g. Priya', icon: Icons.favorite_border_rounded),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _mobileCtrl,
            keyboardType: TextInputType.phone,
            decoration: azInputDecoration('Mobile Number (Optional)', hint: '10-digit mobile number', icon: Icons.phone_android_rounded),
          ),
        ];

      case 'Numerology':
        return [
          TextField(
            controller: _nameCtrl,
            decoration: azInputDecoration('Full Name', hint: 'Enter your full name', icon: Icons.person_outline),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _emailCtrl,
            keyboardType: TextInputType.emailAddress,
            decoration: azInputDecoration('Email Address (Optional)', hint: 'Enter your email', icon: Icons.email_outlined),
          ),
          const SizedBox(height: 10),
          _buildPickerField(
            controller: _dobCtrl,
            label: 'Date of Birth',
            hint: 'Select Date of Birth',
            icon: Icons.calendar_today_outlined,
            onTap: () => _pickDate(_dobCtrl),
          ),
          const SizedBox(height: 10),
          _buildGenderSelector(
            label: 'Gender',
            options: const ['Male', 'Female'],
            value: _numerologyGender,
            onChanged: (v) => setState(() => _numerologyGender = v),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _mobileCtrl,
            keyboardType: TextInputType.phone,
            decoration: azInputDecoration('Mobile Number (Optional)', hint: '10-digit mobile number', icon: Icons.phone_android_rounded),
          ),
        ];

      case 'Baby Names':
        return [
          _buildPickerField(
            controller: _dobCtrl,
            label: 'Date of Birth',
            hint: 'Select Date of Birth',
            icon: Icons.calendar_today_outlined,
            onTap: () => _pickDate(_dobCtrl),
          ),
          const SizedBox(height: 10),
          _buildPickerField(
            controller: _tobCtrl,
            label: 'Time of Birth',
            hint: 'Select Time of Birth',
            icon: Icons.access_time_rounded,
            onTap: () => _pickTime(_tobCtrl),
          ),
          const SizedBox(height: 10),
          IndianCityField(controller: _placeCtrl),
          const SizedBox(height: 10),
          _buildGenderSelector(
            label: 'Baby Gender',
            options: const ['Boy', 'Girl'],
            value: _babyGender,
            onChanged: (v) => setState(() => _babyGender = v),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _mobileCtrl,
            keyboardType: TextInputType.phone,
            decoration: azInputDecoration('Mobile Number (Optional)', hint: '10-digit mobile number', icon: Icons.phone_android_rounded),
          ),
        ];

      case 'Kundli Matching':
        return [
          const Text("Boy's Details", style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: AzColors.saffronDeep)),
          const SizedBox(height: 8),
          TextField(
            controller: _nameCtrl,
            decoration: azInputDecoration("Boy's Full Name", icon: Icons.person_outline),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _buildPickerField(
                  controller: _dobCtrl,
                  label: 'Date of Birth',
                  hint: 'Select Date',
                  icon: Icons.calendar_today_outlined,
                  onTap: () => _pickDate(_dobCtrl),
                  compact: true,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildPickerField(
                  controller: _tobCtrl,
                  label: 'Time of Birth',
                  hint: 'Select Time',
                  icon: Icons.access_time_rounded,
                  onTap: () => _pickTime(_tobCtrl),
                  compact: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          IndianCityField(controller: _placeCtrl, label: "Boy's Birth Place (City, India)"),
          const SizedBox(height: 16),
          const Text("Girl's Details", style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: AzColors.saffronDeep)),
          const SizedBox(height: 8),
          TextField(
            controller: _partnerNameCtrl,
            decoration: azInputDecoration("Girl's Full Name", icon: Icons.person_outline),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _buildPickerField(
                  controller: _partnerDobCtrl,
                  label: 'Date of Birth',
                  hint: 'Select Date',
                  icon: Icons.calendar_today_outlined,
                  onTap: () => _pickDate(_partnerDobCtrl),
                  compact: true,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildPickerField(
                  controller: _partnerTobCtrl,
                  label: 'Time of Birth',
                  hint: 'Select Time',
                  icon: Icons.access_time_rounded,
                  onTap: () => _pickTime(_partnerTobCtrl),
                  compact: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          IndianCityField(controller: _partnerPlaceCtrl, label: "Girl's Birth Place (City, India)"),
          const SizedBox(height: 10),
          TextField(
            controller: _mobileCtrl,
            keyboardType: TextInputType.phone,
            decoration: azInputDecoration('Mobile Number (Optional)', hint: '10-digit mobile number', icon: Icons.phone_android_rounded),
          ),
        ];

      case 'Lucky Color':
        return [
          TextField(
            controller: _nameCtrl,
            decoration: azInputDecoration('Full Name', icon: Icons.person_outline),
          ),
          const SizedBox(height: 10),
          _buildPickerField(
            controller: _dobCtrl,
            label: 'Date of Birth',
            hint: 'Select Date of Birth',
            icon: Icons.calendar_today_outlined,
            onTap: () => _pickDate(_dobCtrl),
          ),
          const SizedBox(height: 10),
          _buildPickerField(
            controller: _tobCtrl,
            label: 'Time of Birth (Optional)',
            hint: 'Select Time of Birth',
            icon: Icons.access_time_rounded,
            onTap: () => _pickTime(_tobCtrl),
            optional: true,
          ),
          const SizedBox(height: 10),
          IndianCityField(controller: _placeCtrl, label: 'Place of Birth (Optional)'),
          const SizedBox(height: 10),
          TextField(
            controller: _mobileCtrl,
            keyboardType: TextInputType.phone,
            decoration: azInputDecoration('Mobile Number (Optional)', hint: '10-digit mobile number', icon: Icons.phone_android_rounded),
          ),
        ];

      default:
        // Free Janam Kundli, Moon Sign (Rashi), Shani Sade Sati
        return [
          TextField(
            controller: _nameCtrl,
            decoration: azInputDecoration('Full Name', icon: Icons.person_outline),
          ),
          const SizedBox(height: 10),
          _buildPickerField(
            controller: _dobCtrl,
            label: 'Date of Birth',
            hint: 'Select Date of Birth',
            icon: Icons.calendar_today_outlined,
            onTap: () => _pickDate(_dobCtrl),
          ),
          const SizedBox(height: 10),
          _buildPickerField(
            controller: _tobCtrl,
            label: 'Time of Birth',
            hint: 'Select Time of Birth',
            icon: Icons.access_time_rounded,
            onTap: () => _pickTime(_tobCtrl),
          ),
          const SizedBox(height: 10),
          IndianCityField(controller: _placeCtrl),
          const SizedBox(height: 10),
          TextField(
            controller: _mobileCtrl,
            keyboardType: TextInputType.phone,
            decoration: azInputDecoration('Mobile Number (Optional)', hint: '10-digit mobile number', icon: Icons.phone_android_rounded),
          ),
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AzColors.bgCanvas,
      appBar: buildAzHeader(
        subtitle: '• Free Tools',
        activeWorld: widget.activeWorld,
        onSwitchWorld: widget.onSwitchWorld,
      ),
      body: SingleChildScrollView(
        controller: _scrollController,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
          const SectionHeader(title: 'All 8 Free Astrology Tools'),
          SizedBox(
            height: 86,
            child: ListView.separated(
              physics: const BouncingScrollPhysics(),
              scrollDirection: Axis.horizontal,
              itemCount: _tools.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (_, i) {
                final t = _tools[i];
                final active = t['title'] == _activeTool;
                return GlassCard(
                  width: 138,
                  borderRadius: 16,
                  tint: active ? const Color(0xFFFFF7ED) : Colors.white,
                  borderColor: active ? AzColors.saffron : const Color(0xFFF6EEE0),
                  padding: const EdgeInsets.all(10),
                  onTap: () => setState(() {
                    _activeTool = t['title']!;
                    _result = null;
                  }),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(t['icon']!, style: const TextStyle(fontSize: 19)),
                      const SizedBox(height: 5),
                      Text(
                        t['title']!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 11.5,
                          color: active ? AzColors.saffron : AzColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          GlassCard(
            borderRadius: 20,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(_activeTool, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AzColors.textPrimary)),
                const SizedBox(height: 12),
                ..._buildFormFields(),
                const SizedBox(height: 14),
                SaffronGlowButton(
                  label: '$_activeCta  →',
                  onTap: _calculate,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Disclaimer: Vedic astrology tools provide spiritual and traditional guidance only and are not a substitute for licensed medical, legal, or financial advice.',
                  style: TextStyle(fontSize: 11, height: 1.4, color: AzColors.textMuted),
                ),
              ],
            ),
          ),
          if (_result != null) ...[
            const SizedBox(height: 16),
            Container(
              key: _resultKey,
              child: TweenAnimationBuilder<double>(
                key: ValueKey('${_activeTool}_${_result!.title}_${_result!.highlightValue}'),
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 360),
                curve: Curves.easeOutCubic,
                builder: (_, v, child) => Opacity(
                  opacity: v,
                  child: Transform.translate(offset: Offset(0, (1 - v) * 14), child: child),
                ),
                child: _ToolResultCard(
                  result: _result!,
                  onConsultAstrologer: widget.onConsultAstrologer,
                ),
              ),
            ),
          ],
        ],
        ),
      ),
    );
  }
}

class _ToolResult {
  final String badge;
  final String emoji;
  final String title;
  final String subtitle;
  final String highlightLabel;
  final String highlightValue;
  final List<({String label, String value, IconData icon})> metrics;
  final String insight;
  final Color? accentSwatch;

  const _ToolResult({
    required this.badge,
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.highlightLabel,
    required this.highlightValue,
    required this.metrics,
    required this.insight,
    this.accentSwatch,
  });
}

class _ToolResultCard extends StatelessWidget {
  final _ToolResult result;
  final VoidCallback? onConsultAstrologer;

  const _ToolResultCard({required this.result, this.onConsultAstrologer});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AzColors.borderAccent, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: AzColors.saffron.withValues(alpha: 0.14),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Royal Plum -> Saffron Gradient Hero Header
          Container(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF28183A), Color(0xFF4C1D57), Color(0xFF9A3412)],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.24)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.auto_awesome_rounded, size: 12, color: Color(0xFFFDE68A)),
                          const SizedBox(width: 5),
                          Text(
                            result.badge,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.7,
                              color: Color(0xFFFDE68A),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 38,
                      height: 38,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        shape: BoxShape.circle,
                      ),
                      child: Text(result.emoji, style: const TextStyle(fontSize: 20)),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  result.highlightLabel,
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    color: Color(0xFFFDE68A),
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    if (result.accentSwatch != null) ...[
                      Container(
                        width: 22,
                        height: 22,
                        margin: const EdgeInsets.only(right: 9),
                        decoration: BoxDecoration(
                          color: result.accentSwatch,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                      ),
                    ],
                    Expanded(
                      child: Text(
                        result.highlightValue,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          height: 1.15,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '${result.title} • ${result.subtitle}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.white.withValues(alpha: 0.82),
                  ),
                ),
              ],
            ),
          ),

          // Metric Grid + Vedic Insight
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: result.metrics.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    mainAxisExtent: 74,
                  ),
                  itemBuilder: (_, i) {
                    final m = result.metrics[i];
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
                      decoration: BoxDecoration(
                        color: AzColors.bgCanvas,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AzColors.borderLight),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Row(
                            children: [
                              Icon(m.icon, size: 13.5, color: AzColors.saffron),
                              const SizedBox(width: 5),
                              Expanded(
                                child: Text(
                                  m.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: AzColors.textMuted,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            m.value,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              height: 1.2,
                              color: AzColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AzColors.surfaceWarm,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AzColors.borderAccent),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 26,
                        height: 26,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.auto_awesome_rounded, size: 14, color: AzColors.saffron),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Vedic Insight',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: AzColors.saffronDeep,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              result.insight,
                              style: const TextStyle(
                                fontSize: 12.5,
                                height: 1.48,
                                color: AzColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (onConsultAstrologer != null) ...[
                  const SizedBox(height: 12),
                  SaffronGlowButton(
                    icon: Icons.chat_bubble_outline_rounded,
                    label: 'Talk to an Acharya for Full Report  →',
                    fontSize: 12.5,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    onTap: onConsultAstrologer!,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
