import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/db.dart';
import '../../services/export_service.dart';
import '../../models/vehicle.dart';
import '../../models/inspection.dart';
import '../../theme/y_theme.dart';
import '../../widgets/shared.dart';
import 'vehicle_detail_screen.dart';
import 'add_vehicle_dialog.dart';
import '../transfer/transfer_dialog.dart';
import '../inspection/inspect_screen.dart';

class VehiclesScreen extends StatefulWidget {
  const VehiclesScreen({super.key});
  @override
  State<VehiclesScreen> createState() => _State();
}

class _State extends State<VehiclesScreen> {
  final _db = DB.instance;
  final _searchCtrl = TextEditingController();
  String _wilaya = '', _type = '';
  List<Vehicle> _vehicles = [];
  Map<int, Inspection?> _latest = {};
  List<String> _wilayas = [];
  bool _loading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _loading = true);
    final vehicles = await _db.getVehicles(
      wilaya: _wilaya.isEmpty ? null : _wilaya,
      type: _type.isEmpty ? null : _type,
      search: _searchCtrl.text.isEmpty ? null : _searchCtrl.text,
    );
    final wilayas = await _db.getWilayas();
    final Map<int, Inspection?> latest = {};
    for (final v in vehicles) latest[v.id!] = await _db.getLatestInspection(v.id!);
    setState(() { _vehicles = vehicles; _wilayas = wilayas; _latest = latest; _loading = false; });
  }

  Future<void> _delete(Vehicle v) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Supprimer ce véhicule',
            style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 16)),
        content: Text('${v.immatriculation} sera supprimé définitivement.',
            style: GoogleFonts.inter(fontSize: 14, color: YTheme.inkSoft)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false),
              child: Text('Annuler')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: YTheme.danger),
            onPressed: () => Navigator.pop(context, true),
            child: Text('Supprimer'),
          ),
        ],
      ),
    );
    if (ok == true) { await _db.deleteVehicle(v.id!); _load(); }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: YTheme.surface,
      appBar: AppBar(
        title: Text('Véhicules'),
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: YTheme.divider),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.upload_file_outlined, size: 20),
            tooltip: 'Importer Excel',
            onPressed: () async {
              final count = await ExportService.instance.importVehiclesFromExcel(context);
              if (count > 0) {
                _load();
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text('$count véhicule(s) importé(s)'),
                  backgroundColor: YTheme.success,
                ));
              }
            },
          ),
          IconButton(
            icon: Icon(Icons.download_outlined, size: 20),
            tooltip: 'Exporter Excel',
            onPressed: () => ExportService.instance.exportVehiclesExcel(context, _vehicles, _latest),
          ),
          Padding(
            padding: EdgeInsets.only(right: 8),
            child: TextButton.icon(
              onPressed: _addVehicle,
              icon: Icon(Icons.add, size: 18, color: YTheme.red),
              label: Text('Ajouter', style: GoogleFonts.inter(
                  fontSize: 13, fontWeight: FontWeight.w600, color: YTheme.red)),
            ),
          ),
        ],
      ),
      body: Column(children: [
        // ── Search & Filters ─────────────────────────────
        Container(
          color: YTheme.white,
          padding: EdgeInsets.fromLTRB(16, 12, 16, 14),
          child: Column(children: [
            TextField(
              controller: _searchCtrl,
              style: GoogleFonts.inter(fontSize: 14, color: YTheme.ink),
              decoration: InputDecoration(
                hintText: 'Immatriculation, marque, modèle...',
                prefixIcon: Icon(Icons.search_rounded, size: 18, color: YTheme.inkSoft),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(
                        icon: Icon(Icons.close_rounded, size: 16, color: YTheme.inkSoft),
                        onPressed: () { _searchCtrl.clear(); _load(); })
                    : null,
                filled: true,
                fillColor: YTheme.surface,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: YTheme.divider)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: YTheme.divider)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: YTheme.red, width: 1.5)),
                isDense: true,
                contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              ),
              onChanged: (_) => _load(),
            ),
            SizedBox(height: 10),
            Row(children: [
              Expanded(child: _DropFilter('Wilaya', ['', ..._wilayas], _wilaya,
                  (v) { setState(() => _wilaya = v ?? ''); _load(); })),
              SizedBox(width: 10),
              Expanded(child: _DropFilter('Type', ['', ...vehicleTypes], _type,
                  (v) { setState(() => _type = v ?? ''); _load(); })),
            ]),
            SizedBox(height: 8),
            Row(children: [
              Text('${_vehicles.length} véhicule(s)',
                  style: GoogleFonts.inter(fontSize: 12, color: YTheme.inkSoft,
                      fontWeight: FontWeight.w500)),
              Spacer(),
              if (_wilaya.isNotEmpty || _type.isNotEmpty)
                GestureDetector(
                  onTap: () { setState(() { _wilaya = ''; _type = ''; }); _load(); },
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.close_rounded, size: 12, color: YTheme.red),
                    SizedBox(width: 3),
                    Text('Effacer filtres', style: GoogleFonts.inter(
                        fontSize: 12, color: YTheme.red, fontWeight: FontWeight.w600)),
                  ]),
                ),
            ]),
          ]),
        ),
        Divider(height: 1, color: YTheme.divider),

        // ── List ─────────────────────────────────────────
        Expanded(
          child: _loading
              ? YLoading()
              : _vehicles.isEmpty
                  ? YEmptyState(message: 'Aucun véhicule trouvé',
                      actionLabel: 'Ajouter un véhicule', onAction: _addVehicle)
                  : RefreshIndicator(
                      onRefresh: _load,
                      color: YTheme.red,
                      child: ListView.separated(
                        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        itemCount: _vehicles.length,
                        separatorBuilder: (_, __) => SizedBox(height: 10),
                        itemBuilder: (_, i) {
                          final v = _vehicles[i];
                          return _VehicleCard(
                            vehicle: v,
                            inspection: _latest[v.id],
                            onTap: () => Navigator.push(context, MaterialPageRoute(
                                builder: (_) => VehicleDetailScreen(vehicleId: v.id!)))
                                .then((_) => _load()),
                            onInspect: () => Navigator.push(context, MaterialPageRoute(
                                builder: (_) => InspectScreen(vehicle: v)))
                                .then((_) => _load()),
                            onTransfer: () => showDialog(context: context,
                                builder: (_) => TransferDialog(vehicle: v))
                                .then((_) => _load()),
                            onEdit: () => showDialog(context: context,
                                builder: (_) => AddVehicleDialog(vehicle: v))
                                .then((ok) { if (ok == true) _load(); }),
                            onDelete: () => _delete(v),
                          );
                        },
                      ),
                    ),
        ),
      ]),
    );
  }

  Future<void> _addVehicle() async {
    final ok = await showDialog<bool>(context: context, builder: (_) => AddVehicleDialog());
    if (ok == true) _load();
  }

  @override
  void dispose() { _searchCtrl.dispose(); super.dispose(); }
}

