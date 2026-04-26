import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:geolocator/geolocator.dart';

import '../../models/post_model.dart';
import '../../services/database_service.dart';
import '../../utils/app_colors.dart';
import '../../services/notification_service.dart';
import '../../services/firestore_service.dart';

class AddPostScreen extends StatefulWidget {
  const AddPostScreen({super.key});

  static const routeName = '/add-post';

  @override
  State<AddPostScreen> createState() => _AddPostScreenState();
}

class _AddPostScreenState extends State<AddPostScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _positionController = TextEditingController();
  final TextEditingController _neededPlayersController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _eventDateController = TextEditingController();
  final TextEditingController _deadlineController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  String _selectedCategory = 'Futsal';
  bool _isLoading = false;
  double? _latitude;
  double? _longitude;

  final List<String> _categories = const [
    'Futsal',
    'Basket',
    'Mobile Legends',
    'Valorant',
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _positionController.dispose();
    _neededPlayersController.dispose();
    _locationController.dispose();
    _eventDateController.dispose();
    _deadlineController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickDate(TextEditingController controller) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );

    if (pickedDate == null) return;

    final formatted =
        '${pickedDate.day.toString().padLeft(2, '0')}/${pickedDate.month.toString().padLeft(2, '0')}/${pickedDate.year}';

    controller.text = formatted;
  }

  Future<void> _getCurrentLocation() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Izin lokasi dibutuhkan untuk mengambil lokasi.'),
          ),
        );
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() {
        _latitude = position.latitude;
        _longitude = position.longitude;
        _locationController.text =
            'Lat: ${position.latitude.toStringAsFixed(5)}, Lng: ${position.longitude.toStringAsFixed(5)}';
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lokasi berhasil diambil.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengambil lokasi: $e'),
        ),
      );
    }
  }

  Future<void> _savePost() async {
    if (!_formKey.currentState!.validate()) return;

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('User belum login.'),
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final post = PostModel(
        title: _titleController.text.trim(),
        category: _selectedCategory,
        positionNeeded: _positionController.text.trim(),
        neededPlayers: int.parse(_neededPlayersController.text.trim()),
        location: _locationController.text.trim(),
        eventDate: _eventDateController.text.trim(),
        deadline: _deadlineController.text.trim(),
        description: _descriptionController.text.trim(),
        createdBy: user.email ?? 'unknown@email.com',
        ownerUid: user.uid,
        latitude: _latitude,
        longitude: _longitude,
      );

          final postMap = post.toMap();

          // ✅ simpan ke SQLite
          await DatabaseService.instance.insertPost(postMap);

          // ✅ simpan ke Firestore
          try {
            await FirestoreService().createPost(postData: postMap);
          } catch (e) {
            print('Firestore error: $e');
          }

        await NotificationService.instance.showNotification(
          id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
          title: 'Posting Berhasil Dibuat',
          body: 'Recruitment "${_titleController.text.trim()}" berhasil dipublikasikan.',
        );

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Posting berhasil dibuat.'),
          ),
        );

        Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan post: $e'),
        ),
      );
    } finally {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
    }
  }

  String? _validateRequired(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return '$label wajib diisi';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        title: const Text(
          'Add Recruitment Post',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildSection(
                title: 'Basic Info',
                child: Column(
                  children: [
                    _buildTextField(
                      controller: _titleController,
                      label: 'Judul Postingan',
                      icon: Icons.title_rounded,
                      validator: (value) =>
                          _validateRequired(value, 'Judul postingan'),
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      value: _selectedCategory,
                      dropdownColor: AppColors.surface,
                      style: const TextStyle(color: AppColors.textPrimary),
                      decoration: _inputDecoration(
                        label: 'Kategori',
                        icon: Icons.category_rounded,
                      ),
                      items: _categories.map((category) {
                        return DropdownMenuItem(
                          value: category,
                          child: Text(category),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedCategory = value!;
                        });
                      },
                    ),
                    const SizedBox(height: 14),
                    _buildTextField(
                      controller: _positionController,
                      label: 'Posisi yang Dibutuhkan',
                      icon: Icons.sports_esports_rounded,
                      validator: (value) =>
                          _validateRequired(value, 'Posisi yang dibutuhkan'),
                    ),
                    const SizedBox(height: 14),
                    _buildTextField(
                      controller: _neededPlayersController,
                      label: 'Jumlah Pemain Dibutuhkan',
                      icon: Icons.groups_rounded,
                      keyboardType: TextInputType.number,
                      validator: (value) =>
                          _validateRequired(value, 'Jumlah pemain'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _buildSection(
                title: 'Location & Date',
                child: Column(
                  children: [
                    _buildTextField(
                      controller: _locationController,
                      label: 'Lokasi',
                      icon: Icons.location_on_outlined,
                      validator: (value) =>
                          _validateRequired(value, 'Lokasi'),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: OutlinedButton.icon(
                        onPressed: _getCurrentLocation,
                        icon: const Icon(Icons.my_location_rounded),
                        label: const Text('Ambil Lokasi Sekarang'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.accent,
                          side: const BorderSide(color: AppColors.accent),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _eventDateController,
                      readOnly: true,
                      onTap: () => _pickDate(_eventDateController),
                      style: const TextStyle(color: AppColors.textPrimary),
                      validator: (value) =>
                          _validateRequired(value, 'Tanggal event'),
                      decoration: _inputDecoration(
                        label: 'Tanggal Event',
                        icon: Icons.event_rounded,
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _deadlineController,
                      readOnly: true,
                      onTap: () => _pickDate(_deadlineController),
                      style: const TextStyle(color: AppColors.textPrimary),
                      validator: (value) =>
                          _validateRequired(value, 'Deadline'),
                      decoration: _inputDecoration(
                        label: 'Deadline Apply',
                        icon: Icons.schedule_rounded,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _buildSection(
                title: 'Description',
                child: _buildTextField(
                  controller: _descriptionController,
                  label: 'Deskripsi',
                  icon: Icons.description_outlined,
                  maxLines: 5,
                  validator: (value) =>
                      _validateRequired(value, 'Deskripsi'),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _savePost,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.textPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: AppColors.textPrimary,
                          ),
                        )
                      : const Text(
                          'Save Post',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required String? Function(String?) validator,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: const TextStyle(color: AppColors.textPrimary),
      decoration: _inputDecoration(label: label, icon: icon),
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    required IconData icon,
  }) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: AppColors.textSecondary),
      prefixIcon: Icon(icon, color: AppColors.textSecondary),
      filled: true,
      fillColor: AppColors.background.withOpacity(0.4),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.accent),
      ),
    );
  }
}