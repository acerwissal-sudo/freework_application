import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> 
    with SingleTickerProviderStateMixin {
  
  final _formKey = GlobalKey<FormState>();
  
  // Common fields (for both roles)
  final _nom = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();
  
  // Client specific fields
  final _prenom = TextEditingController();
  final _numTel = TextEditingController();
  final _adresse = TextEditingController();
  
  // Freelancer specific fields
  final _bio = TextEditingController();
  final _portfolio = TextEditingController();
  final _specialites = <String>[]; // For multiple specialties
  final _specialiteController = TextEditingController();
  
  String _role = 'freelancer';
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;
  
  // Animation controller
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animationController, curve: Curves.easeOut));
    
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _nom.dispose();
    _email.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    _prenom.dispose();
    _numTel.dispose();
    _adresse.dispose();
    _bio.dispose();
    _portfolio.dispose();
    _specialiteController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);
    
    final auth = context.read<AuthProvider>();
    
    bool ok;
    
    // Call register with the correct named parameters based on role
    if (_role == 'client') {
      ok = await auth.register(
        nom: _nom.text.trim(),
        email: _email.text.trim(),
        motDePasse: _password.text,
        role: _role,
        prenom: _prenom.text.trim().isNotEmpty ? _prenom.text.trim() : null,
        numTel: _numTel.text.trim().isNotEmpty ? _numTel.text.trim() : null,
        adresse: _adresse.text.trim().isNotEmpty ? _adresse.text.trim() : null,
        bio: null,
        portfolio: null,
      );
    } else {
      ok = await auth.register(
        nom: _nom.text.trim(),
        email: _email.text.trim(),
        motDePasse: _password.text,
        role: _role,
        prenom: null,
        numTel: null,
        adresse: null,
        bio: _bio.text.trim().isNotEmpty ? _bio.text.trim() : null,
        portfolio: _portfolio.text.trim().isNotEmpty ? _portfolio.text.trim() : null,
      );
    }
    
    if (!mounted) return;
    
    setState(() => _isLoading = false);
    
    if (ok) {
      Navigator.pushReplacementNamed(context, '/home');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error_outline, color: Colors.white),
              const SizedBox(width: 8),
              Expanded(child: Text(auth.error ?? 'Erreur lors de l\'inscription')),
            ],
          ),
          backgroundColor: Colors.red.shade400,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  void _addSpecialite() {
    if (_specialiteController.text.isNotEmpty) {
      setState(() {
        _specialites.add(_specialiteController.text);
        _specialiteController.clear();
      });
    }
  }

  void _removeSpecialite(String specialite) {
    setState(() {
      _specialites.remove(specialite);
    });
  }

  @override
  Widget build(BuildContext context) {
    // Color scheme
    const Color primaryBlue = Color(0xFF1E88E5);
    const Color secondaryBlue = Color(0xFF0D47A1);
    const Color softBlue = Color(0xFFE3F2FD);
    
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [primaryBlue, secondaryBlue],
          ),
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Column(
              children: [
                // Header with back button and title
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Créer un compte',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Main content
                Expanded(
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(30),
                        topRight: Radius.circular(30),
                      ),
                    ),
                    child: SlideTransition(
                      position: _slideAnimation,
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(24),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 20),
                              
                              // Role selector
                              const Text(
                                'JE SUIS',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.grey,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: _buildRoleCard(
                                      label: 'Freelancer',
                                      icon: Icons.laptop_mac_outlined,
                                      selected: _role == 'freelancer',
                                      onTap: () => setState(() => _role = 'freelancer'),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _buildRoleCard(
                                      label: 'Client',
                                      icon: Icons.business_outlined,
                                      selected: _role == 'client',
                                      onTap: () => setState(() => _role = 'client'),
                                    ),
                                  ),
                                ],
                              ),
                              
                              const SizedBox(height: 24),
                              
                              // Common fields section
                              const Text(
                                'INFORMATIONS GÉNÉRALES',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.grey,
                                ),
                              ),
                              const SizedBox(height: 12),
                              
                              // Nom field
                              Container(
                                decoration: BoxDecoration(
                                  color: softBlue,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: TextFormField(
                                  controller: _nom,
                                  decoration: const InputDecoration(
                                    labelText: 'Nom complet *',
                                    prefixIcon: Icon(Icons.person_outline, color: primaryBlue),
                                    border: InputBorder.none,
                                    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                  ),
                                  validator: (v) => v!.isEmpty ? 'Nom requis' : null,
                                ),
                              ),
                              const SizedBox(height: 12),
                              
                              // Email field
                              Container(
                                decoration: BoxDecoration(
                                  color: softBlue,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: TextFormField(
                                  controller: _email,
                                  keyboardType: TextInputType.emailAddress,
                                  decoration: const InputDecoration(
                                    labelText: 'Email *',
                                    prefixIcon: Icon(Icons.email_outlined, color: primaryBlue),
                                    border: InputBorder.none,
                                    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                  ),
                                  validator: (v) {
                                    if (v!.isEmpty) return 'Email requis';
                                    if (!v.contains('@') || !v.contains('.')) return 'Email invalide';
                                    return null;
                                  },
                                ),
                              ),
                              const SizedBox(height: 12),
                              
                              // Password field
                              Container(
                                decoration: BoxDecoration(
                                  color: softBlue,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: TextFormField(
                                  controller: _password,
                                  obscureText: _obscurePassword,
                                  decoration: InputDecoration(
                                    labelText: 'Mot de passe *',
                                    prefixIcon: const Icon(Icons.lock_outline, color: primaryBlue),
                                    suffixIcon: IconButton(
                                      icon: Icon(
                                        _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                                        color: primaryBlue,
                                      ),
                                      onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                                    ),
                                    border: InputBorder.none,
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                  ),
                                  validator: (v) {
                                    if (v!.isEmpty) return 'Mot de passe requis';
                                    if (v.length < 6) return 'Minimum 6 caractères';
                                    return null;
                                  },
                                ),
                              ),
                              const SizedBox(height: 12),
                              
                              // Confirm password field
                              Container(
                                decoration: BoxDecoration(
                                  color: softBlue,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: TextFormField(
                                  controller: _confirmPassword,
                                  obscureText: _obscureConfirmPassword,
                                  decoration: InputDecoration(
                                    labelText: 'Confirmer mot de passe *',
                                    prefixIcon: const Icon(Icons.lock_outline, color: primaryBlue),
                                    suffixIcon: IconButton(
                                      icon: Icon(
                                        _obscureConfirmPassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                                        color: primaryBlue,
                                      ),
                                      onPressed: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
                                    ),
                                    border: InputBorder.none,
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                  ),
                                  validator: (v) {
                                    if (v!.isEmpty) return 'Confirmation requise';
                                    if (v != _password.text) return 'Les mots de passe ne correspondent pas';
                                    return null;
                                  },
                                ),
                              ),
                              
                              const SizedBox(height: 24),
                              
                              // CLIENT FIELDS
                              if (_role == 'client') ...[
                                const Text(
                                  'INFORMATIONS CLIENT',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                
                                // Prénom
                                Container(
                                  decoration: BoxDecoration(
                                    color: softBlue,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: TextFormField(
                                    controller: _prenom,
                                    decoration: const InputDecoration(
                                      labelText: 'Prénom',
                                      prefixIcon: Icon(Icons.badge_outlined, color: primaryBlue),
                                      border: InputBorder.none,
                                      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                
                                // Téléphone
                                Container(
                                  decoration: BoxDecoration(
                                    color: softBlue,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: TextFormField(
                                    controller: _numTel,
                                    keyboardType: TextInputType.phone,
                                    decoration: const InputDecoration(
                                      labelText: 'Téléphone',
                                      prefixIcon: Icon(Icons.phone_outlined, color: primaryBlue),
                                      border: InputBorder.none,
                                      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                
                                // Adresse
                                Container(
                                  decoration: BoxDecoration(
                                    color: softBlue,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: TextFormField(
                                    controller: _adresse,
                                    decoration: const InputDecoration(
                                      labelText: 'Adresse',
                                      prefixIcon: Icon(Icons.location_on_outlined, color: primaryBlue),
                                      border: InputBorder.none,
                                      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                    ),
                                  ),
                                ),
                              ],
                              
                              // FREELANCER FIELDS
                              if (_role == 'freelancer') ...[
                                const Text(
                                  'PROFIL FREELANCER',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                
                                // Bio
                                Container(
                                  decoration: BoxDecoration(
                                    color: softBlue,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: TextFormField(
                                    controller: _bio,
                                    maxLines: 3,
                                    decoration: const InputDecoration(
                                      labelText: 'Bio / Description',
                                      prefixIcon: Icon(Icons.info_outline, color: primaryBlue),
                                      border: InputBorder.none,
                                      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                      alignLabelWithHint: true,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                
                                // Portfolio URL
                                Container(
                                  decoration: BoxDecoration(
                                    color: softBlue,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: TextFormField(
                                    controller: _portfolio,
                                    decoration: const InputDecoration(
                                      labelText: 'Lien Portfolio (URL)',
                                      prefixIcon: Icon(Icons.link_outlined, color: primaryBlue),
                                      border: InputBorder.none,
                                      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                
                                // Spécialités
                                const Text(
                                  'Spécialités',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                
                                // Specialties input
                                Row(
                                  children: [
                                    Expanded(
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: softBlue,
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: TextFormField(
                                          controller: _specialiteController,
                                          decoration: const InputDecoration(
                                            hintText: 'Ajouter une spécialité',
                                            prefixIcon: Icon(Icons.add_outlined, color: primaryBlue),
                                            border: InputBorder.none,
                                            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      decoration: BoxDecoration(
                                        color: primaryBlue,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: IconButton(
                                        icon: const Icon(Icons.add, color: Colors.white),
                                        onPressed: _addSpecialite,
                                      ),
                                    ),
                                  ],
                                ),
                                
                                // Display specialties
                                if (_specialites.isNotEmpty) ...[
                                  const SizedBox(height: 12),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: _specialites.map((specialite) {
                                      return Chip(
                                        label: Text(specialite),
                                        deleteIcon: const Icon(Icons.close, size: 18),
                                        onDeleted: () => _removeSpecialite(specialite),
                                        backgroundColor: softBlue,
                                        labelStyle: const TextStyle(color: primaryBlue),
                                      );
                                    }).toList(),
                                  ),
                                ],
                              ],
                              
                              const SizedBox(height: 32),
                              
                              // Register button
                              Container(
                                width: double.infinity,
                                height: 55,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(15),
                                  gradient: const LinearGradient(
                                    colors: [primaryBlue, secondaryBlue],
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: primaryBlue.withAlpha(77),
                                      blurRadius: 15,
                                      offset: const Offset(0, 5),
                                    ),
                                  ],
                                ),
                                child: ElevatedButton(
                                  onPressed: _isLoading ? null : _register,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.transparent,
                                    shadowColor: Colors.transparent,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                  ),
                                  child: _isLoading
                                      ? const SizedBox(
                                          height: 25,
                                          width: 25,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                          ),
                                        )
                                      : const Text(
                                          'S\'inscrire',
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                ),
                              ),
                              
                              const SizedBox(height: 16),
                              
                              // Login link
                              Center(
                                child: TextButton(
                                  onPressed: () => Navigator.pushReplacementNamed(context, '/login'),
                                  child: RichText(
                                    text: TextSpan(
                                      children: [
                                        TextSpan(
                                          text: 'Déjà inscrit ? ',
                                          style: TextStyle(color: Colors.grey.shade600),
                                        ),
                                        const TextSpan(
                                          text: 'Se connecter',
                                          style: TextStyle(
                                            color: primaryBlue,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
  
  Widget _buildRoleCard({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    const Color primaryBlue = Color(0xFF1E88E5);
    
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: selected ? primaryBlue : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? primaryBlue : Colors.grey.shade300,
            width: 2,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: selected ? Colors.white : Colors.grey.shade600,
              size: 28,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : Colors.grey.shade800,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}