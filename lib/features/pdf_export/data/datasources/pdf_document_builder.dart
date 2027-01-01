import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:checkly/core/util/format.dart';
import 'package:checkly/features/checklist_templates/domain/entities/checklist_template.dart';
import 'package:checkly/features/entries/domain/entities/entry.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// Rebuilds the official paper layout (A4, same header / table / signature
/// block) with the answers typed in. The form wording comes from the template.
class PdfDocumentBuilder {
  pw.Font? _regular;
  pw.Font? _bold;
  pw.MemoryImage? _logo;

  static const _navy = PdfColor.fromInt(0xFF1F3864);
  static const _sectionFill = PdfColor.fromInt(0xFFD9E2F3);
  static const _line = 0.7;

  Future<void> _load() async {
    _regular ??= pw.Font.ttf(await rootBundle.load('assets/fonts/LiberationSans-Regular.ttf'));
    _bold ??= pw.Font.ttf(await rootBundle.load('assets/fonts/LiberationSans-Bold.ttf'));
    _logo ??= pw.MemoryImage(
      (await rootBundle.load('assets/images/logo.png')).buffer.asUint8List(),
    );
  }

  String fileName(ChecklistTemplate t, Entry e) =>
      '${safeFileName(t.code)}_${safeFileName(fmtDate(e.inspectionDate))}.pdf';

