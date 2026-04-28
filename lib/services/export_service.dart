import 'dart:io';
import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import '../models/vehicle.dart';
import '../models/inspection.dart';
import '../services/db.dart';
import '../services/auth.dart';

class ExportService {
  static final ExportService instance = ExportService._();
  ExportService._();

  // ── EXPORT EXCEL ─────────────────────────────────────────
  Future<void> exportVehiclesExcel(BuildContext context, List<Vehicle> vehicles, Map<int, Inspection?> inspections) async {
    try {
      final excel = Excel.createExcel();
      final sheet = excel['Véhicules'];
      excel.delete('Sheet1');

      // Header row
      final headers = ['Immatriculation', 'Marque', 'Modèle', 'Type', 'Année', 'Wilaya', 'Commune', 'Filiale', 'Agence', 'Statut Inspection', 'Date Inspection'];
      for (int i = 0; i < headers.length; i++) {
        final cell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0));
        cell.value = TextCellValue(headers[i]);
        cell.cellStyle = CellStyle(bold: true, backgroundColorHex: ExcelColor.fromHexString('#E30613'), fontColorHex: ExcelColor.fromHexString('#FFFFFF'));
      }

      // Data rows
      for (int r = 0; r < vehicles.length; r++) {
        final v = vehicles[r];
        final insp = inspections[v.id];
        final row = [
          v.immatriculation, v.marque, v.modele, v.type,
          v.annee?.toString() ?? '',
          v.wilaya ?? '', v.commune ?? '', v.filiale ?? '', v.agence ?? '',
          insp?.statut ?? 'Non inspecté',
          insp != null ? DateFormat('dd/MM/yyyy HH:mm').format(insp.date) : '',
        ];
        for (int c = 0; c < row.length; c++) {
          sheet.cell(CellIndex.indexByColumnRow(columnIndex: c, rowIndex: r + 1)).value = TextCellValue(row[c]);
        }
      }

