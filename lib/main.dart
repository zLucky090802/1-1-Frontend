import 'package:advisersapp/core/widgets/main_layout.dart';
import 'package:flutter/material.dart';
import 'features/auth/presentation/screens/register_screen.dart';
import 'features/auth/presentation/screens/login_screen.dart';
import 'features/auth/presentation/screens/welcome_screen.dart';
import 'features/advisor/screens/advisor_home_screen.dart';
import 'features/advisor/screens/advisor_agenda_screen.dart';
import 'features/advisor/screens/advisor_professional_profile_screen.dart';
import 'features/advisor/screens/advisor_hours_screen.dart';
import 'features/advisor/screens/advisor_booking_requests_screen.dart';
import 'features/advisor/screens/advisor_plan_tasks_screen.dart';
import 'features/advisor/screens/advisor_account_screen.dart';
import 'features/advisor/screens/advisor_clients_screen.dart';
import 'features/chat/screen/chat_list_screen.dart';
import 'core/theme/app_theme.dart';

void main() {
  runApp(const AsesoriaApp());
}

class AsesoriaApp extends StatelessWidget {
  const AsesoriaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Asesoria 1:1',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialRoute: '/advisor/home',
      routes: {
        '/welcome': (_) => const WelcomeScreen(),
        '/login': (_) => const LoginScreen(),
        '/register': (_) => const RegisterScreen(),
        '/advisor/home': (_) => const AdvisorHomeScreen(),
        '/advisor/agenda': (_) => const AdvisorAgendaScreen(),
        '/advisor/hours': (_) => const AdvisorHoursScreen(),
        '/advisor/requests': (_) => const AdvisorBookingRequestsScreen(),
        '/advisor/tasks': (_) => const AdvisorPlanTasksScreen(),
        '/advisor/account': (_) => const AdvisorAccountScreen(),
        '/advisor/clients': (_) => const AdvisorClientsScreen(),
        '/advisor/chats': (_) => const ChatListScreen(isAdvisor: true),
        '/advisor/profile/setup': (_) =>
            const AdvisorProfessionalProfileScreen(),
        // '/home': (_) => const HomeScreen(), // TODO: implementar según HOME_REQUIREMENTS.md
        '/home': (_) => const MainLayout(),
      },
    );
  }
}
