import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../providers/resume_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_formatter.dart';

class ResumePreviewScreen extends ConsumerWidget {
  final String resumeId;

  const ResumePreviewScreen({super.key, required this.resumeId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resume = ref.read(resumeProvider.notifier).getById(resumeId);

    if (resume == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Resume Preview')),
        body: const Center(child: Text('Resume not found')),
      );
    }

    return Scaffold(
      backgroundColor: Colors.grey[200],
      appBar: AppBar(
        title: Text(resume.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => context.push('/resume/edit/${resume.id}'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 20,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Section
              Container(
                padding: const EdgeInsets.all(24),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppTheme.primaryColor, AppTheme.primaryDark],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      resume.fullName,
                      style: GoogleFonts.poppins(
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _ContactRow(
                        icon: Icons.email, text: resume.email),
                    _ContactRow(
                        icon: Icons.phone, text: resume.phone),
                    if (resume.address.isNotEmpty)
                      _ContactRow(
                          icon: Icons.location_on, text: resume.address),
                  ],
                ),
              ),

              // Education
              _Section(
                title: 'EDUCATION',
                icon: Icons.school,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      resume.education.college,
                      style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600, fontSize: 15),
                    ),
                    Text(
                      resume.education.degree,
                      style: GoogleFonts.poppins(
                          fontSize: 13, color: AppTheme.primaryColor),
                    ),
                    Row(
                      children: [
                        Text(
                          '${resume.education.startYear} – ${resume.education.endYear}',
                          style: GoogleFonts.poppins(
                              fontSize: 12, color: Colors.grey[600]),
                        ),
                        if (resume.education.cgpa.isNotEmpty) ...[
                          const SizedBox(width: 16),
                          Text(
                            'CGPA: ${resume.education.cgpa}',
                            style: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: FontWeight.w500),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),

              // Skills
              if (resume.skills.isNotEmpty)
                _Section(
                  title: 'SKILLS',
                  icon: Icons.psychology,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: resume.skills.map((skill) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppTheme.primaryColor.withOpacity(0.3),
                          ),
                        ),
                        child: Text(
                          skill,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: AppTheme.primaryColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),

              // Experience
              if (resume.experiences.isNotEmpty)
                _Section(
                  title: 'WORK EXPERIENCE',
                  icon: Icons.work,
                  child: Column(
                    children: resume.experiences.map((exp) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              exp.role,
                              style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w600, fontSize: 14),
                            ),
                            Text(
                              exp.company,
                              style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  color: AppTheme.primaryColor),
                            ),
                            Text(
                              exp.duration,
                              style: GoogleFonts.poppins(
                                  fontSize: 12, color: Colors.grey[600]),
                            ),
                            if (exp.description.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                exp.description,
                                style: GoogleFonts.poppins(fontSize: 13),
                              ),
                            ],
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),

              // Footer
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Last updated: ${DateFormatter.toDisplay(resume.updatedAt)}',
                  style: GoogleFonts.poppins(
                      fontSize: 11, color: Colors.grey[400]),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _ContactRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          Icon(icon, size: 14, color: Colors.white70),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              text,
              style: GoogleFonts.poppins(
                  fontSize: 13, color: Colors.white.withOpacity(0.9)),
            ),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;

  const _Section(
      {required this.title, required this.icon, required this.child});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: AppTheme.primaryColor),
              const SizedBox(width: 8),
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primaryColor,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
          const Divider(color: AppTheme.primaryColor, thickness: 2),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}
