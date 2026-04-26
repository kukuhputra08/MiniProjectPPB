import 'package:flutter/material.dart';

import '../../models/post_model.dart';
import '../../services/database_service.dart';
import '../../utils/app_colors.dart';

class EditPostScreen extends StatefulWidget {
  const EditPostScreen({super.key});

  static const routeName = '/edit-post';

  @override
  State<EditPostScreen> createState() => _EditPostScreenState();
}

class _EditPostScreenState extends State<EditPostScreen> {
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
  PostModel? _post;

  final List<String> _categories = const [
    'Futsal',
    'Basket',
    'Mobile Legends',
    'Valorant',
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_post != null) return;

    final args = ModalRoute.of(context)?.settings.arguments;
    if (args != null && args is PostModel) {
      _post = args;
      _selectedCategory = args.category;
      _titleController.text = args.title;
      _positionController.text = args.positionNeeded;
      _neededPlayersController.text = args.neededPlayers.toString();
      _locationController.text = args.location;
      _eventDateController.text = args.eventDate;
      _deadlineController.text = args.deadline;
      _descriptionController.text = args.description;
      _latitude = args.latitude;
      _longitude = args.longitude;
    }
  }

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

  Future<void> _updatePost() async {
    if (!_formKey.currentState!.validate()) return;
    if (_post == null || _post!.id == null) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final updatedPost = PostModel(
        id: _post!.id,
        title: _titleController.text.trim(),
        category: _selectedCategory,
        positionNeeded: _positionController.text.trim(),
        neededPlayers: int.parse(_neededPlayersController.text.trim()),
        location: _locationController.text.trim(),
        eventDate: _eventDateController.text.trim(),
        deadline: _deadlineController.text.trim(),
        description: _descriptionController.text.trim(),
        createdBy: _post!.createdBy,
        ownerUid: _post!.ownerUid,
        imagePath: _post!.imagePath,
        latitude: _latitude,
        longitude: _longitude,
      );

      await DatabaseService.instance.updatePost(
        _post!.id!,
        updatedPost.toMap(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Posting berhasil diupdate.'),
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal update post: $e'),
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
    if (_post == null) {
      return const Scaffold(
        body: Center(
          child: Text('Post tidak ditemukan'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        title: const Text(
          'Edit Post',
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
                  onPressed: _isLoading ? null : _updatePost,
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
                          'Update Post',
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