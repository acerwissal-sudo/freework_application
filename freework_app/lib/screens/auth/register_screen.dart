import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/auth_provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen>
    with SingleTickerProviderStateMixin {

  static const Color _bg     = Color(0xFFF0F4FF);
  static const Color _navy   = Color(0xFF1E3A8A);
  static const Color _orange = Color(0xFFFF6B35);
  static const Color _white  = Color(0xFFFFFFFF);
  static const Color _ink    = Color(0xFF0F172A);
  static const Color _muted  = Color(0xFF64748B);
  static const Color _border = Color(0xFFE2E8F0);
  static const Color _error  = Color(0xFFDC2626);

  final _formKey           = GlobalKey<FormState>();
  final _nom               = TextEditingController();
  final _email             = TextEditingController();
  final _password          = TextEditingController();
  final _confirmPassword   = TextEditingController();
  final _prenom            = TextEditingController();
  final _numTel            = TextEditingController();
  final _adresse           = TextEditingController();
  final _bio               = TextEditingController();
  final _portfolio         = TextEditingController();
  final _specialiteCtrl    = TextEditingController();
  final List<String> _specialites = [];

  String _role   = 'freelancer';
  bool _obscure1 = true;
  bool _obscure2 = true;
  bool _loading  = false;

  late final AnimationController _ctrl;
  late final Animation<double> _fade;
  late final Animation<double> _slide;

  static const List<String> _quickSkills = [
    'Flutter', 'React', 'Node.js', 'Python', 'UI/UX',
    'Figma', 'Laravel', 'WordPress', 'DevOps', 'Data Science',
  ];

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 900));
    _fade  = Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(parent: _ctrl,
            curve: const Interval(0.0, 0.6, curve: Curves.easeOut)));
    _slide = Tween<double>(begin: 20, end: 0).animate(
        CurvedAnimation(parent: _ctrl,
            curve: const Interval(0.0, 0.6, curve: Curves.easeOut)));
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _nom.dispose(); _email.dispose(); _password.dispose();
    _confirmPassword.dispose(); _prenom.dispose(); _numTel.dispose();
    _adresse.dispose(); _bio.dispose(); _portfolio.dispose();
    _specialiteCtrl.dispose();
    super.dispose();
  }

  void _addSpecialite([String? value]) {
    final s = (value ?? _specialiteCtrl.text).trim();
    if (s.isNotEmpty && !_specialites.contains(s)) {
      setState(() { _specialites.add(s); _specialiteCtrl.clear(); });
    }
  }

  void _removeSpecialite(String s) => setState(() => _specialites.remove(s));

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    final auth = context.read<AuthProvider>();
    bool ok;
    if (_role == 'client') {
      ok = await auth.register(
        nom: _nom.text.trim(), email: _email.text.trim(),
        motDePasse: _password.text, role: _role,
        prenom: _prenom.text.trim().isNotEmpty ? _prenom.text.trim() : null,
        numTel: _numTel.text.trim().isNotEmpty ? _numTel.text.trim() : null,
        adresse: _adresse.text.trim().isNotEmpty ? _adresse.text.trim() : null,
        bio: null, portfolio: null,
      );
    } else {
      ok = await auth.register(
        nom: _nom.text.trim(), email: _email.text.trim(),
        motDePasse: _password.text, role: _role,
        prenom: null, numTel: null, adresse: null,
        bio: _bio.text.trim().isNotEmpty ? _bio.text.trim() : null,
        portfolio: _portfolio.text.trim().isNotEmpty
            ? _portfolio.text.trim() : null,
      );
    }
    if (!mounted) return;
    setState(() => _loading = false);
    if (ok) {
      Navigator.pushReplacementNamed(context, '/home');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(auth.error ?? 'Erreur lors de l\'inscription',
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
        Positioned(top: -80, left: -80,
            child: _Orb(color: _navy.withValues(alpha: 0.07), size: 320)),
        Positioned(bottom: -60, right: -60,
            child: _Orb(color: _orange.withValues(alpha: 0.07), size: 240)),
        Positioned.fill(child: CustomPaint(painter: _DotGridPainter())),

        SafeArea(
          child: AnimatedBuilder(
            animation: _ctrl,
            builder: (_, __) => Opacity(
              opacity: _fade.value,
              child: Transform.translate(
                offset: Offset(0, _slide.value),
                child: Column(children: [

                  // Top bar
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 24, 0),
                    child: Row(children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          width: 40, height: 40,
                          decoration: BoxDecoration(
                            color: _white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: _border, width: 1.5),
                            boxShadow: [BoxShadow(
                              color: _navy.withValues(alpha: 0.08),
                              blurRadius: 10,
                              offset: const Offset(0, 3))]),
                          child: const Icon(
                              Icons.arrow_back_ios_new_rounded,
                              size: 15, color: _ink)),
                      ),
                      const SizedBox(width: 14),
                      Text('Créer un compte',
                        style: GoogleFonts.cormorantGaramond(
                          fontSize: 24, fontWeight: FontWeight.w700,
                          color: _ink, letterSpacing: -0.3)),
                    ]),
                  ),

                  const SizedBox(height: 20),

                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [

                            // Role selector
                            _SectionLabel(label: 'Je suis', muted: _muted),
                            const SizedBox(height: 10),
                            _RoleSelector(
                              selected: _role,
                              onChanged: (r) => setState(() => _role = r),
                              navy: _navy, border: _border,
                              ink: _ink, muted: _muted),

                            const SizedBox(height: 28),

                            // General fields
                            _SectionLabel(
                                label: 'Informations générales',
                                muted: _muted),
                            const SizedBox(height: 12),
                            _InputField(
                              label: 'Nom complet', controller: _nom,
                              icon: Icons.person_outline,
                              validator: (v) => (v == null || v.isEmpty)
                                  ? 'Nom requis' : null),
                            const SizedBox(height: 12),
                            _InputField(
                              label: 'Email', controller: _email,
                              icon: Icons.email_outlined,
                              keyboardType: TextInputType.emailAddress,
                              validator: (v) {
                                if (v == null || v.isEmpty) return 'Email requis';
                                if (!v.contains('@')) return 'Email invalide';
                                return null;
                              }),
                            const SizedBox(height: 12),
                            _InputField(
                              label: 'Mot de passe', controller: _password,
                              icon: Icons.lock_outline, obscureText: _obscure1,
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscure1
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  color: _muted, size: 18),
                                onPressed: () =>
                                    setState(() => _obscure1 = !_obscure1)),
                              validator: (v) {
                                if (v == null || v.isEmpty) return 'Requis';
                                if (v.length < 6) return 'Minimum 6 caractères';
                                return null;
                              }),
                            const SizedBox(height: 12),
                            _InputField(
                              label: 'Confirmer mot de passe',
                              controller: _confirmPassword,
                              icon: Icons.lock_outline, obscureText: _obscure2,
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscure2
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  color: _muted, size: 18),
                                onPressed: () =>
                                    setState(() => _obscure2 = !_obscure2)),
                              validator: (v) {
                                if (v == null || v.isEmpty) return 'Requis';
                                if (v != _password.text)
                                  return 'Mots de passe différents';
                                return null;
                              }),

                            const SizedBox(height: 28),

                            // Client fields
                            if (_role == 'client') ...[
                              _SectionLabel(
                                  label: 'Informations client',
                                  muted: _muted),
                              const SizedBox(height: 12),
                              _InputField(label: 'Prénom',
                                  controller: _prenom,
                                  icon: Icons.badge_outlined),
                              const SizedBox(height: 12),
                              _InputField(label: 'Téléphone',
                                  controller: _numTel,
                                  icon: Icons.phone_outlined,
                                  keyboardType: TextInputType.phone),
                              const SizedBox(height: 12),
                              _InputField(label: 'Adresse',
                                  controller: _adresse,
                                  icon: Icons.location_on_outlined),
                            ],

                            // Freelancer fields
                            if (_role == 'freelancer') ...[
                              _SectionLabel(
                                  label: 'Profil freelancer', muted: _muted),
                              const SizedBox(height: 12),
                              _InputField(
                                  label: 'Bio / Description',
                                  controller: _bio,
                                  icon: Icons.notes_outlined, maxLines: 3),
                              const SizedBox(height: 12),
                              _InputField(label: 'Portfolio (URL)',
                                  controller: _portfolio,
                                  icon: Icons.link_outlined),
                              const SizedBox(height: 20),

                              _SkillsSelector(
                                specialites: _specialites,
                                controller: _specialiteCtrl,
                                quickSkills: _quickSkills,
                                onAdd: _addSpecialite,
                                onRemove: _removeSpecialite,
                                navy: _navy, orange: _orange,
                                white: _white, ink: _ink,
                                muted: _muted, border: _border),
                            ],

                            const SizedBox(height: 32),

                            _SubmitButton(
                              label: 'Créer mon compte',
                              isLoading: _loading,
                              onPressed: _register,
                              navy: _navy, white: _white),

                            const SizedBox(height: 20),

                            Center(child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text('Déjà inscrit ? ',
                                  style: GoogleFonts.inter(
                                      fontSize: 14, color: _muted)),
                                GestureDetector(
                                  onTap: () =>
                                      Navigator.pushReplacementNamed(
                                          context, '/login'),
                                  child: Text('Se connecter',
                                    style: GoogleFonts.inter(
                                      fontSize: 14, color: _orange,
                                      fontWeight: FontWeight.w600))),
                              ],
                            )),
                          ],
                        ),
                      ),
                    ),
                  ),
                ]),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}

