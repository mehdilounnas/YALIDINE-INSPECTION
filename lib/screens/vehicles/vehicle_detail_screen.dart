import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../models/vehicle.dart';
import '../../models/inspection.dart';
import '../../models/transfer.dart';
import '../../services/db.dart';
import '../../theme/y_theme.dart';
import '../../widgets/shared.dart';
import '../inspection/inspect_screen.dart';
import '../transfer/transfer_dialog.dart';

class VehicleDetailScreen extends StatefulWidget {
  final int vehicleId;
  const VehicleDetailScreen({super.key, required this.vehicleId});
  @override
  State<VehicleDetailScreen> createState() => _State();
}

class _State extends State<VehicleDetailScreen> with SingleTickerProviderStateMixin {
  Vehicle? _v;
  List<Inspection> _inspections = [];
  List<Transfer> _transfers = [];
  late TabController _tab;
  bool _loading = true;

  @override
  void initState() { super.initState(); _tab = TabController(length: 2, vsync: this); _load(); }

  Future<void> _load() async {
    setState(() => _loading = true);
    final v = await DB.instance.getVehicle(widget.vehicleId);
    final insp = await DB.instance.getInspections(vehicleId: widget.vehicleId);
    final trans = await DB.instance.getTransfers(vehicleId: widget.vehicleId);
    setState(() { _v = v; _inspections = insp; _transfers = trans; _loading = false; });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: YTheme.pageBg,
    appBar: AppBar(
      title: _v == null ? Text('Détail Véhicule') : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(_v!.immatriculation, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, letterSpacing: 0.3)),
        Text('${_v!.marque} ${_v!.modele}', style: TextStyle(fontSize: 11, color: YTheme.textSecondary, fontWeight: FontWeight.w400)),
      ]),
      actions: [
        if (_v != null) TextButton.icon(
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => InspectScreen(vehicle: _v!))).then((_) => _load()),
          icon: Icon(Icons.add, color: YTheme.red, size: 16),
          label: Text('Inspecter', style: TextStyle(color: YTheme.red, fontSize: 13, fontWeight: FontWeight.w600)),
        ),
      ],
      bottom: TabBar(
        controller: _tab,
        labelColor: YTheme.red,
        unselectedLabelColor: YTheme.textSecondary,
        indicatorColor: YTheme.red,
        indicatorWeight: 2,
        labelStyle: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
        tabs: [
          Tab(text: 'Inspections (${_inspections.length})'),
          Tab(text: 'Transferts (${_transfers.length})'),
        ],
      ),
    ),
    body: _loading
        ? YLoading()
        : Column(children: [
            // Vehicle info strip
            if (_v != null) _InfoStrip(vehicle: _v!),
            Expanded(
              child: TabBarView(controller: _tab, children: [
                _inspections.isEmpty
                    ? YEmptyState(message: 'Aucune inspection pour ce véhicule', actionLabel: 'Créer la première inspection',
                        onAction: () => Navigator.push(context, MaterialPageRoute(builder: (_) => InspectScreen(vehicle: _v!))).then((_) => _load()))
                    : ListView.builder(padding: EdgeInsets.all(16), itemCount: _inspections.length,
                        itemBuilder: (_, i) => _InspectionCard(inspection: _inspections[i])),
                _transfers.isEmpty
                    ? YEmptyState(message: 'Aucun transfert enregistré', actionLabel: 'Effectuer un transfert',
                        onAction: () => showDialog(context: context, builder: (_) => TransferDialog(vehicle: _v!)).then((_) => _load()))
                    : ListView.builder(padding: EdgeInsets.all(16), itemCount: _transfers.length,
                        itemBuilder: (_, i) => _TransferCard(transfer: _transfers[i])),
              ]),
            ),
          ]),
    floatingActionButton: _v != null
        ? FloatingActionButton.extended(
            onPressed: () => showDialog(context: context, builder: (_) => TransferDialog(vehicle: _v!)).then((_) => _load()),
            backgroundColor: YTheme.red,
            icon: Icon(Icons.swap_horiz, color: Colors.white),
            label: Text('Transfert', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
          )
        : null,
  );

  @override
  void dispose() { _tab.dispose(); super.dispose(); }
}

class _InfoStrip extends StatelessWidget {
  final Vehicle vehicle;
  const _InfoStrip({required this.vehicle});

  @override
  Widget build(BuildContext context) => Container(
    color: YTheme.white,
    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    child: Row(
      children: [
        _col('Immatriculation', vehicle.immatriculation),
        _col('Marque', vehicle.marque),
        _col('Modèle', vehicle.modele),
        _col('Type', vehicle.type),
      ],
    ),
  );