// ── Filter Dropdown ───────────────────────────────────────
class _DropFilter extends StatelessWidget {
  final String hint;
  final List<String> items;
  final String value;
  final ValueChanged<String?> onChange;
  const _DropFilter(this.hint, this.items, this.value, this.onChange);

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.symmetric(horizontal: 12),
    height: 40,
    decoration: BoxDecoration(
      color: value.isEmpty ? YTheme.surface : YTheme.red.withOpacity(0.05),
      border: Border.all(color: value.isEmpty ? YTheme.divider : YTheme.red.withOpacity(0.5)),
      borderRadius: BorderRadius.circular(10),
    ),
    child: DropdownButtonHideUnderline(
      child: DropdownButton<String>(
        value: value,
        isExpanded: true,
        isDense: true,
        icon: Icon(Icons.keyboard_arrow_down_rounded, size: 16,
            color: value.isEmpty ? YTheme.inkSoft : YTheme.red),
        hint: Text(hint, style: GoogleFonts.inter(fontSize: 12, color: YTheme.inkFaint)),
        style: GoogleFonts.inter(fontSize: 12, color: YTheme.ink),
        items: items.map((e) => DropdownMenuItem(value: e,
            child: Text(e.isEmpty ? 'Tout' : e,
                style: GoogleFonts.inter(fontSize: 12, color: YTheme.ink)))).toList(),
        onChanged: onChange,
      ),
    ),
  );
}

