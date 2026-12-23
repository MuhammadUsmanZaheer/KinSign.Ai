import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../domain/learning_summary.dart';

/// "14 Nov 2026 · 4:30 PM".
String historyTime(DateTime t) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
  return '${t.day} ${months[t.month - 1]} ${t.year} · '
      '$h:${t.minute.toString().padLeft(2, '0')} ${t.hour < 12 ? 'AM' : 'PM'}';
}

String lessonTitle(LessonRecord r) =>
    'PSL ${r.course.topic} · Lesson ${r.lesson.number}';

/// The "Export Progress Report" PDF (10): name, date, stats, recent lessons.
Future<Uint8List> buildProgressReport({
  required String name,
  required String role,
  required LearningSummary summary,
  required DateTime now,
}) {
  final doc = pw.Document(title: 'KinSign AI progress report', author: name);
  pw.Widget stat(String label, String value) => pw.Expanded(
    child: pw.Container(
      margin: const pw.EdgeInsets.only(right: 8),
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColor.fromInt(0xFFEBE4DA)),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(label, style: const pw.TextStyle(fontSize: 9)),
          pw.SizedBox(height: 4),
          pw.Text(
            value,
            style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
          ),
        ],
      ),
    ),
  );
  doc.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a4,
      build: (context) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'KinSign AI · Learning Progress Report',
            style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          pw.Text('$name · $role'),
          pw.Text('Created ${historyTime(now)}'),
          pw.SizedBox(height: 18),
          pw.Row(
            children: [
              stat('Total study time', summary.studyTimeLabel),
              stat(
                'Completed lessons',
                '${summary.lessonsDone}/${summary.lessonsTotal}',
              ),
              stat(
                'Average accuracy',
                summary.accuracy == null ? '-' : '${summary.accuracy}%',
              ),
            ],
          ),
          pw.SizedBox(height: 8),
          pw.Row(
            children: [
              stat('Courses started', '${summary.coursesStarted}'),
              stat('Streak', summary.streakLabel),
              stat(
                'Badges',
                '${summary.badgesUnlocked}/${summary.badgesTotal}',
              ),
            ],
          ),
          pw.SizedBox(height: 20),
          pw.Text(
            'Recent learning history',
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 8),
          if (summary.history.isEmpty)
            pw.Text('No lessons completed yet.')
          else
            pw.TableHelper.fromTextArray(
              headers: ['Lesson', 'Completed', 'Score'],
              data: [
                for (final r in summary.history)
                  [
                    '${lessonTitle(r)}: ${r.lesson.title}',
                    historyTime(r.at),
                    r.score == null ? 'No AI check' : '${r.score}%',
                  ],
              ],
            ),
        ],
      ),
    ),
  );
  return doc.save();
}
