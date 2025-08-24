import 'package:flutter/material.dart';

Future<void> showGamificationModal(
    BuildContext context, int points, String tier) {
  return showModalBottomSheet(
    context: context,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(12))),
    builder: (_) => GamificationModal(points: points, tier: tier),
  );
}

class GamificationModal extends StatelessWidget {
  final int points;
  final String tier;
  const GamificationModal({Key? key, required this.points, required this.tier})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    final needed = 500 - (points % 500);
    final recent = [
      '+50 PP: Sighting Reported',
      '+30 PP: Shared a Post',
      '+20 PP: Volunteer Activity',
    ];

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(radius: 28, child: Text(tier.substring(0, 1))),
              const SizedBox(width: 12),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(tier,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold)),
                Text('$points PP')
              ]),
            ],
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(value: (points % 500) / 500),
          const SizedBox(height: 8),
          Text('$needed PP to next tier',
              style: const TextStyle(fontSize: 12, color: Colors.black54)),
          const SizedBox(height: 12),
          const Text('Recent Activity',
              style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          SizedBox(
            height: 120,
            child: ListView.builder(
              itemCount: recent.length,
              itemBuilder: (ctx, i) => ListTile(
                  leading: const Icon(Icons.star), title: Text(recent[i])),
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
                onPressed: () {}, child: const Text('See full points table')),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
                onPressed: () {}, child: const Text('Share my badge')),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
