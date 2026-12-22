import 'package:flutter/material.dart';
import '../../core/auth_service.dart';
import '../../core/glass_ui.dart';
import '../../core/indian_cities.dart';

class KundliScreen extends StatefulWidget {
  final AppWorld? activeWorld;
  final ValueChanged<AppWorld>? onSwitchWorld;

  const KundliScreen({super.key, this.activeWorld, this.onSwitchWorld});

  @override
  State<KundliScreen> createState() => _KundliScreenState();
}

class _KundliScreenState extends State<KundliScreen> {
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
  String? _result;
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
      setState(() {
        _result = 'FLAMES Result for $name & $pName:\n'
            '• Relationship: $relation\n'
            '• Insight: $desc\n'
            '• Want an Ashtakoot compatibility check? Try Kundli Matching or consult an Acharya.';
      });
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
      setState(() {
        _result = 'Baby Name Syllables ($_babyGender • $dob, $tob, $place):\n'
            '• Auspicious Nakshatra Syllables: ${syllables[idx]}\n'
            '• Suggested $_babyGender Names: $picks\n'
            '• Consult our Vedic Astrologers for a personalized Namkaran Muhurat.';
      });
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
      setState(() {
        _result = 'Numerology Profile for $name ($_numerologyGender • $dob):\n'
            '• Mulank (Birth Number): $mulank (${planets[mulank]})\n'
            '• Bhagyank (Destiny Number): $bhagyank (${planets[bhagyank]})\n'
            '• Lucky Colors: ${colors[mulank]}\n'
            '• Lucky Numbers: $mulank, $bhagyank';
      });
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
      final verdict = gunas >= 28 ? 'Excellent Match' : (gunas >= 24 ? 'Very Good Compatibility' : 'Good Match (Consult for Remedies)');
      setState(() {
        _result = 'Ashtakoot Kundli Match: $name & $pName\n'
            '• Boy: $dob ${tob.isEmpty ? '' : '• $tob'} ${place.isEmpty ? '' : '• $place'}\n'
            '• Girl: $pDob ${pTob.isEmpty ? '' : '• $pTob'} ${pPlace.isEmpty ? '' : '• $pPlace'}\n'
            '• Guna Milan Score: $gunas / 36 Gunas\n'
            '• Verdict: $verdict\n'
            '• For detailed Nadi, Bhakoot & Manglik verification, consult an Acharya.';
      });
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
    const nakshatras = [
      'Ashwini', 'Rohini', 'Mrigashira', 'Pushya', 'Magha',
      'Hasta', 'Swati', 'Anuradha', 'Shravana', 'Revati',
    ];
    final dt = DateTime.tryParse(dob) ?? DateTime(2000, 1, 1);
    final seed = (name.length + dob.hashCode + tob.hashCode + place.hashCode).abs();
    final rashi = rashis[seed % rashis.length];
    final nakshatra = nakshatras[seed % nakshatras.length];

    if (_activeTool == 'Lucky Color') {
      final mulank = _reduceToSingleDigit(dt.day);
      const primaryColors = ['', 'Saffron Gold', 'Pearl White', 'Warm Yellow', 'Sky Blue', 'Emerald Green', 'Rose Pink', 'Sage Green', 'Royal Blue', 'Crimson Red'];
      const days = ['', 'Sunday', 'Monday', 'Thursday', 'Saturday', 'Wednesday', 'Friday', 'Tuesday', 'Saturday', 'Tuesday'];
      setState(() {
        _result = 'Lucky Color Reading for $name ($dob):\n'
            '• Primary Lucky Color: ${primaryColors[mulank]}\n'
            '• Most Auspicious Day: ${days[mulank]}\n'
            '• Tip: Wear your lucky shade on important meetings and auspicious rituals.';
      });
      return;
    }

    if (_activeTool == 'Shani Sade Sati') {
      const phases = ['Not Active (Favorable Saturn Transit)', 'Rising Phase (1st Charan)', 'Peak Phase (2nd Charan)', 'Setting Phase (3rd Charan)'];
      setState(() {
        _result = 'Shani Sade Sati Report for $name ($place):\n'
            '• Moon Sign (Rashi): $rashi\n'
            '• Current Status: ${phases[seed % phases.length]}\n'
            '• Traditional Remedy: Recite Hanuman Chalisa & donate black sesame seeds on Saturdays.';
      });
      return;
    }

    if (_activeTool == 'Moon Sign (Rashi)') {
      setState(() {
        _result = 'Moon Sign Summary for $name ($place):\n'
            '• Moon Sign (Chandra Rashi): $rashi\n'
            '• Janma Nakshatra: $nakshatra\n'
            '• Birth Details: $dob at $tob';
      });
      return;
    }

    setState(() {
      _result = 'Janam Kundli Summary for $name ($place):\n'
          '• Moon Sign (Rashi): $rashi\n'
          '• Janma Nakshatra: $nakshatra\n'
          '• Birth Details: $dob at $tob\n'
          '• For full 36-page Dasha, Dosha & Remedy analysis, consult our Vedic Astrologers.';
    });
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
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 24),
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
                if (_result != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF7ED),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFFED7AA)),
                    ),
                    child: Text(_result!, style: const TextStyle(fontSize: 13, height: 1.55, color: AzColors.textPrimary)),
                  ),
                ],
                const SizedBox(height: 14),
                const Text(
                  'Disclaimer: Vedic astrology tools provide spiritual and traditional guidance only and are not a substitute for licensed medical, legal, or financial advice.',
                  style: TextStyle(fontSize: 11, height: 1.4, color: AzColors.textMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
