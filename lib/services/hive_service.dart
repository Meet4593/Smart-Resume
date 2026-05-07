import 'package:hive_flutter/hive_flutter.dart';
import '../models/resume_model.dart';
import '../models/education_model.dart';
import '../models/experience_model.dart';
import '../models/job_application_model.dart';
import '../models/user_model.dart';
import '../core/constants/app_constants.dart';

class HiveService {
  static Future<void> initialize() async {
    await Hive.initFlutter();

    // Register adapters
    if (!Hive.isAdapterRegistered(AppConstants.educationModelTypeId)) {
      Hive.registerAdapter(EducationModelAdapter());
    }
    if (!Hive.isAdapterRegistered(AppConstants.experienceModelTypeId)) {
      Hive.registerAdapter(ExperienceModelAdapter());
    }
    if (!Hive.isAdapterRegistered(AppConstants.resumeModelTypeId)) {
      Hive.registerAdapter(ResumeModelAdapter());
    }
    if (!Hive.isAdapterRegistered(AppConstants.jobApplicationModelTypeId)) {
      Hive.registerAdapter(JobApplicationModelAdapter());
    }
    if (!Hive.isAdapterRegistered(AppConstants.userModelTypeId)) {
      Hive.registerAdapter(UserModelAdapter());
    }

    // Open boxes
    await Hive.openBox<ResumeModel>(AppConstants.resumeBox);
    await Hive.openBox<JobApplicationModel>(AppConstants.applicationBox);
    await Hive.openBox<UserModel>(AppConstants.userBox);
    await Hive.openBox(AppConstants.settingsBox);
    await Hive.openBox<String>(AppConstants.syncQueueBox);
  }

  // ─── Resume Operations ────────────────────────────────────────────────────

  static Box<ResumeModel> get resumeBox =>
      Hive.box<ResumeModel>(AppConstants.resumeBox);

  static List<ResumeModel> getAllResumes() => resumeBox.values.toList();

  static ResumeModel? getResume(String id) {
    try {
      return resumeBox.values.firstWhere((r) => r.id == id);
    } catch (_) {
      return null;
    }
  }

  static Future<void> saveResume(ResumeModel resume) async {
    await resumeBox.put(resume.id, resume);
  }

  static Future<void> deleteResume(String id) async {
    await resumeBox.delete(id);
  }

  static bool isResumeUsedInApplications(String resumeId) {
    final appBox = Hive.box<JobApplicationModel>(AppConstants.applicationBox);
    return appBox.values.any((app) => app.resumeId == resumeId);
  }

  // ─── Application Operations ───────────────────────────────────────────────

  static Box<JobApplicationModel> get applicationBox =>
      Hive.box<JobApplicationModel>(AppConstants.applicationBox);

  static List<JobApplicationModel> getAllApplications() =>
      applicationBox.values.toList();

  static JobApplicationModel? getApplication(String id) {
    try {
      return applicationBox.values.firstWhere((a) => a.id == id);
    } catch (_) {
      return null;
    }
  }

  static Future<void> saveApplication(JobApplicationModel application) async {
    await applicationBox.put(application.id, application);
  }

  static Future<void> deleteApplication(String id) async {
    await applicationBox.delete(id);
  }

  // ─── User Operations ──────────────────────────────────────────────────────

  static Box<UserModel> get userBox =>
      Hive.box<UserModel>(AppConstants.userBox);

  static UserModel? getCurrentUser() {
    try {
      return userBox.values.firstWhere((u) => u.isLoggedIn);
    } catch (_) {
      return null;
    }
  }

  static Future<void> saveUser(UserModel user) async {
    await userBox.put(user.uid, user);
  }

  static Future<void> clearUser() async {
    await userBox.clear();
  }

  // ─── Settings Operations ──────────────────────────────────────────────────

  static Box get settingsBox => Hive.box(AppConstants.settingsBox);

  static T? getSetting<T>(String key) => settingsBox.get(key) as T?;

  static Future<void> putSetting(String key, dynamic value) async {
    await settingsBox.put(key, value);
  }

  // ─── Sync Queue ───────────────────────────────────────────────────────────

  static Box<String> get syncQueueBox =>
      Hive.box<String>(AppConstants.syncQueueBox);

  static Future<void> addToSyncQueue(String operationJson) async {
    await syncQueueBox.add(operationJson);
  }

  static Future<void> clearSyncQueue() async {
    await syncQueueBox.clear();
  }

  static List<String> getSyncQueue() => syncQueueBox.values.toList();
}
