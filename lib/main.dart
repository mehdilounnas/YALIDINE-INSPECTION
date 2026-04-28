import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'services/auth.dart';
import 'screens/auth/auth_screens.dart';
import 'screens/home/home_screen.dart';
import 'theme/y_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('fr_FR', null);
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ));
  runApp(const YalidineApp());
}

class YalidineApp extends StatelessWidget {
  const YalidineApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Yalidine Inspection',
      debugShowCheckedModeBanner: false,
      theme: YTheme.theme,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('fr', 'FR'), Locale('en', 'US')],
      home: const _Splash(),
    );
  }
}

class _Splash extends StatefulWidget {
  const _Splash();
  @override
  State<_Splash> createState() => _SplashState();
}

class _SplashState extends State<_Splash> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: Duration(milliseconds: 1000));
    _fade = CurvedAnimation(parent: _ctrl, curve: Interval(0, 0.6, curve: Curves.easeOut));
    _scale = Tween<double>(begin: 0.88, end: 1.0)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutBack));
    _ctrl.forward();
    _check();
  }

  Future<void> _check() async {
    await Future.delayed(Duration(milliseconds: 1800));
    final loggedIn = await AuthService.instance.checkSession();
    if (!mounted) return;
    Navigator.pushReplacement(context, PageRouteBuilder(
      pageBuilder: (_, __, ___) => loggedIn ? HomeScreen() : LoginScreen(),
      transitionsBuilder: (_, anim, __, child) => FadeTransition(opacity: anim, child: child),
      transitionDuration: Duration(milliseconds: 400),
    ));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [YTheme.redDark, YTheme.red, Color(0xFFFF2233)],
          stops: [0, 0.5, 1],
        ),
      ),
      child: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Spacer(),
            FadeTransition(
              opacity: _fade,
              child: ScaleTransition(
                scale: _scale,
                child: Column(children: [
                  // Logo card
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 28, vertical: 20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.15),
                            blurRadius: 40, offset: Offset(0, 16)),
                      ],
                    ),
                    child: Image.asset('assets/images/yalidine_logo.png', height: 52),
                  ),
                  SizedBox(height: 28),
                  Text('INSPECTION', style: GoogleFonts.inter(
                      color: Colors.white, fontSize: 13,
                      fontWeight: FontWeight.w600, letterSpacing: 4)),
                  SizedBox(height: 6),
                  Text('Parc Roulant', style: GoogleFonts.inter(
                      color: Colors.white.withOpacity(0.6),
                      fontSize: 14, letterSpacing: 0.5)),
                ]),
              ),
            ),
            Spacer(),
            Padding(
              padding: EdgeInsets.only(bottom: 48),
              child: Column(children: [
                SizedBox(
                  width: 28, height: 28,
                  child: CircularProgressIndicator(
                      color: Colors.white.withOpacity(0.5), strokeWidth: 2),
                ),
                SizedBox(height: 12),
                Text('Chargement...', style: GoogleFonts.inter(
                    color: Colors.white.withOpacity(0.5), fontSize: 12)),
              ]),
            ),
          ],
        ),
      ),
    ),
  );

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }
}
