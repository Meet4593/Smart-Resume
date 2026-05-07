import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';

class SkillChipInput extends StatefulWidget {
  final List<String> skills;
  final ValueChanged<List<String>> onChanged;

  const SkillChipInput({
    super.key,
    required this.skills,
    required this.onChanged,
  });

  @override
  State<SkillChipInput> createState() => _SkillChipInputState();
}

class _SkillChipInputState extends State<SkillChipInput> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  void _addSkill() {
    final skill = _controller.text.trim();
    if (skill.isEmpty) return;
    if (widget.skills.any((s) => s.toLowerCase() == skill.toLowerCase())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Skill already added')),
      );
      return;
    }
    final updated = [...widget.skills, skill];
    widget.onChanged(updated);
    _controller.clear();
    _focusNode.requestFocus();
  }

  void _removeSkill(String skill) {
    final updated = widget.skills.where((s) => s != skill).toList();
    widget.onChanged(updated);
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _controller,
                focusNode: _focusNode,
                style: GoogleFonts.poppins(fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'e.g. Flutter, Python, React...',
                  hintStyle: GoogleFonts.poppins(
                    fontSize: 14,
                    color: theme.colorScheme.onSurface.withOpacity(0.5),
                  ),
                  labelText: 'Add Skill',
                ),
                onFieldSubmitted: (_) => _addSkill(),
                textInputAction: TextInputAction.done,
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: _addSkill,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                minimumSize: Size.zero,
              ),
              child: const Icon(Icons.add, size: 20),
            ),
          ],
        ),
        if (widget.skills.isNotEmpty) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: widget.skills.map((skill) {
              return AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                child: Chip(
                  label: Text(
                    skill,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                  backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                  deleteIcon: Icon(
                    Icons.close,
                    size: 16,
                    color: AppTheme.primaryColor,
                  ),
                  onDeleted: () => _removeSkill(skill),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: BorderSide(
                      color: AppTheme.primaryColor.withOpacity(0.3),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ] else ...[
          const SizedBox(height: 8),
          Text(
            'No skills added yet',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: theme.colorScheme.onSurface.withOpacity(0.4),
            ),
          ),
        ],
      ],
    );
  }
}
