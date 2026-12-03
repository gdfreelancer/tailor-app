import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../core/theme/app_colors.dart';
import '../models/report_filter.dart';
import '../services/report_service.dart';
import '../../documents/services/document_export_service.dart';

class ReportDetailScreen extends StatelessWidget {
  const ReportDetailScreen({super.key, required this.kind, required this.filter});
  final ReportKind kind;
  final ReportFilter filter;
  @override
  Widget build(BuildContext context) {
    final data = ReportService.instance.build(kind, filter);
    return Scaffold(
      appBar: AppBar(title: Text(data.title), actions: [
        IconButton(tooltip: 'Export CSV', onPressed: () => DocumentExportService.exportCsv(data), icon: const FaIcon(FontAwesomeIcons.fileCsv, size: 18)),
      ]),
      body: ListView(padding: const EdgeInsets.all(18), children: [
        Container(padding: const EdgeInsets.all(19), decoration: BoxDecoration(color: AppColors.deepBrown, borderRadius: BorderRadius.circular(20)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(data.title.toUpperCase(), style: const TextStyle(color: AppColors.sand, fontSize: 10, letterSpacing: 1.2, fontWeight: FontWeight.w800)),
          const SizedBox(height: 9),
          Text(data.summary, style: const TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.w900)),
          const SizedBox(height: 5),
          const Text('Calculated from currently available records', style: TextStyle(color: AppColors.sand, fontSize: 10)),
        ])),
        const SizedBox(height: 18),
        Row(children: [const Expanded(child: Text('Details', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900))), Text('${data.rows.length} records', style: const TextStyle(color: AppColors.muted, fontSize: 11))]),
        const SizedBox(height: 9),
        if (data.rows.isEmpty) Container(padding: const EdgeInsets.all(24), decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)), child: const Center(child: Text('No records available for this report period.', style: TextStyle(color: AppColors.muted, fontSize: 12))))
        else ...data.rows.map((row) => Container(margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(15), border: Border.all(color: AppColors.border)), child: Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(row.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12)), if (row.subtitle.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 4), child: Text(row.subtitle, style: const TextStyle(color: AppColors.muted, fontSize: 10)))])),
          const SizedBox(width: 10), Text(row.value, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: AppColors.brown)),
        ]))),
        const SizedBox(height: 12),
        OutlinedButton.icon(onPressed: () => DocumentExportService.exportCsv(data), icon: const FaIcon(FontAwesomeIcons.fileCsv, size: 15), label: const Text('Share CSV report')),
        const SizedBox(height: 8),
        OutlinedButton.icon(onPressed: () => DocumentExportService.sharePdf(title: data.title, rows: [if (data.columns.isNotEmpty) data.columns, ...data.csvRows]), icon: const FaIcon(FontAwesomeIcons.filePdf, size: 15), label: const Text('Export / Share PDF')),
        const SizedBox(height: 8),
        OutlinedButton.icon(onPressed: () => DocumentExportService.printPdf(title: data.title, rows: [if (data.columns.isNotEmpty) data.columns, ...data.csvRows]), icon: const FaIcon(FontAwesomeIcons.print, size: 15), label: const Text('Print report')),
      ]),
    );
  }
}
