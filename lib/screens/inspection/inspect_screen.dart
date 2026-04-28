import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/vehicle.dart';
import '../../models/inspection.dart';
import '../../services/db.dart';
import '../../services/auth.dart';
import '../../theme/y_theme.dart';

class InspectScreen extends StatefulWidget {
  final Vehicle vehicle;
  const InspectScreen({super.key, required this.vehicle});
  @override
  State<InspectScreen> createState() => _State();
}

class _State extends State<InspectScreen> {
  late Inspection _insp;
  bool _loading = false;
  final _lieuCtrl = TextEditingController();
  final _kmCtrl = TextEditingController();
  final _obsCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _insp = Inspection(
      vehicleId: widget.vehicle.id!,
      statut: 'Conforme',
      inspecteur: AuthService.instance.current?.fullName,
      wilaya: widget.vehicle.wilaya,
    );
  }

  @override
  void dispose() { _lieuCtrl.dispose(); _kmCtrl.dispose(); _obsCtrl.dispose(); super.dispose(); }

  Future<void> _submit() async {
    setState(() => _loading = true);
    _insp.computeStatut();
    final toSave = Inspection(
      vehicleId: widget.vehicle.id!,
      statut: _insp.statut,
      inspecteur: _insp.inspecteur,
      lieuInspection: _lieuCtrl.text.trim().isEmpty ? null : _lieuCtrl.text.trim(),
      kilometrage: int.tryParse(_kmCtrl.text),
      observations: _obsCtrl.text.trim().isEmpty ? null : _obsCtrl.text.trim(),
      wilaya: widget.vehicle.wilaya,
      date: _insp.date,
      aspectExterieur: _insp.aspectExterieur,
      gpsPresent: _insp.gpsPresent,
      gpsFonctionnel: _insp.gpsFonctionnel,
      gpsRemarque: _insp.gpsRemarque,
      maintenance: _insp.maintenance,
      etatConteneur: _insp.etatConteneur,
      freinage: _insp.freinage,
      suspension: _insp.suspension,
      documents: _insp.documents,
    );
    await DB.instance.insertInspection(toSave);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Inspection enregistrée — ${toSave.statut}'),
        backgroundColor: toSave.statutColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ));
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: YTheme.pageBg,
      appBar: AppBar(
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Nouvelle Inspection', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          Text(widget.vehicle.immatriculation, style: TextStyle(fontSize: 11, color: YTheme.textSecondary, fontWeight: FontWeight.w400)),
        ]),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 12, top: 10, bottom: 10),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 0),
              decoration: BoxDecoration(
                color: _insp.statutColor,
                borderRadius: BorderRadius.circular(8),
              ),
              alignment: Alignment.center,
              child: Text(
                _insp.statut.toUpperCase(),
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.3,
                ),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.all(16),
        children: [
          _Section(title: 'Informations Générales', icon: Icons.info_outline,
            child: Column(children: [
              Row(children: [
                Expanded(child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                  decoration: BoxDecoration(color: YTheme.white, border: Border.all(color: YTheme.border), borderRadius: BorderRadius.circular(12)),
                  child: Row(children: [
                    Icon(Icons.calendar_today_outlined, size: 16, color: YTheme.textSecondary),
                    SizedBox(width: 8),
                    Text('${_insp.date.day.toString().padLeft(2,'0')}/${_insp.date.month.toString().padLeft(2,'0')}/${_insp.date.year}', style: TextStyle(fontSize: 14)),
                  ]),
                )),
                SizedBox(width: 12),
                Expanded(child: TextFormField(
                  controller: _lieuCtrl,
                  decoration: InputDecoration(labelText: 'Lieu d\'inspection'),
                )),
              ]),
              SizedBox(height: 12),
              Row(children: [
                Expanded(child: TextFormField(
                  initialValue: _insp.inspecteur ?? '',
                  decoration: InputDecoration(labelText: 'Inspecteur'),
                  onChanged: (v) => _insp.inspecteur == v,
                )),
                SizedBox(width: 12),
                Expanded(child: TextFormField(
                  controller: _kmCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: 'Kilométrage', hintText: 'ex: 144900'),
                )),
              ]),
            ]),
          ),
          SizedBox(height: 12),

          _Section(title: 'Aspect Extérieur', icon: Icons.directions_car_outlined,
            child: Column(children: [
              ..._insp.aspectExterieur.map((item) => _ItemRow(item: item, onChanged: () => setState(() { _insp.computeStatut(); }))),
              _RemarquesField('REMARQUES GÉNÉRALES EXTÉRIEUR'),
            ]),
          ),
          SizedBox(height: 12),

          _Section(title: 'GPS', icon: Icons.gps_fixed_outlined,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: _CheckRow('GPS présent', _insp.gpsPresent, (v) => setState(() => _insp.gpsPresent = v!))),
                SizedBox(width: 8),
                Expanded(child: _CheckRow('GPS fonctionnel', _insp.gpsFonctionnel, (v) => setState(() => _insp.gpsFonctionnel = v!))),
              ]),
              SizedBox(height: 10),
              TextFormField(
                decoration: InputDecoration(hintText: 'Remarque GPS...', isDense: true),
                onChanged: (v) => _insp.gpsRemarque = v,
              ),
            ]),
          ),
          SizedBox(height: 12),

          _Section(title: 'Maintenance Curative', icon: Icons.build_outlined,
            subtitle: 'Cocher si l\'opération a été effectuée',
            child: Column(children: [
              ..._insp.maintenance.map((item) => _MaintenanceRow(item: item, onChanged: () => setState(() {}))),
              _RemarquesField('REMARQUES MAINTENANCE'),
            ]),
          ),
          SizedBox(height: 12),

          _Section(title: 'État du Conteneur', icon: Icons.inventory_2_outlined,
            child: Column(children: [
              ..._insp.etatConteneur.map((item) => _ItemRow(item: item, onChanged: () => setState(() { _insp.computeStatut(); }))),
              _RemarquesField('REMARQUES CONTENEUR'),
            ]),
          ),
          SizedBox(height: 12),

          _Section(title: 'Freinage', icon: Icons.radio_button_checked_outlined,
            child: Column(children: [
              ..._insp.freinage.map((item) => _ItemRow(item: item, onChanged: () => setState(() { _insp.computeStatut(); }))),
              _RemarquesField('REMARQUES FREINAGE'),
            ]),
          ),
          SizedBox(height: 12),

          _Section(title: 'Suspension', icon: Icons.settings_outlined,
            child: Column(children: [
              ..._insp.suspension.map((item) => _ItemRow(item: item, onChanged: () => setState(() { _insp.computeStatut(); }))),
              _RemarquesField('REMARQUES SUSPENSION'),
            ]),
          ),
          SizedBox(height: 12),

          _Section(title: 'Documents & Papiers / Livraison', icon: Icons.description_outlined,
            child: Column(children: [
              ..._insp.documents.map((doc) => _DocumentRow(doc: doc, onChanged: () => setState(() { _insp.computeStatut(); }))),
              _RemarquesField('REMARQUES PAPIERS / LIVRAISON'),
            ]),
          ),
          SizedBox(height: 12),

          Container(
            padding: EdgeInsets.all(14),
            decoration: BoxDecoration(color: YTheme.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: YTheme.border)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('REMARQUES GÉNÉRALES DE L\'INSPECTION', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: YTheme.textTertiary, letterSpacing: 0.5)),
              SizedBox(height: 8),
              TextFormField(controller: _obsCtrl, maxLines: 4,
                decoration: InputDecoration(hintText: 'Observations générales, problèmes constatés, actions à entreprendre...')),
            ]),
          ),
          SizedBox(height: 24),

          Row(children: [
            Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(context), child: Text('Annuler'))),
            SizedBox(width: 12),
            Expanded(flex: 2, child: ElevatedButton.icon(
              onPressed: _loading ? null : _submit,
              icon: _loading
                ? SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : Icon(Icons.check, size: 18),
              label: Text('Enregistrer l\'inspection'),
            )),
          ]),
          SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _Section extends StatefulWidget {
  final String title;
  final IconData icon;
  final String? subtitle;
  final Widget child;
  const _Section({required this.title, required this.icon, this.subtitle, required this.child});
  @override
  State<_Section> createState() => _SectionState();
}
class _SectionState extends State<_Section> {
  bool _expanded = true;
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(color: YTheme.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: YTheme.border)),
    child: Column(children: [
      InkWell(
        onTap: () => setState(() => _expanded = !_expanded),
        borderRadius: BorderRadius.vertical(top: Radius.circular(14), bottom: _expanded ? Radius.zero : Radius.circular(14)),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: YTheme.red,
            borderRadius: BorderRadius.vertical(top: Radius.circular(14), bottom: _expanded ? Radius.zero : Radius.circular(14)),
          ),
          child: Row(children: [
            Icon(widget.icon, color: Colors.white, size: 18),
            SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(widget.title, style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13, letterSpacing: -0.1)),
              if (widget.subtitle != null) Text(widget.subtitle!, style: GoogleFonts.inter(color: Colors.white.withOpacity(0.65), fontSize: 10)),
            ])),
            Icon(_expanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down, color: Colors.white),
          ]),
        ),
      ),
      if (_expanded) Padding(padding: EdgeInsets.all(14), child: widget.child),
    ]),
  );
}

