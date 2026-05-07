import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../models/job_application_model.dart';
import '../../../providers/application_provider.dart';
import '../../../providers/resume_provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/validators.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../widgets/custom_text_field.dart';
import '../../../widgets/custom_button.dart';


class ApplicationFormScreen extends ConsumerStatefulWidget {
  final String? applicationId;

  const ApplicationFormScreen({super.key, this.applicationId});

  @override
  ConsumerState<ApplicationFormScreen> createState() =>
      _ApplicationFormScreenState();
}

class _ApplicationFormScreenState
    extends ConsumerState<ApplicationFormScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool _isEditMode = false;
  JobApplicationModel? _existingApp;

  final _companyController = TextEditingController();
  final _roleController = TextEditingController();
  final _locationController = TextEditingController();
  final _notesController = TextEditingController();
  final _dateController = TextEditingController();

  String _selectedStatus = 'Applied';
  String? _selectedResumeId;
  String? _selectedResumeTitle;
  DateTime _dateApplied = DateTime.now();

  @override
  void initState() {
    super.initState();
    _isEditMode = widget.applicationId != null;
    _dateController.text = DateFormatter.formatForPicker(_dateApplied);

    if (_isEditMode) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _loadExisting();
      });
    }
  }

  void _loadExisting() {
    final app = ref
        .read(applicationProvider.notifier)
        .getById(widget.applicationId!);
    if (app == null) return;
    _existingApp = app;

    setState(() {
      _companyController.text = app.company;
      _roleController.text = app.role;
      _locationController.text = app.location;
      _notesController.text = app.notes;
      _selectedStatus = app.status;
      _selectedResumeId = app.resumeId;
      _selectedResumeTitle = app.resumeTitle;
      _dateApplied = app.dateApplied;
      _dateController.text = DateFormatter.formatForPicker(_dateApplied);
    });
  }

  @override
  void dispose() {
    _companyController.dispose();
    _roleController.dispose();
    _locationController.dispose();
    _notesController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dateApplied,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: Theme.of(context).colorScheme.primary,
                ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _dateApplied = picked;
        _dateController.text = DateFormatter.formatForPicker(picked);
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedResumeId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a resume'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      if (_isEditMode && _existingApp != null) {
        final updated = _existingApp!.copyWith(
          company: _companyController.text.trim(),
          role: _roleController.text.trim(),
          dateApplied: _dateApplied,
          resumeId: _selectedResumeId,
          resumeTitle: _selectedResumeTitle ?? '',
          notes: _notesController.text.trim(),
          location: _locationController.text.trim(),
          status: _selectedStatus,
          updatedAt: DateTime.now(),
          isSynced: false,
        );
        await ref.read(applicationProvider.notifier).updateApplication(updated);
      } else {
        await ref.read(applicationProvider.notifier).createApplication(
              company: _companyController.text.trim(),
              role: _roleController.text.trim(),
              dateApplied: _dateApplied,
              resumeId: _selectedResumeId!,
              resumeTitle: _selectedResumeTitle ?? '',
              notes: _notesController.text.trim(),
              location: _locationController.text.trim(),
              status: _selectedStatus,
            );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isEditMode
                ? 'Application updated!'
                : 'Application added!'),
            backgroundColor: Colors.green,
          ),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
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
    final resumes = ref.watch(resumeProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? 'Edit Application' : 'New Application'),
        actions: [
          TextButton.icon(
            onPressed: _isLoading ? null : _save,
            icon: const Icon(Icons.save_outlined),
            label: const Text('Save'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Application ID badge (for edit mode)
              if (_isEditMode && _existingApp != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.fingerprint,
                          size: 16,
                          color: theme.colorScheme.primary.withOpacity(0.6)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'ID: ${_existingApp!.id}',
                          style: TextStyle(
                            fontSize: 11,
                            fontFamily: 'monospace',
                            color:
                                theme.colorScheme.primary.withValues(alpha: 0.6),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Company & Role
              _buildSectionLabel('Company Details', Icons.business_outlined),
              const SizedBox(height: 12),
              CustomTextField(
                label: 'Company Name *',
                hint: 'Google, Microsoft, etc.',
                controller: _companyController,
                validator: (v) => Validators.required(v, 'Company name'),
                prefixIcon: const Icon(Icons.business_outlined),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 14),
              CustomTextField(
                label: 'Job Role *',
                hint: 'Software Engineer, Product Manager...',
                controller: _roleController,
                validator: (v) => Validators.required(v, 'Job role'),
                prefixIcon: const Icon(Icons.work_outline),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 14),
              CustomTextField(
                label: 'Location',
                hint: 'Remote, New York, etc.',
                controller: _locationController,
                prefixIcon: const Icon(Icons.location_on_outlined),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 24),

              // Date Applied
              _buildSectionLabel('Application Details', Icons.article_outlined),
              const SizedBox(height: 12),
              CustomTextField(
                label: 'Date Applied *',
                controller: _dateController,
                validator: (v) => Validators.required(v, 'Date'),
                prefixIcon: const Icon(Icons.calendar_today_outlined),
                readOnly: true,
                onTap: _pickDate,
              ),
              const SizedBox(height: 14),

              // Status
              DropdownButtonFormField<String>(
                value: _selectedStatus,
                items: AppConstants.applicationStatuses.map((s) {
                  final color = AppConstants.statusColors[s]!;
                  return DropdownMenuItem(
                    value: s,
                    child: Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                              color: color, shape: BoxShape.circle),
                        ),
                        const SizedBox(width: 10),
                        Text(s, style: GoogleFonts.poppins(fontSize: 14)),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (v) => setState(() => _selectedStatus = v!),
                decoration: InputDecoration(
                  labelText: 'Status',
                  prefixIcon: const Icon(Icons.flag_outlined),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                        color: theme.dividerColor),
                  ),
                ),
                borderRadius: BorderRadius.circular(12),
                isExpanded: true,
              ),
              const SizedBox(height: 14),

              // Resume selection
              DropdownButtonFormField<String>(
                value: _selectedResumeId,
                hint: Text(
                  'Select Resume',
                  style: GoogleFonts.poppins(fontSize: 14),
                ),
                items: resumes.map((r) {
                  return DropdownMenuItem(
                    value: r.id,
                    onTap: () => _selectedResumeTitle = r.title,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          r.title,
                          style: GoogleFonts.poppins(
                              fontSize: 14, fontWeight: FontWeight.w500),
                        ),
                        Text(
                          r.fullName,
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: theme.colorScheme.onSurface.withOpacity(0.5),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (v) => setState(() => _selectedResumeId = v),
                decoration: InputDecoration(
                  labelText: 'Resume Used *',
                  prefixIcon: const Icon(Icons.description_outlined),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: theme.dividerColor),
                  ),
                  hintStyle: GoogleFonts.poppins(fontSize: 14),
                ),
                borderRadius: BorderRadius.circular(12),
                isExpanded: true,
              ),
              const SizedBox(height: 14),

              // Notes
              CustomTextField(
                label: 'Notes',
                hint: 'Recruiter name, referral, interview details...',
                controller: _notesController,
                prefixIcon: const Icon(Icons.notes_outlined),
                maxLines: 4,
              ),
              const SizedBox(height: 28),

              CustomButton(
                label: _isEditMode ? 'Update Application' : 'Add Application',
                onPressed: _save,
                isLoading: _isLoading,
                width: double.infinity,
                icon: const Icon(Icons.save, color: Colors.white),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionLabel(String title, IconData icon) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon,
              size: 16, color: Theme.of(context).colorScheme.primary),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}
