import 'package:get/get.dart';
import '../models/job_model.dart';
import '../services/job_service.dart';

/// Represents every possible state of the job feed pipeline.
/// Using an enum instead of booleans avoids impossible states.
enum FetchStatus { idle, loading, success, empty, error }

class JobController extends GetxController {

  // Service injected via GetX — not newed directly in widgets
  final JobService _service = JobService();

  // ─── Reactive State ────────────────────────────────────────────────────────
  final Rx<FetchStatus>  status            = FetchStatus.idle.obs;
  final RxList<JobModel> allJobs           = <JobModel>[].obs;
  final RxList<JobModel> filteredJobs      = <JobModel>[].obs;
  final RxList<JobModel> bookmarkedJobs    = <JobModel>[].obs;
  final RxString         errorMessage      = ''.obs;
  final RxString         searchQuery       = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchJobs(); // Auto-fetch when controller initialises
  }

  // ─── Network Pipeline ──────────────────────────────────────────────────────

  Future<void> fetchJobs() async {
    status.value       = FetchStatus.loading;
    errorMessage.value = '';

    try {
      final jobs = await _service.fetchJobs();
      allJobs.assignAll(jobs);

      if (jobs.isEmpty) {
        status.value = FetchStatus.empty;
      } else {
        status.value = FetchStatus.success;
        _applySearch(searchQuery.value); // Re-apply any active search
      }
    } catch (e) {
      status.value       = FetchStatus.error;
      errorMessage.value =
      'Couldn\'t load jobs. Please check your connection and try again.';
    }
  }

  // ─── Search / Filter ───────────────────────────────────────────────────────

  void onSearchChanged(String query) {
    searchQuery.value = query;
    _applySearch(query);
  }

  void _applySearch(String query) {
    if (query.trim().isEmpty) {
      filteredJobs.assignAll(allJobs);
      return;
    }
    final lower = query.toLowerCase();
    filteredJobs.assignAll(
      allJobs.where(
            (job) =>
        job.title.toLowerCase().contains(lower) ||
            job.companyName.toLowerCase().contains(lower),
      ),
    );
  }

  // ─── Bookmark Toggle ───────────────────────────────────────────────────────

  void toggleBookmark(JobModel job) {
    if (bookmarkedJobs.contains(job)) {
      bookmarkedJobs.remove(job);
    } else {
      bookmarkedJobs.add(job);
    }
  }

  bool isBookmarked(JobModel job) => bookmarkedJobs.contains(job);
}