// ── Skills Selector ────────────────────────────────────────────────────────────

class _SkillsSelector extends StatelessWidget {
  final List<String> specialites;
  final TextEditingController controller;
  final List<String> quickSkills;
  final void Function([String?]) onAdd;
  final void Function(String) onRemove;
  final Color navy, orange, white, ink, muted, border;

  const _SkillsSelector({
    required this.specialites, required this.controller,
    required this.quickSkills, required this.onAdd, required this.onRemove,
    required this.navy, required this.orange, required this.white,
    required this.ink, required this.muted, required this.border,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: border, width: 1.5),
        boxShadow: [BoxShadow(
          color: navy.withValues(alpha: 0.05),
          blurRadius: 12, offset: const Offset(0, 4))]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: navy.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8)),
              child: Icon(Icons.auto_awesome_outlined,
                  color: navy, size: 14)),
            const SizedBox(width: 10),
            Text('Compétences',
              style: GoogleFonts.inter(
                fontSize: 14, color: ink,
                fontWeight: FontWeight.w600)),
            const Spacer(),
            if (specialites.isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: navy.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(20)),
                child: Text('${specialites.length}',
                  style: GoogleFonts.inter(
                    fontSize: 11, color: navy,
                    fontWeight: FontWeight.w700))),
          ]),

          const SizedBox(height: 14),

          // Quick-add pills
          Wrap(
            spacing: 7, runSpacing: 7,
            children: quickSkills.map((s) {
              final added = specialites.contains(s);
              return GestureDetector(
                onTap: () => added ? onRemove(s) : onAdd(s),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: added ? navy : white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: added ? navy : border, width: 1.5)),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    if (added) ...[
                      Icon(Icons.check_rounded, size: 11, color: white),
                      const SizedBox(width: 4),
                    ],
                    Text(s, style: GoogleFonts.inter(
                      fontSize: 12,
                      color: added ? white : muted,
                      fontWeight: added
                          ? FontWeight.w600 : FontWeight.w400)),
                  ]),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 14),

          // Divider
          Container(height: 1, color: border),
          const SizedBox(height: 14),

          // Custom input
          Row(children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFF),
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(color: border, width: 1.5)),
                child: TextField(
                  controller: controller,
                  style: GoogleFonts.inter(fontSize: 14, color: ink),
                  onSubmitted: (_) => onAdd(),
                  decoration: InputDecoration(
                    hintText: 'Autre compétence…',
                    hintStyle: GoogleFonts.inter(
                        fontSize: 13, color: muted),
                    prefixIcon: Icon(Icons.add_outlined,
                        color: muted, size: 16),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 12)),
                )),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () => onAdd(),
              child: Container(
                width: 44, height: 44,
                decoration: BoxDecoration(
                  color: navy,
                  borderRadius: BorderRadius.circular(11),
                  boxShadow: [BoxShadow(
                    color: navy.withValues(alpha: 0.25),
                    blurRadius: 8,
                    offset: const Offset(0, 3))]),
                child: Icon(Icons.add_rounded, color: white, size: 20)),
            ),
          ]),

          // Custom (non-preset) skills
          if (specialites.any((s) => !quickSkills.contains(s))) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 7, runSpacing: 7,
              children: specialites
                  .where((s) => !quickSkills.contains(s))
                  .map((s) => Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: orange.withValues(alpha: 0.09),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: orange.withValues(alpha: 0.28))),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Text(s, style: GoogleFonts.inter(
                        fontSize: 12, color: orange,
                        fontWeight: FontWeight.w500)),
                      const SizedBox(width: 6),
                      GestureDetector(
                        onTap: () => onRemove(s),
                        child: Icon(Icons.close_rounded,
                            size: 13, color: orange)),
                    ])))
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }
}

