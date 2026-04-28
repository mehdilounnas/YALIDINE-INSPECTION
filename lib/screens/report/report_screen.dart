import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../services/db.dart';
import '../../services/auth.dart';
import '../../services/export_service.dart';
import '../../models/vehicle.dart';
import '../../models/inspection.dart';
import '../../theme/y_theme.dart';
import '../../widgets/shared.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});
  @override
  State<ReportScreen> createState() => _State();
}

class _State extends State<ReportScreen> {
  final _db = DB.instance;
  DateTime? _from, _to;
  String _wilaya = '';
  bool _loading = false;
  Map<String, int> _stats = {};
  int _totalVehicles = 0;
  List<Map<String, dynamic>> _rows = [];
  List<String> _wilayas = [];

  @override
  void initState() { super.initState(); _loadMeta(); _load(); }

  Future<void> _loadMeta() async {
    final w = await _db.getWilayas();
    setState(() => _wilayas = w);
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final stats = await _db.getInspectionStats(from: _from, to: _to, wilaya: _wilaya.isEmpty ? null : _wilaya);
    final total = await _db.countVehicles();
    final inspections = await _db.getInspections(from: _from, to: _to, wilaya: _wilaya.isEmpty ? null : _wilaya);
    final rows = <Map<String, dynamic>>[];
    for (final insp in inspections) {
      final v = await _db.getVehicle(insp.vehicleId);
      if (v != null) rows.add({'vehicle': v, 'inspection': insp});
    }
    setState(() { _stats = stats; _totalVehicles = total; _rows = rows; _loading = false; });
  }

