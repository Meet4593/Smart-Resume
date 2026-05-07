import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../models/resume_model.dart';
import '../models/education_model.dart';
import '../models/experience_model.dart';
import '../repositories/resume_repository.dart';

// Repository provider
final resumeRepositoryProvider = Provider<ResumeRepository>((ref) {
  return ResumeRepository();
});

// State notifier
class ResumeNotifier extends StateNotifier<List<ResumeModel>> {
  final ResumeRepository _repository;
  final _uuid = const Uuid();

  ResumeNotifier(this._repository) : super([]) {
    loadResumes();
  }

  void loadResumes() {
    state = _repository.getAll();
  }

  Future<ResumeModel> createResume({
    required String title,
    required String fullName,
    required String email,
    required String phone,
    required String address,
    required EducationModel education,
    required List<String> skills,
    List<ExperienceModel>? experiences,
  }) async {
    final now = DateTime.now();
    final resume = ResumeModel(
      id: _uuid.v4(),
      title: title,
      fullName: fullName,
      email: email,
      phone: phone,
      address: address,
      education: education,
      skills: skills,
      experiences: experiences ?? [],
      updatedAt: now,
      createdAt: now,
    );
    await _repository.save(resume);
    state = _repository.getAll();
    return resume;
  }

  Future<void> updateResume(ResumeModel resume) async {
    final updated = resume.copyWith(
      updatedAt: DateTime.now(),
      isSynced: false,
    );
    await _repository.save(updated);
    state = _repository.getAll();
  }

  /// Returns false if resume is linked to applications
  Future<bool> deleteResume(String id) async {
    final success = await _repository.delete(id);
    if (success) {
      state = _repository.getAll();
    }
    return success;
  }

  ResumeModel? getById(String id) => _repository.getById(id);

  bool isLinkedToApplication(String resumeId) =>
      _repository.isLinkedToApplication(resumeId);
}

// Main provider
final resumeProvider =
    StateNotifierProvider<ResumeNotifier, List<ResumeModel>>((ref) {
  final repo = ref.watch(resumeRepositoryProvider);
  return ResumeNotifier(repo);
});
