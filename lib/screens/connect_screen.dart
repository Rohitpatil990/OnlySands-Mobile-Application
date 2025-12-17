import 'dart:convert';
import '../services/language_service.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import 'map_run_screen.dart';

import '../providers/app_provider.dart';
import '../providers/run_provider.dart';
import '../utils/node_splitter.dart';
import '../services/supabase_service.dart'; // Direct access for command fetching
// Note: I intentionally kept all your original UI code and added the "Start Run" card.

class ConnectScreen extends StatefulWidget {
  const ConnectScreen({super.key});

  @override
  State<ConnectScreen> createState() => _ConnectScreenState();
}

class _ConnectScreenState extends State<ConnectScreen> {
  // New state for Start Run inputs
  final TextEditingController _aLatController = TextEditingController();
  final TextEditingController _aLngController = TextEditingController();
  final TextEditingController _bLatController = TextEditingController();
  final TextEditingController _bLngController = TextEditingController();
  int _divisions = 1;
  bool _startingRun = false;
  String _piIp = '<PI_IP_HERE>'; // replace with your Pi IP or make configurable
  bool _prefilledLocation = false;

  @override
  void dispose() {
    _aLatController.dispose();
    _aLngController.dispose();
    _bLatController.dispose();
    _bLngController.dispose();
    super.dispose();
  }

  Future<void> _prefillAFromProvider(AppProvider appProvider) async {
    if (_prefilledLocation) return;
    _prefilledLocation = true;

    // 1) Try to use the most recent sample location if available
    try {
      if (appProvider.samples.isNotEmpty) {
        final sample = appProvider.samples.first;
        _aLatController.text = sample.latitude.toString();
        _aLngController.text = sample.longitude.toString();
        return;
      }
    } catch (_) {
      // ignore and fall back to geolocator
    }

    // 2) Ask for location permission and read device GPS
    try {
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        final req = await Geolocator.requestPermission();
        if (req == LocationPermission.denied ||
            req == LocationPermission.deniedForever) {
          return; // user denied - don't block UI
        }
      }

      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        // Location services are disabled; nothing we can do programmatically.
        return;
      }

