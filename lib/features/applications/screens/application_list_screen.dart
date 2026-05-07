import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../providers/application_provider.dart';
import '../../../providers/connectivity_provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../widgets/empty_state_widget.dart';
import '../../../widgets/connectivity_banner.dart';
import '../widgets/application_card.dart';

class ApplicationListScreen extends ConsumerStatefulWidget {
  const ApplicationListScreen({super.key});

  @override
  ConsumerState<ApplicationListScreen> createState() =>
      _ApplicationListScreenState();
}

class _ApplicationListScreenState
    extends ConsumerState<ApplicationListScreen> {
  String _selectedStatus = '';

  @override
  Widget build(BuildContext context) {
    final allApps = ref.watch(applicationProvider);
    final isOnline = ref.watch(isOnlineProvider);

    final filtered = _selectedStatus.isEmpty
        ? allApps
        : allApps.where((a) => a.status == _selectedStatus).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Job Applications'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => context.push('/search'),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: isOnline ? Size.zero : const Size.fromHeight(30),
          child: ConnectivityBanner(isOnline: isOnline),
        ),
      ),
      body: Column(
        children: [
          // Status filter chips
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              children: [
                _FilterChip(
                  label: 'All',
                  isSelected: _selectedStatus.isEmpty,
                  color: Colors.grey,
                  onTap: () => setState(() => _selectedStatus = ''),
                ),
                ...AppConstants.applicationStatuses.map((s) {
                  return _FilterChip(
                    label: s,
                    isSelected: _selectedStatus == s,
                    color: AppConstants.statusColors[s]!,
                    onTap: () => setState(
                        () => _selectedStatus = _selectedStatus == s ? '' : s),
                  );
                }),
              ],
            ),
          ),
          // Count summary
          if (allApps.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                children: [
                  Text(
                    '${filtered.length} ${filtered.length == 1 ? 'application' : 'applications'}',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withOpacity(0.5),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: filtered.isEmpty
                ? EmptyStateWidget(
                    title: _selectedStatus.isEmpty
                        ? 'No Applications Yet'
                        : 'No "$_selectedStatus" Applications',
                    subtitle: _selectedStatus.isEmpty
                        ? 'Track your job applications here!'
                        : 'Try a different filter',
                    icon: Icons.work_outline,
                    actionLabel:
                        _selectedStatus.isEmpty ? 'Add Application' : null,
                    onAction: _selectedStatus.isEmpty
                        ? () => context.push('/application/new')
                        : null,
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(top: 4, bottom: 80),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final app = filtered[index];
                      return ApplicationCard(
                        application: app,
                        onTap: () =>
                            context.push('/application/edit/${app.id}'),
                        onDelete: () => _confirmDelete(context, ref, app.id,
                            app.company, app.role),
                        onStatusChange: (newStatus) async {
                          await ref
                              .read(applicationProvider.notifier)
                              .updateStatus(app.id, newStatus);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                    'Status updated to "$newStatus"'),
                                backgroundColor: AppConstants
                                    .statusColors[newStatus],
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          }
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'app_fab',
        onPressed: () => context.push('/application/new'),
        icon: const Icon(Icons.add),
        label: Text(
          'Add Application',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    String id,
    String company,
    String role,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Delete Application',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        content: Text(
          'Delete the application for "$role" at "$company"?',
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
      await ref.read(applicationProvider.notifier).deleteApplication(id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Application deleted'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final Color color;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: isSelected ? color : color.withOpacity(0.08),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color.withOpacity(0.4)),
          ),
          child: Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: isSelected ? Colors.white : color,
            ),
          ),
        ),
      ),
    );
  }
}