class _ItemRow extends StatelessWidget {
  final InspectionItem item;
  final VoidCallback onChanged;
  const _ItemRow({required this.item, required this.onChanged});
  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: 10),
    child: Row(children: [
      Expanded(flex: 4, child: Text(item.nom,
          style: GoogleFonts.inter(fontSize: 12, color: YTheme.ink, fontWeight: FontWeight.w400),
          overflow: TextOverflow.ellipsis)),
      SizedBox(width: 4),
      Expanded(flex: 5, child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [
        _Btn('BON', item.valeur == 'BON', YTheme.success, () { item.valeur = 'BON'; onChanged(); }),
        SizedBox(width: 3),
        _Btn('MOYEN', item.valeur == 'MOYEN', YTheme.warning, () { item.valeur = 'MOYEN'; onChanged(); }),
        SizedBox(width: 3),
        _Btn('MAUVAIS', item.valeur == 'MAUVAIS', YTheme.danger, () { item.valeur = 'MAUVAIS'; onChanged(); }),
        SizedBox(width: 3),
        _Btn('N/A', item.valeur == 'NA', YTheme.textTertiary, () { item.valeur = 'NA'; onChanged(); }),
      ])),
    ]),
  );
}

class _Btn extends StatelessWidget {
  final String label; final bool selected; final Color color; final VoidCallback onTap;
  const _Btn(this.label, this.selected, this.color, this.onTap);
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: EdgeInsets.symmetric(horizontal: 6, vertical: 5),
      decoration: BoxDecoration(
        color: selected ? color : Colors.transparent,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: selected ? color : YTheme.border),
      ),
      child: Text(label, style: GoogleFonts.inter(fontSize: 9, color: selected ? Colors.white : YTheme.inkFaint, fontWeight: selected ? FontWeight.w700 : FontWeight.w400)),
    ),
  );
}

