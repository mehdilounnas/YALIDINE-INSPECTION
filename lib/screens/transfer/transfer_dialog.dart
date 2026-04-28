import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/vehicle.dart';
import '../../models/transfer.dart';
import '../../services/db.dart';
import '../../theme/y_theme.dart';

class TransferDialog extends StatefulWidget {
  final Vehicle vehicle;
  const TransferDialog({super.key, required this.vehicle});
  @override
  State<TransferDialog> createState() => _State();
}

class _State extends State<TransferDialog> {
  final _searchCtrl = TextEditingController();
  final _motifCtrl = TextEditingController();
  String _wilaya = '', _filiale = '';
  Agence? _selected;
  bool _loading = false;

  List<Agence> get _filtered {
    final q = _searchCtrl.text.toLowerCase();
    return agences.where((a) {
      if (_wilaya.isNotEmpty && a.wilaya != _wilaya) return false;
      if (_filiale.isNotEmpty && a.filiale != _filiale) return false;
      if (q.isNotEmpty && !a.nom.toLowerCase().contains(q) && !a.commune.toLowerCase().contains(q) && !a.adresse.toLowerCase().contains(q)) return false;
      return true;
    }).toList();
  }

  Future<void> _confirm() async {
    if (_selected == null) { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Sélectionnez une agence'))); return; }
    setState(() => _loading = true);
    await DB.instance.insertTransfer(Transfer(
      vehicleId: widget.vehicle.id!,
      fromAgence: widget.vehicle.agence ?? 'Inconnue',
      fromWilaya: widget.vehicle.wilaya ?? 'Inconnue',
      toAgence: _selected!.nom,
      toWilaya: _selected!.wilaya,
      toFiliale: _selected!.filiale,
      motif: _motifCtrl.text.trim().isEmpty ? null : _motifCtrl.text.trim(),
    ));
    await DB.instance.updateVehicle(widget.vehicle.copyWith(
      wilaya: _selected!.wilaya,
      commune: _selected!.commune,
      agence: _selected!.nom,
      filiale: _selected!.filiale,
    ));
    if (mounted) {
      Navigator.pop(context, true);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Transfert confirmé'),
        backgroundColor: YTheme.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ));
    }
  }

  Set<String> get _wilayaList => agences.map((a) => a.wilaya).toSet();
  Set<String> get _filialeList => agences.map((a) => a.filiale).toSet();

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      insetPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 24),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        // Header
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: YTheme.red,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text("Changement d'emplacement", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
              SizedBox(height: 2),
              Text('${widget.vehicle.immatriculation} — ${widget.vehicle.marque}', style: TextStyle(color: Colors.white60, fontSize: 11)),
            ])),
            GestureDetector(onTap: () => Navigator.pop(context), child: Icon(Icons.close, color: Colors.white, size: 20)),
          ]),
        ),
        // Filters
        Padding(
          padding: EdgeInsets.fromLTRB(14, 14, 14, 0),
          child: Column(children: [
            TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: 'Rechercher par nom, commune, adresse...',
                prefixIcon: Icon(Icons.search, size: 18),
                isDense: true,
              ),
              onChanged: (_) => setState(() {}),
            ),
            SizedBox(height: 10),
            Row(children: [
              Expanded(child: _drop('Wilaya', ['', ..._wilayaList.toList()..sort()], _wilaya, (v) => setState(() { _wilaya = v ?? ''; _selected = null; }))),
              SizedBox(width: 8),
              Expanded(child: _drop('Filiale', ['', ..._filialeList.toList()..sort()], _filiale, (v) => setState(() { _filiale = v ?? ''; _selected = null; }))),
              if (_wilaya.isNotEmpty || _filiale.isNotEmpty)
                GestureDetector(
                  onTap: () => setState(() { _wilaya = ''; _filiale = ''; }),
                  child: Padding(padding: EdgeInsets.only(left: 8), child: Text('Effacer', style: TextStyle(fontSize: 11, color: YTheme.red, fontWeight: FontWeight.w500))),
                ),
            ]),
            SizedBox(height: 6),
            Align(alignment: Alignment.centerLeft, child: Text('${filtered.length} site(s) trouvé(s)', style: TextStyle(fontSize: 11, color: YTheme.textSecondary))),
          ]),
        ),
        // Agency list
        SizedBox(
          height: 240,
          child: ListView.builder(
            padding: EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            itemCount: filtered.length,
            itemBuilder: (_, i) {
              final a = filtered[i];
              final sel = _selected == a;
              return GestureDetector(
                onTap: () => setState(() => _selected = sel ? null : a),
                child: Container(
                  margin: EdgeInsets.only(bottom: 6),
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: sel ? YTheme.red.withOpacity(0.06) : YTheme.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: sel ? YTheme.red : YTheme.border, width: sel ? 1.5 : 1),
                  ),
                  child: Row(children: [
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(a.nom, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: sel ? YTheme.red : YTheme.textPrimary)),
                      SizedBox(height: 2),
                      Row(children: [
                        Icon(Icons.location_on_outlined, size: 11, color: YTheme.textTertiary),
                        SizedBox(width: 3),
                        Text('${a.wilaya} — ${a.commune}', style: TextStyle(fontSize: 11, color: YTheme.textSecondary)),
                      ]),
                      if (a.adresse.isNotEmpty)
                        Text(a.adresse, style: TextStyle(fontSize: 10, color: YTheme.textTertiary)),
                    ])),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: YTheme.warning.withOpacity(0.1), borderRadius: BorderRadius.circular(6), border: Border.all(color: YTheme.warning.withOpacity(0.3))),
                      child: Text(a.filiale, style: TextStyle(fontSize: 10, color: YTheme.warning, fontWeight: FontWeight.w600)),
                    ),
                  ]),
                ),
              );
            },
          ),
        ),
        // Motif
        Padding(
          padding: EdgeInsets.fromLTRB(14, 0, 14, 0),
          child: TextField(
            controller: _motifCtrl,
            decoration: InputDecoration(hintText: 'Motif du transfert (optionnel)', isDense: true),
          ),
        ),
        // Actions
        Padding(
          padding: EdgeInsets.all(14),
          child: Row(children: [
            Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(context), child: Text('Annuler'))),
            SizedBox(width: 10),
            Expanded(child: ElevatedButton(
              onPressed: (_loading || _selected == null) ? null : _confirm,
              child: _loading
                  ? SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : Text('Confirmer'),
            )),
          ]),
        ),
      ]),
    );
  }

  Widget _drop(String hint, List<String> items, String value, ValueChanged<String?> onChange) =>
    Container(
      padding: EdgeInsets.symmetric(horizontal: 10),
      height: 40,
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
          hint: Text(hint, style: TextStyle(fontSize: 12, color: YTheme.textTertiary)),
          style: TextStyle(fontSize: 12, color: YTheme.textPrimary),
          items: items.map((e) => DropdownMenuItem(value: e, child: Text(e.isEmpty ? 'Tous' : e, style: TextStyle(fontSize: 12)))).toList(),
          onChanged: onChange,
        ),
      ),
    );

  @override
  void dispose() { _searchCtrl.dispose(); _motifCtrl.dispose(); super.dispose(); }
}
