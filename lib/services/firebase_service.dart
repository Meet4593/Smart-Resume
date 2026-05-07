/// Firebase Service - Stub for offline-first app.
/// Full Firebase integration can be enabled by adding google-services.json
/// and uncommenting the Firebase imports/code below.
///
/// The app works fully offline without Firebase configured.

import '../models/resume_model.dart';
import '../models/job_application_model.dart';

class FirebaseService {
  static final FirebaseService _instance = FirebaseService._internal();
  factory FirebaseService() => _instance;
  FirebaseService._internal();

  bool get isAvailable => false; // Set to true when Firebase is configured

  // ─── Resume Sync ──────────────────────────────────────────────────────────

  Future<void> syncResumeToCloud(ResumeModel resume) async {
    if (!isAvailable) return;
    // When Firebase is configured, implement:
    // await FirebaseFirestore.instance
    //     .collection('resumes')
    //     .doc(resume.id)
    //     .set(resume.toJson());
  }

  Future<void> deleteResumeFromCloud(String resumeId) async {
    if (!isAvailable) return;
    // await FirebaseFirestore.instance
    //     .collection('resumes')
    //     .doc(resumeId)
    //     .delete();
  }

  Future<List<ResumeModel>> fetchResumesFromCloud(String userId) async {
    if (!isAvailable) return [];
    // final snapshot = await FirebaseFirestore.instance
    //     .collection('resumes')
    //     .where('userId', isEqualTo: userId)
    //     .get();
    // return snapshot.docs
    //     .map((d) => ResumeModel.fromJson(d.data()))
    //     .toList();
    return [];
  }

  // ─── Application Sync ─────────────────────────────────────────────────────

  Future<void> syncApplicationToCloud(JobApplicationModel app) async {
    if (!isAvailable) return;
    // await FirebaseFirestore.instance
    //     .collection('applications')
    //     .doc(app.id)
    //     .set(app.toJson());
  }

  Future<void> deleteApplicationFromCloud(String appId) async {
    if (!isAvailable) return;
  }

  Future<List<JobApplicationModel>> fetchApplicationsFromCloud(
      String userId) async {
    if (!isAvailable) return [];
    return [];
  }

  // ─── Auth ─────────────────────────────────────────────────────────────────

  Future<bool> signInWithEmail(String email, String password) async {
    // Stub - Firebase Auth not required
    return false;
  }

  Future<bool> registerWithEmail(
      String email, String password, String name) async {
    // Stub - Firebase Auth not required
    return false;
  }

  Future<void> signOut() async {
    // Stub
  }
}
