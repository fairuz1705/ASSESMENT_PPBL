import 'package:flutter/material.dart';
import 'package:tubesppbl/helpers/database_helper.dart';
import 'package:tubesppbl/helpers/preference_helper.dart';
import 'package:tubesppbl/models/booking_model.dart';
import 'package:tubesppbl/models/partner_model.dart';

class FormScreen extends StatefulWidget {
  const FormScreen({super.key});

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Global Keys for Validation
  final _bookingFormKey = GlobalKey<FormState>();
  final _partnerFormKey = GlobalKey<FormState>();

  // Text Controllers - Booking
  final _bookingFieldNameController = TextEditingController();
  final _bookingDateController = TextEditingController();
  final _bookingTimeController = TextEditingController();
  String _bookingSelectedSport = 'Futsal';

  // Text Controllers - Partner Finder
  final _partnerCreatorNameController = TextEditingController();
  final _partnerDateController = TextEditingController();
  final _partnerTimeController = TextEditingController();
  final _partnerVenueController = TextEditingController();
  String _partnerSelectedSport = 'Futsal';
  int _partnerSlotsNeeded = 2;

  final List<String> _sportsList = ['Futsal', 'Badminton', 'Basketball', 'Tennis', 'Volleyball'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadUserPreferences();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _bookingFieldNameController.dispose();
    _bookingDateController.dispose();
    _bookingTimeController.dispose();
    _partnerCreatorNameController.dispose();
    _partnerDateController.dispose();
    _partnerTimeController.dispose();
    _partnerVenueController.dispose();
    super.dispose();
  }

  // Pre-populate fields based on user SharedPreferences
  Future<void> _loadUserPreferences() async {
    final userName = await PreferenceHelper.getUserName();
    final favSport = await PreferenceHelper.getFavoriteSport();

    setState(() {
      _partnerCreatorNameController.text = userName;
      if (_sportsList.contains(favSport)) {
        _bookingSelectedSport = favSport;
        _partnerSelectedSport = favSport;
      }
    });
  }

