import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'theme.dart';
import 'providers/auth_provider.dart';
import 'screens/welcome_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/freelancers/freelancer_list_screen.dart';
import 'screens/demandes/demande_list_screen.dart';
import 'screens/demandes/create_demande_screen.dart';
import 'screens/propositions/my_propositions_screen.dart';
import 'screens/profile/profile_screen.dart';

void main() {
  runApp(const FreeworkApp());
}

class FreeworkApp extends StatelessWidget {
  const FreeworkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AuthProvider(),
      child: MaterialApp(
        title: 'FreeWork DZ',
        debugShowCheckedModeBanner: false,
        theme: appTheme,
        home: const WelcomeScreen(),
        routes: {
          '/login': (_) => const LoginScreen(),
          '/register': (_) => const RegisterScreen(),
          '/home': (_) => const HomeScreen(),
          '/freelancers': (_) => const FreelancerListScreen(),
          '/demandes': (_) => const DemandeListScreen(),
          '/create-demande': (_) => const CreateDemandeScreen(),
          '/my-propositions': (_) => const MyPropositionsScreen(),
          '/profile': (_) => const ProfileScreen(),
        },
      ),
    );
  }
}