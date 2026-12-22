import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:teacher/l10n/app_localizations.dart';
import 'package:teacher/src/shared/helpers/colors/hex_color.dart';
import 'package:teacher/src/shared/services/group_service.dart';
import 'package:teacher/src/shared/theme/colors/app_colors.dart';
import 'package:teacher/src/teacher/shared-widgets/session_app_bar_title.dart';

/// Optional step after a first attendance: give the class a homework. Defaults to "due the next
/// session, not graded", so the teacher only types what to do. Leaving it empty, Skip and the back
/// arrow all just move on. Existing homework is changed in the class's Homework tab, not here.
class AttendanceHomeworkScreen extends StatefulWidget {
  final String groupTitle;
  final int groupSessionId;
  final String? sessionStartDate;
  final String? sessionEndDate;

  const AttendanceHomeworkScreen({
    super.key,
    required this.groupTitle,
    required this.groupSessionId,
    this.sessionStartDate,
    this.sessionEndDate,
  });

  @override
  State<AttendanceHomeworkScreen> createState() =>
      _AttendanceHomeworkScreenState();
}

class _AttendanceHomeworkScreenState extends State<AttendanceHomeworkScreen> {
  static const int _deadlineSessions = 1;
  static const int _deadlineDays = 2;

  final GroupService _groupService = GroupService();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _deadlineController =
      TextEditingController(text: '1');
  final TextEditingController _gradeController = TextEditingController();

  int _deadlineType = _deadlineSessions;
  bool _isGraded = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    // Rebuild so the extra options and the Save button follow the description.
    _descriptionController.addListener(() => setState(() {}));
    _deadlineController.addListener(() => setState(() {}));
    _gradeController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _deadlineController.dispose();
    _gradeController.dispose();
    super.dispose();
  }

  bool get _hasDescription => _descriptionController.text.trim().isNotEmpty;
  int? get _deadline => int.tryParse(_deadlineController.text);
  double? get _grade => double.tryParse(_gradeController.text);

  bool get _canSave =>
      !_isSaving &&
      _hasDescription &&
      (_deadline ?? 0) >= 1 &&
      (!_isGraded || (_grade ?? 0) > 0);

  void _skip() => Navigator.pop(context, false);

  Future<void> _save() async {
    if (!_canSave) return;
    setState(() => _isSaving = true);
    try {
      await _groupService.addSessionHomework(
        widget.groupSessionId,
        description: _descriptionController.text.trim(),
        deadlineType: _deadlineType,
        deadline: _deadline!,
        grade: _isGraded ? _grade : null,
      );
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final accent = HexColor.fromHex(AppColors.accentColor);

    return Scaffold(
      appBar: AppBar(
        title: SessionAppBarTitle(
          title: widget.groupTitle,
          startDate: widget.sessionStartDate,
          endDate: widget.sessionEndDate,
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: accent),
          onPressed: _isSaving ? null : _skip,
        ),
        iconTheme: IconThemeData(color: accent),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.homework,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.homeworkStepHint,
              style: TextStyle(color: Colors.grey.shade700),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _descriptionController,
              autofocus: true,
              minLines: 4,
              maxLines: 10,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.homeworkDescription,
                alignLabelWithHint: true,
                border: const OutlineInputBorder(),
              ),
            ),
            if (_hasDescription) ...[
              const SizedBox(height: 20),
              Text(l10n.homeworkDueIn,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: SegmentedButton<int>(
                      segments: [
                        ButtonSegment(
                            value: _deadlineSessions,
                            label: Text(l10n.homeworkSessions)),
                        ButtonSegment(
                            value: _deadlineDays,
                            label: Text(l10n.homeworkDays)),
                      ],
                      selected: {_deadlineType},
                      showSelectedIcon: false,
                      onSelectionChanged: (s) =>
                          setState(() => _deadlineType = s.first),
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 110,
                    child: TextField(
                      controller: _deadlineController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      textAlign: TextAlign.end,
                      decoration: InputDecoration(
                        labelText: _deadlineType == _deadlineSessions
                            ? l10n.homeworkNumberOfSessions
                            : l10n.homeworkNumberOfDays,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _isGraded,
                activeThumbColor: accent,
                title: Text(l10n.homeworkGraded),
                onChanged: (v) => setState(() {
                  _isGraded = v;
                  if (!v) _gradeController.clear();
                }),
              ),
              if (_isGraded)
                TextField(
                  controller: _gradeController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[\d.]'))
                  ],
                  decoration: InputDecoration(
                    labelText: l10n.homeworkMaxGrade,
                    border: const OutlineInputBorder(),
                  ),
                ),
            ],
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _isSaving ? null : _skip,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 48),
                    foregroundColor: accent,
                  ),
                  child: Text(l10n.skip, style: const TextStyle(fontSize: 16)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: _canSave ? _save : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accent,
                    minimumSize: const Size(double.infinity, 48),
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2),
                        )
                      : Text(
                          l10n.save,
                          style: const TextStyle(
                              color: Colors.white, fontSize: 16),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
