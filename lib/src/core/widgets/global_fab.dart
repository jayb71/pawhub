import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:pawhub/src/features/emergency/presentation/screens/report_emergency_screen.dart';
import 'package:pawhub/src/features/sightings/presentation/screens/add_sighting_screen.dart';
import '../theme/app_colors.dart';

class GlobalFAB extends StatelessWidget {
  const GlobalFAB({super.key});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      backgroundColor: AppColors.primaryBlue,
      onPressed: () {
        showModalBottomSheet(
            context: context,
            builder: (_) {
              return SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ListTile(
                      leading: const Icon(Icons.add_a_photo),
                      title: const Text('Add sighting'),
                      onTap: () {
                        Navigator.of(context).pop();
                        // GoRouter.of(context).go('/add-sighting');
                        Navigator.of(context).push(MaterialPageRoute(
                            builder: (_) => const AddSightingScreen()));
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.report_problem),
                      title: const Text('Report emergency'),
                      onTap: () {
                        Navigator.of(context).pop();
                        // context.go('/report-emergency');
                        Navigator.of(context).push(MaterialPageRoute(
                            builder: (_) => const ReportEmergencyScreen()));
                      },
                    ),
                  ],
                ),
              );
            });
      },
      child: const Icon(Icons.add),
    );
  }
}
