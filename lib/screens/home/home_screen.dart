import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../services/auth.dart';
import '../../services/db.dart';
import '../../theme/y_theme.dart';
import '../../widgets/shared.dart';
import '../vehicles/vehicles_screen.dart';
import '../report/report_screen.dart';
import '../profile/profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _db = DB.instance;
  bool _loading = true;
  int _totalVehicles = 0;
  Map<String, int> _stats = {};
  Map<String, int> _byWilaya = {};
  Map<String, int> _byType = {};

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _loading = true);
    final total = await _db.countVehicles();
    final stats = await _db.getInspectionStats();
    final byWilaya = await _db.getVehicleCountByWilaya();
    final byType = await _db.getVehicleCountByType();
    setState(() {
      _totalVehicles = total;
      _stats = stats;
      _byWilaya = byWilaya;
      _byType = byType;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.instance.current;
    final inspected = _stats['total'] ?? 0;
    final pct = _totalVehicles > 0 ? (inspected / _totalVehicles * 100) : 0.0;
    final today = DateFormat('EEEE d MMMM yyyy', 'fr_FR').format(DateTime.now());

    return Scaffold(
      backgroundColor: YTheme.pageBg,
      body: RefreshIndicator(
        onRefresh: _load,
        color: YTheme.red,
        child: CustomScrollView(
          slivers: [
            // ── Clean Red Header ─────────────────────────
            SliverAppBar(
              expandedHeight: 160,
              pinned: true,
              backgroundColor: YTheme.red,
              automaticallyImplyLeading: false,
              elevation: 0,
              flexibleSpace: FlexibleSpaceBar(
                collapseMode: CollapseMode.pin,
                background: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [YTheme.redDark, YTheme.red],
                    ),
                  ),
                  child: SafeArea(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(20, 12, 20, 16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              // Logo white tinted
                              Row(mainAxisSize: MainAxisSize.min, children: [
                                Container(
                                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Image.asset(
                                    'assets/images/yalidine_logo.png',
                                    height: 22,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ]),
                              GestureDetector(
                                onTap: () => Navigator.push(context,
                                  MaterialPageRoute(builder: (_) => ProfileScreen()))
                                  .then((_) => _load()),
                                child: YAvatar(user: user, size: 36),
                              ),
                            ],
                          ),
                          SizedBox(height: 14),
                          Text('Bonjour, ${user?.prenom ?? 'Inspecteur'}',
                              style: TextStyle(color: Colors.white, fontSize: 20,
                                  fontWeight: FontWeight.w700, letterSpacing: -0.3)),
                          SizedBox(height: 2),
                          Text(today, style: TextStyle(color: Colors.white60, fontSize: 12)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              actions: [
                IconButton(
                  icon: Icon(Icons.refresh, color: Colors.white, size: 20),
                  onPressed: _load,
                ),
              ],
            ),

            SliverToBoxAdapter(
              child: _loading
                  ? SizedBox(height: 300, child: YLoading())
                  : Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ── Progress ──────────────────
                          _ProgressCard(inspected: inspected, total: _totalVehicles, pct: pct),
                          SizedBox(height: 14),

                          // ── Stats 2x2 ─────────────────
                          Row(children: [
                            _StatBox('Total inspectés', '${_stats['total'] ?? 0}',
                                YTheme.textPrimary, Icons.assignment_turned_in_outlined),
                            SizedBox(width: 10),
                            _StatBox('Conformes', '${_stats['conforme'] ?? 0}',
                                YTheme.success, Icons.check_circle_outline),
                          ]),
                          SizedBox(height: 10),
                          Row(children: [
                            _StatBox('Sous réserve', '${_stats['sousReserve'] ?? 0}',
                                YTheme.warning, Icons.warning_amber_outlined),
                            SizedBox(width: 10),
                            _StatBox('Non conformes', '${_stats['nonConforme'] ?? 0}',
                                YTheme.danger, Icons.cancel_outlined),
                          ]),
                          SizedBox(height: 22),

                          // ── Quick Actions ──────────────
                          Text('Actions rapides', style: TextStyle(fontSize: 16,
                              fontWeight: FontWeight.w700, color: YTheme.textPrimary,
                              letterSpacing: -0.3)),
                          SizedBox(height: 10),
                          Row(children: [
                            _QuickAction(Icons.directions_car_outlined, 'Véhicules',
                                YTheme.red, () => Navigator.push(context,
                                    MaterialPageRoute(builder: (_) => VehiclesScreen()))
                                    .then((_) => _load())),
                            SizedBox(width: 10),
                            _QuickAction(Icons.bar_chart_outlined, 'Rapport',
                                Color(0xFF5856D6), () => Navigator.push(context,
                                    MaterialPageRoute(builder: (_) => ReportScreen()))),
                            SizedBox(width: 10),
                            _QuickAction(Icons.person_outline, 'Profil',
                                Color(0xFF32ADE6), () => Navigator.push(context,
                                    MaterialPageRoute(builder: (_) => ProfileScreen()))
                                    .then((_) => _load())),
                          ]),
                          SizedBox(height: 22),

                          // ── Wilaya ────────────────────
                          if (_byWilaya.isNotEmpty) ...[
                            Text('Répartition par wilaya', style: TextStyle(fontSize: 16,
                                fontWeight: FontWeight.w700, color: YTheme.textPrimary,
                                letterSpacing: -0.3)),
                            SizedBox(height: 10),
                            Container(
                              decoration: BoxDecoration(color: YTheme.white,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: YTheme.border)),
                              padding: EdgeInsets.all(16),
                              child: Column(
                                children: _byWilaya.entries.take(6).map((e) {
                                  final pct = _totalVehicles > 0 ? e.value / _totalVehicles : 0.0;
                                  return Padding(
                                    padding: EdgeInsets.only(bottom: 10),
                                    child: Row(children: [
                                      SizedBox(width: 90, child: Text(e.key,
                                          style: TextStyle(fontSize: 12,
                                              fontWeight: FontWeight.w500,
                                              color: YTheme.textSecondary),
                                          overflow: TextOverflow.ellipsis)),
                                      SizedBox(width: 8),
                                      Expanded(child: ClipRRect(
                                        borderRadius: BorderRadius.circular(4),
                                        child: LinearProgressIndicator(value: pct,
                                            backgroundColor: YTheme.lightGrey,
                                            color: YTheme.red.withOpacity(0.7),
                                            minHeight: 6),
                                      )),
                                      SizedBox(width: 8),
                                      SizedBox(width: 28, child: Text('${e.value}',
                                          style: TextStyle(fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: YTheme.textSecondary),
                                          textAlign: TextAlign.right)),
                                    ]),
                                  );
                                }).toList(),
                              ),
                            ),
                            SizedBox(height: 22),
                          ],

                          // ── Inspector card ────────────
                          Container(
                            decoration: BoxDecoration(color: YTheme.white,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: YTheme.border)),
                            padding: EdgeInsets.all(16),
                            child: Row(children: [
                              YAvatar(user: user, size: 48),
                              SizedBox(width: 14),
                              Expanded(child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(user?.fullName ?? '',
                                      style: TextStyle(fontWeight: FontWeight.w600,
                                          fontSize: 15, color: YTheme.textPrimary),
                                      overflow: TextOverflow.ellipsis),
                                  SizedBox(height: 2),
                                  Text(user?.role ?? '',
                                      style: TextStyle(color: YTheme.textSecondary,
                                          fontSize: 12)),
                                  if (user?.wilaya != null)
                                    Text(user!.wilaya!, style: TextStyle(
                                        color: YTheme.textTertiary, fontSize: 11)),
                                ],
                              )),
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                    color: YTheme.red.withOpacity(0.08),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: YTheme.red.withOpacity(0.2))),
                                child: Text('Inspecteur', style: TextStyle(
                                    color: YTheme.red, fontSize: 11,
                                    fontWeight: FontWeight.w600)),
                              ),
                            ]),
                          ),
                          SizedBox(height: 32),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  final int inspected, total;
  final double pct;
  const _ProgressCard({required this.inspected, required this.total, required this.pct});

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(color: YTheme.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: YTheme.border)),
    padding: EdgeInsets.all(16),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Expanded(child: Text('Progression des inspections',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14,
                color: YTheme.textPrimary))),
        Text('${pct.toStringAsFixed(1)}%', style: TextStyle(
            color: YTheme.red, fontWeight: FontWeight.w800, fontSize: 24)),
      ]),
      SizedBox(height: 4),
      Text('$inspected véhicule(s) inspecté(s) sur $total parc total',
          style: TextStyle(color: YTheme.textSecondary, fontSize: 12)),
      SizedBox(height: 12),
      ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: LinearProgressIndicator(
          value: total > 0 ? inspected / total : 0,
          backgroundColor: YTheme.lightGrey,
          color: YTheme.red,
          minHeight: 8,
        ),
      ),
    ]),
  );
}

class _StatBox extends StatelessWidget {
  final String label, value;
  final Color color;
  final IconData icon;
  const _StatBox(this.label, this.value, this.color, this.icon);

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.07),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.18)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: color, size: 20),
        SizedBox(height: 8),
        Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800,
            color: color, height: 1)),
        SizedBox(height: 4),
        Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500,
            color: color.withOpacity(0.8)),
            maxLines: 1, overflow: TextOverflow.ellipsis),
      ]),
    ),
  );
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _QuickAction(this.icon, this.label, this.color, this.onTap);

  @override
  Widget build(BuildContext context) => Expanded(
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.07),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.15)),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, color: color, size: 24),
          SizedBox(height: 6),
          Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
              color: color)),
        ]),
      ),
    ),
  );
}