// ── Supporting widgets ────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String label;
  final Color muted;
  const _SectionLabel({required this.label, required this.muted});
  @override
  Widget build(BuildContext context) => Text(label.toUpperCase(),
    style: GoogleFonts.inter(
      fontSize: 10, color: muted,
      fontWeight: FontWeight.w700, letterSpacing: 1.2));
}

class _RoleSelector extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onChanged;
  final Color navy, border, ink, muted;
  const _RoleSelector({required this.selected, required this.onChanged,
      required this.navy, required this.border,
      required this.ink, required this.muted});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: border, width: 1.5),
      boxShadow: [BoxShadow(color: navy.withValues(alpha: 0.06),
          blurRadius: 10, offset: const Offset(0, 3))]),
    child: Row(children: [
      _RoleOption(label: 'Freelancer', icon: Icons.laptop_mac_outlined,
          isSelected: selected == 'freelancer',
          onTap: () => onChanged('freelancer'),
          navy: navy, muted: muted),
      const SizedBox(width: 4),
      _RoleOption(label: 'Client', icon: Icons.business_outlined,
          isSelected: selected == 'client',
          onTap: () => onChanged('client'),
          navy: navy, muted: muted),
    ]),
  );
}

class _RoleOption extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;
  final Color navy, muted;
  const _RoleOption({required this.label, required this.icon,
      required this.isSelected, required this.onTap,
      required this.navy, required this.muted});

  @override
  Widget build(BuildContext context) => Expanded(
    child: GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(
          color: isSelected ? navy : Colors.transparent,
          borderRadius: BorderRadius.circular(11),
          boxShadow: isSelected ? [BoxShadow(
            color: navy.withValues(alpha: 0.25),
            blurRadius: 10, offset: const Offset(0, 4))] : null),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon,
              color: isSelected ? Colors.white : muted, size: 17),
          const SizedBox(width: 8),
          Text(label, style: GoogleFonts.inter(
            fontSize: 14,
            color: isSelected ? Colors.white : muted,
            fontWeight: isSelected
                ? FontWeight.w600 : FontWeight.w400)),
        ]),
      ),
    ),
  );
}

