import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../controllers/job_controller.dart';
import '../models/job_model.dart';
import '../theme/app_theme.dart';

class JobDetailScreen extends StatelessWidget {
  final JobModel job;

  const JobDetailScreen({
    super.key,
    required this.job,
  });

  // ─── URL Launcher ─────────────────────────────────────────────────────────

  Future<void> _launchJobUrl() async {
    if (job.url.isEmpty) {
      _showSnackBar('No URL available for this job.');
      return;
    }

    final uri = Uri.tryParse(job.url);
    if (uri == null || (!uri.hasScheme)) {
      _showSnackBar('Invalid job URL.');
      return;
    }

    try {
      // Try external browser first
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        // Fallback: in-app browser (WebView)
        await launchUrl(uri, mode: LaunchMode.inAppBrowserView);
      }
    } catch (_) {
      // Last resort: platform default
      try {
        await launchUrl(uri, mode: LaunchMode.platformDefault);
      } catch (e) {
        _showSnackBar('Could not open this link: ${uri.toString()}');
      }
    }
  }

  void _showSnackBar(String message) {
    Get.snackbar(
      'Notice',
      message,
      backgroundColor: const Color(0xFFEF4444),
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
    );
  }

  // ─── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<JobController>();

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Get.back(),
          tooltip: 'Back to jobs',
        ),
        title: const Text('Job Details'),
        actions: [
          // Bookmark toggle reactive to controller — no setState
          Obx(() {
            final saved = controller.isBookmarked(job);
            return IconButton(
              onPressed: () => controller.toggleBookmark(job),
              tooltip: saved ? 'Remove bookmark' : 'Save job',
              icon: Icon(
                saved
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                color: saved
                    ? AppTheme.heartActive
                    : AppTheme.textSecondary,
              ),
            );
          }),
        ],
      ),
      body: Column(
        children: [
          // Scrollable content area
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildJobHeader(),
                  const SizedBox(height: 16),
                  _buildLocationCard(),
                  const SizedBox(height: 24),
                  _buildDescriptionSection(),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
          // Sticky Apply Now button — always visible
          _buildApplyButton(),
        ],
      ),
    );
  }

  // ─── Job Header Card ──────────────────────────────────────────────────────

  Widget _buildJobHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppTheme.accentLight,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Center(
              child: Text(
                job.companyName.isNotEmpty
                    ? job.companyName[0].toUpperCase()
                    : '?',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.accent,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  job.title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textPrimary,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  job.companyName,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppTheme.accent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── Location Card ────────────────────────────────────────────────────────

  Widget _buildLocationCard() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Row(
        children: [
          const Icon(Icons.location_on_rounded,
              color: AppTheme.accent, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              job.location,
              style: const TextStyle(
                fontSize: 14,
                color: AppTheme.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Description Section ──────────────────────────────────────────────────

  Widget _buildDescriptionSection() {
    // Strip HTML tags — descriptions from API often contain raw HTML
    final clean = job.description
        .replaceAll(RegExp(r'<br\s*/?>'), '\n')
        .replaceAll(RegExp(r'<li>'), '\n• ')
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll(RegExp(r'&amp;'), '&')
        .replaceAll(RegExp(r'&nbsp;'), ' ')
        .replaceAll(RegExp(r'&lt;'), '<')
        .replaceAll(RegExp(r'&gt;'), '>')
        .replaceAll(RegExp(r'\n{3,}'), '\n\n')
        .trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'About the Role',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppTheme.borderColor),
          ),
          child: Text(
            clean.isEmpty ? 'No description available.' : clean,
            style: const TextStyle(
              fontSize: 14,
              color: AppTheme.textSecondary,
              height: 1.75,
            ),
          ),
        ),
      ],
    );
  }

  // ─── Apply Now Button ─────────────────────────────────────────────────────

  Widget _buildApplyButton() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        border: Border(top: BorderSide(color: AppTheme.borderColor)),
      ),
      child: Semantics(
        label: 'Apply now for ${job.title} at ${job.companyName}',
        button: true,
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _launchJobUrl,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.accent,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              elevation: 0,
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Apply Now',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.2,
                  ),
                ),
                SizedBox(width: 8),
                Icon(Icons.open_in_new_rounded, size: 18),
              ],
            ),
          ),
        ),
      ),
    );
  }
}