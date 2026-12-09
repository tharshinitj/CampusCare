
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'admin_dashboard.dart';
import 'firebase_options.dart';
import 'login_page.dart';
import 'student_dashboard.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const CampusCareApp());

  Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  ).then((_) {
    debugPrint('Firebase Connected Successfully!');
  }).catchError((Object error) {
    debugPrint('Firebase Connection Failed: $error');
  });
}

const Color navy = Color(0xFF172B43);
const Color primaryBlue = Color(0xFF2457C5);
const Color pageBackground = Color(0xFFF3F4F8);
const Color green = Color(0xFF119889);

class CampusCareApp extends StatelessWidget {
  const CampusCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CampusCare',

      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',
        colorSchemeSeed: primaryBlue,
      ),

      home: LoginPage(
        studentDashboardBuilder: (role, onLogout) {
          return CampusCareDashboard(
            role: role,
            onLogout: onLogout,
          );
        },

        adminDashboardBuilder: (onLogout) {
          return AdminDashboard(onLogout: onLogout);
        },
      ),
    );
  }
}
// ---------------- REUSABLE WIDGETS ----------------

class SummaryCard extends StatelessWidget {
  final String number;
  final String label;
  final Color color;

  const SummaryCard({
    super.key,
    required this.number,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            number,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: const TextStyle(color: Colors.blueGrey),
          ),
        ],
      ),
    );
  }
}

class StatusBadge extends StatelessWidget {
  final String status;

  const StatusBadge(this.status, {super.key});

  @override
  Widget build(BuildContext context) {
    Color background;
    Color foreground;

    switch (status) {
      case 'Pending':
        background = const Color(0xFFFFF1D5);
        foreground = const Color(0xFF9A6A14);
        break;
      case 'In progress':
        background = const Color(0xFFE0ECFC);
        foreground = const Color(0xFF32699D);
        break;
      default:
        background = const Color(0xFFDDF4E8);
        foreground = const Color(0xFF27805A);
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 11,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: foreground,
          fontSize: 12,
        ),
      ),
    );
  }
}

class ActivityTile extends StatelessWidget {
  final String id;
  final String complaint;
  final String status;

  const ActivityTile({
    super.key,
    required this.id,
    required this.complaint,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(
        complaint,
        style: const TextStyle(fontSize: 13),
      ),
      subtitle: Text(id),
      trailing: StatusBadge(status),
    );
  }
}