      final dir = await getApplicationDocumentsDirectory();
      final fileName = 'Yalidine_Vehicules_${DateFormat('yyyyMMdd_HHmm').format(DateTime.now())}.xlsx';
      final file = File('${dir.path}/$fileName');
      final bytes = excel.encode();
      if (bytes != null) {
        await file.writeAsBytes(bytes);
        await Share.shareXFiles([XFile(file.path)], text: 'Liste des véhicules — Yalidine Inspection');
      }
    } catch (e) {
      _showError(context, 'Erreur export Excel : $e');
    }
  }

  // ── EXPORT PDF RAPPORT ────────────────────────────────────
  Future<void> exportReportPdf(BuildContext context, {
    required Map<String, int> stats,
    required int totalVehicles,
    required List<Map<String, dynamic>> rows,
    DateTime? from,
    DateTime? to,
    String? wilaya,
  }) async {
    try {
      final user = AuthService.instance.current;
      final doc = pw.Document();
      final red = PdfColor.fromHex('#E30613');
      final grey = PdfColor.fromHex('#6E6E73');
      final lightGrey = PdfColor.fromHex('#F2F2F7');
      final borderColor = PdfColor.fromHex('#E5E5EA');
      final now = DateTime.now();
      final inspected = stats['total'] ?? 0;
      final pct = totalVehicles > 0 ? (inspected / totalVehicles * 100).toStringAsFixed(1) : '0.0';

      doc.addPage(pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.all(32),
        header: (ctx) => pw.Column(children: [
          pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
            pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
              pw.Text('YALIDINE EXPRESS', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: red)),
              pw.Text('Rapport d\'Inspection du Parc Roulant', style: pw.TextStyle(fontSize: 11, color: grey)),
            ]),
            pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.end, children: [
              pw.Text('Généré le ${DateFormat('dd/MM/yyyy à HH:mm').format(now)}', style: pw.TextStyle(fontSize: 9, color: grey)),
              pw.Text('${user?.fullName ?? ''} — ${user?.role ?? ''}', style: pw.TextStyle(fontSize: 9, color: grey)),
            ]),
          ]),
          pw.SizedBox(height: 4),
          pw.Divider(color: red, thickness: 1.5),
          pw.SizedBox(height: 8),
        ]),
        build: (ctx) => [
          // Filters summary
          if (from != null || to != null || (wilaya != null && wilaya.isNotEmpty))
            pw.Container(
              padding: pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(color: lightGrey, borderRadius: pw.BorderRadius.circular(6)),
              child: pw.Row(children: [
                pw.Text('Période : ', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10)),
                pw.Text(
                  [
                    if (from != null) 'Du ${DateFormat('dd/MM/yyyy').format(from)}',
                    if (to != null) 'au ${DateFormat('dd/MM/yyyy').format(to)}',
                    if (wilaya != null && wilaya.isNotEmpty) '| Wilaya : $wilaya',
                  ].join(' '),
                  style: pw.TextStyle(fontSize: 10, color: grey),
                ),
              ]),
            ),
          pw.SizedBox(height: 16),

          // KPI row
          pw.Row(children: [
            _pdfKpi('Total inspectés', '$inspected', PdfColor.fromHex('#0D0D0D')),
            pw.SizedBox(width: 8),
            _pdfKpi('Conformes', '${stats['conforme'] ?? 0}', PdfColor.fromHex('#34C759')),
            pw.SizedBox(width: 8),
            _pdfKpi('Sous réserve', '${stats['sousReserve'] ?? 0}', PdfColor.fromHex('#FF9500')),
            pw.SizedBox(width: 8),
            _pdfKpi('Non conformes', '${stats['nonConforme'] ?? 0}', PdfColor.fromHex('#FF3B30')),
          ]),
          pw.SizedBox(height: 16),

          // Progression
          pw.Container(
            padding: pw.EdgeInsets.all(14),
            decoration: pw.BoxDecoration(border: pw.Border.all(color: borderColor), borderRadius: pw.BorderRadius.circular(8)),
            child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
              pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
                pw.Text('Progression des inspections', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12)),
                pw.Text('$pct%', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 20, color: red)),
              ]),
              pw.SizedBox(height: 6),
              pw.Text('$inspected véhicule(s) inspecté(s) sur $totalVehicles au total', style: pw.TextStyle(fontSize: 10, color: grey)),
              pw.SizedBox(height: 8),
              pw.LinearProgressIndicator(
                value: totalVehicles > 0 ? inspected / totalVehicles : 0,
                backgroundColor: lightGrey,
                valueColor: red,
              ),
            ]),
          ),
          pw.SizedBox(height: 20),

          // Table
          pw.Text('Détail des véhicules inspectés', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 13)),
          pw.SizedBox(height: 8),
          if (rows.isEmpty)
            pw.Text('Aucun véhicule inspecté dans la période sélectionnée.', style: pw.TextStyle(fontSize: 10, color: grey))
          else
            pw.TableHelper.fromTextArray(
              headers: ['Immatriculation', 'Marque', 'Wilaya', 'Type', 'Statut', 'Date'],
              data: rows.map((row) {
                final v = row['vehicle'] as Vehicle;
                final i = row['inspection'] as Inspection;
                return [
                  v.immatriculation,
                  '${v.marque} ${v.modele}',
                  v.wilaya ?? '—',
                  v.type,
                  i.statut,
                  DateFormat('dd/MM/yyyy').format(i.date),
                ];
              }).toList(),
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white, fontSize: 9),
              headerDecoration: pw.BoxDecoration(color: red),
              rowDecoration: pw.BoxDecoration(),
              oddRowDecoration: pw.BoxDecoration(color: lightGrey),
              cellStyle: pw.TextStyle(fontSize: 9),
              cellAlignments: {
                0: pw.Alignment.centerLeft,
                1: pw.Alignment.centerLeft,
                2: pw.Alignment.centerLeft,
                3: pw.Alignment.centerLeft,
                4: pw.Alignment.center,
                5: pw.Alignment.center,
              },
              border: pw.TableBorder.all(color: borderColor, width: 0.5),
              columnWidths: {
                0: pw.FlexColumnWidth(2),
                1: pw.FlexColumnWidth(2),
                2: pw.FlexColumnWidth(1.5),
                3: pw.FlexColumnWidth(1.5),
                4: pw.FlexColumnWidth(1.5),
                5: pw.FlexColumnWidth(1.5),
              },
            ),
        ],
        footer: (ctx) => pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
          pw.Text('Yalidine Express — Confidentiel', style: pw.TextStyle(fontSize: 8, color: grey)),
          pw.Text('Page ${ctx.pageNumber} / ${ctx.pagesCount}', style: pw.TextStyle(fontSize: 8, color: grey)),
        ]),
      ));

      await Printing.layoutPdf(onLayout: (format) async => doc.save());
    } catch (e) {
      _showError(context, 'Erreur export PDF : $e');
    }
  }

  // ── IMPORT EXCEL ─────────────────────────────────────────
  Future<int> importVehiclesFromExcel(BuildContext context) async {
    try {
      final result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['xlsx', 'xls']);
      if (result == null || result.files.isEmpty) return 0;
      final bytes = result.files.first.bytes ?? await File(result.files.first.path!).readAsBytes();
      final excel = Excel.decodeBytes(bytes);
      final sheet = excel.tables[excel.tables.keys.first];
      if (sheet == null) return 0;

      int imported = 0;
      for (int r = 1; r < sheet.maxRows; r++) {
        final row = sheet.row(r);
        if (row.isEmpty || row[0]?.value == null) continue;
        final immat = row[0]?.value?.toString().trim() ?? '';
        if (immat.isEmpty) continue;
        final v = Vehicle(
          immatriculation: immat,
          marque: row.length > 1 ? row[1]?.value?.toString() ?? '' : '',
          modele: row.length > 2 ? row[2]?.value?.toString() ?? '' : '',
          type: row.length > 3 ? row[3]?.value?.toString() ?? '' : '',
          annee: row.length > 4 ? int.tryParse(row[4]?.value?.toString() ?? '') : null,
          wilaya: row.length > 5 ? row[5]?.value?.toString() : null,
          commune: row.length > 6 ? row[6]?.value?.toString() : null,
          filiale: row.length > 7 ? row[7]?.value?.toString() : null,
          agence: row.length > 8 ? row[8]?.value?.toString() : null,
        );
        await DB.instance.insertVehicle(v);
        imported++;
      }
      return imported;
    } catch (e) {
      _showError(context, 'Erreur import Excel : $e');
      return 0;
    }
  }

  pw.Widget _pdfKpi(String label, String value, PdfColor color) => pw.Expanded(
    child: pw.Container(
      padding: pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: color, width: 0.8),
        borderRadius: pw.BorderRadius.circular(6),
      ),
      child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        pw.Text(value, style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold, color: color)),
        pw.SizedBox(height: 2),
        pw.Text(label, style: pw.TextStyle(fontSize: 8, color: color)),
      ]),
    ),
  );

  void _showError(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: Colors.red,
      behavior: SnackBarBehavior.floating,
    ));
  }
}
