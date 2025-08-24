import 'package:flutter/material.dart';
import '../../domain/entities/emergency_report.dart';

Future<void> showReportedEmergenciesSheet(
    BuildContext context, List<EmergencyReport> reports) {
  return showModalBottomSheet(
    context: context,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
    builder: (ctx) => Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Reported Emergencies',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          SizedBox(
            height: 300,
            child: ListView.builder(
              itemCount: reports.length,
              itemBuilder: (ctx, i) {
                final r = reports[i];
                return ListTile(
                  leading: const Icon(Icons.report),
                  title: Text(r.description.isNotEmpty
                      ? r.description
                      : 'Report ${r.id}'),
                  subtitle: Text(
                      '${r.emergency_type ?? 'unknown'} • ${r.createdAt ?? ''}'),
                  trailing: Text(r.id),
                );
              },
            ),
          )
        ],
      ),
    ),
  );
}
