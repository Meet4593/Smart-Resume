import '../models/resume_model.dart';
import '../services/hive_service.dart';
import '../services/firebase_service.dart';
import '../services/connectivity_service.dart';

class ResumeRepository {
  final FirebaseService _firebaseService = FirebaseService();
  final ConnectivityService _connectivity = ConnectivityService();

  List<ResumeModel> getAll() {
    final resumes = HiveService.getAllResumes();
    resumes.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return resumes;
  }

  ResumeModel? getById(String id) => HiveService.getResume(id);

  Future<void> save(ResumeModel resume) async {
    await HiveService.saveResume(resume);

    // Attempt cloud sync if online
    if (_connectivity.isOnline) {
      try {
        await _firebaseService.syncResumeToCloud(resume);
        final synced = resume.copyWith(isSynced: true);
        await HiveService.saveResume(synced);
      } catch (_) {
        // Queue for later sync
        await HiveService.addToSyncQueue('resume:save:${resume.id}');
      }
    } else {
      await HiveService.addToSyncQueue('resume:save:${resume.id}');
    }
  }

  Future<bool> delete(String id) async {
    // Referential integrity check
    if (HiveService.isResumeUsedInApplications(id)) {
      return false; // Cannot delete linked resume
    }

    await HiveService.deleteResume(id);

    if (_connectivity.isOnline) {
      try {
        await _firebaseService.deleteResumeFromCloud(id);
      } catch (_) {
        await HiveService.addToSyncQueue('resume:delete:$id');
      }
    } else {
      await HiveService.addToSyncQueue('resume:delete:$id');
    }
    return true;
  }

  bool isLinkedToApplication(String resumeId) =>
      HiveService.isResumeUsedInApplications(resumeId);

  Future<void> syncPending() async {
    if (!_connectivity.isOnline) return;
    final queue = HiveService.getSyncQueue();
    for (final op in queue) {
      if (op.startsWith('resume:save:')) {
        final id = op.replaceFirst('resume:save:', '');
        final resume = getById(id);
        if (resume != null) {
          await _firebaseService.syncResumeToCloud(resume);
        }
      } else if (op.startsWith('resume:delete:')) {
        final id = op.replaceFirst('resume:delete:', '');
        await _firebaseService.deleteResumeFromCloud(id);
      }
    }
  }
}
