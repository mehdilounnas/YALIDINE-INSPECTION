import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/user.dart';
import '../../services/auth.dart';
import '../../theme/y_theme.dart';
import '../auth/auth_screens.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _State();
}

class _State extends State<ProfileScreen> {
  bool _editing = false, _loading = false;
  late TextEditingController _nom, _prenom, _tel, _email;
  String? _role, _wilaya, _photoPath;

  @override
  void initState() { super.initState(); _reset(); }

  void _reset() {
    final u = AuthService.instance.current!;
    _nom   = TextEditingController(text: u.nom);
    _prenom = TextEditingController(text: u.prenom);
    _tel   = TextEditingController(text: u.telephone);
    _email = TextEditingController(text: u.email);
    _role  = u.role;
    _wilaya = u.wilaya;
    _photoPath = u.photoPath;
  }

  @override
  void dispose() {
    _nom.dispose(); _prenom.dispose(); _tel.dispose(); _email.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final p = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 80, maxWidth: 400);
    if (p != null) setState(() => _photoPath = p.path);
  }

  Future<void> _save() async {
    setState(() => _loading = true);
    final u = AuthService.instance.current!;
    await AuthService.instance.updateProfile(u.copyWith(
      nom: _nom.text.trim().toUpperCase(),
      prenom: _prenom.text.trim(),
      telephone: _tel.text.trim(),
      email: _email.text.trim().toLowerCase(),
      role: _role, wilaya: _wilaya, photoPath: _photoPath,
    ));
    setState(() { _loading = false; _editing = false; });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('Profil mis à jour'),
      backgroundColor: YTheme.success,
    ));
  }

  Future<void> _logout() async {
    final ok = await showDialog<bool>(context: context, builder: (_) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text('Déconnexion', style: GoogleFonts.inter(fontWeight: FontWeight.w700)),
      content: Text('Voulez-vous vous déconnecter ?',
          style: GoogleFonts.inter(fontSize: 14, color: YTheme.inkSoft)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text('Annuler')),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: YTheme.danger),
          onPressed: () => Navigator.pop(context, true),
          child: Text('Déconnexion'),
        ),
      ],
    ));
    if (ok == true) {
      await AuthService.instance.logout();
      if (mounted) Navigator.pushAndRemoveUntil(
          context, MaterialPageRoute(builder: (_) => LoginScreen()), (_) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final u = AuthService.instance.current!;
    return Scaffold(
      backgroundColor: YTheme.surface,
      appBar: AppBar(
        title: Text('Mon profil'),
        bottom: PreferredSize(
            preferredSize: Size.fromHeight(1),
            child: Divider(height: 1, color: YTheme.divider)),
        actions: [
          if (!_editing)
            TextButton(
              onPressed: () => setState(() => _editing = true),
              child: Text('Modifier', style: GoogleFonts.inter(
                  color: YTheme.red, fontWeight: FontWeight.w600, fontSize: 14)),
            )
          else ...[
            TextButton(
              onPressed: () { setState(() { _editing = false; _reset(); }); },
              child: Text('Annuler', style: GoogleFonts.inter(
                  color: YTheme.inkSoft, fontWeight: FontWeight.w500, fontSize: 14)),
            ),
            TextButton(
              onPressed: _loading ? null : _save,
              child: _loading
                  ? SizedBox(width: 16, height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2, color: YTheme.red))
                  : Text('Enregistrer', style: GoogleFonts.inter(
                      color: YTheme.red, fontWeight: FontWeight.w700, fontSize: 14)),
            ),
          ],
        ],
      ),
      body: ListView(
        padding: EdgeInsets.all(20),
        children: [
          // ── Profile Header ──────────────────────────
          Container(
            padding: EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: YTheme.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: YTheme.divider),
            ),
            child: Column(children: [
              GestureDetector(
                onTap: _editing ? _pickPhoto : null,
                child: Stack(alignment: Alignment.center, children: [
                  Container(
                    width: 90, height: 90,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: YTheme.red,
                      border: Border.all(color: YTheme.white, width: 3),
                      boxShadow: [BoxShadow(color: YTheme.red.withOpacity(0.2),
                          blurRadius: 12, offset: Offset(0, 4))],
                      image: _photoPath != null && File(_photoPath!).existsSync()
                          ? DecorationImage(image: FileImage(File(_photoPath!)), fit: BoxFit.cover)
                          : null,
                    ),
                    child: (_photoPath == null || !File(_photoPath!).existsSync())
                        ? Text(u.initials, style: GoogleFonts.inter(
                            color: Colors.white, fontSize: 28, fontWeight: FontWeight.w700))
                        : null,
                  ),
                  if (_editing) Positioned(bottom: 0, right: 0,
                    child: Container(
                      width: 28, height: 28,
                      decoration: BoxDecoration(
                          color: YTheme.ink, shape: BoxShape.circle,
                          border: Border.all(color: YTheme.white, width: 2)),
                      child: Icon(Icons.camera_alt_rounded, size: 14, color: Colors.white),
                    )),
                ]),
              ),
              SizedBox(height: 14),
              if (!_editing) ...[
                Text(u.fullName, style: GoogleFonts.inter(
                    fontSize: 20, fontWeight: FontWeight.w700, color: YTheme.ink),
                    textAlign: TextAlign.center),
                SizedBox(height: 4),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: YTheme.red.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: YTheme.red.withOpacity(0.2)),
                  ),
                  child: Text(u.role, style: GoogleFonts.inter(
                      color: YTheme.red, fontSize: 12, fontWeight: FontWeight.w600)),
                ),
                if (u.wilaya != null) ...[
                  SizedBox(height: 6),
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(Icons.location_on_outlined, size: 13, color: YTheme.inkSoft),
                    SizedBox(width: 3),
                    Text(u.wilaya!, style: GoogleFonts.inter(
                        color: YTheme.inkSoft, fontSize: 13)),
                  ]),
                ],
              ],
            ]),
          ),
          SizedBox(height: 16),

          if (_editing) ...[
            // ── Edit Form ─────────────────────────────
            _FormSection('Informations personnelles', [
              Row(children: [
                Expanded(child: _field(_nom, 'Nom',
                    cap: TextCapitalization.characters)),
                SizedBox(width: 12),
                Expanded(child: _field(_prenom, 'Prénom',
                    cap: TextCapitalization.words)),
              ]),
              SizedBox(height: 12),
              _field(_tel, 'Téléphone', icon: Icons.phone_outlined,
                  type: TextInputType.phone),
              SizedBox(height: 12),
              _field(_email, 'Email', icon: Icons.mail_outline_rounded,
                  type: TextInputType.emailAddress),
              SizedBox(height: 12),
              _dropField('Rôle', userRoles, _role,
                  (v) => setState(() => _role = v)),
              SizedBox(height: 12),
              _dropField('Wilaya', ['Alger','Oran','Constantine','Annaba','Blida',
                'Sétif','Batna','Tizi Ouzou','Béjaïa','Autre'],
                  _wilaya, (v) => setState(() => _wilaya = v), hint: 'Sélectionner'),
            ]),
          ] else ...[
            // ── Info Display ──────────────────────────
            _InfoSection('Informations du compte', [
              _infoTile(Icons.phone_outlined, 'Téléphone', u.telephone),
              _infoTile(Icons.mail_outline_rounded, 'Email', u.email),
              _infoTile(Icons.badge_outlined, 'Rôle', u.role),
              if (u.wilaya != null) _infoTile(Icons.location_on_outlined, 'Wilaya', u.wilaya!),
              _infoTile(Icons.calendar_today_outlined, 'Membre depuis',
                  '${u.createdAt.day.toString().padLeft(2,'0')}/${u.createdAt.month.toString().padLeft(2,'0')}/${u.createdAt.year}'),
            ]),
          ],
          SizedBox(height: 24),

          // ── Logout ────────────────────────────────
          SizedBox(
            width: double.infinity, height: 50,
            child: OutlinedButton.icon(
              onPressed: _logout,
              icon: Icon(Icons.logout_rounded, color: YTheme.danger, size: 18),
              label: Text('Se déconnecter', style: GoogleFonts.inter(
                  color: YTheme.danger, fontWeight: FontWeight.w600, fontSize: 14)),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: YTheme.danger.withOpacity(0.3)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          SizedBox(height: 20),

          // ── App info ──────────────────────────────
          Center(child: Column(children: [
            Image.asset('assets/images/yalidine_logo.png', height: 20,
                color: YTheme.inkFaint),
            SizedBox(height: 6),
            Text('Yalidine Inspection v1.0.0', style: GoogleFonts.inter(
                fontSize: 11, color: YTheme.inkFaint)),
          ])),
          SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _FormSection(String title, List<Widget> children) => Container(
    padding: EdgeInsets.all(16),
    decoration: BoxDecoration(color: YTheme.white,
        borderRadius: BorderRadius.circular(16), border: Border.all(color: YTheme.divider)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600,
          color: YTheme.inkSoft, letterSpacing: 0.2)),
      SizedBox(height: 14),
      ...children,
    ]),
  );

  Widget _InfoSection(String title, List<Widget> children) => Container(
    decoration: BoxDecoration(color: YTheme.white,
        borderRadius: BorderRadius.circular(16), border: Border.all(color: YTheme.divider)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: EdgeInsets.fromLTRB(16, 14, 16, 10),
        child: Text(title, style: GoogleFonts.inter(fontSize: 13,
            fontWeight: FontWeight.w600, color: YTheme.inkSoft)),
      ),
      ...children.map((w) => Column(children: [
        Divider(height: 1, color: YTheme.divider),
        w,
      ])),
    ]),
  );

  Widget _infoTile(IconData icon, String label, String value) => Padding(
    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 13),
    child: Row(children: [
      Container(
        width: 34, height: 34,
        decoration: BoxDecoration(color: YTheme.surface,
            borderRadius: BorderRadius.circular(8)),
        child: Icon(icon, size: 16, color: YTheme.inkSoft),
      ),
      SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: GoogleFonts.inter(fontSize: 11,
            color: YTheme.inkSoft, fontWeight: FontWeight.w500)),
        SizedBox(height: 1),
        Text(value, style: GoogleFonts.inter(fontSize: 14,
            color: YTheme.ink, fontWeight: FontWeight.w500),
            overflow: TextOverflow.ellipsis),
      ])),
    ]),
  );

  Widget _field(TextEditingController ctrl, String label,
      {IconData? icon, TextInputType? type,
       TextCapitalization cap = TextCapitalization.none}) =>
    TextFormField(
      controller: ctrl,
      keyboardType: type,
      textCapitalization: cap,
      style: GoogleFonts.inter(fontSize: 14, color: YTheme.ink),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: icon != null ? Icon(icon, size: 18, color: YTheme.inkSoft) : null,
      ),
    );

  Widget _dropField(String label, List<String> items, String? value,
      ValueChanged<String?> onChange, {String? hint}) =>
    InputDecorator(
      decoration: InputDecoration(labelText: label),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value, isExpanded: true, isDense: true,
          hint: hint != null ? Text(hint, style: GoogleFonts.inter(
              fontSize: 13, color: YTheme.inkFaint)) : null,
          style: GoogleFonts.inter(fontSize: 14, color: YTheme.ink),
          items: items.map((e) => DropdownMenuItem(value: e,
              child: Text(e))).toList(),
          onChanged: onChange,
        ),
      ),
    );
}