      final pos = await Geolocator.getCurrentPosition(
              desiredAccuracy: LocationAccuracy.best)
          .timeout(const Duration(seconds: 8));
      _aLatController.text = pos.latitude.toStringAsFixed(6);
      _aLngController.text = pos.longitude.toStringAsFixed(6);
    } catch (e) {
      // Timeout or permission error - ignore so UI remains responsive
      return;
    }
  }

  Future<void> _startRun(BuildContext context) async {
    final runProvider = Provider.of<RunProvider>(context, listen: false);

    // Validate inputs
    final aLat = double.tryParse(_aLatController.text);
    final aLng = double.tryParse(_aLngController.text);
    final bLat = double.tryParse(_bLatController.text);
    final bLng = double.tryParse(_bLngController.text);

    if (aLat == null || aLng == null || bLat == null || bLng == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please provide valid coordinates for A and B')),
      );
      return;
    }

    if (_divisions < 1 || _divisions > 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Divisions must be between 1 and 4')),
      );
      return;
    }

    setState(() => _startingRun = true);

    try {
      // 1) Start the run in provider -> provider creates run and creates DB row
      await runProvider.startRun(_divisions);

      // Store location in provider for Dashboard to use
      runProvider.setRunLocation(
        aLat: aLat,
        aLng: aLng,
        bLat: bLat,
        bLng: bLng,
      );

      // Get runId created by provider
      final runId = runProvider.currentRun?.id;
      if (runId == null) throw Exception('Failed to create run');

      // 2) Compute nodes (A -> divisions -> B)
      final nodes = computeNodes(aLat, aLng, bLat, bLng, _divisions);
      final payload = {
        'run_id': runId,
        'nodes': nodes
            .asMap()
            .entries
            .map((e) => {
                  'index': e.key,
                  'lat': e.value['lat'],
                  'lng': e.value['lng'],
                })
            .toList(),
        'expected': nodes.length,
      };

      // 3) Send nodes to Pi
      final piUrl = Uri.parse('http://$_piIp:5000/start_run');
      final resp = await http
          .post(
            piUrl,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 8));

      if (resp.statusCode < 200 || resp.statusCode >= 300) {
        // Pi failed — inform user but run is created so they can still use Demo Mode
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content:
                  Text('Pi responded with ${resp.statusCode}: ${resp.body}')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Run started successfully (Pi notified)')),
        );
      }

      // Navigate to Live screen which reads from provider (route must be registered)
      Navigator.pushNamed(context, '/run_live');
    } catch (e) {
      // Log and notify user
      debugPrint('Start run error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to start run: $e')),
      );
    } finally {
      setState(() => _startingRun = false);
    }
  }

  Future<void> _fetchActiveMission() async {
    setState(() => _startingRun = true); // reuse loading state
    try {
      final command = await SupabaseService.instance.fetchLatestCommand();
      if (command == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No active mission found')),
          );
        }
        return;
      }

      final waypoints = command.waypoints;
      if (waypoints.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Mission has no waypoints')),
          );
        }
        return;
      }

      // Helper to extract Lat/Lng
      double? getLat(dynamic wp) {
        if (wp is Map) return (wp['lat'] ?? wp['latitude']) as double?;
        if (wp is List && wp.isNotEmpty) return wp[0] as double?;
        return null;
      }

      double? getLng(dynamic wp) {
        if (wp is Map) {
          return (wp['lng'] ?? wp['lon'] ?? wp['longitude']) as double?;
        }
        if (wp is List && wp.length > 1) return wp[1] as double?;
        return null;
      }

      // Point A (Start) - from the single waypoint
      final start = waypoints.first;
      final aLat = getLat(start);
      final aLng = getLng(start);

      // Point B is left for the user to define manually

      if (aLat != null && aLng != null) {
        _aLatController.text = aLat.toString();
        _aLngController.text = aLng.toString();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('Bot location (A) loaded from mission')),
          );
        }
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
                  'Loaded mission: ${command.commandType} (${waypoints.length} waypoints)')),
        );
      }
    } catch (e) {
      debugPrint('Error loading mission: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading mission: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _startingRun = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageService>(
      builder: (context, lang, _) {
        return Scaffold(
          appBar: AppBar(
            title: Text(lang.translate('app_title')),
            actions: [
              // Language Switcher
              PopupMenuButton<String>(
                icon: const Icon(Icons.language),
                onSelected: (val) => lang.setLanguage(val),
                itemBuilder: (context) => [
                  const PopupMenuItem(value: 'en', child: Text('English')),
                  const PopupMenuItem(value: 'hi', child: Text('हिंदी')),
                  const PopupMenuItem(value: 'mr', child: Text('मराठी')),
                ],
              ),
              // Help / Documentation
              IconButton(
                icon: const Icon(Icons.help_outline),
                tooltip: lang.translate('how_to_use'),
                onPressed: () => Navigator.pushNamed(context, '/documentation'),
              ),
            ],
          ),
          body: Consumer<AppProvider>(
            builder: (context, provider, child) {
              // Pre-fill A coords if possible (only once)
              // (safe to call here because it will do nothing if controllers already have values)
              if (_aLatController.text.isEmpty &&
                  _aLngController.text.isEmpty) {
                _prefillAFromProvider(provider);
              }

              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Connection Status Card
                    _buildConnectionStatusCard(context, provider),
                    const SizedBox(height: 24),

                    // Demo Mode Section
                    _buildDemoModeSection(context, provider),
                    const SizedBox(height: 24),

                    // NEW: Start Run Card (added) — does not modify your existing cards
                    _buildStartRunCard(context),

                    const SizedBox(height: 24),

                    // Configuration Information
                    _buildConfigurationInfo(context),
                    const SizedBox(height: 24),

                    // About Section
                    _buildAboutSection(context),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  // ========== YOUR ORIGINAL METHODS (UNCHANGED) ==========
  Widget _buildConnectionStatusCard(
      BuildContext context, AppProvider provider) {
    final isConnected = provider.isConnected;

    return Card(
      color: isConnected ? Colors.green.shade50 : Colors.red.shade50,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(
              isConnected ? Icons.cloud_done : Icons.cloud_off,
              size: 64,
              color: isConnected ? Colors.green : Colors.red,
            ),
            const SizedBox(height: 16),
            Text(
              isConnected ? 'Connected' : 'Not Connected',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: isConnected
                        ? Colors.green.shade900
                        : Colors.red.shade900,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              isConnected
                  ? 'Successfully connected to Supabase'
                  : 'No Supabase credentials configured',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: isConnected
                        ? Colors.green.shade700
                        : Colors.red.shade700,
                  ),
              textAlign: TextAlign.center,
            ),
            if (!isConnected) ...[
              const SizedBox(height: 16),
              Text(
                'Enable Demo Mode below to test the app',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey[700],
                    ),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDemoModeSection(BuildContext context, AppProvider provider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.science, color: Colors.amber.shade700),
                const SizedBox(width: 12),
                Text(
                  'Demo Mode',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'When enabled, the app will generate mock samples every 7 seconds for testing purposes.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[700],
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Each sample includes:',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[800],
                  ),
            ),
            const SizedBox(height: 4),
            ...[
              '• Average grain size',
              '• D-50 and D-70 metrics',
              '• Timestamp and location',
              '• GPS coordinates',
              '• Sample image URL',
            ].map((item) => Padding(
                  padding: const EdgeInsets.only(left: 8, top: 4),
                  child: Text(
                    item,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                  ),
                )),
            const SizedBox(height: 20),
            SwitchListTile(
              value: provider.isDemoMode,
              onChanged: (value) {
                provider.toggleDemoMode(value);

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      value
                          ? 'Demo Mode enabled - Generating samples every 7 seconds'
                          : 'Demo Mode disabled',
                    ),
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
              title: Text(
                provider.isDemoMode ? 'Demo Mode Active' : 'Demo Mode Inactive',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                provider.isDemoMode
                    ? 'Generating mock samples...'
                    : 'Toggle to enable demo mode',
              ),
              activeThumbColor: Colors.amber.shade700,
              contentPadding: EdgeInsets.zero,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConfigurationInfo(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.info_outline, color: Colors.blue),
                const SizedBox(width: 12),
                Text(
                  'Configuration',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'To connect to your Supabase instance, run the app with:',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[700],
                  ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: SelectableText(
                'flutter run \\\n'
                '  --dart-define=SUPABASE_URL=https://xxx.supabase.co \\\n'
                '  --dart-define=SUPABASE_ANON_KEY=your-anon-key',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontFamily: 'monospace',
                      color: Colors.grey[800],
                    ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'See README.md for detailed setup instructions.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey[600],
                    fontStyle: FontStyle.italic,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAboutSection(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.apps, color: Colors.purple),
                const SizedBox(width: 12),
                Text(
                  'About OnlySands Mobile',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildInfoRow(context, 'Version', '2.0.0'),
            const SizedBox(height: 8),
            _buildInfoRow(context, 'Database', 'Supabase'),
            const SizedBox(height: 8),
            _buildInfoRow(context, 'Real-time', 'MPU6050 Events'),
            const SizedBox(height: 16),
            Text(
              'A Flutter application for sand-grain analysis with real-time crash and tilt detection.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey[600],
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
              ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
      ],
    );
  }

  // ========== NEW: START RUN CARD & HELPERS (ADDED) ==========
  Widget _buildStartRunCard(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.rocket_launch, color: Colors.teal),
                const SizedBox(width: 12),
                Text(
                  'Start Run (A → B)',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Provide start (A) and destination (B) coordinates and the number of divisions (1–4).',
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: Colors.grey[700]),
            ),
            const SizedBox(height: 12),

            // Row for A coordinates
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _aLatController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'A Latitude'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _aLngController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'A Longitude'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Row for B coordinates
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _bLatController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'B Latitude'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _bLngController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'B Longitude'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // Map picker buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.map),
                    label: const Text('Pick A & B on Map'),
                    onPressed: () async {
                      final aLat = double.tryParse(_aLatController.text);
                      final aLng = double.tryParse(_aLngController.text);
                      final bLat = double.tryParse(_bLatController.text);
                      final bLng = double.tryParse(_bLngController.text);

                      final res =
                          await Navigator.of(context).push<Map<String, double>>(
                        MaterialPageRoute(
                          builder: (_) => MapRunScreen(
                            initialDivisions: _divisions,
                            initialALat: aLat,
                            initialALng: aLng,
                            initialBLat: bLat,
                            initialBLng: bLng,
                            piIp: _piIp,
                          ),
                        ),
                      );
                      if (res != null) {
                        if (res.containsKey('aLat')) {
                          _aLatController.text =
                              res['aLat']!.toStringAsFixed(6);
                          _aLngController.text =
                              res['aLng']!.toStringAsFixed(6);
                        }
                        if (res.containsKey('bLat')) {
                          _bLatController.text =
                              res['bLat']!.toStringAsFixed(6);
                          _bLngController.text =
                              res['bLng']!.toStringAsFixed(6);
                        }
                        setState(() {});
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _startingRun ? null : _fetchActiveMission,
                    icon: const Icon(Icons.download),
                    label: const Text('Fetch Mission'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Divisions selector
            Row(
              children: [
                const Text('Divisions'),
                const Spacer(),
                DropdownButton<int>(
                  value: _divisions,
                  items: [1, 2, 3, 4]
                      .map((i) => DropdownMenuItem(value: i, child: Text('$i')))
                      .toList(),
                  onChanged: (v) => setState(() => _divisions = v ?? 1),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // PI IP input
            TextField(
              decoration: const InputDecoration(
                labelText: 'Pi IP (LAN)',
                hintText: 'e.g. 192.168.1.100',
              ),
              onChanged: (v) => _piIp = v,
            ),

            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _startingRun ? null : () => _startRun(context),
                    icon: const Icon(Icons.play_arrow, size: 18),
                    label: _startingRun
                        ? const Text('Starting...',
                            style: TextStyle(fontSize: 13))
                        : const Text('Start Run',
                            style: TextStyle(fontSize: 13)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      // Prefill B with a small offset from A for quick testing (if A present)
                      if (_aLatController.text.isNotEmpty &&
                          _aLngController.text.isNotEmpty) {
                        final aLat =
                            double.tryParse(_aLatController.text) ?? 0.0;
                        final aLng =
                            double.tryParse(_aLngController.text) ?? 0.0;
                        _bLatController.text =
                            (aLat + 0.002).toStringAsFixed(6);
                        _bLngController.text =
                            (aLng + 0.002).toStringAsFixed(6);
                        setState(() {});
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('Fill A coordinates first')));
                      }
                    },
                    icon: const Icon(Icons.auto_fix_high, size: 18),
                    label: const Text('Quick Fill B',
                        style: TextStyle(fontSize: 13)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
