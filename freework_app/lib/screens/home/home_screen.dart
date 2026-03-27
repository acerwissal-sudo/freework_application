import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/auth_provider.dart';
import '../freelancers/freelancer_list_screen.dart';
import '../demandes/demande_list_screen.dart';
import '../demandes/create_demande_screen.dart';
import '../propositions/my_propositions_screen.dart';
import '../profile/profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {

  static const Color _bg     = Color(0xFFF0F4FF);
  static const Color _navy   = Color(0xFF1E3A8A);
  static const Color _orange = Color(0xFFFF6B35);
  static const Color _white  = Color(0xFFFFFFFF);
  static const Color _ink    = Color(0xFF0F172A);
  static const Color _muted  = Color(0xFF64748B);
  static const Color _border = Color(0xFFE2E8F0);
  static const Color _error  = Color(0xFFDC2626);

  int _tab = 0;
  bool _bannerVisible = true;

  late final AnimationController _bannerCtrl;
  late final Animation<double> _bannerHeight;
  late final Animation<double> _bannerFade;
  late final AnimationController _entryCtrl;
  late final Animation<double> _entryFade;
  late final Animation<double> _entrySlide;
  late final AnimationController _floatCtrl;
  late final Animation<double> _float;

  // FIX 1: Build tabs as a getter (not const) so they're always fresh instances
  Widget _tabForIndex(bool isFreelancer, int index) {
    if (isFreelancer) {
      switch (index) {
        case 0: return DemandeListScreen(key: const ValueKey('demandes'));
        case 1: return MyPropositionsScreen(key: const ValueKey('propositions'));
        case 2: return ProfileScreen(key: const ValueKey('profile'));
      }
    } else {
      switch (index) {
        case 0: return FreelancerListScreen(key: const ValueKey('freelancers'));
        case 1: return DemandeListScreen(key: const ValueKey('demandes'));
        case 2: return ProfileScreen(key: const ValueKey('profile'));
      }
    }
    return const SizedBox.shrink();
  }

  @override
  void initState() {
    super.initState();

    _bannerCtrl   = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 500));
    _bannerHeight = CurvedAnimation(
        parent: _bannerCtrl, curve: Curves.easeInOut);
    _bannerFade   = CurvedAnimation(
        parent: _bannerCtrl, curve: Curves.easeOut);
    _bannerCtrl.value = 1.0;

    _entryCtrl  = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 900));
    _entryFade  = Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOut));
    _entrySlide = Tween<double>(begin: 16, end: 0).animate(
        CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOut));

    _floatCtrl = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 3200))
      ..repeat(reverse: true);
    _float = Tween<double>(begin: -10, end: 10).animate(
        CurvedAnimation(parent: _floatCtrl, curve: Curves.easeInOut));

    _entryCtrl.forward();
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) _collapseBanner();
    });
  }

  void _collapseBanner() {
    setState(() => _bannerVisible = false);
    _bannerCtrl.reverse();
  }

  @override
  void dispose() {
    _bannerCtrl.dispose();
    _entryCtrl.dispose();
    _floatCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth         = context.watch<AuthProvider>();
    final isFreelancer = auth.isFreelancer;
    final user         = auth.user;
    final firstName    = user?.nom != null
        ? (user!.nom.contains(' ')
            ? user.nom.split(' ').first
            : user.nom)
        : '';
    final initials = user?.nom.isNotEmpty == true
        ? user!.nom[0].toUpperCase() : '?';

    return Scaffold(
      backgroundColor: _bg,
      // FIX 2: do NOT extendBody — it caused the nav to overlap and
      // eat touch events from the content area
      extendBody: false,
      body: Stack(children: [

        // ── Decorative background (IgnorePointer so it never eats taps) ──
        IgnorePointer(child: Stack(children: [
          AnimatedBuilder(animation: _floatCtrl, builder: (_, __) =>
            Positioned(top: -80, right: -80,
              child: Transform.translate(
                offset: Offset(_float.value * 0.4, _float.value),
                child: _Orb(
                    color: _navy.withValues(alpha: 0.06), size: 360)))),
          AnimatedBuilder(animation: _floatCtrl, builder: (_, __) =>
            Positioned(bottom: 100, left: -60,
              child: Transform.translate(
                offset: Offset(
                    -_float.value * 0.3, -_float.value * 0.5),
                child: _Orb(
                    color: _orange.withValues(alpha: 0.05), size: 260)))),
          Positioned.fill(
              child: CustomPaint(painter: _DotGridPainter())),
        ])),

        // ── Main content column ───────────────────────────────────────
        SafeArea(
          bottom: false,
          child: Column(children: [

            // AppBar
            AnimatedBuilder(
              animation: _entryCtrl,
              builder: (_, __) => Opacity(
                opacity: _entryFade.value,
                child: Transform.translate(
                  offset: Offset(0, _entrySlide.value),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 16, 20, 0),
                    child: Row(children: [
                      // Logo
                      Container(
                        width: 36, height: 36,
                        decoration: BoxDecoration(
                          color: _white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                              color: _border, width: 1.5),
                          boxShadow: [BoxShadow(
                            color: _navy.withValues(alpha: 0.08),
                            blurRadius: 10,
                            offset: const Offset(0, 3))]),
                        child: Stack(
                            alignment: Alignment.center, children: [
                          Container(
                            width: 16, height: 16,
                            decoration: BoxDecoration(
                              color: _navy.withValues(alpha: 0.08),
                              shape: BoxShape.circle)),
                          Icon(Icons.work_outline_rounded,
                              color: _navy, size: 17),
                        ])),
                      const SizedBox(width: 10),
                      Text('FreeworkDZ',
                        style: GoogleFonts.cormorantGaramond(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: _ink,
                          letterSpacing: -0.3)),
                      const Spacer(),
                      if (!isFreelancer) ...[
                        GestureDetector(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) =>
                                    const CreateDemandeScreen())),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: _orange,
                              borderRadius:
                                  BorderRadius.circular(10),
                              boxShadow: [BoxShadow(
                                color: _orange.withValues(alpha: 0.28),
                                blurRadius: 10,
                                offset: const Offset(0, 4))]),
                            child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                              Icon(Icons.add_rounded,
                                  color: _white, size: 15),
                              const SizedBox(width: 5),
                              Text('Publier',
                                style: GoogleFonts.inter(
                                  color: _white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600)),
                            ]))),
                        const SizedBox(width: 10),
                      ],
                      _AvatarMenu(
                        initials: initials,
                        navy: _navy, orange: _orange,
                        white: _white, border: _border,
                        ink: _ink, muted: _muted, error: _error,
                        onProfile: () =>
                            setState(() => _tab = 2),
                        onLogout: () =>
                            _showLogoutDialog(context)),
                    ]),
                  )))),

            const SizedBox(height: 16),

            // Welcome banner
            SizeTransition(
              sizeFactor: _bannerHeight,
              axisAlignment: -1,
              child: FadeTransition(
                opacity: _bannerFade,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 16),
                    decoration: BoxDecoration(
                      color: _navy,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [BoxShadow(
                        color: _navy.withValues(alpha: 0.25),
                        blurRadius: 20,
                        offset: const Offset(0, 6))]),
                    child: Row(children: [
                      Expanded(child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Bonjour, $firstName 👋',
                            style: GoogleFonts.inter(
                              fontSize: 15, color: _white,
                              fontWeight: FontWeight.w600)),
                          const SizedBox(height: 4),
                          Text(
                            isFreelancer
                                ? 'Trouvez votre prochain projet'
                                : 'Trouvez le talent parfait',
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              color: _white.withValues(alpha: 0.65),
                              fontWeight: FontWeight.w300)),
                        ])),
                      GestureDetector(
                        onTap: _collapseBanner,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: _white.withValues(alpha: 0.12),
                            shape: BoxShape.circle),
                          child: Icon(Icons.close_rounded,
                              color: _white, size: 14))),
                    ]),
                  ),
                ),
              ),
            ),

            // FIX 3: Tab content — uses _tabForIndex so each screen
            // gets a stable key and is a proper non-const instance
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                transitionBuilder: (child, anim) => FadeTransition(
                  opacity: anim,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.03, 0),
                      end: Offset.zero,
                    ).animate(CurvedAnimation(
                        parent: anim,
                        curve: Curves.easeOutCubic)),
                    child: child)),
                child: KeyedSubtree(
                  key: ValueKey(_tab),
                  child: _tabForIndex(isFreelancer, _tab),
                ),
              ),
            ),

            // FIX 4: Floating nav INSIDE the column, not in Stack,
            // so it never overlaps and always receives taps correctly
            AnimatedBuilder(
              animation: _entryCtrl,
              builder: (_, __) => Opacity(
                opacity: _entryFade.value,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(32, 12, 32, 20),
                  child: _FloatingNav(
                    selectedIndex: _tab,
                    isFreelancer: isFreelancer,
                    onTap: (i) => setState(() => _tab = i),
                    navy: _navy, white: _white,
                    border: _border, muted: _muted,
                  ),
                ),
              ),
            ),

          ]),
        ),
      ]),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierColor: _navy.withValues(alpha: 0.25),
      builder: (_) => Dialog(
        backgroundColor: _white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: _border)),
        elevation: 0,
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: _error.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10)),
                child: Icon(Icons.logout_outlined,
                    color: _error, size: 22)),
              const SizedBox(height: 18),
              Text('Déconnexion',
                style: GoogleFonts.cormorantGaramond(
                  fontSize: 26, fontWeight: FontWeight.w600,
                  color: _ink)),
              const SizedBox(height: 8),
              Text(
                'Êtes-vous sûr de vouloir vous déconnecter ?',
                style: GoogleFonts.inter(
                    fontSize: 14, color: _muted, height: 1.6)),
              const SizedBox(height: 28),
              Row(children: [
                Expanded(child: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      border: Border.all(color: _border),
                      borderRadius: BorderRadius.circular(12)),
                    alignment: Alignment.center,
                    child: Text('Annuler',
                      style: GoogleFonts.inter(
                          color: _muted, fontSize: 14))))),
                const SizedBox(width: 12),
                Expanded(child: GestureDetector(
                  onTap: () async {
                    Navigator.pop(context);
                    await context.read<AuthProvider>().logout();
                    if (mounted) {
                      Navigator.pushReplacementNamed(
                          context, '/login');
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: _error,
                      borderRadius: BorderRadius.circular(12)),
                    alignment: Alignment.center,
                    child: Text('Quitter',
                      style: GoogleFonts.inter(
                        color: _white, fontSize: 14,
                        fontWeight: FontWeight.w600))))),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Floating Nav ──────────────────────────────────────────────────────────────

