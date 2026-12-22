import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'glass_ui.dart';

/// Curated list of Indian cities and pilgrimage towns for instant offline autocomplete.
const List<String> kIndianCities = [
  'Agartala, Tripura',
  'Agra, Uttar Pradesh',
  'Ahmedabad, Gujarat',
  'Ahmednagar, Maharashtra',
  'Aizawl, Mizoram',
  'Ajmer, Rajasthan',
  'Akola, Maharashtra',
  'Aligarh, Uttar Pradesh',
  'Alwar, Rajasthan',
  'Ambala, Haryana',
  'Amravati, Maharashtra',
  'Amritsar, Punjab',
  'Anand, Gujarat',
  'Anantapur, Andhra Pradesh',
  'Asansol, West Bengal',
  'Aurangabad, Maharashtra',
  'Ayodhya, Uttar Pradesh',
  'Azamgarh, Uttar Pradesh',
  'Bareilly, Uttar Pradesh',
  'Bathinda, Punjab',
  'Begusarai, Bihar',
  'Belagavi, Karnataka',
  'Bengaluru, Karnataka',
  'Bhagalpur, Bihar',
  'Bharatpur, Rajasthan',
  'Bhavnagar, Gujarat',
  'Bhilai, Chhattisgarh',
  'Bhilwara, Rajasthan',
  'Bhopal, Madhya Pradesh',
  'Bhubaneswar, Odisha',
  'Bikaner, Rajasthan',
  'Bilaspur, Chhattisgarh',
  'Bodh Gaya, Bihar',
  'Bokaro, Jharkhand',
  'Chandigarh, Chandigarh',
  'Chennai, Tamil Nadu',
  'Chhindwara, Madhya Pradesh',
  'Coimbatore, Tamil Nadu',
  'Cuttack, Odisha',
  'Darbhanga, Bihar',
  'Darjeeling, West Bengal',
  'Davanagere, Karnataka',
  'Dehradun, Uttarakhand',
  'Deoghar, Jharkhand',
  'Dewas, Madhya Pradesh',
  'Dhanbad, Jharkhand',
  'Dharamshala, Himachal Pradesh',
  'Dibrugarh, Assam',
  'Dimapur, Nagaland',
  'Durgapur, West Bengal',
  'Dwarka, Gujarat',
  'Erode, Tamil Nadu',
  'Faridabad, Haryana',
  'Firozabad, Uttar Pradesh',
  'Gandhinagar, Gujarat',
  'Gangtok, Sikkim',
  'Gaya, Bihar',
  'Ghaziabad, Uttar Pradesh',
  'Gorakhpur, Uttar Pradesh',
  'Greater Noida, Uttar Pradesh',
  'Guntur, Andhra Pradesh',
  'Gurugram, Haryana',
  'Guwahati, Assam',
  'Gwalior, Madhya Pradesh',
  'Haldwani, Uttarakhand',
  'Haridwar, Uttarakhand',
  'Hisar, Haryana',
  'Hosur, Tamil Nadu',
  'Howrah, West Bengal',
  'Hubballi, Karnataka',
  'Hyderabad, Telangana',
  'Imphal, Manipur',
  'Indore, Madhya Pradesh',
  'Itanagar, Arunachal Pradesh',
  'Jabalpur, Madhya Pradesh',
  'Jaipur, Rajasthan',
  'Jalandhar, Punjab',
  'Jalgaon, Maharashtra',
  'Jammu, Jammu & Kashmir',
  'Jamnagar, Gujarat',
  'Jamshedpur, Jharkhand',
  'Jhansi, Uttar Pradesh',
  'Jodhpur, Rajasthan',
  'Jorhat, Assam',
  'Junagadh, Gujarat',
  'Kakinada, Andhra Pradesh',
  'Kalaburagi, Karnataka',
  'Kalyan, Maharashtra',
  'Kanchipuram, Tamil Nadu',
  'Kannur, Kerala',
  'Kanpur, Uttar Pradesh',
  'Kanyakumari, Tamil Nadu',
  'Karnal, Haryana',
  'Kashi (Varanasi), Uttar Pradesh',
  'Katra, Jammu & Kashmir',
  'Khammam, Telangana',
  'Kharagpur, West Bengal',
  'Kochi, Kerala',
  'Kohima, Nagaland',
  'Kolhapur, Maharashtra',
  'Kolkata, West Bengal',
  'Kollam, Kerala',
  'Kota, Rajasthan',
  'Kozhikode, Kerala',
  'Kullu, Himachal Pradesh',
  'Kurukshetra, Haryana',
  'Latur, Maharashtra',
  'Leh, Ladakh',
  'Lucknow, Uttar Pradesh',
  'Ludhiana, Punjab',
  'Madurai, Tamil Nadu',
  'Malappuram, Kerala',
  'Manali, Himachal Pradesh',
  'Mangaluru, Karnataka',
  'Mathura, Uttar Pradesh',
  'Meerut, Uttar Pradesh',
  'Moradabad, Uttar Pradesh',
  'Mumbai, Maharashtra',
  'Muzaffarpur, Bihar',
  'Mysuru, Karnataka',
  'Nadiad, Gujarat',
  'Nagercoil, Tamil Nadu',
  'Nagpur, Maharashtra',
  'Nainital, Uttarakhand',
  'Nanded, Maharashtra',
  'Nashik, Maharashtra',
  'Navi Mumbai, Maharashtra',
  'Nellore, Andhra Pradesh',
  'New Delhi, Delhi',
  'Nizamabad, Telangana',
  'Noida, Uttar Pradesh',
  'Palakkad, Kerala',
  'Panaji, Goa',
  'Panipat, Haryana',
  'Patiala, Punjab',
  'Patna, Bihar',
  'Pimpri-Chinchwad, Maharashtra',
  'Pondicherry, Puducherry',
  'Porbandar, Gujarat',
  'Prayagraj, Uttar Pradesh',
  'Pune, Maharashtra',
  'Puri, Odisha',
  'Purnia, Bihar',
  'Pushkar, Rajasthan',
  'Raipur, Chhattisgarh',
  'Rajahmundry, Andhra Pradesh',
  'Rajkot, Gujarat',
  'Rameswaram, Tamil Nadu',
  'Ranchi, Jharkhand',
  'Ratlam, Madhya Pradesh',
  'Rewa, Madhya Pradesh',
  'Rishikesh, Uttarakhand',
  'Rohtak, Haryana',
  'Rourkela, Odisha',
  'Sagar, Madhya Pradesh',
  'Saharanpur, Uttar Pradesh',
  'Salem, Tamil Nadu',
  'Sambalpur, Odisha',
  'Sangli, Maharashtra',
  'Satna, Madhya Pradesh',
  'Secunderabad, Telangana',
  'Shillong, Meghalaya',
  'Shimla, Himachal Pradesh',
  'Shirdi, Maharashtra',
  'Shivamogga, Karnataka',
  'Sikar, Rajasthan',
  'Silchar, Assam',
  'Siliguri, West Bengal',
  'Solapur, Maharashtra',
  'Somnath, Gujarat',
  'Sonipat, Haryana',
  'Srinagar, Jammu & Kashmir',
  'Surat, Gujarat',
  'Thane, Maharashtra',
  'Thanjavur, Tamil Nadu',
  'Thiruvananthapuram, Kerala',
  'Thrissur, Kerala',
  'Tiruchirappalli, Tamil Nadu',
  'Tirunelveli, Tamil Nadu',
  'Tirupati, Andhra Pradesh',
  'Udaipur, Rajasthan',
  'Ujjain, Madhya Pradesh',
  'Vadodara, Gujarat',
  'Vapi, Gujarat',
  'Varanasi, Uttar Pradesh',
  'Vasai-Virar, Maharashtra',
  'Vellore, Tamil Nadu',
  'Vijayawada, Andhra Pradesh',
  'Visakhapatnam, Andhra Pradesh',
  'Vrindavan, Uttar Pradesh',
  'Warangal, Telangana',
];