class _MaintenanceRow extends StatelessWidget {
  final MaintenanceItem item; final VoidCallback onChanged;
  const _MaintenanceRow({required this.item, required this.onChanged});
  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: 10),
    child: Row(children: [
      SizedBox(
        width: 32, height: 32,
        child: Checkbox(
          value: item.effectuee,
          activeColor: YTheme.success,
          visualDensity: VisualDensity.compact,
          onChanged: (v) { item.effectuee = v ?? false; onChanged(); },
        ),
      ),
      SizedBox(width: 4),
      Expanded(child: Text(item.nom,
          style: GoogleFonts.inter(fontSize: 12, color: YTheme.ink),
          overflow: TextOverflow.ellipsis)),
      SizedBox(width: 8),
      SizedBox(width: 52, child: TextFormField(
        initialValue: item.km,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          hintText: 'KM',
          isDense: true,
          contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        ),
        onChanged: (v) => item.km = v,
      )),
      SizedBox(width: 6),
      Container(
        padding: EdgeInsets.symmetric(horizontal: 7, vertical: 5),
        decoration: BoxDecoration(
          color: item.effectuee ? YTheme.success.withOpacity(0.1) : YTheme.danger.withOpacity(0.08),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: item.effectuee ? YTheme.success.withOpacity(0.3) : YTheme.danger.withOpacity(0.25),
          ),
        ),
        child: Text(
          item.effectuee ? 'OK' : 'NON',
          style: GoogleFonts.inter(
            fontSize: 10,
            color: item.effectuee ? YTheme.success : YTheme.danger,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    ]),
  );
}

