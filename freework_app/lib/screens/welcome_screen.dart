import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with TickerProviderStateMixin {

  // ── Design System ─────────────────────────────────────────────────────────
  static const Color _navy    = Color(0xFF1E3A8A);
  static const Color _orange  = Color(0xFFFF6B35);
  static const Color _white   = Color(0xFFFFFFFF);
  static const Color _ink     = Color(0xFF0F172A);
  static const Color _muted   = Color(0xFF64748B);
  static const Color _border  = Color(0xFFE2E8F0);
  static const Color _violetDark = Color(0xFF3730A3);

  late final AnimationController _entryCtrl;
  late final AnimationController _lineCtrl;
  late final AnimationController _shimmerCtrl;
  late final AnimationController _floatCtrl;

  late final Animation<double> _logoFade, _logoSlide;
  late final Animation<double> _titleFade, _titleSlide;
  late final Animation<double> _cardsFade, _btnFade;
  late final Animation<double> _lineWidth, _shimmer, _float;

  @override
  void initState() {
    super.initState();

    _entryCtrl   = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200));
    _lineCtrl    = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
    _shimmerCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400))..repeat();
    _floatCtrl   = AnimationController(vsync: this, duration: const Duration(milliseconds: 3200))..repeat(reverse: true);

    _logoFade  = _interval(0.00, 0.30);
    _logoSlide = _intervalVal(0.00, 0.30, 28, 0);
    _titleFade = _interval(0.18, 0.48);
    _titleSlide= _intervalVal(0.18, 0.48, 20, 0);
    _cardsFade = _interval(0.45, 0.72);
    _btnFade   = _interval(0.62, 0.90);
    _lineWidth = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _lineCtrl, curve: Curves.easeOut));
    _shimmer   = Tween<double>(begin: -2, end: 2).animate(CurvedAnimation(parent: _shimmerCtrl, curve: Curves.easeInOut));
    _float     = Tween<double>(begin: -10, end: 10).animate(CurvedAnimation(parent: _floatCtrl, curve: Curves.easeInOut));

    _entryCtrl.forward();
    Future.delayed(const Duration(milliseconds: 500), () { if (mounted) _lineCtrl.forward(); });
  }

  Animation<double> _interval(double begin, double end) =>
      Tween<double>(begin: 0, end: 1).animate(
          CurvedAnimation(parent: _entryCtrl, curve: Interval(begin, end, curve: Curves.easeOut)));

  Animation<double> _intervalVal(double begin, double end, double from, double to) =>
      Tween<double>(begin: from, end: to).animate(
          CurvedAnimation(parent: _entryCtrl, curve: Interval(begin, end, curve: Curves.easeOut)));

  @override
  void dispose() {
    _entryCtrl.dispose(); _lineCtrl.dispose();
    _shimmerCtrl.dispose(); _floatCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // More Vibrant Background Gradient
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF0F172A),
                  Color(0xFF3730A3),
                  Color(0xFF6366F1),
                  Color(0xFF818CF8),
                ],
              ),
            ),
          ),
          
          // Dynamic abstract spheres
          Positioned(
            top: -60,
            right: -40,
            child: _buildSphere(240, Colors.white.withValues(alpha: 0.12)),
          ),
          Positioned(
            top: 150,
            left: -50,
            child: _buildSphere(180, Colors.white.withValues(alpha: 0.08)),
          ),
          Positioned(
            bottom: 200,
            right: 20,
            child: _buildSphere(100, Colors.white.withValues(alpha: 0.15)),
          ),
          Positioned(
            bottom: -30,
            left: 40,
            child: _buildSphere(150, Colors.white.withValues(alpha: 0.1)),
          ),

          // Animated orbs
          AnimatedBuilder(animation: _floatCtrl, builder: (_, __) =>
            Positioned(top: -80, right: -80,
              child: Transform.translate(
                offset: Offset(_float.value * 0.4, _float.value),
                child: _Orb(color: Colors.white.withValues(alpha: 0.07), size: 340)))),
          AnimatedBuilder(animation: _floatCtrl, builder: (_, __) =>
            Positioned(bottom: -60, left: -60,
              child: Transform.translate(
                offset: Offset(-_float.value * 0.3, -_float.value * 0.6),
                child: _Orb(color: _orange.withValues(alpha: 0.08), size: 260)))),
          Positioned.fill(child: CustomPaint(painter: _DotGridPainter())),

          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 52),

                  // Logo
                  _anim(_logoFade, _logoSlide, _LogoMark(navy: _white, border: Colors.white.withValues(alpha: 0.3))),

                  const SizedBox(height: 36),

                  // Welcome Text
                  _anim(_titleFade, _titleSlide,
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome\nBack!',
                          style: GoogleFonts.cormorantGaramond(
                            fontSize: 52,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            height: 1.1,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Find your next professional opportunity or top-tier talent in Algeria\'s premier marketplace.',
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            color: Colors.white.withValues(alpha: 0.8),
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 48),

                  // Feature cards
                  AnimatedBuilder(animation: _entryCtrl, builder: (_, __) =>
                    Opacity(opacity: _cardsFade.value,
                      child: Transform.translate(
                        offset: Offset(0, (1 - _cardsFade.value) * 16),
                        child: _FeatureCards(
                          navy: _violetDark,
                          orange: _orange,
                          border: Colors.white.withValues(alpha: 0.2),
                          ink: Colors.white,
                          muted: Colors.white.withValues(alpha: 0.7),
                        )))),

                  const SizedBox(height: 48),

                  // Buttons
                  AnimatedBuilder(animation: _entryCtrl, builder: (_, __) =>
                    Opacity(opacity: _btnFade.value,
                      child: Transform.translate(
                        offset: Offset(0, (1 - _btnFade.value) * 12),
                        child: Column(children: [
                          _PrimaryButton(
                            label: 'Sign in',
                            navy: Colors.white,
                            white: _violetDark,
                            onPressed: () => Navigator.pushReplacementNamed(context, '/login')),
                          const SizedBox(height: 12),
                          _SecondaryButton(
                            label: 'Sign up',
                            navy: _violetDark,
                            border: Colors.white,
                            ink: Colors.white,
                            onPressed: () => Navigator.pushReplacementNamed(context, '/register')),
                          const SizedBox(height: 22),
                          // Changed from "Continue as guest" to "Discover the App"
                          GestureDetector(
                            onTap: () {
                              Navigator.pushReplacementNamed(context, '/discover');
                            },
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text('Discover the App',
                                  style: GoogleFonts.inter(
                                    fontSize: 13, 
                                    color: Colors.white.withValues(alpha: 0.8),
                                    fontWeight: FontWeight.w500,
                                  )),
                                const SizedBox(width: 6),
                                Icon(Icons.explore, size: 14, color: Colors.white.withValues(alpha: 0.8)),
                              ],
                            ),
                          ),
                        ]),
                      ))),

                  const SizedBox(height: 40),

                  // Stats
                  AnimatedBuilder(animation: _entryCtrl, builder: (_, __) =>
                    Opacity(opacity: _btnFade.value,
                      child: _StatsRow(
                        navy: Colors.white,
                        border: Colors.white.withValues(alpha: 0.2),
                        muted: Colors.white.withValues(alpha: 0.7),
                        ink: Colors.white,
                      ))),

                  const SizedBox(height: 36),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _anim(Animation<double> fade, Animation<double> slide, Widget child) =>
    AnimatedBuilder(animation: _entryCtrl, builder: (_, __) =>
      Opacity(opacity: fade.value,
        child: Transform.translate(offset: Offset(0, slide.value), child: child)));

  Widget _buildSphere(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color, color.withValues(alpha: 0)],
          center: const Alignment(-0.3, -0.3),
        ),
      ),
    );
  }
}