/// Indian city input with instant local autocomplete and optional Nominatim India fallback.
class IndianCityField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String hint;

  const IndianCityField({
    super.key,
    required this.controller,
    this.label = 'Birth Place (City, India)',
    this.hint = 'Type Indian city name...',
  });

  @override
  State<IndianCityField> createState() => _IndianCityFieldState();
}

class _IndianCityFieldState extends State<IndianCityField> {
  static final Dio _nominatimDio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 4),
      receiveTimeout: const Duration(seconds: 4),
      headers: {'User-Agent': 'AstroZivaApp/1.0'},
    ),
  );
  final FocusNode _focusNode = FocusNode();
  Timer? _debounce;
  List<String> _suggestions = [];
  bool _showDropdown = false;
  bool _loadingRemote = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    if (!_focusNode.hasFocus) {
      Future.delayed(const Duration(milliseconds: 140), () {
        if (mounted && !_focusNode.hasFocus) {
          setState(() => _showDropdown = false);
        }
      });
    } else if (widget.controller.text.trim().isNotEmpty) {
      _updateMatches(widget.controller.text);
    }
  }

  void _updateMatches(String raw) {
    final query = raw.trim().toLowerCase();
    _debounce?.cancel();

    if (query.isEmpty) {
      setState(() {
        _suggestions = [];
        _showDropdown = false;
        _loadingRemote = false;
      });
      return;
    }

    final startsWithMatches = <String>[];
    final containsMatches = <String>[];
    for (final city in kIndianCities) {
      final lower = city.toLowerCase();
      if (lower.startsWith(query)) {
        startsWithMatches.add(city);
      } else if (lower.contains(query)) {
        containsMatches.add(city);
      }
    }

    final localMatches = [...startsWithMatches, ...containsMatches].take(6).toList();
    setState(() {
      _suggestions = localMatches;
      _showDropdown = true;
      _loadingRemote = query.length >= 3 && localMatches.length < 3;
    });

    if (query.length >= 3 && localMatches.length < 3) {
      _debounce = Timer(const Duration(milliseconds: 350), () => _fetchRemoteIndianCities(raw.trim(), localMatches));
    }
  }

  Future<void> _fetchRemoteIndianCities(String query, List<String> seed) async {
    try {
      final res = await _nominatimDio.get(
        'https://nominatim.openstreetmap.org/search',
        queryParameters: {
          'format': 'json',
          'countrycodes': 'in',
          'addressdetails': 1,
          'limit': 6,
          'q': query,
        },
      );

      if (!mounted || widget.controller.text.trim().toLowerCase() != query.toLowerCase()) return;

      final merged = List<String>.from(seed);
      final seen = merged.map((e) => e.toLowerCase()).toSet();

      if (res.data is List) {
        for (final item in res.data as List) {
          if (item is! Map) continue;
          final addr = item['address'];
          String label = '';
          if (addr is Map) {
            final city = (addr['city'] ?? addr['town'] ?? addr['village'] ?? addr['state_district'] ?? '').toString().trim();
            final state = (addr['state'] ?? '').toString().trim();
            if (city.isNotEmpty && state.isNotEmpty) {
              label = '$city, $state';
            } else if (city.isNotEmpty) {
              label = city;
            }
          }
          if (label.isEmpty) {
            final disp = (item['display_name'] ?? '').toString().split(',').take(2).map((e) => e.trim()).where((e) => e.isNotEmpty).join(', ');
            label = disp;
          }
          if (label.isNotEmpty && seen.add(label.toLowerCase())) {
            merged.add(label);
          }
        }
      }

      if (mounted) {
        setState(() {
          _suggestions = merged.take(6).toList();
          _loadingRemote = false;
          _showDropdown = _focusNode.hasFocus && _suggestions.isNotEmpty;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loadingRemote = false);
    }
  }

  void _selectCity(String city) {
    _debounce?.cancel();
    widget.controller.text = city;
    widget.controller.selection = TextSelection.collapsed(offset: city.length);
    setState(() {
      _showDropdown = false;
      _loadingRemote = false;
    });
    _focusNode.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: widget.controller,
          focusNode: _focusNode,
          onChanged: _updateMatches,
          decoration: azInputDecoration(
            widget.label,
            hint: widget.hint,
            icon: Icons.location_on_outlined,
          ).copyWith(
            suffixIcon: widget.controller.text.isNotEmpty
                ? IconButton(
                    tooltip: 'Clear city',
                    icon: const Icon(Icons.close_rounded, size: 18, color: AzColors.textMuted),
                    onPressed: () {
                      widget.controller.clear();
                      _updateMatches('');
                    },
                  )
                : const Icon(Icons.arrow_drop_down_rounded, color: AzColors.textMuted),
          ),
        ),
        if (_showDropdown && (_suggestions.isNotEmpty || _loadingRemote))
          Container(
            margin: const EdgeInsets.only(top: 4),
            constraints: const BoxConstraints(maxHeight: 210),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AzColors.borderAccent),
              boxShadow: [
                BoxShadow(
                  color: AzColors.saffron.withValues(alpha: 0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: ListView.separated(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                physics: const ClampingScrollPhysics(),
                itemCount: _suggestions.length + (_loadingRemote ? 1 : 0),
                separatorBuilder: (_, __) => const Divider(height: 1, color: AzColors.borderLight),
                itemBuilder: (_, i) {
                  if (i >= _suggestions.length) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      child: Row(
                        children: [
                          SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2)),
                          SizedBox(width: 10),
                          Text('Searching more Indian cities...', style: TextStyle(fontSize: 12, color: AzColors.textMuted)),
                        ],
                      ),
                    );
                  }
                  final city = _suggestions[i];
                  return InkWell(
                    onTap: () => _selectCity(city),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      child: Row(
                        children: [
                          const Icon(Icons.location_city_rounded, size: 16, color: AzColors.saffron),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              city,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AzColors.textPrimary),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
      ],
    );
  }
}
