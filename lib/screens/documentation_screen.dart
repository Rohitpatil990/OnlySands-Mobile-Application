import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/language_service.dart';

class DocumentationScreen extends StatelessWidget {
  const DocumentationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Listen to language changes
    final lang = Provider.of<LanguageService>(context);

    // List of steps for the guide
    final steps = [
      {
        'title': lang.translate('step_1_title'),
        'desc': lang.translate('step_1_desc'),
        'icon': Icons.wifi_tethering,
      },
      {
        'title': lang.translate('step_2_title'),
        'desc': lang.translate('step_2_desc'),
        'icon': Icons.map,
      },
      {
        'title': lang.translate('step_3_title'),
        'desc': lang.translate('step_3_desc'),
        'icon': Icons.tune,
      },
      {
        'title': lang.translate('step_4_title'),
        'desc': lang.translate('step_4_desc'),
        'icon': Icons.videocam,
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(lang.translate('how_to_use')),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: steps.length,
        itemBuilder: (context, index) {
          final step = steps[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 16.0),
            elevation: 2,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(step['icon'] as IconData,
                        color: Colors.blue, size: 28),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Step ${index + 1}: ${step['title']}',
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          step['desc'] as String,
                          style:
                              const TextStyle(fontSize: 14, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