  Widget _col(String label, String val) => Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(label, style: TextStyle(fontSize: 10, color: YTheme.textTertiary, fontWeight: FontWeight.w500)),
    SizedBox(height: 2),
    Text(val.isNotEmpty ? val : '—', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: YTheme.textPrimary), overflow: TextOverflow.ellipsis),
  ]));
}

class _InspectionCard extends StatelessWidget {
  final Inspection inspection;
  const _InspectionCard({required this.inspection});

  @override
  Widget build(BuildContext context) {
    final color = inspection.statutColor;
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(color: YTheme.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: YTheme.border)),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(20), border: Border.all(color: color.withOpacity(0.3))),
              child: Text(inspection.statut, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12)),
            ),
            Spacer(),
            Text(DateFormat('dd MMM yyyy  HH:mm').format(inspection.date), style: TextStyle(fontSize: 11, color: YTheme.textSecondary)),
          ]),
          if (inspection.inspecteur != null) ...[
            SizedBox(height: 8),
            Row(children: [
              Icon(Icons.person_outline, size: 14, color: YTheme.textTertiary),
              SizedBox(width: 4),
              Text(inspection.inspecteur!, style: TextStyle(fontSize: 12, color: YTheme.textSecondary)),
            ]),
          ],
          if (inspection.freinage.any((i) => i.valeur == 'MAUVAIS') ||
              inspection.suspension.any((i) => i.valeur == 'MAUVAIS') ||
              inspection.aspectExterieur.any((i) => i.valeur == 'MAUVAIS')) ...[
            SizedBox(height: 10),
            Wrap(spacing: 6, runSpacing: 4, children: [
              ...[...inspection.aspectExterieur, ...inspection.freinage, ...inspection.suspension, ...inspection.etatConteneur]
                  .where((i) => i.valeur == 'MAUVAIS')
                  .map((i) => Container(
                    padding: EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(color: YTheme.danger.withOpacity(0.06), borderRadius: BorderRadius.circular(8), border: Border.all(color: YTheme.danger.withOpacity(0.15))),
                    child: Text(i.nom, style: TextStyle(fontSize: 11, color: YTheme.danger)),
                  )),
            ]),
          ],
          if (inspection.observations != null && inspection.observations!.isNotEmpty) ...[
            SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(color: YTheme.lightGrey, borderRadius: BorderRadius.circular(8)),
              child: Text(inspection.observations!, style: TextStyle(fontSize: 12, color: YTheme.textSecondary)),
            ),
          ],
        ]),
      ),
    );
  }
}

class _TransferCard extends StatelessWidget {
  final Transfer transfer;
  const _TransferCard({required this.transfer});

  @override
  Widget build(BuildContext context) => Container(
    margin: EdgeInsets.only(bottom: 12),
    decoration: BoxDecoration(color: YTheme.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: YTheme.border)),
    child: Padding(
      padding: EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(Icons.swap_horiz, color: YTheme.red, size: 18),
          SizedBox(width: 6),
          Text('Transfert', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
          Spacer(),
          Text(DateFormat('dd MMM yyyy').format(transfer.date), style: TextStyle(fontSize: 11, color: YTheme.textSecondary)),
        ]),
        SizedBox(height: 12),
        Row(children: [
          Expanded(child: _loc('Origine', transfer.fromAgence, transfer.fromWilaya)),
          SizedBox(width: 8),
          Icon(Icons.arrow_forward, color: YTheme.red, size: 18),
          SizedBox(width: 8),
          Expanded(child: _loc('Destination', transfer.toAgence, transfer.toWilaya, filiale: transfer.toFiliale)),
        ]),
        if (transfer.motif != null && transfer.motif!.isNotEmpty) ...[
          SizedBox(height: 10),
          Text('Motif : ${transfer.motif}', style: TextStyle(fontSize: 12, color: YTheme.textSecondary)),
        ],
      ]),
    ),
  );

  Widget _loc(String label, String name, String wilaya, {String? filiale}) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(label, style: TextStyle(fontSize: 10, color: YTheme.textTertiary, fontWeight: FontWeight.w500)),
    SizedBox(height: 2),
    Text(name, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis),
    Text(filiale != null ? '$wilaya — $filiale' : wilaya, style: TextStyle(fontSize: 11, color: YTheme.textSecondary), overflow: TextOverflow.ellipsis),
  ]);
}