class _FloatingNav extends StatelessWidget {
  final int selectedIndex;
  final bool isFreelancer;
  final ValueChanged<int> onTap;
  final Color navy, white, border, muted;

  const _FloatingNav({
    required this.selectedIndex,
    required this.isFreelancer,
    required this.onTap,
    required this.navy,
    required this.white,
    required this.border,
    required this.muted,
  });

  @override
  Widget build(BuildContext context) {
    final tabs = isFreelancer
        ? [
            (Icons.grid_view_rounded, Icons.grid_view_outlined, 'Offres'),
            (Icons.send_rounded, Icons.send_outlined, 'Candidatures'),
            (Icons.person_rounded, Icons.person_outline_rounded, 'Profil'),
          ]
        : [
            (Icons.people_rounded, Icons.people_outline_rounded, 'Talents'),
            (Icons.list_alt_rounded, Icons.list_alt_outlined, 'Demandes'),
            (Icons.person_rounded, Icons.person_outline_rounded, 'Profil'),
          ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(36),
        border: Border.all(color: border, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: navy.withValues(alpha: 0.12),
            blurRadius: 28,
            offset: const Offset(0, 8)),
        ],
      ),
      // FIX 5: Material + InkWell so taps are always registered even
      // when the nav slides in via the AnimatedBuilder wrapper
      child: Row(
        children: List.generate(tabs.length, (i) {
          final isSelected = selectedIndex == i;
          return Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onTap(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOut,
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? navy : Colors.transparent,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: isSelected
                      ? [BoxShadow(
                          color: navy.withValues(alpha: 0.28),
                          blurRadius: 10,
                          offset: const Offset(0, 3))]
                      : null,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isSelected ? tabs[i].$1 : tabs[i].$2,
                      color: isSelected ? white : muted,
                      size: 20),
                    const SizedBox(height: 4),
                    Text(tabs[i].$3,
                      style: GoogleFonts.inter(
                        fontSize: 10,
                        color: isSelected ? white : muted,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.w400)),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

// ── Avatar Menu ────────────────────────────────────────────────────────────────

class _AvatarMenu extends StatelessWidget {
  final String initials;
  final Color navy, orange, white, border, ink, muted, error;
  final VoidCallback onProfile, onLogout;

  const _AvatarMenu({
    required this.initials,
    required this.navy, required this.orange,
    required this.white, required this.border,
    required this.ink, required this.muted, required this.error,
    required this.onProfile, required this.onLogout,
  });

  @override
  Widget build(BuildContext context) => PopupMenuButton<String>(
    color: white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(color: border)),
    elevation: 8,
    shadowColor: navy.withValues(alpha: 0.12),
    offset: const Offset(0, 48),
    onSelected: (v) {
      if (v == 'profile') onProfile();
      if (v == 'logout') onLogout();
    },
    itemBuilder: (_) => [
      PopupMenuItem(value: 'profile',
        child: Row(children: [
          Icon(Icons.person_outline_rounded, color: navy, size: 17),
          const SizedBox(width: 12),
          Text('Mon Profil',
            style: GoogleFonts.inter(
              fontSize: 14, color: ink,
              fontWeight: FontWeight.w500)),
        ])),
      const PopupMenuDivider(height: 1),
      PopupMenuItem(value: 'logout',
        child: Row(children: [
          Icon(Icons.logout_outlined, color: error, size: 17),
          const SizedBox(width: 12),
          Text('Déconnexion',
            style: GoogleFonts.inter(
              fontSize: 14, color: error,
              fontWeight: FontWeight.w500)),
        ])),
    ],
    child: Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
            color: navy.withValues(alpha: 0.25), width: 1.5),
        boxShadow: [BoxShadow(
          color: navy.withValues(alpha: 0.1),
          blurRadius: 8, offset: const Offset(0, 2))]),
      child: CircleAvatar(
        radius: 17,
        backgroundColor: navy.withValues(alpha: 0.08),
        child: Text(initials,
          style: GoogleFonts.cormorantGaramond(
            fontSize: 16, fontWeight: FontWeight.w700,
            color: navy)))),
  );
}

// ── Helpers ───────────────────────────────────────────────────────────────────

class _Orb extends StatelessWidget {
  final Color color;
  final double size;
  const _Orb({required this.color, required this.size});
  @override
  Widget build(BuildContext context) => Container(
    width: size, height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: RadialGradient(
          colors: [color, Colors.transparent])));
}

class _DotGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = const Color(0x121E3A8A);
    const s = 36.0;
    for (double x = 0; x < size.width; x += s) {
      for (double y = 0; y < size.height; y += s) {
        canvas.drawCircle(Offset(x, y), 1.2, p);
      }
    }
  }
  @override
  bool shouldRepaint(_) => false;
}