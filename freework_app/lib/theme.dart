import 'package:flutter/material.dart';

// ── COLORS ────────────────────────────────────────────────
const kPrimary = Color(0xFF2563EB); // blue
const kNavy = Color(0xFF1E3A5F); // dark navy
const kBackground = Color(0xFFF8FAFC); // off-white
const kSurface = Color(0xFFFFFFFF); // white cards
const kBorder = Color(0xFFE2E8F0); // light border
const kTextDark = Color(0xFF0F172A); // near black
const kTextGrey = Color(0xFF64748B); // grey
const kSuccess = Color(0xFF22C55E); // green
const kError = Color(0xFFEF4444); // red
const kAmber = Color(0xFFF59E0B); // star color

// ── THEME ─────────────────────────────────────────────────
ThemeData get appTheme => ThemeData(
  useMaterial3: true,
  fontFamily: 'Arial',
  scaffoldBackgroundColor: kBackground,
  colorScheme: ColorScheme.fromSeed(
    seedColor: kPrimary,
    brightness: Brightness.light,
  ),
  appBarTheme: const AppBarTheme(
    backgroundColor: kSurface,
    foregroundColor: kTextDark,
    elevation: 0,
    centerTitle: false,
    titleTextStyle: TextStyle(
      color: kTextDark,
      fontSize: 18,
      fontWeight: FontWeight.w700,
    ),
  ),
  cardTheme: const CardThemeData(  // ← FIXED: Removed 'const' before CardTheme
    color: kSurface,
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(16)),
      side: BorderSide(color: kBorder),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: kSurface,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: kBorder),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: kBorder),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: kPrimary, width: 2),
    ),
    labelStyle: const TextStyle(color: kTextGrey),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: kPrimary,
      foregroundColor: Colors.white,
      minimumSize: const Size(double.infinity, 52),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
    ),
  ),
);

// ── REUSABLE WIDGETS ──────────────────────────────────────

// Primary button with loading state
class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;

  const PrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        child: isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : Text(label),
      ),
    );
  }
}

// Section label above form fields
class SectionLabel extends StatelessWidget {
  final String text;

  const SectionLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 20),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: kTextGrey,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

// Star rating display
class StarRating extends StatelessWidget {
  final double rating;
  final double size;

  const StarRating({super.key, required this.rating, this.size = 16});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.star_rounded, size: size, color: kAmber),
        const SizedBox(width: 4),
        Text(
          rating.toStringAsFixed(1),
          style: TextStyle(
            fontSize: size - 2,
            fontWeight: FontWeight.w600,
            color: kTextDark,
          ),
        ),
      ],
    );
  }
}

// Status badge (ouverte / en_cours / fermee)
class StatusBadge extends StatelessWidget {
  final String status;

  const StatusBadge(this.status, {super.key});

  @override
  Widget build(BuildContext context) {
    Map<String, dynamic> cfg;
    
    if (status == 'ouverte') {
      cfg = {
        'color': const Color(0xFFDCFCE7),
        'text': const Color(0xFF166534),
        'label': 'Ouverte'
      };
    } else if (status == 'en_cours') {
      cfg = {
        'color': const Color(0xFFDBEAFE),
        'text': const Color(0xFF1E40AF),
        'label': 'En cours'
      };
    } else if (status == 'fermee') {
      cfg = {
        'color': const Color(0xFFFEE2E2),
        'text': const Color(0xFF991B1B),
        'label': 'Fermée'
      };
    } else {
      cfg = {
        'color': const Color(0xFFF1F5F9),
        'text': const Color(0xFF475569),
        'label': status
      };
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: cfg['color'] as Color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        cfg['label'] as String,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: cfg['text'] as Color,
        ),
      ),
    );
  }
}