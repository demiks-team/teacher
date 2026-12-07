import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:teacher/l10n/app_localizations.dart';

import '../../../shared/helpers/colors/hex_color.dart';
import '../../../shared/models/attendance_model.dart';
import '../../../shared/services/group_service.dart';
import '../../../shared/theme/colors/app_colors.dart';

/// Students sign the attendance list on the teacher's device, one after another (classes with
/// "Collect signature" on). Same flow as the web Teacher portal: hand over the device, each student
/// picks their name and signs, then the device goes back to the teacher.
class StudentSignatureScreen extends StatefulWidget {
  final String groupTitle;
  final List<AttendanceModel> attendances;

  const StudentSignatureScreen({
    super.key,
    required this.groupTitle,
    required this.attendances,
  });

  @override
  State<StudentSignatureScreen> createState() => _StudentSignatureScreenState();
}

class _StudentSignatureScreenState extends State<StudentSignatureScreen> {
  final GroupService _groupService = GroupService();
  final GlobalKey _padKey = GlobalKey();

  bool _started = false;
  int? _currentIndex;
  bool _isSaving = false;
  List<List<Offset>> _strokes = [];

  bool get _allSigned => widget.attendances.every((a) => a.didStudentSign == true);

  String _studentName(AttendanceModel attendance) =>
      attendance.groupEnrollment?.enrollment?.student?.nameIdentification ?? '';

  void _select(int index) {
    if (widget.attendances[index].didStudentSign == true) return;
    setState(() {
      _currentIndex = index;
      _strokes = [];
    });
  }

  void _backToList() {
    setState(() {
      _currentIndex = null;
      _strokes = [];
    });
  }

  Future<void> _save() async {
    final index = _currentIndex;
    final box = _padKey.currentContext?.findRenderObject() as RenderBox?;
    if (index == null || box == null || _strokes.isEmpty) return;

    final attendance = widget.attendances[index];
    final studentId = attendance.groupEnrollment?.enrollment?.student?.id;
    if (studentId == null) return;

    setState(() => _isSaving = true);
    try {
      final dataUrl = await _toPngDataUrl(box.size);
      await _groupService.saveAttendanceSignature(attendance.id, studentId, dataUrl);
      if (!mounted) return;
      setState(() {
        attendance.didStudentSign = true;
        _currentIndex = null;
        _strokes = [];
        _isSaving = false;
      });
    } catch (e) {
      debugPrint('saveAttendanceSignature error: $e');
      if (!mounted) return;
      setState(() => _isSaving = false);
    }
  }

  /// Black strokes on a transparent background, like the web signature pad, drawn at 2x for print.
  Future<String> _toPngDataUrl(Size size) async {
    const scale = 2.0;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.scale(scale);
    _SignaturePainter(_strokes).paint(canvas, size);
    final image = await recorder
        .endRecording()
        .toImage((size.width * scale).ceil(), (size.height * scale).ceil());
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    return 'data:image/png;base64,${base64Encode(bytes!.buffer.asUint8List())}';
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    return PopScope(
      // While a student is signing, back returns to the name list rather than leaving the screen.
      canPop: _currentIndex == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_isSaving) _backToList();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.groupTitle),
          iconTheme: IconThemeData(color: HexColor.fromHex(AppColors.accentColor)),
        ),
        body: SafeArea(
          child: !_started
              ? _buildIntro(l)
              : _currentIndex == null
                  ? _buildList(l)
                  : _buildPad(l),
        ),
      ),
    );
  }

  Widget _buildIntro(AppLocalizations l) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.draw_outlined, size: 64, color: HexColor.fromHex(AppColors.primaryColor)),
            const SizedBox(height: 16),
            Text(l.studentSignatures,
                style: Theme.of(context).textTheme.titleLarge, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            Text(l.handDeviceToStudents, textAlign: TextAlign.center),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: _primaryButtonStyle(),
                onPressed: () => setState(() => _started = true),
                child: Text(l.startSigning, style: const TextStyle(color: Colors.white, fontSize: 18)),
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l.skipSignatures),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildList(AppLocalizations l) {
    final allSigned = _allSigned;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            allSigned ? l.returnDeviceToTeacher : l.selectYourName,
            style: Theme.of(context).textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
        ),
        Expanded(
          child: ListView.separated(
            itemCount: widget.attendances.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final attendance = widget.attendances[index];
              final signed = attendance.didStudentSign == true;
              return ListTile(
                enabled: !signed,
                title: Text(_studentName(attendance)),
                trailing: signed
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(l.signed, style: const TextStyle(color: Colors.green)),
                          const SizedBox(width: 6),
                          const Icon(Icons.check_circle, color: Colors.green),
                        ],
                      )
                    : const Icon(Icons.chevron_right),
                onTap: signed ? null : () => _select(index),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            child: allSigned
                ? ElevatedButton(
                    style: _primaryButtonStyle(),
                    onPressed: () => Navigator.pop(context),
                    child: Text(l.done, style: const TextStyle(color: Colors.white, fontSize: 18)),
                  )
                : OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(l.finishSigning),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildPad(AppLocalizations l) {
    final attendance = widget.attendances[_currentIndex!];
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(_studentName(attendance),
              style: Theme.of(context).textTheme.titleLarge, textAlign: TextAlign.center),
          const SizedBox(height: 4),
          Text(l.signHere, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: Colors.grey.shade400),
                borderRadius: BorderRadius.circular(8),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: GestureDetector(
                  key: _padKey,
                  behavior: HitTestBehavior.opaque,
                  onPanStart: (d) => setState(() => _strokes.add([d.localPosition])),
                  onPanUpdate: (d) => setState(() => _strokes.last.add(d.localPosition)),
                  child: CustomPaint(
                    painter: _SignaturePainter(_strokes),
                    size: Size.infinite,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _isSaving ? null : _backToList,
                  child: Text(l.cancel),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: _isSaving || _strokes.isEmpty ? null : () => setState(() => _strokes = []),
                  child: Text(l.clearSignature),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  style: _primaryButtonStyle(),
                  onPressed: _isSaving || _strokes.isEmpty ? null : _save,
                  child: _isSaving
                      ? const SizedBox(
                          width: 18, height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : Text(l.save, style: const TextStyle(color: Colors.white)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  ButtonStyle _primaryButtonStyle() => ElevatedButton.styleFrom(
        backgroundColor: HexColor.fromHex(AppColors.primaryColor),
        padding: const EdgeInsets.symmetric(vertical: 16),
      );
}

class _SignaturePainter extends CustomPainter {
  final List<List<Offset>> strokes;

  _SignaturePainter(this.strokes);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    for (final stroke in strokes) {
      if (stroke.isEmpty) continue;
      if (stroke.length == 1) {
        canvas.drawCircle(stroke.first, paint.strokeWidth / 2, paint..style = PaintingStyle.fill);
        paint.style = PaintingStyle.stroke;
        continue;
      }
      final path = Path()..moveTo(stroke.first.dx, stroke.first.dy);
      for (final point in stroke.skip(1)) {
        path.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  // Strokes are mutated in place, so always repaint.
  @override
  bool shouldRepaint(covariant _SignaturePainter oldDelegate) => true;
}