  // Pick Date helper
  Future<void> _selectDate(BuildContext context, TextEditingController controller) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFF0D9488),
              onPrimary: Colors.white,
              surface: Color(0xFF1E1E2E),
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        controller.text = "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
      });
    }
  }

  // Save Booking
  Future<void> _saveBooking() async {
    if (_bookingFormKey.currentState!.validate()) {
      final booking = Booking(
        fieldName: _bookingFieldNameController.text.trim(),
        bookingDate: _bookingDateController.text.trim(),
        bookingTime: _bookingTimeController.text.trim(),
        sportType: _bookingSelectedSport,
      );

      await DatabaseHelper.instance.insertBooking(booking);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Booking lapangan berhasil disimpan!'),
            backgroundColor: Colors.teal,
          ),
        );
        Navigator.pop(context, true); // Pop back with success signal
      }
    }
  }

  // Save Partner Request
  Future<void> _savePartnerRequest() async {
    if (_partnerFormKey.currentState!.validate()) {
      final request = PartnerRequest(
        creatorName: _partnerCreatorNameController.text.trim(),
        sportType: _partnerSelectedSport,
        matchDate: _partnerDateController.text.trim(),
        matchTime: _partnerTimeController.text.trim(),
        venue: _partnerVenueController.text.trim(),
        slotsNeeded: _partnerSlotsNeeded,
      );

      await DatabaseHelper.instance.insertPartnerRequest(request);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Postingan cari partner berhasil ditambahkan!'),
            backgroundColor: Colors.teal,
          ),
        );
        Navigator.pop(context, true); // Pop back with success signal
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F0F1E),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context, false),
        ),
        title: const Text(
          'Tambah Aktivitas Baru',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.tealAccent,
          labelColor: Colors.tealAccent,
          unselectedLabelColor: Colors.grey,
          tabs: const [
            Tab(text: 'Booking Lapangan'),
            Tab(text: 'Cari Partner'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Tab 1: Booking Form
          _buildBookingForm(),

          // Tab 2: Partner Request Form
          _buildPartnerForm(),
        ],
      ),
    );
  }

  // Booking Form Widget
  Widget _buildBookingForm() {
    return Form(
      key: _bookingFormKey,
      child: ListView(
        padding: const EdgeInsets.all(20.0),
        children: [
          _buildTextField(
            controller: _bookingFieldNameController,
            label: 'Nama Lapangan / Gedung Olahraga',
            hint: 'Contoh: Gor Grogol Lapangan 2',
            icon: Icons.sports_tennis,
            validator: (value) => value == null || value.trim().isEmpty ? 'Nama lapangan wajib diisi' : null,
          ),
          const SizedBox(height: 16),
          _buildDropdown(
            value: _bookingSelectedSport,
            label: 'Cabang Olahraga',
            items: _sportsList,
            onChanged: (val) {
              if (val != null) {
                setState(() => _bookingSelectedSport = val);
              }
            },
          ),
          const SizedBox(height: 16),
          _buildDatePickerField(
            controller: _bookingDateController,
            label: 'Tanggal Booking',
            onTap: () => _selectDate(context, _bookingDateController),
            validator: (value) => value == null || value.trim().isEmpty ? 'Tanggal wajib dipilih' : null,
          ),
          const SizedBox(height: 16),
          _buildTextField(
            controller: _bookingTimeController,
            label: 'Waktu Booking (Jam)',
            hint: 'Contoh: 18:00 - 20:00',
            icon: Icons.access_time,
            validator: (value) => value == null || value.trim().isEmpty ? 'Waktu booking wajib diisi' : null,
          ),
          const SizedBox(height: 40),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.tealAccent,
              foregroundColor: const Color(0xFF0F0F1E),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 4,
            ),
            onPressed: _saveBooking,
            child: const Text(
              'Simpan Booking Lapangan',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }

  // Partner Request Form Widget
  Widget _buildPartnerForm() {
    return Form(
      key: _partnerFormKey,
      child: ListView(
        padding: const EdgeInsets.all(20.0),
        children: [
          _buildTextField(
            controller: _partnerCreatorNameController,
            label: 'Nama Pengirim / Pembuat Postingan',
            hint: 'Masukkan nama Anda',
            icon: Icons.person_outline,
            validator: (value) => value == null || value.trim().isEmpty ? 'Nama pembuat wajib diisi' : null,
          ),
          const SizedBox(height: 16),
          _buildDropdown(
            value: _partnerSelectedSport,
            label: 'Cabang Olahraga',
            items: _sportsList,
            onChanged: (val) {
              if (val != null) {
                setState(() => _partnerSelectedSport = val);
              }
            },
          ),
          const SizedBox(height: 16),
          _buildTextField(
            controller: _partnerVenueController,
            label: 'Lokasi / Nama Tempat Main',
            hint: 'Contoh: Gor Badminton Kuningan',
            icon: Icons.pin_drop_outlined,
            validator: (value) => value == null || value.trim().isEmpty ? 'Lokasi wajib diisi' : null,
          ),
          const SizedBox(height: 16),
          _buildDatePickerField(
            controller: _partnerDateController,
            label: 'Tanggal Main',
            onTap: () => _selectDate(context, _partnerDateController),
            validator: (value) => value == null || value.trim().isEmpty ? 'Tanggal wajib dipilih' : null,
          ),
          const SizedBox(height: 16),
          _buildTextField(
            controller: _partnerTimeController,
            label: 'Waktu Main (Jam)',
            hint: 'Contoh: 16:00 - 18:00',
            icon: Icons.access_time,
            validator: (value) => value == null || value.trim().isEmpty ? 'Waktu mabar wajib diisi' : null,
          ),
          const SizedBox(height: 16),
          const Text(
            'Jumlah Partner yang Dibutuhkan',
            style: TextStyle(color: Colors.grey, fontSize: 12),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              CircleAvatar(
                backgroundColor: const Color(0xFF1E1E2E),
                child: IconButton(
                  icon: const Icon(Icons.remove, color: Colors.tealAccent),
                  onPressed: () {
                    if (_partnerSlotsNeeded > 1) {
                      setState(() => _partnerSlotsNeeded--);
                    }
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Text(
                  '$_partnerSlotsNeeded Orang',
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              CircleAvatar(
                backgroundColor: const Color(0xFF1E1E2E),
                child: IconButton(
                  icon: const Icon(Icons.add, color: Colors.tealAccent),
                  onPressed: () {
                    if (_partnerSlotsNeeded < 22) {
                      setState(() => _partnerSlotsNeeded++);
                    }
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 40),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.tealAccent,
              foregroundColor: const Color(0xFF0F0F1E),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 4,
            ),
            onPressed: _savePartnerRequest,
            child: const Text(
              'Posting Cari Partner',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }

  // Custom Input Field builder
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required String? Function(String?) validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          validator: validator,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Colors.white30),
            filled: true,
            fillColor: const Color(0xFF1E1E2E),
            prefixIcon: Icon(icon, color: Colors.tealAccent),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }

  // Custom Date Picker Field builder
  Widget _buildDatePickerField({
    required TextEditingController controller,
    required String label,
    required VoidCallback onTap,
    required String? Function(String?) validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          validator: validator,
          readOnly: true,
          onTap: onTap,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: 'Pilih tanggal...',
            hintStyle: const TextStyle(color: Colors.white30),
            filled: true,
            fillColor: const Color(0xFF1E1E2E),
            prefixIcon: const Icon(Icons.calendar_today, color: Colors.tealAccent),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }

  // Custom Dropdown builder
  Widget _buildDropdown({
    required String value,
    required String label,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFF1E1E2E),
            borderRadius: BorderRadius.circular(12),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              dropdownColor: const Color(0xFF1E1E2E),
              style: const TextStyle(color: Colors.white, fontSize: 16),
              icon: const Icon(Icons.arrow_drop_down, color: Colors.tealAccent),
              isExpanded: true,
              items: items.map((String val) {
                return DropdownMenuItem<String>(
                  value: val,
                  child: Text(val),
                );
              }).toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }
}
