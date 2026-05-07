import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../providers/resume_provider.dart';

import '../../../providers/connectivity_provider.dart';
import '../../../widgets/empty_state_widget.dart';
import '../../../widgets/connectivity_banner.dart';
import '../widgets/resume_card.dart';

class ResumeListScreen extends ConsumerWidget {
  const ResumeListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resumes = ref.watch(resumeProvider);
    final isOnline = ref.watch(isOnlineProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Resumes'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => context.push('/search'),
            tooltip: 'Search',
          ),
        ],
        bottom: PreferredSize(
          preferredSize:
              isOnline ? Size.zero : const Size.fromHeight(30),
          child: ConnectivityBanner(isOnline: isOnline),
        ),
      ),
      body: resumes.isEmpty
          ? EmptyStateWidget(
              title: 'No Resumes Yet',
              subtitle:
                  'Create your first resume to get started on your career journey!',
              icon: Icons.description_outlined,
              actionLabel: 'Create Resume',
              onAction: () => context.push('/resume/new'),
            )
          : ListView.builder(
              padding: const EdgeInsets.only(top: 8, bottom: 80),
              itemCount: resumes.length,
              itemBuilder: (context, index) {
                final resume = resumes[index];
                final isLinked = ref
                    .read(resumeProvider.notifier)
                    .isLinkedToApplication(resume.id);

                return ResumeCard(
                  resume: resume,
                  isLinked: isLinked,
                  onPreview: () =>
                      context.push('/resume/preview/${resume.id}'),
                  onEdit: () => context.push('/resume/edit/${resume.id}'),
                  onDelete: () => _confirmDelete(context, ref, resume.id,
                      resume.title, isLinked),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'resume_fab',
        onPressed: () => context.push('/resume/new'),
        icon: const Icon(Icons.add),
        label: Text(
          'New Resume',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    String id,
    String title,
    bool isLinked,
  ) async {
    if (isLinked) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              '"$title" is linked to a job application and cannot be deleted.'),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Text(
          'Delete Resume',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        content: Text(
          'Are you sure you want to delete "$title"? This cannot be undone.',
          style: GoogleFonts.poppins(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      final success =
          await ref.read(resumeProvider.notifier).deleteResume(id);
      if (!success && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
                'Resume is used in an application and cannot be deleted.'),
            backgroundColor: Colors.orange,
          ),
        );
      } else if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Resume deleted'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }
}
