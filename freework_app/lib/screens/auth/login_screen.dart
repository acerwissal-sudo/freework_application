import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/auth_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {

  static const Color _bg     = Color(0xFFF0F4FF);
  static const Color _navy   = Color(0xFF1E3A8A);
  static const Color _navyMid= Color(0xFF2D52A8);
  static const Color _orange = Color(0xFFFF6B35);
  static const Color _white  = Color(0xFFFFFFFF);
  static const Color _ink    = Color(0xFF0F172A);
  static const Color _muted  = Color(0xFF64748B);
  static const Color _border = Color(0xFFE2E8F0);
  static const Color _error  = Color(0xFFDC2626);

  final _formKey  = GlobalKey<FormState>();
  final _email    = TextEditingController();
  final _password = TextEditingController();
  bool _obscure   = true;
  bool _isLoading = false;

  late final AnimationController _ctrl;
  late final Animation<double> _logoFade, _logoSlide;
  late final Animation<double> _formFade, _formSlide;
  late final Animation<double> _footerFade, _lineWidth;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 1600));

    _logoFade  = _iv(0.0, 0.40);
    _logoSlide = _ivVal(0.0, 0.40, 20, 0);
    _formFade  = _iv(0.28, 0.68);
    _formSlide = _ivVal(0.28, 0.68, 24, 0);
    _footerFade= _iv(0.58, 1.0);
    _lineWidth = Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(parent: _ctrl,
            curve: const Interval(0.15, 0.42, curve: Curves.easeOut)));

    _ctrl.forward();
  }

  Animation<double> _iv(double b, double e) =>
    Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(parent: _ctrl, curve: Interval(b, e, curve: Curves.easeOut)));

  Animation<double> _ivVal(double b, double e, double from, double to) =>
    Tween<double>(begin: from, end: to).animate(
        CurvedAnimation(parent: _ctrl, curve: Interval(b, e, curve: Curves.easeOut)));

  @override
  void dispose() { _ctrl.dispose(); _email.dispose(); _password.dispose(); super.dispose(); }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    final auth = context.read<AuthProvider>();
    final ok = await auth.login(_email.text.trim(), _password.text);
    if (!mounted) return;
    setState(() => _isLoading = false);
    if (ok) {
      Navigator.pushReplacementNamed(context, '/home');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(auth.error ?? 'Erreur de connexion',
            style: GoogleFonts.inter(color: _white)),
        backgroundColor: _error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: Stack(children: [
        Positioned(top: -100, right: -100,
            child: _Orb(color: _navy.withOpacity(0.07), size: 360)),
        Positioned(bottom: -60, left: -60,
            child: _Orb(color: _orange.withOpacity(0.07), size: 260)),
        Positioned.fill(child: CustomPaint(painter: _DotGridPainter())),

        SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 52),

                  // Logo + wordmark
                  AnimatedBuilder(animation: _ctrl, builder: (_, __) =>
                    Opacity(opacity: _logoFade.value,
                      child: Transform.translate(
                        offset: Offset(0, _logoSlide.value),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Container(
                            width: 54, height: 54,
                            decoration: BoxDecoration(
                              color: _white,
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(color: _border, width: 1.5),
                              boxShadow: [BoxShadow(color: _navy.withOpacity(0.1),
                                  blurRadius: 18, offset: const Offset(0, 6))]),
                            child: Stack(alignment: Alignment.center, children: [
                              Container(width: 26, height: 26,
                                decoration: BoxDecoration(
                                  color: _navy.withOpacity(0.08),
                                  shape: BoxShape.circle)),
                              Icon(Icons.work_outline_rounded, color: _navy, size: 24),
                            ])),
                          const SizedBox(height: 28),
                          Text('FreeworkDZ',
                            style: GoogleFonts.cormorantGaramond(
                              fontSize: 38, fontWeight: FontWeight.w700,
                              color: _ink, letterSpacing: -0.5, height: 1.0)),
                          const SizedBox(height: 10),
                          AnimatedBuilder(animation: _ctrl, builder: (_, __) =>
                            Container(
                              width: 200 * _lineWidth.value, height: 2,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(2),
                                gradient: LinearGradient(
                                    colors: [_orange, _orange.withOpacity(0)])))),
                          const SizedBox(height: 10),
                          Text('Bon retour.',
                            style: GoogleFonts.inter(
                              fontSize: 15, color: _muted,
                              fontWeight: FontWeight.w300, height: 1.6)),
                        ]),
                      ))),

                  const SizedBox(height: 40),

                  // Form
                  AnimatedBuilder(animation: _ctrl, builder: (_, __) =>
                    Opacity(opacity: _formFade.value,
                      child: Transform.translate(
                        offset: Offset(0, _formSlide.value),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          _FieldLabel(label: 'Email'),
                          const SizedBox(height: 8),
                          _InputField(
                            controller: _email,
                            hint: 'votre@email.com',
                            icon: Icons.email_outlined,
                            keyboardType: TextInputType.emailAddress,
                            validator: (v) {
                              if (v == null || v.isEmpty) return 'Email requis';
                              if (!v.contains('@')) return 'Email invalide';
                              return null;
                            },
                          ),
                          const SizedBox(height: 18),
                          _FieldLabel(label: 'Mot de passe'),
                          const SizedBox(height: 8),
                          _InputField(
                            controller: _password,
                            hint: '••••••••',
                            icon: Icons.lock_outline,
                            obscureText: _obscure,
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscure ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                color: _muted, size: 18),
                              onPressed: () => setState(() => _obscure = !_obscure)),
                            validator: (v) {
                              if (v == null || v.isEmpty) return 'Mot de passe requis';
                              if (v.length < 6) return 'Minimum 6 caractères';
                              return null;
                            },
                          ),
                          const SizedBox(height: 10),
                          Align(
                            alignment: Alignment.centerRight,
                            child: GestureDetector(
                              onTap: () {},
                              child: Text('Mot de passe oublié ?',
                                style: GoogleFonts.inter(
                                  fontSize: 13, color: _orange,
                                  fontWeight: FontWeight.w500)))),
                          const SizedBox(height: 28),
                          _PrimaryButton(
                            label: 'Se connecter',
                            isLoading: _isLoading,
                            onPressed: _login,
                            navy: _navy, white: _white),
                          const SizedBox(height: 18),
                          Row(children: [
                            Expanded(child: Container(height: 1, color: _border)),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 14),
                              child: Text('ou', style: GoogleFonts.inter(
                                  fontSize: 12, color: _muted))),
                            Expanded(child: Container(height: 1, color: _border)),
                          ]),
                          const SizedBox(height: 18),
                          Row(children: [
                            Expanded(child: _SocialButton(
                                icon: Icons.g_mobiledata, label: 'Google',
                                navy: _navy, border: _border, ink: _ink, muted: _muted)),
                            const SizedBox(width: 10),
                            Expanded(child: _SocialButton(
                                icon: Icons.facebook, label: 'Facebook',
                                navy: _navy, border: _border, ink: _ink, muted: _muted)),
                            const SizedBox(width: 10),
                            Expanded(child: _SocialButton(
                                icon: Icons.apple, label: 'Apple',
                                navy: _navy, border: _border, ink: _ink, muted: _muted)),
                          ]),
                        ]),
                      ))),

                  const SizedBox(height: 36),

                  // Footer
                  AnimatedBuilder(animation: _ctrl, builder: (_, __) =>
                    Opacity(opacity: _footerFade.value,
                      child: Center(child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text("Pas encore de compte ? ",
                            style: GoogleFonts.inter(fontSize: 14, color: _muted)),
                          GestureDetector(
                            onTap: () => Navigator.pushNamed(context, '/register'),
                            child: Text("S'inscrire",
                              style: GoogleFonts.inter(
                                fontSize: 14, color: _orange,
                                fontWeight: FontWeight.w600))),
                        ],
                      )))),

                  const SizedBox(height: 36),
                ],
              ),
            ),
          ),
        ),
      ]),
    );
  }
}

