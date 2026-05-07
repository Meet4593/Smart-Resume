import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../providers/application_provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../models/job_application_model.dart';
import '../../applications/widgets/application_card.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  String _selectedStatus = '';
  DateTime? _fromDate;
  DateTime? _toDate;
  bool _showFilters = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<JobApplicationModel> _getFiltered(
      List<JobApplicationModel> all) {
    return all.where((app) {
      // Search filter
      if (_query.isNotEmpty) {
        final q = _query.toLowerCase();
        if (!app.company.toLowerCase().contains(q) &&
            !app.role.toLowerCase().contains(q) &&
            !app.location.toLowerCase().contains(q)) {
          return false;
        }
      }
      // Status filter
      if (_selectedStatus.isNotEmpty && app.status != _selectedStatus) {
        return false;
      }
      // Date filter
      if (_fromDate != null &&
          app.dateApplied.isBefore(_fromDate!)) {
        return false;
      }
      if (_toDate != null &&
          app.dateApplied.isAfter(
              _toDate!.add(const Duration(days: 1)))) {
        return false;
      }
      return true;
    }).toList();
  }

  bool get _hasFilters =>
      _selectedStatus.isNotEmpty ||
      _fromDate != null ||
      _toDate != null;

  void _clearFilters() {
    setState(() {
      _selectedStatus = '';
      _fromDate = null;
      _toDate = null;
    });
  }

  Future<void> _pickFromDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _fromDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _fromDate = picked);
  }

  Future<void> _pickToDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _toDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _toDate = picked);
  }

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(applicationProvider);
    final filtered = _getFiltered(all);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Search & Filter'),
        actions: [
          if (_hasFilters)
            TextButton.icon(
              onPressed: _clearFilters,
              icon: const Icon(Icons.clear, size: 16),
              label: const Text('Clear'),
            ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    autofocus: true,
                    style: GoogleFonts.poppins(fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'Search company or role...',
                      hintStyle: GoogleFonts.poppins(fontSize: 14),
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _query.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _query = '');
                              },
                            )
                          : null,
                    ),
                    onChanged: (v) => setState(() => _query = v),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: () =>
                      setState(() => _showFilters = !_showFilters),
                  icon: Icon(_showFilters
                      ? Icons.filter_list_off
                      : Icons.filter_list),
                  style: IconButton.styleFrom(
                    backgroundColor: _hasFilters
                        ? theme.colorScheme.primary
                        : theme.colorScheme.primary.withOpacity(0.1),
                    foregroundColor: _hasFilters
                        ? Colors.white
                        : theme.colorScheme.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Filter panel
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 250),
            crossFadeState: _showFilters
                ? CrossFadeState.showFirst
                : CrossFadeState.showSecond,
            firstChild: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: theme.colorScheme.primary.withOpacity(0.1),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Status filter
                  Text(
                    'Filter by Status',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilterChip(
                        label: Text(
                          'All',
                          style: GoogleFonts.poppins(fontSize: 12),
                        ),
                        selected: _selectedStatus.isEmpty,
                        onSelected: (_) =>
                            setState(() => _selectedStatus = ''),
                        selectedColor:
                            theme.colorScheme.primary.withOpacity(0.2),
                      ),
                      ...AppConstants.applicationStatuses.map((s) {
                        final color = AppConstants.statusColors[s]!;
                        return FilterChip(
                          label: Text(
                            s,
                            style: GoogleFonts.poppins(fontSize: 12),
                          ),
                          selected: _selectedStatus == s,
                          onSelected: (_) => setState(
                              () => _selectedStatus =
                                  _selectedStatus == s ? '' : s),
                          selectedColor: color.withOpacity(0.2),
                          checkmarkColor: color,
                        );
                      }),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Date range filter
                  Text(
                    'Filter by Date',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _pickFromDate,
                          icon: const Icon(Icons.calendar_today, size: 14),
                          label: Text(
                            _fromDate == null
                                ? 'From'
                                : DateFormatter.toShort(_fromDate!),
                            style: GoogleFonts.poppins(fontSize: 12),
                          ),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _pickToDate,
                          icon: const Icon(Icons.event, size: 14),
                          label: Text(
                            _toDate == null
                                ? 'To'
                                : DateFormatter.toShort(_toDate!),
                            style: GoogleFonts.poppins(fontSize: 12),
                          ),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                          ),
                        ),
                      ),
                      if (_fromDate != null || _toDate != null)
                        IconButton(
                          icon: const Icon(Icons.close, size: 18),
                          onPressed: () => setState(() {
                            _fromDate = null;
                            _toDate = null;
                          }),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            secondChild: const SizedBox.shrink(),
          ),

          const SizedBox(height: 8),

          // Results count
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                Text(
                  '${filtered.length} result${filtered.length == 1 ? '' : 's'}',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: theme.colorScheme.onSurface.withOpacity(0.5),
                  ),
                ),
              ],
            ),
          ),

          // Results list
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.search_off,
                          size: 56,
                          color: theme.colorScheme.onSurface.withOpacity(0.2),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No results found',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            color: theme.colorScheme.onSurface.withOpacity(0.4),
                          ),
                        ),
                        Text(
                          'Try different search terms or filters',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color:
                                theme.colorScheme.onSurface.withOpacity(0.3),
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 20),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final app = filtered[index];
                      return ApplicationCard(
                        application: app,
                        onTap: () =>
                            context.push('/application/edit/${app.id}'),
                        onDelete: () async {
                          await ref
                              .read(applicationProvider.notifier)
                              .deleteApplication(app.id);
                        },
                        onStatusChange: (s) async {
                          await ref
                              .read(applicationProvider.notifier)
                              .updateStatus(app.id, s);
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