// ── Shared Widgets (Same as before) ─────────────────────────────────────────────

class _LogoMark extends StatelessWidget {
  final Color navy, border;
  const _LogoMark({required this.navy, required this.border});

  @override
  Widget build(BuildContext context) => Container(
    width: 58, height: 58,
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.15),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: border, width: 1.5),
      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1),
          blurRadius: 20, offset: const Offset(0, 6))]),
    child: Stack(alignment: Alignment.center, children: [
      Container(width: 28, height: 28,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.2), shape: BoxShape.circle)),
      Icon(Icons.work_outline_rounded, color: navy, size: 26),
    ]),
  );
}

class _FeatureCards extends StatelessWidget {
  final Color navy, orange, border, ink, muted;
  const _FeatureCards({required this.navy, required this.orange,
      required this.border, required this.ink, required this.muted});

  @override
  Widget build(BuildContext context) {
    final items = [
      (Icons.search_rounded, 'Projects', 'Find opportunities', navy),
      (Icons.groups_rounded, 'Talents', 'Hire the best', orange),
      (Icons.shield_outlined, 'Secure', 'Protected payments', navy),
    ];
    return Row(children: [
      for (int i = 0; i < items.length; i++) ...[
        if (i > 0) const SizedBox(width: 10),
        Expanded(child: Container(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: border, width: 1.5),
            boxShadow: [BoxShadow(color: items[i].$4.withValues(alpha: 0.07),
                blurRadius: 16, offset: const Offset(0, 6))]),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: items[i].$4.withValues(alpha: 0.09),
                borderRadius: BorderRadius.circular(10)),
              child: Icon(items[i].$1, color: items[i].$4, size: 20)),
            const SizedBox(height: 12),
            Text(items[i].$2,
              style: GoogleFonts.inter(color: ink, fontSize: 13, fontWeight: FontWeight.w600)),
            const SizedBox(height: 3),
            Text(items[i].$3,
              style: GoogleFonts.inter(color: muted, fontSize: 10, height: 1.4)),
          ]),
        )),
      ],
    ]);
  }
}