// ── Vehicle Card ──────────────────────────────────────────
class _VehicleCard extends StatelessWidget {
  final Vehicle vehicle;
  final Inspection? inspection;
  final VoidCallback onTap, onInspect, onTransfer, onEdit, onDelete;
  const _VehicleCard({required this.vehicle, this.inspection,
      required this.onTap, required this.onInspect, required this.onTransfer,
      required this.onEdit, required this.onDelete});

  @override
  Widget build(BuildContext context) => Material(
    color: YTheme.white,
    borderRadius: BorderRadius.circular(14),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: YTheme.divider),
        ),
        child: Column(children: [
          // Header strip
          Container(
            padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(children: [
              Container(
                width: 40, height: 40,
                decoration: BoxDecoration(
                  color: YTheme.red.withOpacity(0.07),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(_vehicleIcon(vehicle.type), color: YTheme.red, size: 20),
              ),
              SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(vehicle.immatriculation, style: GoogleFonts.jetBrainsMono(
                    fontSize: 13, fontWeight: FontWeight.w700,
                    color: YTheme.ink, letterSpacing: 0.3)),
                SizedBox(height: 1),
                Text('${vehicle.marque}  ${vehicle.modele}',
                    style: GoogleFonts.inter(fontSize: 12, color: YTheme.inkSoft),
                    overflow: TextOverflow.ellipsis),
              ])),
              YStatusBadge(statut: inspection?.statut),
            ]),
          ),
          Divider(height: 1, color: YTheme.divider),
          // Meta row
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Row(children: [
              if (vehicle.wilaya != null) _meta(Icons.location_on_outlined, vehicle.wilaya!),
              if (vehicle.wilaya != null && vehicle.type.isNotEmpty) SizedBox(width: 12),
              if (vehicle.type.isNotEmpty) _meta(Icons.local_shipping_outlined, vehicle.type),
              if (vehicle.filiale != null) ...[
                SizedBox(width: 12),
                _meta(Icons.business_outlined, vehicle.filiale!),
              ],
            ]),
          ),
          // Actions
          Container(
            padding: EdgeInsets.fromLTRB(12, 6, 12, 10),
            child: Row(children: [
              _ActionBtn('Inspecter', Icons.checklist_rounded,
                  YTheme.ink, YTheme.surface, onInspect),
              SizedBox(width: 8),
              _ActionBtn('Transfert', Icons.swap_horiz_rounded,
                  YTheme.red, YTheme.red.withOpacity(0.07), onTransfer),
              Spacer(),
              _IconBtn(Icons.edit_outlined, YTheme.inkSoft, onEdit),
              SizedBox(width: 4),
              _IconBtn(Icons.delete_outline_rounded, YTheme.danger, onDelete),
            ]),
          ),
        ]),
      ),
    ),
  );

  Widget _meta(IconData icon, String label) => Row(mainAxisSize: MainAxisSize.min, children: [
    Icon(icon, size: 11, color: YTheme.inkFaint),
    SizedBox(width: 3),
    Text(label, style: GoogleFonts.inter(fontSize: 11, color: YTheme.inkSoft),
        overflow: TextOverflow.ellipsis),
  ]);

  IconData _vehicleIcon(String type) {
    if (type.contains('Bus')) return Icons.directions_bus_rounded;
    if (type.contains('Moto')) return Icons.two_wheeler_rounded;
    if (type.contains('Camion')) return Icons.local_shipping_rounded;
    if (type.contains('Fourgon')) return Icons.airport_shuttle_rounded;
    return Icons.directions_car_rounded;
  }
}

class _ActionBtn extends StatelessWidget {
  final String label; final IconData icon;
  final Color color, bg; final VoidCallback onTap;
  const _ActionBtn(this.label, this.icon, this.color, this.bg, this.onTap);
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(color: bg,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(0.2))),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 13, color: color),
        SizedBox(width: 5),
        Text(label, style: GoogleFonts.inter(
            fontSize: 12, color: color, fontWeight: FontWeight.w600)),
      ]),
    ),
  );
}

class _IconBtn extends StatelessWidget {
  final IconData icon; final Color color; final VoidCallback onTap;
  const _IconBtn(this.icon, this.color, this.onTap);
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: EdgeInsets.all(7),
      decoration: BoxDecoration(
          color: color.withOpacity(0.07),
          borderRadius: BorderRadius.circular(8)),
      child: Icon(icon, size: 16, color: color),
    ),
  );
}
