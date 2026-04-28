import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/user.dart';
import '../../services/auth.dart';
import '../../theme/y_theme.dart';
import '../home/home_screen.dart';

// ── LOGIN ─────────────────────────────────────────────────
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _form = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _loading = false, _obscure = true;
  String? _error;
  late AnimationController _anim;
  late Animation<double> _fade;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(vsync: this, duration: Duration(milliseconds: 700));
    _fade = CurvedAnimation(parent: _anim, curve: Curves.easeOut);
    _slide = Tween<Offset>(begin: Offset(0, 0.08), end: Offset.zero)
        .animate(CurvedAnimation(parent: _anim, curve: Curves.easeOut));
    _anim.forward();
  }

  @override
  void dispose() { _anim.dispose(); _emailCtrl.dispose(); _passCtrl.dispose(); super.dispose(); }

  Future<void> _login() async {
    if (!_form.currentState!.validate()) return;
    setState(() { _loading = true; _error = null; });
    final err = await AuthService.instance.login(_emailCtrl.text.trim(), _passCtrl.text);
    if (!mounted) return;
    if (err == null) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => HomeScreen()));
    } else {
      setState(() { _loading = false; _error = err; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: YTheme.white,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fade,
          child: SlideTransition(
            position: _slide,
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 52),

                  // Logo
                  Center(child: Column(children: [
                    Container(
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: YTheme.red.withOpacity(0.06),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: YTheme.red.withOpacity(0.15)),
                      ),
                      child: Image.asset('assets/images/yalidine_logo.png', height: 44),
                    ),
                    SizedBox(height: 12),
                    Text('Inspection', style: GoogleFonts.inter(
                        fontSize: 13, color: YTheme.inkSoft,
                        fontWeight: FontWeight.w500, letterSpacing: 2)),
                  ])),
                  SizedBox(height: 44),

                  Text('Connexion', style: GoogleFonts.inter(
                      fontSize: 28, fontWeight: FontWeight.w800,
                      color: YTheme.ink, letterSpacing: -0.5)),
                  SizedBox(height: 6),
                  Text('Accédez à votre espace de gestion de flotte',
                      style: GoogleFonts.inter(fontSize: 14, color: YTheme.inkSoft)),
                  SizedBox(height: 32),

                  Form(
                    key: _form,
                    child: Column(children: [
                      TextFormField(
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        style: GoogleFonts.inter(fontSize: 14, color: YTheme.ink),
                        decoration: InputDecoration(
                          labelText: 'Adresse email',
                          prefixIcon: Icon(Icons.mail_outline_rounded, size: 18, color: YTheme.inkSoft),
                        ),
                        validator: (v) => v!.isEmpty ? 'Requis' : null,
                      ),
                      SizedBox(height: 14),
                      TextFormField(
                        controller: _passCtrl,
                        obscureText: _obscure,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _login(),
                        style: GoogleFonts.inter(fontSize: 14, color: YTheme.ink),
                        decoration: InputDecoration(
                          labelText: 'Mot de passe',
                          prefixIcon: Icon(Icons.lock_outline_rounded, size: 18, color: YTheme.inkSoft),
                          suffixIcon: IconButton(
                            icon: Icon(_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                size: 18, color: YTheme.inkSoft),
                            onPressed: () => setState(() => _obscure = !_obscure),
                          ),
                        ),
                        validator: (v) => v!.isEmpty ? 'Requis' : null,
                      ),
                      if (_error != null) ...[
                        SizedBox(height: 14),
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: YTheme.danger.withOpacity(0.07),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: YTheme.danger.withOpacity(0.2)),
                          ),
                          child: Row(children: [
                            Icon(Icons.error_outline, size: 16, color: YTheme.danger),
                            SizedBox(width: 8),
                            Expanded(child: Text(_error!, style: GoogleFonts.inter(
                                color: YTheme.danger, fontSize: 13))),
                          ]),
                        ),
                      ],
                      SizedBox(height: 28),
                      SizedBox(
                        width: double.infinity, height: 52,
                        child: ElevatedButton(
                          onPressed: _loading ? null : _login,
                          child: _loading
                              ? SizedBox(width: 20, height: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                              : Text('Se connecter'),
                        ),
                      ),
                    ]),
                  ),
                  SizedBox(height: 32),
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text('Pas encore de compte ? ', style: GoogleFonts.inter(
                        color: YTheme.inkSoft, fontSize: 14)),
                    GestureDetector(
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => RegisterScreen())),
                      child: Text("S'inscrire", style: GoogleFonts.inter(
                          color: YTheme.red, fontWeight: FontWeight.w700, fontSize: 14)),
                    ),
                  ]),
                  SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── REGISTER ─────────────────────────────────────────────
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _nom   = TextEditingController();
  final _prenom = TextEditingController();
  final _tel   = TextEditingController();
  final _email = TextEditingController();
  final _pass  = TextEditingController();
  final _pass2 = TextEditingController();
  String? _role = 'Inspecteur', _wilaya, _photoPath;
  bool _loading = false, _ob1 = true, _ob2 = true;
  String? _error;

  @override
  void dispose() {
    _nom.dispose(); _prenom.dispose(); _tel.dispose();
    _email.dispose(); _pass.dispose(); _pass2.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final p = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 80, maxWidth: 400);
    if (p != null) setState(() => _photoPath = p.path);
  }

  Future<void> _register() async {
    if (!_form.currentState!.validate()) return;
    if (_pass.text != _pass2.text) { setState(() => _error = 'Les mots de passe ne correspondent pas'); return; }
    setState(() { _loading = true; _error = null; });
    final err = await AuthService.instance.register(AppUser(
      nom: _nom.text.trim().toUpperCase(),
      prenom: _prenom.text.trim(),
      telephone: _tel.text.trim(),
      email: _email.text.trim().toLowerCase(),
      role: _role ?? 'Inspecteur',
      wilaya: _wilaya,
      photoPath: _photoPath,
      password: _pass.text,
    ));
    if (!mounted) return;
    if (err == null) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => HomeScreen()));
    } else {
      setState(() { _loading = false; _error = err; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: YTheme.white,
      appBar: AppBar(
        leading: BackButton(),
        title: Image.asset('assets/images/yalidine_logo.png', height: 26),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: YTheme.divider),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 16),
                Text('Créer un compte', style: GoogleFonts.inter(
                    fontSize: 26, fontWeight: FontWeight.w800,
                    color: YTheme.ink, letterSpacing: -0.5)),
                SizedBox(height: 6),
                Text('Renseignez vos informations professionnelles',
                    style: GoogleFonts.inter(fontSize: 14, color: YTheme.inkSoft)),
                SizedBox(height: 28),

                // Photo
                Center(child: GestureDetector(
                  onTap: _pickPhoto,
                  child: Stack(children: [
                    Container(
                      width: 88, height: 88,
                      decoration: BoxDecoration(
                        color: YTheme.divider,
                        shape: BoxShape.circle,
                        image: _photoPath != null
                            ? DecorationImage(image: FileImage(File(_photoPath!)), fit: BoxFit.cover)
                            : null,
                        border: Border.all(color: YTheme.red.withOpacity(0.2), width: 2),
                      ),
                      child: _photoPath == null
                          ? Icon(Icons.person_rounded, size: 40, color: YTheme.inkFaint)
                          : null,
                    ),
                    Positioned(bottom: 0, right: 0, child: Container(
                      width: 28, height: 28,
                      decoration: BoxDecoration(
                          color: YTheme.red, shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2)),
                      child: Icon(Icons.camera_alt_rounded, size: 14, color: Colors.white),
                    )),
                  ]),
                )),
                SizedBox(height: 8),
                Center(child: Text('Photo de profil (optionnel)',
                    style: GoogleFonts.inter(fontSize: 12, color: YTheme.inkSoft))),
                SizedBox(height: 24),

                Row(children: [
                  Expanded(child: _f(_nom, 'Nom *', cap: TextCapitalization.characters, req: true)),
                  SizedBox(width: 12),
                  Expanded(child: _f(_prenom, 'Prénom *', cap: TextCapitalization.words, req: true)),
                ]),
                SizedBox(height: 14),
                _f(_tel, 'Téléphone *', icon: Icons.phone_outlined,
                    type: TextInputType.phone, req: true),
                SizedBox(height: 14),
                _f(_email, 'Email professionnel *', icon: Icons.mail_outline_rounded,
                    type: TextInputType.emailAddress, req: true,
                    extraValidator: (v) => !v!.contains('@') ? 'Email invalide' : null),
                SizedBox(height: 14),
                _drop('Rôle', userRoles, _role, (v) => setState(() => _role = v)),
                SizedBox(height: 14),
                _drop('Wilaya', ['Alger','Oran','Constantine','Annaba','Blida','Sétif','Batna','Tizi Ouzou','Béjaïa','Autre'],
                    _wilaya, (v) => setState(() => _wilaya = v), hint: 'Sélectionner'),
                SizedBox(height: 14),
                _f(_pass, 'Mot de passe *', icon: Icons.lock_outline_rounded,
                    obscure: _ob1, req: true,
                    suffix: IconButton(
                        icon: Icon(_ob1 ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 18),
                        onPressed: () => setState(() => _ob1 = !_ob1)),
                    extraValidator: (v) => v!.length < 6 ? 'Minimum 6 caractères' : null),
                SizedBox(height: 14),
                _f(_pass2, 'Confirmer le mot de passe *', icon: Icons.lock_outline_rounded,
                    obscure: _ob2, req: true,
                    suffix: IconButton(
                        icon: Icon(_ob2 ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 18),
                        onPressed: () => setState(() => _ob2 = !_ob2))),
                if (_error != null) ...[
                  SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                        color: YTheme.danger.withOpacity(0.07),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: YTheme.danger.withOpacity(0.2))),
                    child: Text(_error!, style: GoogleFonts.inter(color: YTheme.danger, fontSize: 13)),
                  ),
                ],
                SizedBox(height: 28),
                SizedBox(
                  width: double.infinity, height: 52,
                  child: ElevatedButton(
                    onPressed: _loading ? null : _register,
                    child: _loading
                        ? SizedBox(width: 20, height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : Text('Créer mon compte'),
                  ),
                ),
                SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _f(TextEditingController ctrl, String label, {
    IconData? icon, TextInputType? type, bool req = false,
    bool obscure = false, Widget? suffix,
    TextCapitalization cap = TextCapitalization.none,
    String? Function(String?)? extraValidator,
  }) => TextFormField(
    controller: ctrl,
    keyboardType: type,
    obscureText: obscure,
    textCapitalization: cap,
    style: GoogleFonts.inter(fontSize: 14, color: YTheme.ink),
    decoration: InputDecoration(
      labelText: label,
      prefixIcon: icon != null ? Icon(icon, size: 18, color: YTheme.inkSoft) : null,
      suffixIcon: suffix,
    ),
    validator: (v) {
      if (req && (v == null || v.isEmpty)) return 'Requis';
      return extraValidator?.call(v);
    },
  );

  Widget _drop(String label, List<String> items, String? value,
      ValueChanged<String?> onChanged, {String? hint}) =>
    InputDecorator(
      decoration: InputDecoration(labelText: label),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value, isExpanded: true, isDense: true,
          hint: hint != null ? Text(hint, style: GoogleFonts.inter(fontSize: 13, color: YTheme.inkFaint)) : null,
          style: GoogleFonts.inter(fontSize: 14, color: YTheme.ink),
          items: items.map((e) => DropdownMenuItem(value: e,
              child: Text(e, style: GoogleFonts.inter(fontSize: 14, color: YTheme.ink)))).toList(),
          onChanged: onChanged,
        ),
      ),
    );
}
