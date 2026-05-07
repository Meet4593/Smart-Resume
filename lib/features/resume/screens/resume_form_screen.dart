import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../models/resume_model.dart';
import '../../../models/education_model.dart';
import '../../../models/experience_model.dart';
import '../../../providers/resume_provider.dart';
import '../../../core/utils/validators.dart';
import '../../../widgets/custom_text_field.dart';
import '../../../widgets/custom_button.dart';
import '../widgets/section_header.dart';
import '../widgets/skill_chip_input.dart';

class ResumeFormScreen extends ConsumerStatefulWidget {
  final String? resumeId;

  const ResumeFormScreen({super.key, this.resumeId});

  @override
  ConsumerState<ResumeFormScreen> createState() => _ResumeFormScreenState();
}

class _ResumeFormScreenState extends ConsumerState<ResumeFormScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool _isEditMode = false;
  ResumeModel? _existingResume;

  // Controllers — Personal
  final _titleController = TextEditingController();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();

  // Controllers — Education
  final _collegeController = TextEditingController();
  final _degreeController = TextEditingController();
  final _cgpaController = TextEditingController();
  final _startYearController = TextEditingController();
  final _endYearController = TextEditingController();

  // Skills
  List<String> _skills = [];

  // Experiences
  List<ExperienceModel> _experiences = [];

  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _isEditMode = widget.resumeId != null;

    if (_isEditMode) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _loadExistingResume();
      });
    }
  }

  void _loadExistingResume() {
    final resume =
        ref.read(resumeProvider.notifier).getById(widget.resumeId!);
    if (resume == null) return;
    _existingResume = resume;

    setState(() {
      _titleController.text = resume.title;
      _nameController.text = resume.fullName;
      _emailController.text = resume.email;
      _phoneController.text = resume.phone;
      _addressController.text = resume.address;

      _collegeController.text = resume.education.college;
      _degreeController.text = resume.education.degree;
      _cgpaController.text = resume.education.cgpa;
      _startYearController.text = resume.education.startYear;
      _endYearController.text = resume.education.endYear;

      _skills = List.from(resume.skills);
      _experiences = List.from(resume.experiences);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _titleController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _collegeController.dispose();
    _degreeController.dispose();
    _cgpaController.dispose();
    _startYearController.dispose();
    _endYearController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fix validation errors before saving'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }
    if (_skills.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add at least one skill'),
          backgroundColor: Colors.orange,
        ),
      );
      _tabController.animateTo(2);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final education = EducationModel(
        college: _collegeController.text.trim(),
        degree: _degreeController.text.trim(),
        cgpa: _cgpaController.text.trim(),
        startYear: _startYearController.text.trim(),
        endYear: _endYearController.text.trim(),
      );

      if (_isEditMode && _existingResume != null) {
        final updated = _existingResume!.copyWith(
          title: _titleController.text.trim(),
          fullName: _nameController.text.trim(),
          email: _emailController.text.trim(),
          phone: _phoneController.text.trim(),
          address: _addressController.text.trim(),
          education: education,
          skills: _skills,
          experiences: _experiences,
          updatedAt: DateTime.now(),
          isSynced: false,
        );
        await ref.read(resumeProvider.notifier).updateResume(updated);
      } else {
        await ref.read(resumeProvider.notifier).createResume(
              title: _titleController.text.trim(),
              fullName: _nameController.text.trim(),
              email: _emailController.text.trim(),
              phone: _phoneController.text.trim(),
              address: _addressController.text.trim(),
              education: education,
              skills: _skills,
              experiences: _experiences,
            );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                _isEditMode ? 'Resume updated!' : 'Resume saved successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving resume: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? 'Edit Resume' : 'New Resume'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          padding: EdgeInsets.zero,
          tabs: const [
            Tab(text: 'Personal'),
            Tab(text: 'Education'),
            Tab(text: 'Skills'),
            Tab(text: 'Experience'),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: _isLoading ? null : _save,
            icon: _isLoading
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.save_outlined),
            label: const Text('Save'),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: TabBarView(
          controller: _tabController,
          children: [
            _buildPersonalTab(),
            _buildEducationTab(),
            _buildSkillsTab(),
            _buildExperienceTab(),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.fromLTRB(
            16, 8, 16, MediaQuery.of(context).padding.bottom + 8),
        child: CustomButton(
          label: _isEditMode ? 'Update Resume' : 'Save Resume',
          onPressed: _save,
          isLoading: _isLoading,
          width: double.infinity,
          icon: const Icon(Icons.save, color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildPersonalTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'Personal Details',
            subtitle: 'Basic information for your resume',
            icon: Icons.person_outline,
          ),
          const SizedBox(height: 16),
          CustomTextField(
            label: 'Resume Title *',
            hint: 'e.g. Software Engineer Resume',
            controller: _titleController,
            validator: (v) => Validators.required(v, 'Resume title'),
            prefixIcon: const Icon(Icons.title),
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 14),
          CustomTextField(
            label: 'Full Name *',
            hint: 'John Doe',
            controller: _nameController,
            validator: (v) => Validators.required(v, 'Full name'),
            prefixIcon: const Icon(Icons.badge_outlined),
            keyboardType: TextInputType.name,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 14),
          CustomTextField(
            label: 'Email Address *',
            hint: 'john@example.com',
            controller: _emailController,
            validator: Validators.email,
            prefixIcon: const Icon(Icons.email_outlined),
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 14),
          CustomTextField(
            label: 'Phone Number *',
            hint: '+91 98765 43210',
            controller: _phoneController,
            validator: Validators.phone,
            prefixIcon: const Icon(Icons.phone_outlined),
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 14),
          CustomTextField(
            label: 'Address',
            hint: 'City, State, Country',
            controller: _addressController,
            prefixIcon: const Icon(Icons.location_on_outlined),
            maxLines: 2,
            textInputAction: TextInputAction.done,
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildEducationTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'Education',
            subtitle: 'Your academic background',
            icon: Icons.school_outlined,
          ),
          const SizedBox(height: 16),
          CustomTextField(
            label: 'College / University *',
            hint: 'MIT, IIT, etc.',
            controller: _collegeController,
            validator: (v) => Validators.required(v, 'College'),
            prefixIcon: const Icon(Icons.account_balance_outlined),
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 14),
          CustomTextField(
            label: 'Degree *',
            hint: 'B.Tech / B.Sc / M.Tech etc.',
            controller: _degreeController,
            validator: (v) => Validators.required(v, 'Degree'),
            prefixIcon: const Icon(Icons.workspace_premium_outlined),
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 14),
          CustomTextField(
            label: 'CGPA / Percentage',
            hint: 'e.g. 8.5 or 85%',
            controller: _cgpaController,
            validator: Validators.cgpa,
            prefixIcon: const Icon(Icons.grade_outlined),
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: CustomTextField(
                  label: 'Start Year *',
                  hint: '2020',
                  controller: _startYearController,
                  validator: Validators.year,
                  prefixIcon: const Icon(Icons.calendar_today_outlined),
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: CustomTextField(
                  label: 'End Year *',
                  hint: '2024',
                  controller: _endYearController,
                  validator: Validators.year,
                  prefixIcon: const Icon(Icons.event_outlined),
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                ),
              ),
            ],
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildSkillsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'Skills',
            subtitle: 'Add your technical & soft skills',
            icon: Icons.psychology_outlined,
          ),
          const SizedBox(height: 16),
          SkillChipInput(
            skills: _skills,
            onChanged: (s) => setState(() => _skills = s),
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildExperienceTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'Work Experience',
            subtitle: 'Optional — Add your experience',
            icon: Icons.work_outline,
            trailing: TextButton.icon(
              onPressed: _addExperience,
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Add'),
            ),
          ),
          const SizedBox(height: 8),
          if (_experiences.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.work_outline,
                    size: 40,
                    color: Theme.of(context)
                        .colorScheme
                        .primary
                        .withOpacity(0.4),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'No experience added yet',
                    style: GoogleFonts.poppins(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withOpacity(0.5),
                    ),
                  ),
                ],
              ),
            )
          else
            ..._experiences.asMap().entries.map((entry) {
              final idx = entry.key;
              final exp = entry.value;
              return _ExperienceCard(
                experience: exp,
                index: idx,
                onEdit: () => _editExperience(idx, exp),
                onDelete: () => setState(() => _experiences.removeAt(idx)),
              );
            }),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  void _addExperience() => _showExperienceDialog(null, null);

  void _editExperience(int index, ExperienceModel exp) =>
      _showExperienceDialog(index, exp);

  Future<void> _showExperienceDialog(
      int? index, ExperienceModel? existing) async {
    final companyCtrl =
        TextEditingController(text: existing?.company ?? '');
    final roleCtrl = TextEditingController(text: existing?.role ?? '');
    final durationCtrl =
        TextEditingController(text: existing?.duration ?? '');
    final descCtrl =
        TextEditingController(text: existing?.description ?? '');
    final formKey = GlobalKey<FormState>();

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.fromLTRB(
          24,
          24,
          24,
          MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                index == null ? 'Add Experience' : 'Edit Experience',
                style: GoogleFonts.poppins(
                    fontSize: 18, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Company Name *',
                controller: companyCtrl,
                validator: (v) => Validators.required(v, 'Company'),
                prefixIcon: const Icon(Icons.business_outlined),
              ),
              const SizedBox(height: 12),
              CustomTextField(
                label: 'Job Role *',
                controller: roleCtrl,
                validator: (v) => Validators.required(v, 'Job role'),
                prefixIcon: const Icon(Icons.work_outlined),
              ),
              const SizedBox(height: 12),
              CustomTextField(
                label: 'Duration *',
                hint: 'Jan 2022 - Dec 2023',
                controller: durationCtrl,
                validator: (v) => Validators.required(v, 'Duration'),
                prefixIcon: const Icon(Icons.date_range_outlined),
              ),
              const SizedBox(height: 12),
              CustomTextField(
                label: 'Description',
                hint: 'Key responsibilities and achievements',
                controller: descCtrl,
                maxLines: 3,
                prefixIcon: const Icon(Icons.notes_outlined),
              ),
              const SizedBox(height: 20),
              CustomButton(
                label: index == null ? 'Add Experience' : 'Update',
                onPressed: () {
                  if (!formKey.currentState!.validate()) return;
                  final exp = ExperienceModel(
                    company: companyCtrl.text.trim(),
                    role: roleCtrl.text.trim(),
                    duration: durationCtrl.text.trim(),
                    description: descCtrl.text.trim(),
                  );
                  setState(() {
                    if (index == null) {
                      _experiences.add(exp);
                    } else {
                      _experiences[index] = exp;
                    }
                  });
                  Navigator.pop(context);
                },
                width: double.infinity,
              ),
            ],
          ),
        ),
      ),
    );

    companyCtrl.dispose();
    roleCtrl.dispose();
    durationCtrl.dispose();
    descCtrl.dispose();
  }
}

class _ExperienceCard extends StatelessWidget {
  final ExperienceModel experience;
  final int index;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ExperienceCard({
    required this.experience,
    required this.index,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.business_center_outlined,
                color: theme.colorScheme.primary,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    experience.role,
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    experience.company,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  Text(
                    experience.duration,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: theme.colorScheme.onSurface.withOpacity(0.5),
                    ),
                  ),
                  if (experience.description.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      experience.description,
                      style: GoogleFonts.poppins(fontSize: 12),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            Column(
              children: [
                IconButton(
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  onPressed: onEdit,
                  color: theme.colorScheme.primary,
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, size: 18),
                  onPressed: onDelete,
                  color: Colors.red,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