  Future<Uint8List> build(ChecklistTemplate t, Entry e) async {
    await _load();
    final doc = pw.Document(
      title: '${t.title} ${fmtDate(e.inspectionDate)}',
      author: e.inspector,
      theme: pw.ThemeData.withFont(base: _regular!, bold: _bold!),
    );

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(36), // 720 twips = 1.27 cm like the .docx
        header: (ctx) => _header(t, ctx),
        build: (ctx) => [
          pw.SizedBox(height: 14),
          _infoLine(t, e),
          pw.SizedBox(height: 10),
          for (var si = 0; si < t.sections.length; si++) ...[
            _section(t, si, e),
            pw.SizedBox(height: 6),
          ],
          pw.SizedBox(height: 14),
          pw.Text(t.commentLabel,
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10)),
          pw.SizedBox(height: 6),
          _comment(e),
          pw.SizedBox(height: 30),
          _signature(t, e),
        ],
      ),
    );
    return doc.save();
  }

  // ---------------------------------------------------------------- header
  pw.Widget _header(ChecklistTemplate t, pw.Context ctx) {
    pw.Widget metaCell(String text, {bool last = false}) => pw.Container(
          height: 24,
          width: double.infinity,
          alignment: pw.Alignment.centerLeft,
          padding: const pw.EdgeInsets.symmetric(horizontal: 4),
          decoration: last
              ? null
              : const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(width: _line))),
          child: pw.Text(
            text,
            style: pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold, color: _navy),
          ),
        );

    return pw.Container(
      height: 74,
      decoration: pw.BoxDecoration(border: pw.Border.all(width: _line)),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          pw.Container(
            width: 100,
            padding: const pw.EdgeInsets.all(5),
            decoration: const pw.BoxDecoration(
              border: pw.Border(right: pw.BorderSide(width: _line)),
            ),
            child: pw.Image(_logo!, fit: pw.BoxFit.contain),
          ),
          pw.Expanded(
            child: pw.Center(
              child: pw.Text(
                t.title,
                textAlign: pw.TextAlign.center,
                style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, color: _navy),
              ),
            ),
          ),
          pw.Container(
            width: 150,
            decoration: const pw.BoxDecoration(
              border: pw.Border(left: pw.BorderSide(width: _line)),
            ),
            child: pw.Column(
              children: [
                metaCell('N°:${t.code}'),
                metaCell('Date :${t.revisionDate}'),
                metaCell('Page : ${ctx.pageNumber}/${ctx.pagesCount}', last: true),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------- info line
  pw.Widget _infoLine(ChecklistTemplate t, Entry e) {
    pw.InlineSpan part(String label, String value) => pw.TextSpan(children: [
          pw.TextSpan(text: '$label : ', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          pw.TextSpan(text: value),
        ]);

    return pw.Wrap(
      spacing: 40,
      runSpacing: 6,
      children: [
        pw.RichText(
          text: pw.TextSpan(
            style: const pw.TextStyle(fontSize: 10),
            children: [part(t.dateLabel, fmtDate(e.inspectionDate))],
          ),
        ),
        for (final f in t.fields)
          pw.RichText(
            text: pw.TextSpan(
              style: const pw.TextStyle(fontSize: 10),
              children: [part(f.label, e.fields[f.key] ?? '')],
            ),
          ),
      ],
    );
  }

  // --------------------------------------------------------------- section
  pw.Widget _section(ChecklistTemplate t, int si, Entry e) {
    final s = t.sections[si];

    pw.Widget cell(String text, {bool bold = false, bool center = false}) => pw.Padding(
          padding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 3),
          child: pw.Text(
            text,
            textAlign: center ? pw.TextAlign.center : pw.TextAlign.left,
            style: pw.TextStyle(
              fontSize: 9.5,
              fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
            ),
          ),
        );

    pw.Widget markCell(pw.Widget? mark) => pw.Padding(
          padding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 3),
          child: pw.Center(
            child: mark ?? pw.SizedBox(width: 12, height: 12),
          ),
        );

    final rows = <pw.TableRow>[
      pw.TableRow(children: [
        cell('Désignations', bold: true, center: true),
        cell('C', bold: true, center: true),
        cell('NC', bold: true, center: true),
        cell('Observation', bold: true, center: true),
      ]),
      for (var ii = 0; ii < s.items.length; ii++)
        pw.TableRow(children: [
          cell(s.items[ii]),
          markCell(e.answers[Entry.key(si, ii)] == Answer.c ? _checkMark() : null),
          markCell(e.answers[Entry.key(si, ii)] == Answer.nc ? _xMark() : null),
          cell(e.notes[Entry.key(si, ii)] ?? ''),
        ]),
    ];

    return pw.Column(
      children: [
        pw.Container(
          width: double.infinity,
          alignment: pw.Alignment.center,
          padding: const pw.EdgeInsets.symmetric(vertical: 3),
          decoration: pw.BoxDecoration(color: _sectionFill, border: pw.Border.all(width: _line)),
          child: pw.Text(
            s.title,
            style: pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold),
          ),
        ),
        pw.Table(
          border: pw.TableBorder.all(width: _line),
          defaultVerticalAlignment: pw.TableCellVerticalAlignment.middle,
          columnWidths: const {
            0: pw.FlexColumnWidth(4.8),
            1: pw.FlexColumnWidth(1.1),
            2: pw.FlexColumnWidth(1.1),
            3: pw.FlexColumnWidth(3.7),
          },
          children: rows,
        ),
      ],
    );
  }

  /// Vector check mark, drawn so it never depends on a font glyph.
  pw.Widget _checkMark() => pw.CustomPaint(
        size: const PdfPoint(12, 12),
        painter: (canvas, size) {
          canvas
            ..setStrokeColor(PdfColors.black)
            ..setLineWidth(1.8)
            ..setLineCap(PdfLineCap.round)
            ..setLineJoin(PdfLineJoin.round)
            ..moveTo(2, 6.2)
            ..lineTo(4.8, 2.6)
            ..lineTo(10.4, 10)
            ..strokePath();
        },
      );

  /// Vector X mark for the NC column, drawn without a font glyph.
  pw.Widget _xMark() => pw.CustomPaint(
        size: const PdfPoint(12, 12),
        painter: (canvas, size) {
          canvas
            ..setStrokeColor(PdfColors.black)
            ..setLineWidth(1.8)
            ..setLineCap(PdfLineCap.round)
            ..moveTo(2.6, 2.6)
            ..lineTo(9.4, 9.4)
            ..moveTo(9.4, 2.6)
            ..lineTo(2.6, 9.4)
            ..strokePath();
        },
      );

  // --------------------------------------------------------------- comment
  pw.Widget _comment(Entry e) {
    final text = e.comment.trim();
    if (text.isNotEmpty) {
      return pw.Text(text, style: const pw.TextStyle(fontSize: 10));
    }
    // Same dotted lines as the blank paper form.
    final dots = '.' * 118;
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(dots, style: const pw.TextStyle(fontSize: 9)),
        pw.SizedBox(height: 8),
        pw.Text(dots, style: const pw.TextStyle(fontSize: 9)),
      ],
    );
  }

  // ------------------------------------------------------------- signature
  pw.Widget _signature(ChecklistTemplate t, Entry e) {
    pw.Widget head(String s) => pw.Padding(
          padding: const pw.EdgeInsets.symmetric(vertical: 3),
          child: pw.Center(
            child: pw.Text(s, style: pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold)),
          ),
        );

    return pw.Table(
      border: pw.TableBorder.all(width: _line),
      columnWidths: const {0: pw.FlexColumnWidth(1), 1: pw.FlexColumnWidth(1)},
      children: [
        pw.TableRow(children: [head(t.signatureLabel), head(t.visaLabel)]),
        pw.TableRow(children: [
          pw.Container(
            height: 64,
            alignment: pw.Alignment.center,
            child: pw.Text(e.inspector, style: const pw.TextStyle(fontSize: 11)),
          ),
          pw.Container(height: 64), // left empty: signed by hand on paper
        ]),
      ],
    );
  }
}