class _DocumentRow extends StatefulWidget {
  final DocumentItem doc; final VoidCallback onChanged;
  const _DocumentRow({required this.doc, required this.onChanged});
  @override
  State<_DocumentRow> createState() => _DocumentRowState();
}
class _DocumentRowState extends State<_DocumentRow> {
  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      locale: const Locale('fr', 'FR'),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(colorScheme: ColorScheme.light(primary: YTheme.red)),
        child: child!,
      ),
    );
    if (d != null) {
      setState(() {
        widget.doc.date = '${d.day.toString().padLeft(2,'0')}/${d.month.toString().padLeft(2,'0')}/${d.year}';
      });
      widget.onChanged();
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: 12),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(widget.doc.nom, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: YTheme.textPrimary)),
      SizedBox(height: 8),
      Row(children: [
        _DocBtn('VALIDE', widget.doc.valeur == 'VALIDE', YTheme.success,
            () { setState(() => widget.doc.valeur = 'VALIDE'); widget.onChanged(); }),
        SizedBox(width: 8),
        _DocBtn('INVALIDE', widget.doc.valeur == 'INVALIDE', YTheme.danger,
            () { setState(() => widget.doc.valeur = 'INVALIDE'); widget.onChanged(); }),
        SizedBox(width: 10),
        Expanded(child: GestureDetector(
          onTap: _pickDate,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            decoration: BoxDecoration(
              color: YTheme.white,
              border: Border.all(color: widget.doc.date.isNotEmpty ? YTheme.red : YTheme.border),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(children: [
              Icon(Icons.calendar_today_outlined, size: 14,
                  color: widget.doc.date.isNotEmpty ? YTheme.red : YTheme.textTertiary),
              SizedBox(width: 6),
              Expanded(child: Text(
                widget.doc.date.isNotEmpty ? widget.doc.date : 'jj/mm/aaaa',
                style: TextStyle(fontSize: 12,
                    color: widget.doc.date.isNotEmpty ? YTheme.textPrimary : YTheme.textTertiary),
                overflow: TextOverflow.ellipsis,
              )),
            ]),
          ),
        )),
      ]),
    ]),
  );
}

class _DocBtn extends StatelessWidget {
  final String label; final bool selected; final Color color; final VoidCallback onTap;
  const _DocBtn(this.label, this.selected, this.color, this.onTap);
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(color: selected ? color : Colors.transparent, borderRadius: BorderRadius.circular(6), border: Border.all(color: selected ? color : YTheme.border)),
      child: Text(label, style: TextStyle(fontSize: 11, color: selected ? Colors.white : YTheme.textTertiary, fontWeight: FontWeight.w700)),
    ),
  );
}

class _RemarquesField extends StatelessWidget {
  final String label;
  const _RemarquesField(this.label);
  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: 8),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w600, color: YTheme.inkSoft, letterSpacing: 0.8)),
      SizedBox(height: 6),
      TextFormField(maxLines: 2, decoration: InputDecoration(isDense: true, border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)))),
    ]),
  );
}

class _CheckRow extends StatelessWidget {
  final String label; final bool value; final ValueChanged<bool?> onChange;
  const _CheckRow(this.label, this.value, this.onChange);
  @override
  Widget build(BuildContext context) => Row(children: [
    SizedBox(width: 36, child: Checkbox(value: value, activeColor: YTheme.success, onChanged: onChange, visualDensity: VisualDensity.compact)),
    Expanded(child: Text(label, style: GoogleFonts.inter(fontSize: 13, color: YTheme.ink), overflow: TextOverflow.ellipsis)),
  ]);
}