// ── Widgets ────────────────────────────────────────────────────────────────────

class _FieldLabel extends StatelessWidget {
  final String label;
  static const Color _ink   = Color(0xFF0F172A);
  const _FieldLabel({required this.label});
  @override
  Widget build(BuildContext context) => Text(label,
    style: GoogleFonts.inter(fontSize: 13, color: _ink, fontWeight: FontWeight.w500));
}

class _InputField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final Widget? suffixIcon;
  final String? Function(String?)? validator;

  static const Color _white  = Color(0xFFFFFFFF);
  static const Color _navy   = Color(0xFF1E3A8A);
  static const Color _border = Color(0xFFE2E8F0);
  static const Color _ink    = Color(0xFF0F172A);
  static const Color _muted  = Color(0xFF64748B);

  const _InputField({required this.controller, required this.hint,
      required this.icon, this.obscureText = false, this.keyboardType,
      this.suffixIcon, this.validator});

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: _white,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: _border, width: 1.5),
      boxShadow: [BoxShadow(color: _navy.withOpacity(0.04),
          blurRadius: 8, offset: const Offset(0, 3))]),
    child: TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      style: GoogleFonts.inter(fontSize: 15, color: _ink),
      validator: validator,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.inter(fontSize: 14, color: _muted),
        prefixIcon: Icon(icon, color: _muted, size: 18),
        suffixIcon: suffixIcon,
        border: InputBorder.none,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16)),
    ),
  );
}

class _PrimaryButton extends StatefulWidget {
  final String label;
  final bool isLoading;
  final VoidCallback onPressed;
  final Color navy, white;
  const _PrimaryButton({required this.label, required this.isLoading,
      required this.onPressed, required this.navy, required this.white});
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
      width: double.infinity, height: 54,
      decoration: BoxDecoration(
        color: _p ? widget.navy.withOpacity(0.85) : widget.navy,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(
          color: widget.navy.withOpacity(_p ? 0.4 : 0.22),
          blurRadius: _p ? 18 : 12, offset: const Offset(0, 5))]),
      alignment: Alignment.center,
      child: widget.isLoading
          ? SizedBox(width: 20, height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(widget.white)))
          : Text(widget.label, style: GoogleFonts.inter(
              fontSize: 15, fontWeight: FontWeight.w600,
              color: widget.white, letterSpacing: 0.2)),
    ),
  );
}

class _SocialButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color navy, border, ink, muted;
  const _SocialButton({required this.icon, required this.label,
      required this.navy, required this.border,
      required this.ink, required this.muted});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 12),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: border, width: 1.5),
      boxShadow: [BoxShadow(color: navy.withOpacity(0.04),
          blurRadius: 6, offset: const Offset(0, 2))]),
    child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
      Icon(icon, color: muted, size: 18),
      const SizedBox(width: 6),
      Text(label, style: GoogleFonts.inter(fontSize: 12, color: ink)),
    ]),
  );
}

class _Orb extends StatelessWidget {
  final Color color; final double size;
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
    final p = Paint()..color = const Color(0x151E3A8A);
    const s = 36.0;
    for (double x = 0; x < size.width; x += s)
      for (double y = 0; y < size.height; y += s)
        canvas.drawCircle(Offset(x, y), 1.2, p);
  }
  @override
  bool shouldRepaint(_) => false;
}