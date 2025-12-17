import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
// fl_chart caused Flutter SDK compatibility issues on older Flutter versions.
// Use a lightweight built-in placeholder chart so the app builds across SDKs.
import 'package:cached_network_image/cached_network_image.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';

import '../providers/run_provider.dart';

class RunResultsScreen extends StatelessWidget {
  const RunResultsScreen({super.key});

  Widget _statCard(String title, String value) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            children: [
              Text(title,
                  style: const TextStyle(fontSize: 12, color: Colors.grey)),
              const SizedBox(height: 8),
              Text(value,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }

  // fl_chart support removed; placeholder charting is implemented below.

  String _label(int i, int last) {
    if (i == 0) return 'A';
    if (i == last) return 'B';
    return '$i';
  }

  Future<String> _generateCsv(RunProvider provider) async {
    const header =
        'run_id,division_index,d50,d70,avg_grain_size,image_url,lat,lng,timestamp';
    final rows = provider.images.map((img) {
      final rid = provider.currentRun?.id ?? '';
      final t = img.timestamp.toIso8601String();
      return '$rid,${img.divisionIndex},${img.d50 ?? ''},${img.d70 ?? ''},${img.avgGrainSize ?? ''},${img.imageUrl ?? ''},${img.latitude ?? ''},${img.longitude ?? ''},$t';
    }).join('\n');

    final csv = '$header\n$rows';
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/${provider.currentRun?.id ?? 'run'}.csv');
    await file.writeAsString(csv);
    return file.path;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RunProvider>();
    final imgs = provider.images;
    // legacy fl_chart spots removed (placeholder charts are used)
    final lastIndex = imgs.isEmpty ? 0 : imgs.length - 1;

    return Scaffold(
      appBar: AppBar(title: const Text('Run Results')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Row(
              children: [
                _statCard('Avg D-50', provider.avgD50.toStringAsFixed(2)),
                const SizedBox(width: 8),
                _statCard('Avg D-70', provider.avgD70.toStringAsFixed(2)),
              ],
            ),
            const SizedBox(height: 12),
            // Lightweight placeholder charts (D-50 and D-70) using simple bars
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('D-50 per node',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 120,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: imgs.map((img) {
                          final value = img.d50 ?? 0.0;
                          final normalized = (value / 10.0).clamp(0.0, 1.0);
                          return Expanded(
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 4.0),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Container(
                                    height: 100 * normalized,
                                    color: Colors.blueAccent,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(_label(img.divisionIndex, lastIndex)),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text('D-70 per node',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 120,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: imgs.map((img) {
                          final value = img.d70 ?? 0.0;
                          final normalized = (value / 10.0).clamp(0.0, 1.0);
                          return Expanded(
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 4.0),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Container(
                                    height: 100 * normalized,
                                    color: Colors.deepPurpleAccent,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(_label(img.divisionIndex, lastIndex)),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Node list
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: imgs.length,
              itemBuilder: (context, i) {
                final img = imgs[i];
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  child: ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: CachedNetworkImage(
                        imageUrl: img.imageUrl ?? '',
                        width: 64,
                        height: 64,
                        fit: BoxFit.cover,
                        memCacheWidth: 200,
                        placeholder: (_, __) =>
                            Container(color: Colors.grey[200]),
                        errorWidget: (_, __, ___) =>
                            const Icon(Icons.broken_image),
                      ),
                    ),
                    title: Text('Node ${_label(i, lastIndex)}'),
                    subtitle: Text(
                      'D50: ${img.d50?.toStringAsFixed(2) ?? '—'}  •  D70: ${img.d70?.toStringAsFixed(2) ?? '—'}\n${img.location ?? '${img.latitude?.toStringAsFixed(5)}, ${img.longitude?.toStringAsFixed(5)}'}',
                      style: const TextStyle(fontSize: 12),
                    ),
                    isThreeLine: true,
                  ),
                );
              },
            ),

            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.of(context).pushNamed(
                  '/visual-history',
                  arguments: {'runId': provider.currentRun?.id},
                );
              },
              icon: const Icon(Icons.map),
              label: const Text('🗺️ View Visual History'),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: imgs.isEmpty
                        ? null
                        : () async {
                            final path = await _generateCsv(provider);
                            await Share.shareXFiles([XFile(path)],
                                text:
                                    'Run results ${provider.currentRun?.id ?? ''}');
                          },
                    icon: const Icon(Icons.share),
                    label: const Text('Export & Share CSV'),
                  ),
                ),
                const SizedBox(width: 12),
                OutlinedButton.icon(
                  onPressed: () {
                    provider.disposeRun();
                    Navigator.popUntil(context, (route) => route.isFirst);
                  },
                  icon: const Icon(Icons.done_all),
                  label: const Text('Finish'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
