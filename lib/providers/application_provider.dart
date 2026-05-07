import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../models/job_application_model.dart';
import '../repositories/application_repository.dart';

// Repository provider
final applicationRepositoryProvider = Provider<ApplicationRepository>((ref) {
  return ApplicationRepository();
});

// State notifier
class ApplicationNotifier extends StateNotifier<List<JobApplicationModel>> {
  final ApplicationRepository _repository;
  final _uuid = const Uuid();

  ApplicationNotifier(this._repository) : super([]) {
    loadApplications();
  }

  void loadApplications() {
    state = _repository.getAll();
  }

  Future<JobApplicationModel> createApplication({
    required String company,
    required String role,
    required DateTime dateApplied,
    required String resumeId,
    required String resumeTitle,
    String notes = '',
    String location = '',
    String status = 'Applied',
  }) async {
    final now = DateTime.now();
    final application = JobApplicationModel(
      id: _uuid.v4(),
      company: company,
      role: role,
      dateApplied: dateApplied,
      resumeId: resumeId,
      resumeTitle: resumeTitle,
      notes: notes,
      location: location,
      status: status,
      createdAt: now,
      updatedAt: now,
    );
    await _repository.save(application);
    state = _repository.getAll();
    return application;
  }

  Future<void> updateApplication(JobApplicationModel application) async {
    final updated = application.copyWith(
      updatedAt: DateTime.now(),
      isSynced: false,
    );
    await _repository.save(updated);
    state = _repository.getAll();
  }

  Future<void> updateStatus(String id, String newStatus) async {
    await _repository.updateStatus(id, newStatus);
    state = _repository.getAll();
  }

  Future<void> deleteApplication(String id) async {
    await _repository.delete(id);
    state = _repository.getAll();
  }

  JobApplicationModel? getById(String id) => _repository.getById(id);

  List<JobApplicationModel> getByStatus(String status) =>
      _repository.getByStatus(status);

  List<JobApplicationModel> search(String query) =>
      _repository.search(query);

  List<JobApplicationModel> filter({
    String? status,
    DateTime? fromDate,
    DateTime? toDate,
  }) =>
      _repository.filter(status: status, fromDate: fromDate, toDate: toDate);

  Map<String, int> get statusCounts => _repository.getStatusCounts();

  List<JobApplicationModel> get recentApplications {
    final all = _repository.getAll();
    return all.take(5).toList();
  }
}

// Main provider
final applicationProvider =
    StateNotifierProvider<ApplicationNotifier, List<JobApplicationModel>>(
        (ref) {
  final repo = ref.watch(applicationRepositoryProvider);
  return ApplicationNotifier(repo);
});

// Status counts derived provider
final statusCountsProvider = Provider<Map<String, int>>((ref) {
  ref.watch(applicationProvider);
  final repo = ref.read(applicationRepositoryProvider);
  return repo.getStatusCounts();
});