  Future<void> _pickDate(bool isFrom) async {
    final d = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (ctx, child) => Theme(data: Theme.of(ctx).copyWith(colorScheme: ColorScheme.light(primary: YTheme.red)), child: child!),
    );
    if (d != null) { setState(() => isFrom ? _from = d : _to = d); _load(); }
  }

  double get _pct => _totalVehicles > 0 ? (_stats['total'] ?? 0) / _totalVehicles * 100 : 0;
  int get _nonInspected => _totalVehicles - (_stats['total'] ?? 0);

  @override
  Widget build(BuildContext context) {
    final user = AuthService.instance.current;
    return Scaffold(
      backgroundColor: YTheme.pageBg,
      appBar: AppBar(
        title: Text('Rapport d\'inspection'),
        actions: [
          IconButton(
            icon: Icon(Icons.picture_as_pdf_outlined, color: YTheme.red),
            tooltip: 'Exporter PDF',
            onPressed: () => ExportService.instance.exportReportPdf(
              context,
              stats: _stats,
              totalVehicles: _totalVehicles,
              rows: _rows,
              from: _from,
              to: _to,
              wilaya: _wilaya.isEmpty ? null : _wilaya,
            ),
          ),
          IconButton(icon: Icon(Icons.refresh), onPressed: _load),
        ],
      ),
      body: _loading ? YLoading() : RefreshIndicator(
        onRefresh: _load,
        color: YTheme.red,
        child: ListView(
          padding: EdgeInsets.all(16),
          children: [
            // Report header
            YCard(
              child: Row(children: [
                Image.asset('assets/images/yalidine_logo.png', height: 28),
                SizedBox(width: 14),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Rapport d\'Inspection du Parc Roulant', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  SizedBox(height: 2),
                  Text('${user?.fullName ?? ''} — ${user?.role ?? ''}', style: TextStyle(fontSize: 11, color: YTheme.textSecondary)),
                  Text('Généré le ${DateFormat('dd MMMM yyyy', 'fr_FR').format(DateTime.now())}', style: TextStyle(fontSize: 11, color: YTheme.textTertiary)),
                ])),
              ]),
            ),
            SizedBox(height: 14),

            // Filters
            YCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Filtres', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                SizedBox(height: 12),
                Row(children: [
                  Expanded(child: _DateField(label: 'Du', date: _from, onTap: () => _pickDate(true))),
                  SizedBox(width: 10),
                  Expanded(child: _DateField(label: 'Au', date: _to, onTap: () => _pickDate(false))),
                  SizedBox(width: 10),
                  Expanded(child: _WilayaDrop(wilayas: _wilayas, value: _wilaya, onChange: (v) { setState(() => _wilaya = v ?? ''); _load(); })),
                ]),
                if (_from != null || _to != null || _wilaya.isNotEmpty)
                  Padding(
                    padding: EdgeInsets.only(top: 10),
                    child: GestureDetector(
                      onTap: () { setState(() { _from = null; _to = null; _wilaya = ''; }); _load(); },
                      child: Text('Effacer les filtres', style: TextStyle(fontSize: 12, color: YTheme.red, fontWeight: FontWeight.w500)),
                    ),
                  ),
              ]),
            ),
            SizedBox(height: 14),

            // Progression
            YCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Expanded(child: Text('Progression des inspections', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14))),
                  Text('${_pct.toStringAsFixed(1)}%', style: TextStyle(color: YTheme.red, fontWeight: FontWeight.w800, fontSize: 22)),
                ]),
                SizedBox(height: 4),
                Text('${_stats['total'] ?? 0} véhicule(s) inspecté(s) sur $_totalVehicles au total', style: TextStyle(color: YTheme.textSecondary, fontSize: 12)),
                SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: _totalVehicles > 0 ? (_stats['total'] ?? 0) / _totalVehicles : 0,
                    backgroundColor: YTheme.lightGrey, color: YTheme.red, minHeight: 10,
                  ),
                ),
              ]),
            ),
            SizedBox(height: 14),

            // 4 KPI cards
            Row(children: [
              _KpiCard(label: 'Total inspectés', value: _stats['total'] ?? 0, color: YTheme.textPrimary),
              SizedBox(width: 10),
              _KpiCard(label: 'Conformes', value: _stats['conforme'] ?? 0, color: YTheme.success),
            ]),
            SizedBox(height: 10),
            Row(children: [
              _KpiCard(label: 'Sous réserve', value: _stats['sousReserve'] ?? 0, color: YTheme.warning),
              SizedBox(width: 10),
              _KpiCard(label: 'Non conformes', value: _stats['nonConforme'] ?? 0, color: YTheme.danger),
            ]),
            SizedBox(height: 14),

            // Distribution chart
            YCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Répartition par statut', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                SizedBox(height: 16),
                if ((_stats['total'] ?? 0) == 0)
                  Text('Aucune inspection dans la période sélectionnée.', style: TextStyle(color: YTheme.textSecondary, fontSize: 13))
                else ...[
                  _StatBar('Conformes', _stats['conforme'] ?? 0, _stats['total'] ?? 1, YTheme.success),
                  SizedBox(height: 10),
                  _StatBar('Sous réserve', _stats['sousReserve'] ?? 0, _stats['total'] ?? 1, YTheme.warning),
                  SizedBox(height: 10),
                  _StatBar('Non conformes', _stats['nonConforme'] ?? 0, _stats['total'] ?? 1, YTheme.danger),
                ],
              ]),
            ),
            SizedBox(height: 14),

            // Non inspected warning
            if (_nonInspected > 0)
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: YTheme.warning.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: YTheme.warning.withOpacity(0.3)),
                ),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Container(
                    width: 32, height: 32,
                    decoration: BoxDecoration(color: YTheme.warning.withOpacity(0.15), shape: BoxShape.circle),
                    child: Icon(Icons.info_outline, color: YTheme.warning, size: 18),
                  ),
                  SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('$_nonInspected véhicule(s) non inspecté(s)', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: YTheme.warning)),
                    SizedBox(height: 2),
                    Text("Ces véhicules n'ont aucune inspection enregistrée dans la période sélectionnée.", style: TextStyle(fontSize: 12, color: YTheme.textSecondary)),
                  ])),
                ]),
              ),
            SizedBox(height: 14),

            // Inspected vehicles table
            YCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Détail des véhicules inspectés (${_rows.length})', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                SizedBox(height: 14),
                if (_rows.isEmpty)
                  Text('Aucun véhicule inspecté dans la période sélectionnée.', style: TextStyle(color: YTheme.textSecondary, fontSize: 13))
                else
                  Column(children: [
                    // Table header
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(color: YTheme.lightGrey, borderRadius: BorderRadius.circular(8)),
                      child: Row(children: [
                        Expanded(flex: 3, child: Text('Immatriculation', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: YTheme.textSecondary))),
                        Expanded(flex: 2, child: Text('Marque', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: YTheme.textSecondary))),
                        Expanded(flex: 2, child: Text('Wilaya', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: YTheme.textSecondary))),
                        Expanded(flex: 2, child: Text('Statut', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: YTheme.textSecondary), textAlign: TextAlign.right)),
                      ]),
                    ),
                    SizedBox(height: 4),
                    ..._rows.map((row) {
                      final v = row['vehicle'] as Vehicle;
                      final i = row['inspection'] as Inspection;
                      final c = i.statutColor;
                      return Container(
                        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: YTheme.border))),
                        child: Row(children: [
                          Expanded(flex: 3, child: Text(v.immatriculation, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: YTheme.textPrimary))),
                          Expanded(flex: 2, child: Text(v.marque, style: TextStyle(fontSize: 12, color: YTheme.textSecondary))),
                          Expanded(flex: 2, child: Text(v.wilaya ?? '—', style: TextStyle(fontSize: 12, color: YTheme.textSecondary))),
                          Expanded(flex: 2, child: Align(alignment: Alignment.centerRight, child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(color: c.withOpacity(0.1), borderRadius: BorderRadius.circular(6), border: Border.all(color: c.withOpacity(0.3))),
                            child: Text(i.statut, style: TextStyle(fontSize: 9, color: c, fontWeight: FontWeight.w700)),
                          ))),
                        ]),
                      );
                    }),
                  ]),
              ]),
            ),
            SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _DateField extends StatelessWidget {
  final String label;
  final DateTime? date;
  final VoidCallback onTap;
  const _DateField({required this.label, this.date, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      height: 42,
      padding: EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: YTheme.white,
        border: Border.all(color: date != null ? YTheme.red : YTheme.border),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: TextStyle(fontSize: 9, color: YTheme.textTertiary, fontWeight: FontWeight.w600)),
        Text(
          date != null ? DateFormat('dd/MM/yy').format(date!) : '—',
          style: TextStyle(fontSize: 12, color: date != null ? YTheme.textPrimary : YTheme.textTertiary, fontWeight: FontWeight.w500),
        ),
      ]),
    ),
  );
}

