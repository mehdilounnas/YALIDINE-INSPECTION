import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/vehicle.dart';
import '../../services/db.dart';
import '../../theme/y_theme.dart';

class AddVehicleDialog extends StatefulWidget {
  final Vehicle? vehicle;
  const AddVehicleDialog({super.key, this.vehicle});
  @override
  State<AddVehicleDialog> createState() => _State();
}

class _State extends State<AddVehicleDialog> {
  final _form = GlobalKey<FormState>();
  late TextEditingController _immat, _marque, _modele, _annee;
  String? _type, _wilaya, _filiale;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    final v = widget.vehicle;
    _immat = TextEditingController(text: v?.immatriculation ?? '');
    _marque = TextEditingController(text: v?.marque ?? '');
    _modele = TextEditingController(text: v?.modele ?? '');
    _annee = TextEditingController(text: v?.annee?.toString() ?? '');
    _type = v?.type.isNotEmpty == true ? v!.type : null;
    _wilaya = v?.wilaya;
    _filiale = v?.filiale;
  }

  @override
  void dispose() { _immat.dispose(); _marque.dispose(); _modele.dispose(); _annee.dispose(); super.dispose(); }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    final v = Vehicle(
      id: widget.vehicle?.id,
      immatriculation: _immat.text.trim(),
      marque: _marque.text.trim(),
      modele: _modele.text.trim(),
      type: _type ?? '',
      annee: int.tryParse(_annee.text),
      wilaya: _wilaya,
      filiale: _filiale,
    );
    widget.vehicle == null ? await DB.instance.insertVehicle(v) : await DB.instance.updateVehicle(v);
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) => Dialog(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    insetPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 32),
    child: SingleChildScrollView(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        // Header
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: YTheme.red,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Row(children: [
            Expanded(child: Text(
              widget.vehicle == null ? 'Ajouter un véhicule' : 'Modifier le véhicule',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16),
            )),
            GestureDetector(onTap: () => Navigator.pop(context, false), child: Icon(Icons.close, color: Colors.white, size: 20)),
          ]),
        ),
        Padding(
          padding: EdgeInsets.all(20),
          child: Form(
            key: _form,
            child: Column(children: [
              _field(_immat, 'Immatriculation *', 'ex: 001907-219-16', validate: true),
              SizedBox(height: 12),
              Row(children: [
                Expanded(child: _field(_marque, 'Marque *', 'Hyundai, Fiat...', validate: true)),
                SizedBox(width: 12),
                Expanded(child: _field(_modele, 'Modèle', 'HD78, Ducato...')),
              ]),
              SizedBox(height: 12),
              Row(children: [
                Expanded(child: _drop('Type de véhicule', vehicleTypes, _type, (v) => setState(() => _type = v))),
                SizedBox(width: 12),
                Expanded(child: _field(_annee, 'Année', '2020', keyboard: TextInputType.number)),
              ]),
              SizedBox(height: 12),
              Row(children: [
                Expanded(child: _drop('Wilaya', wilayas, _wilaya, (v) => setState(() => _wilaya = v))),
                SizedBox(width: 12),
                Expanded(child: _drop('Filiale', filiales, _filiale, (v) => setState(() => _filiale = v))),
              ]),
              SizedBox(height: 24),
              Row(children: [
                Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(context, false), child: Text('Annuler'))),
                SizedBox(width: 12),
                Expanded(child: ElevatedButton(
                  onPressed: _loading ? null : _save,
                  child: _loading
                      ? SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : Text(widget.vehicle == null ? 'Ajouter' : 'Enregistrer'),
                )),
              ]),
            ]),
          ),
        ),
      ]),
    ),
  );

  Widget _field(TextEditingController ctrl, String label, String hint, {bool validate = false, TextInputType? keyboard}) =>
    TextFormField(
      controller: ctrl,
      keyboardType: keyboard,
      decoration: InputDecoration(labelText: label, hintText: hint),
      validator: validate ? (v) => v!.isEmpty ? 'Requis' : null : null,
    );

  Widget _drop(String label, List<String> items, String? value, ValueChanged<String?> onChange) =>
    InputDecorator(
      decoration: InputDecoration(labelText: label),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          isDense: true,
          hint: Text('Choisir', style: TextStyle(fontSize: 13, color: YTheme.textTertiary)),
          style: TextStyle(fontSize: 13, color: YTheme.textPrimary),
          items: items.map((e) => DropdownMenuItem(value: e, child: Text(e, style: TextStyle(fontSize: 13)))).toList(),
          onChanged: onChange,
        ),
      ),
    );
}
