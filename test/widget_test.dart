import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:hirehub/controllers/job_controller.dart';
import 'package:hirehub/models/job_model.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('JobController Bookmark Tests', () {
    late JobController controller;
    late JobModel testJob;

    setUp(() {
      Get.testMode = true;
      controller = JobController();
      testJob = JobModel(
        title: 'Software Engineer',
        companyName: 'Tech Corp',
        location: 'Remote',
        description: 'Design and build software',
        url: 'https://example.com/job1',
      );
    });

    tearDown(() {
      Get.reset();
    });

    test('Initial bookmarks list should be empty', () {
      expect(controller.bookmarkedJobs.isEmpty, true);
    });

    test('isBookmarked should return false initially', () {
      expect(controller.isBookmarked(testJob), false);
    });

    test('toggleBookmark should add a job to bookmarks if not present', () {
      controller.toggleBookmark(testJob);
      expect(controller.bookmarkedJobs.length, 1);
      expect(controller.bookmarkedJobs.first, testJob);
      expect(controller.isBookmarked(testJob), true);
    });

    test('toggleBookmark should remove a job from bookmarks if already present', () {
      controller.toggleBookmark(testJob);
      expect(controller.isBookmarked(testJob), true);

      controller.toggleBookmark(testJob);
      expect(controller.bookmarkedJobs.isEmpty, true);
      expect(controller.isBookmarked(testJob), false);
    });

    test('toggleBookmark should prevent duplicates', () {
      controller.toggleBookmark(testJob);
      
      final duplicateJob = JobModel(
        title: 'Software Engineer',
        companyName: 'Tech Corp',
        location: 'Remote',
        description: 'Design and build software',
        url: 'https://example.com/job1',
      );

      // It should match operator == and remove it since it's already present
      controller.toggleBookmark(duplicateJob);
      expect(controller.bookmarkedJobs.isEmpty, true);
    });
  });
}
