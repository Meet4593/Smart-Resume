import '../models/job_application_model.dart';
import '../services/hive_service.dart';
import '../services/firebase_service.dart';
import '../services/connectivity_service.dart';

class ApplicationRepository {
  final FirebaseService _firebaseService = FirebaseService();
  final ConnectivityService _connectivity = ConnectivityService();

  List<JobApplicationModel> getAll() {
    final apps = HiveService.getAllApplications();
    apps.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return apps;
  }

  JobApplicationModel? getById(String id) => HiveService.getApplication(id);

  List<JobApplicationModel> getByStatus(String status) {
    return getAll().where((a) => a.status == status).toList();
  }

  List<JobApplicationModel> getByResumeId(String resumeId) {
    return getAll().where((a) => a.resumeId == resumeId).toList();
  }

  List<JobApplicationModel> search(String query) {
    final q = query.toLowerCase();
    return getAll().where((a) {
      return a.company.toLowerCase().contains(q) ||
          a.role.toLowerCase().contains(q) ||
          a.location.toLowerCase().contains(q);
    }).toList();
  }

  List<JobApplicationModel> filter({
    String? status,
    DateTime? fromDate,
    DateTime? toDate,
  }) {
    return getAll().where((a) {
      if (status != null && status.isNotEmpty && a.status != status) {
        return false;
      }
      if (fromDate != null && a.dateApplied.isBefore(fromDate)) return false;
      if (toDate != null &&
          a.dateApplied.isAfter(toDate.add(const Duration(days: 1)))) {
        return false;
      }
      return true;
    }).toList();
  }

  Map<String, int> getStatusCounts() {
    final all = getAll();
    final counts = <String, int>{};
    for (final status in [
      'Applied',
      'Shortlisted',
      'Interview Scheduled',
      'Rejected',
      'Selected'
    ]) {
      counts[status] = all.where((a) => a.status == status).length;
    }
    return counts;
  }

  Future<void> save(JobApplicationModel application) async {
    await HiveService.saveApplication(application);

    if (_connectivity.isOnline) {
      try {
        await _firebaseService.syncApplicationToCloud(application);
        final synced = application.copyWith(isSynced: true);
        await HiveService.saveApplication(synced);
      } catch (_) {
        await HiveService.addToSyncQueue('app:save:${application.id}');
      }
    } else {
      await HiveService.addToSyncQueue('app:save:${application.id}');
    }
  }

  Future<void> updateStatus(String id, String newStatus) async {
    final app = getById(id);
    if (app == null) return;
    final updated = app.copyWith(
      status: newStatus,
      updatedAt: DateTime.now(),
      isSynced: false,
    );
    await save(updated);
  }

  Future<void> delete(String id) async {
    await HiveService.deleteApplication(id);

    if (_connectivity.isOnline) {
      try {
        await _firebaseService.deleteApplicationFromCloud(id);
      } catch (_) {
        await HiveService.addToSyncQueue('app:delete:$id');
      }
    } else {
      await HiveService.addToSyncQueue('app:delete:$id');
    }
  }
}
