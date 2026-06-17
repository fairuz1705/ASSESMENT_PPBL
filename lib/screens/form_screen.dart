import 'package:flutter/material.dart';
import 'package:tubesppbl/helpers/database_helper.dart';
import 'package:tubesppbl/helpers/preference_helper.dart';
import 'package:tubesppbl/models/partner_model.dart';
import 'package:tubesppbl/models/training_model.dart';
import 'package:tubesppbl/widgets/intensity_dial.dart';

class FormScreen extends StatefulWidget {
  final String? prefilledVenue;
  final String? prefilledSport;
  final String? prefilledDate;
  final String? prefilledTime;
  final int initialTab;

  const FormScreen({
    super.key,
    this.prefilledVenue,
    this.prefilledSport,
    this.prefilledDate,
    this.prefilledTime,
    this.initialTab = 0,
  });

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Global Keys for Validation
  final _partnerFormKey = GlobalKey<FormState>();
  final _trainingFormKey = GlobalKey<FormState>();

  // Text Controllers - Partner Finder (Mabar)
  final _partnerCreatorNameController = TextEditingController();
  final _partnerDateController = TextEditingController();
  final _partnerTimeController = TextEditingController();
  final _partnerVenueController = TextEditingController();
  String _partnerSelectedSport = 'Padel';
  int _partnerSlotsNeeded = 2;

  // Text Controllers - Training (Latihan)
  final _trainingTitleController = TextEditingController();
  final _trainingDescriptionController = TextEditingController();
  final _trainingDateController = TextEditingController();
  final _trainingTimeController = TextEditingController();
  final _trainingNotesController = TextEditingController();
  String _trainingSelectedSport = 'Padel';
  double _selectedIntensity = 5.0;