class _WilayaDrop extends StatelessWidget {
  final List<String> wilayas;
  final String value;
  final ValueChanged<String?> onChange;
  const _WilayaDrop({required this.wilayas, required this.value, required this.onChange});

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.symmetric(horizontal: 10),
    height: 42,
    decoration: BoxDecoration(
      color: YTheme.white,
      border: Border.all(color: value.isEmpty ? YTheme.border : YTheme.red),
      borderRadius: BorderRadius.circular(10),
    ),
    child: DropdownButtonHideUnderline(
      child: DropdownButton<String>(
        value: value,
        isExpanded: true,
        isDense: true,
        hint: Text('Wilaya', style: TextStyle(fontSize: 12, color: YTheme.textTertiary)),
        style: TextStyle(fontSize: 12, color: YTheme.textPrimary),
        items: ['', ...wilayas].map((e) => DropdownMenuItem(value: e, child: Text(e.isEmpty ? 'Toutes' : e, style: TextStyle(fontSize: 12)))).toList(),
        onChanged: onChange,
      ),
    ),
  );
}

class _KpiCard extends StatelessWidget {
  final String label;
  final int value;
  final Color color;
  const _KpiCard({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.18)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('$value', style: GoogleFonts.inter(
            fontSize: 26, fontWeight: FontWeight.w800, color: color, height: 1)),
        SizedBox(height: 5),
        Text(label, style: GoogleFonts.inter(
            fontSize: 11, color: color.withOpacity(0.8), fontWeight: FontWeight.w500),
            maxLines: 2, overflow: TextOverflow.ellipsis),
      ]),
    ),
  );
}

class _StatBar extends StatelessWidget {
  final String label;
  final int value, total;
  final Color color;
  const _StatBar(this.label, this.value, this.total, this.color);

  @override
  Widget build(BuildContext context) {
    final pct = total > 0 ? value / total : 0.0;
    return Row(children: [
      SizedBox(width: 100, child: Text(label, style: GoogleFonts.inter(fontSize: 12, color: YTheme.inkSoft), overflow: TextOverflow.ellipsis)),
      SizedBox(width: 8),
      Expanded(child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: LinearProgressIndicator(value: pct, backgroundColor: YTheme.lightGrey, color: color, minHeight: 8),
      )),
      SizedBox(width: 8),
      SizedBox(width: 30, child: Text('${value}',  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color))),
    ]);
  }
}