class _InputField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final IconData icon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final Widget? suffixIcon;
  final String? Function(String?)? validator;
  final int maxLines;

  static const Color _white  = Color(0xFFFFFFFF);
  static const Color _navy   = Color(0xFF1E3A8A);
  static const Color _border = Color(0xFFE2E8F0);
  static const Color _ink    = Color(0xFF0F172A);
  static const Color _muted  = Color(0xFF64748B);

  const _InputField({
    required this.label, required this.controller, required this.icon,
    this.obscureText = false, this.keyboardType, this.suffixIcon,
    this.validator, this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: _white,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: _border, width: 1.5),
      boxShadow: [BoxShadow(color: _navy.withValues(alpha: 0.04),
          blurRadius: 8, offset: const Offset(0, 3))]),
    child: TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: GoogleFonts.inter(fontSize: 15, color: _ink),
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.inter(fontSize: 13, color: _muted),
        prefixIcon: Icon(icon, color: _muted, size: 18),
        suffixIcon: suffixIcon,
        border: InputBorder.none,
        contentPadding: EdgeInsets.symmetric(
            horizontal: 16, vertical: maxLines > 1 ? 14 : 16)),
    ),
  );
}

class _SubmitButton extends StatefulWidget {
  final String label;
  final bool isLoading;
  final VoidCallback onPressed;
  final Color navy, white;
  const _SubmitButton({required this.label, required this.isLoading,
      required this.onPressed, required this.navy, required this.white});
  @override
  State<_SubmitButton> createState() => _SubmitButtonState();
}

class _SubmitButtonState extends State<_SubmitButton> {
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
        color: _p
            ? widget.navy.withValues(alpha: 0.85)
            : widget.navy,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(
          color: widget.navy.withValues(alpha: _p ? 0.4 : 0.22),
          blurRadius: _p ? 18 : 12,
          offset: const Offset(0, 5))]),
      alignment: Alignment.center,
      child: widget.isLoading
          ? SizedBox(width: 20, height: 20,
              child: CircularProgressIndicator(strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(widget.white)))
          : Text(widget.label, style: GoogleFonts.inter(
              fontSize: 15, fontWeight: FontWeight.w600,
              color: widget.white, letterSpacing: 0.2)),
    ),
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