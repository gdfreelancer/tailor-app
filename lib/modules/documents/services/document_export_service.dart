import 'dart:convert';
import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import '../../reports/services/report_service.dart';

class DocumentExportService {
  static Future<Uint8List> buildPdf({required String title, required List<List<String>> rows}) async {
    final doc = pw.Document();
    doc.addPage(pw.MultiPage(pageFormat: PdfPageFormat.a4, margin: const pw.EdgeInsets.all(30), build: (context) => [
      pw.Text('TAILOR WALA', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: PdfColors.brown)),
      pw.SizedBox(height: 8),
      pw.Text(title, style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold)),
      pw.SizedBox(height: 18),
      pw.Table.fromTextArray(data: rows, headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white), headerDecoration: const pw.BoxDecoration(color: PdfColors.brown), cellStyle: const pw.TextStyle(fontSize: 9), cellPadding: const pw.EdgeInsets.all(7), border: pw.TableBorder.all(color: PdfColors.grey300)),
      pw.SizedBox(height: 18),
      pw.Text('Generated locally • Tailor Wala', style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey)),
    ]));
    return doc.save();
  }
  static Future<void> exportCsv(ReportData data) async {
    final all = <List<String>>[['Report', data.title], ['Generated', DateTime.now().toIso8601String()], ...(data.columns.isEmpty ? <List<String>>[] : <List<String>>[data.columns]), ...(data.columns.isEmpty ? <List<String>>[] : <List<String>>[data.columns]), ...data.csvRows];
    final csv = all.map((r) => r.map(_escape).join(',')).join('\r\n');
    await Share.shareXFiles([XFile.fromData(Uint8List.fromList([0xEF,0xBB,0xBF,...utf8.encode(csv)]), name: '${_file(data.title)}.csv', mimeType: 'text/csv')], text: '${data.title} • Tailor Wala');
  }
  static String _escape(String value) => '"${value.replaceAll('"', '""')}"';
  static String _file(String value) => value.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_').replaceAll(RegExp(r'^_|_$'), '');
  static Future<void> sharePdf({required String title, required List<List<String>> rows}) async {
    final bytes = await buildPdf(title: title, rows: rows);
    await Printing.sharePdf(bytes: bytes, filename: '${_file(title)}.pdf');
  }
  static Future<void> printPdf({required String title, required List<List<String>> rows}) async {
    final bytes = await buildPdf(title: title, rows: rows);
    await Printing.layoutPdf(onLayout: (_) async => bytes, name: '${_file(title)}.pdf');
  }
}
