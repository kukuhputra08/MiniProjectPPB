import 'dart:io';

import 'package:flutter/material.dart';

import '../../models/application_model.dart';
import '../../models/post_model.dart';
import '../../services/database_service.dart';
import '../../utils/app_colors.dart';

class ApplicantsScreen extends StatefulWidget {
  const ApplicantsScreen({super.key});

  static const routeName = '/applicants';

  @override
  State<ApplicantsScreen> createState() => _ApplicantsScreenState();
}

class _ApplicantsScreenState extends State<ApplicantsScreen> {
  List<ApplicationModel> _applications = [];
  bool _isLoading = true;

  Future<void> _loadApplicants(int postId) async {
    setState(() => _isLoading = true);

    final result =
        await DatabaseService.instance.getApplicationsByPostId(postId);

    final apps =
        result.map((e) => ApplicationModel.fromMap(e)).toList();

    setState(() {
      _applications = apps;
      _isLoading = false;
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final PostModel post =
        ModalRoute.of(context)!.settings.arguments as PostModel;

    if (post.id != null) {
      _loadApplicants(post.id!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final PostModel post =
        ModalRoute.of(context)!.settings.arguments as PostModel;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Applicants',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w800,
          ),
        ),
        iconTheme: const IconThemeData(
          color: AppColors.textPrimary,
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              post.title,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Daftar pelamar untuk posting ini',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _applications.isEmpty
                      ? const Center(
                          child: Text(
                            'Belum ada pelamar.',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        )
                      : ListView.separated(
                          itemCount: _applications.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final app = _applications[index];

                            return _buildApplicantCard(app);
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildApplicantCard(ApplicationModel app) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundImage: FileImage(File(app.selfiePath)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  app.fullName,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildRow('WhatsApp', app.whatsapp),
          _buildRow('Posisi', app.mainPosition),
          _buildRow('Pengalaman', app.experience),
        ],
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$label: ',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}