  final List<String> _sportsList = ['Padel', 'Tennis', 'Futsal', 'Sepak Bola', 'Badminton', 'Basketball', 'Volleyball'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this, initialIndex: widget.initialTab);
    _loadUserPreferences();
    _applyPrefilledValues();
  }

  void _applyPrefilledValues() {
    if (widget.prefilledVenue != null) {
      _partnerVenueController.text = widget.prefilledVenue!;
    }
    if (widget.prefilledDate != null) {
      _partnerDateController.text = widget.prefilledDate!;
      _trainingDateController.text = widget.prefilledDate!;
    }
    if (widget.prefilledTime != null) {
      _partnerTimeController.text = widget.prefilledTime!;
      _trainingTimeController.text = widget.prefilledTime!;
    }
    if (widget.prefilledSport != null && _sportsList.contains(widget.prefilledSport)) {
      _partnerSelectedSport = widget.prefilledSport!;
      _trainingSelectedSport = widget.prefilledSport!;
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    
    _partnerCreatorNameController.dispose();
    _partnerDateController.dispose();
    _partnerTimeController.dispose();
    _partnerVenueController.dispose();

    _trainingTitleController.dispose();
    _trainingDescriptionController.dispose();
    _trainingDateController.dispose();
    _trainingTimeController.dispose();
    _trainingNotesController.dispose();

    super.dispose();
  }

  // Pre-populate fields based on user SharedPreferences
  Future<void> _loadUserPreferences() async {
    final userName = await PreferenceHelper.getUserName();
    final favSport = await PreferenceHelper.getFavoriteSport();

    setState(() {
      _partnerCreatorNameController.text = userName;
      if (_sportsList.contains(favSport)) {
        // Only set if not already overridden by prefilled params
        if (widget.prefilledSport == null) {
          _partnerSelectedSport = favSport;
          _trainingSelectedSport = favSport;
        }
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



  // Save Partner Request
  Future<void> _savePartnerRequest() async {
    if (_partnerFormKey.currentState!.validate()) {
      // Generate a realistic mock distance between 0.5 and 4.0 km
      final mockDistance = double.parse((0.5 + (DateTime.now().millisecond % 35) / 10.0).toStringAsFixed(1));

      final request = PartnerRequest(
        creatorName: _partnerCreatorNameController.text.trim(),
        sportType: _partnerSelectedSport,
        matchDate: _partnerDateController.text.trim(),
        matchTime: _partnerTimeController.text.trim(),
        venue: _partnerVenueController.text.trim(),
        slotsNeeded: _partnerSlotsNeeded,
        distanceKm: mockDistance,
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

  // Save Training Session
  Future<void> _saveTrainingSession() async {
    if (_trainingFormKey.currentState!.validate()) {
      final training = PersonalTraining(
        title: _trainingTitleController.text.trim(),
        sportType: _trainingSelectedSport,
        date: _trainingDateController.text.trim(),
        time: _trainingTimeController.text.trim(),
        description: "[Intensitas: ${_selectedIntensity.toStringAsFixed(1)}/10] ${_trainingDescriptionController.text.trim()}",
        isCompleted: false,
        notes: _trainingNotesController.text.trim(),
      );

      await DatabaseHelper.instance.insertPersonalTraining(training);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Rencana latihan berhasil disimpan!'),
            backgroundColor: Colors.teal,
          ),
        );
        Navigator.pop(context, true); // Pop back with success signal
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: isDark ? Colors.white : Colors.black87),
          onPressed: () => Navigator.pop(context, false),
        ),
        title: Text(
          'Tambah Aktivitas Baru',
          style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontWeight: FontWeight.bold),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: isDark ? Colors.tealAccent : const Color(0xFF0D9488),
          labelColor: isDark ? Colors.tealAccent : const Color(0xFF0D9488),
          unselectedLabelColor: isDark ? Colors.grey : Colors.grey.shade600,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          tabs: const [
            Tab(text: 'Mabar'),
            Tab(text: 'Latihan'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildPartnerForm(),
          _buildTrainingForm(),
        ],
      ),
    );
  }



  // Partner Request Form Widget (Mabar)
  Widget _buildPartnerForm() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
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
          Text(
            'Jumlah Partner yang Dibutuhkan',
            style: TextStyle(color: isDark ? Colors.grey : Colors.black54, fontSize: 12),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              CircleAvatar(
                backgroundColor: isDark ? const Color(0xFF1E1E2E) : Colors.grey.shade200,
                child: IconButton(
                  icon: Icon(Icons.remove, color: isDark ? Colors.tealAccent : const Color(0xFF0D9488)),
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
                  style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              CircleAvatar(
                backgroundColor: isDark ? const Color(0xFF1E1E2E) : Colors.grey.shade200,
                child: IconButton(
                  icon: Icon(Icons.add, color: isDark ? Colors.tealAccent : const Color(0xFF0D9488)),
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

  // Training Session Form Widget (Latihan)
  Widget _buildTrainingForm() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Form(
      key: _trainingFormKey,
      child: ListView(
        padding: const EdgeInsets.all(20.0),
        children: [
          _buildTextField(
            controller: _trainingTitleController,
            label: 'Nama Program Latihan',
            hint: 'Contoh: Drill Servis Flat & Slice',
            icon: Icons.fitness_center_outlined,
            validator: (value) => value == null || value.trim().isEmpty ? 'Nama program latihan wajib diisi' : null,
          ),
          const SizedBox(height: 16),
          _buildDropdown(
            value: _trainingSelectedSport,
            label: 'Cabang Olahraga',
            items: _sportsList,
            onChanged: (val) {
              if (val != null) {
                setState(() => _trainingSelectedSport = val);
              }
            },
          ),
          const SizedBox(height: 16),
          _buildDatePickerField(
            controller: _trainingDateController,
            label: 'Tanggal Latihan',
            onTap: () => _selectDate(context, _trainingDateController),
            validator: (value) => value == null || value.trim().isEmpty ? 'Tanggal wajib dipilih' : null,
          ),
          const SizedBox(height: 16),
          _buildTextField(
            controller: _trainingTimeController,
            label: 'Waktu Latihan (Jam)',
            hint: 'Contoh: 07:00 - 08:00',
            icon: Icons.access_time,
            validator: (value) => value == null || value.trim().isEmpty ? 'Waktu latihan wajib diisi' : null,
          ),
          const SizedBox(height: 16),
          _buildTextField(
            controller: _trainingDescriptionController,
            label: 'Detail Program / Fokus Drill Latihan',
            hint: 'Contoh: Latihan mandiri 50x servis flat di deuce court.',
            icon: Icons.description_outlined,
            validator: (value) => value == null || value.trim().isEmpty ? 'Detail program wajib diisi' : null,
          ),
          const SizedBox(height: 16),
          _buildTextField(
            controller: _trainingNotesController,
            label: 'Catatan Awal / Target Evaluasi (Opsional)',
            hint: 'Contoh: Fokus perbaiki putaran slice dan pergelangan tangan.',
            icon: Icons.assignment_outlined,
            validator: (value) => null, // Optional field
          ),
          const SizedBox(height: 24),
          Center(
            child: Text(
              'Target Intensitas Latihan (Seret Lingkaran)',
              style: TextStyle(color: isDark ? Colors.grey : Colors.black54, fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: IntensityDial(
              initialValue: _selectedIntensity,
              onChanged: (val) {
                _selectedIntensity = val;
              },
            ),
          ),
          const SizedBox(height: 32),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: isDark ? Colors.tealAccent : const Color(0xFF0D9488),
              foregroundColor: isDark ? const Color(0xFF0F0F1E) : Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 4,
            ),
            onPressed: _saveTrainingSession,
            child: const Text(
              'Simpan Rencana Latihan',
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: isDark ? Colors.grey : Colors.black54, fontSize: 12)),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          validator: validator,
          style: TextStyle(color: isDark ? Colors.white : Colors.black87),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: isDark ? Colors.white30 : Colors.black38),
            filled: true,
            fillColor: isDark ? const Color(0xFF1E1E2E) : Colors.white,
            prefixIcon: Icon(icon, color: isDark ? Colors.tealAccent : const Color(0xFF0D9488)),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: isDark ? BorderSide.none : BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: isDark ? BorderSide.none : BorderSide(color: Colors.grey.shade300),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: isDark ? Colors.grey : Colors.black54, fontSize: 12)),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          validator: validator,
          readOnly: true,
          onTap: onTap,
          style: TextStyle(color: isDark ? Colors.white : Colors.black87),
          decoration: InputDecoration(
            hintText: 'Pilih tanggal...',
            hintStyle: TextStyle(color: isDark ? Colors.white30 : Colors.black38),
            filled: true,
            fillColor: isDark ? const Color(0xFF1E1E2E) : Colors.white,
            prefixIcon: Icon(Icons.calendar_today, color: isDark ? Colors.tealAccent : const Color(0xFF0D9488)),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: isDark ? BorderSide.none : BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: isDark ? BorderSide.none : BorderSide(color: Colors.grey.shade300),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: isDark ? Colors.grey : Colors.black54, fontSize: 12)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E1E2E) : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: isDark ? null : Border.all(color: Colors.grey.shade300),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              dropdownColor: isDark ? const Color(0xFF1E1E2E) : Colors.white,
              style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontSize: 16),
              icon: Icon(Icons.arrow_drop_down, color: isDark ? Colors.tealAccent : const Color(0xFF0D9488)),
              isExpanded: true,
              items: items.map((String val) {
                return DropdownMenuItem<String>(
                  value: val,
                  child: Text(val, style: TextStyle(color: isDark ? Colors.white : Colors.black87)),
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