class _StatsRow extends StatelessWidget {
  final Color navy, border, muted, ink;
  const _StatsRow({required this.navy, required this.border,
      required this.muted, required this.ink});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 24),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: border, width: 1.5),
      boxShadow: [BoxShadow(color: navy.withValues(alpha: 0.06),
          blurRadius: 16, offset: const Offset(0, 6))]),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
      _Stat(value: '500+', label: 'Freelancers', navy: navy, muted: muted),
      Container(width: 1, height: 32, color: border),
      _Stat(value: '200+', label: 'Projects', navy: navy, muted: muted),
      Container(width: 1, height: 32, color: border),
      _Stat(value: '50+', label: 'Clients', navy: navy, muted: muted),
    ]),
  );
}

class _Stat extends StatelessWidget {
  final String value, label;
  final Color navy, muted;
  const _Stat({required this.value, required this.label,
      required this.navy, required this.muted});

  @override
  Widget build(BuildContext context) => Column(children: [
    Text(value, style: GoogleFonts.cormorantGaramond(
      fontSize: 22, fontWeight: FontWeight.w700, color: navy)),
    const SizedBox(height: 2),
    Text(label, style: GoogleFonts.inter(fontSize: 11, color: muted)),
  ]);
}

class _PrimaryButton extends StatefulWidget {
  final String label;
  final VoidCallback onPressed;
  final Color navy, white;
  const _PrimaryButton({required this.label, required this.onPressed,
      required this.navy, required this.white});

  @override
  State<_PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<_PrimaryButton> {
  bool _p = false;
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTapDown: (_) => setState(() => _p = true),
    onTapUp: (_) { setState(() => _p = false); widget.onPressed(); },
    onTapCancel: () => setState(() => _p = false),
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 100),
      width: double.infinity, height: 56,
      decoration: BoxDecoration(
        color: _p ? widget.navy.withValues(alpha: 0.85) : widget.navy,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(
          color: Colors.black.withValues(alpha: _p ? 0.4 : 0.22),
          blurRadius: _p ? 18 : 12, offset: const Offset(0, 5))]),
      alignment: Alignment.center,
      child: Text(widget.label, style: GoogleFonts.inter(
        fontSize: 15, fontWeight: FontWeight.w600,
        color: widget.white, letterSpacing: 0.2)),
    ),
  );
}

class _SecondaryButton extends StatefulWidget {
  final String label;
  final VoidCallback onPressed;
  final Color navy, border, ink;
  const _SecondaryButton({required this.label, required this.onPressed,
      required this.navy, required this.border, required this.ink});

  @override
  State<_SecondaryButton> createState() => _SecondaryButtonState();
}

class _SecondaryButtonState extends State<_SecondaryButton> {
  bool _p = false;
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTapDown: (_) => setState(() => _p = true),
    onTapUp: (_) { setState(() => _p = false); widget.onPressed(); },
    onTapCancel: () => setState(() => _p = false),
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 100),
      width: double.infinity, height: 56,
      decoration: BoxDecoration(
        color: _p ? widget.navy.withValues(alpha: 0.1) : Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _p ? widget.border.withValues(alpha: 0.8) : widget.border,
          width: 1.5)),
      alignment: Alignment.center,
      child: Text(widget.label, style: GoogleFonts.inter(
        fontSize: 15, fontWeight: FontWeight.w500,
        color: widget.ink, letterSpacing: 0.2)),
    ),
  );
}

class _Orb extends StatelessWidget {
  final Color color;
  final double size;
  const _Orb({required this.color, required this.size});
  @override
  Widget build(BuildContext context) => Container(
    width: size, height: size,
    decoration: BoxDecoration(shape: BoxShape.circle,
      gradient: RadialGradient(colors: [color, Colors.transparent])));
}

class _DotGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = Colors.white.withValues(alpha: 0.05);
    const s = 36.0;
    for (double x = 0; x < size.width; x += s)
      for (double y = 0; y < size.height; y += s)
        canvas.drawCircle(Offset(x, y), 1.2, p);
  }
  @override
  bool shouldRepaint(_) => false;
}