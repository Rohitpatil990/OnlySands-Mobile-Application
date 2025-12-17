// lib/screens/dashboard_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../providers/app_provider.dart';
import '../providers/run_provider.dart';
import '../providers/mpu_provider.dart';
import '../widgets/stat_card.dart';
import '../widgets/event_list.dart';
import '../widgets/visual_history_map_widget.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _lastImpact = -1;
  bool _mpuListenerAttached = false;
  MpuProvider? _mpuProviderRef;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_mpuListenerAttached) {
      try {
        // keep the nullable type because MPU provider might not be provided in some app states
        final mpu = Provider.of<MpuProvider?>(context, listen: false);
        _mpuProviderRef = mpu;
        if (mpu != null) {
          _lastImpact = mpu.impact.toInt();
          mpu.addListener(_onMpuChanged);
        }
        _mpuListenerAttached = true;
        debugPrint('MPU listener attached. initial impact=$_lastImpact');
      } catch (e) {
        debugPrint('MpuProvider not available to attach listener: $e');
      }
    }
  }

  void _onMpuChanged() {
    if (!mounted) return;
    final mpu = _mpuProviderRef;
    if (mpu == null) return;

    // simplified parsing of impact to avoid analyzer warnings about type checks
    final currentImpact = int.tryParse(mpu.impact.toString()) ?? 0;
    debugPrint('🔔 MPU Impact changed: $currentImpact (was $_lastImpact)');
    if (currentImpact != _lastImpact) {
      _lastImpact = currentImpact;
      Future.microtask(() {
        if (!mounted) return;
        debugPrint('📢 Showing obstacle alert for impact=$currentImpact');

        ScaffoldMessenger.of(context).clearSnackBars(); // Clear previous alerts

        if (currentImpact == 1) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Row(
                children: [
                  Icon(Icons.warning_amber_rounded, color: Colors.white),
                  SizedBox(width: 12),
                  Text("🔴 Bot Obstruction Detected!"),
                ],
              ),
              backgroundColor: Colors.red.shade700,
              duration: const Duration(seconds: 4),
              behavior: SnackBarBehavior.floating,
            ),
          );
        } else if (currentImpact == 0) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.white),
                  SizedBox(width: 12),
                  Text("🟢 Bot Running Smoothly"),
                ],
              ),
              backgroundColor: Colors.green.shade700,
              duration: const Duration(seconds: 2),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      });
    }
  }

  @override
  void dispose() {
    try {
      _mpuProviderRef?.removeListener(_onMpuChanged);
      debugPrint('MPU listener removed');
    } catch (e) {
      debugPrint('Error removing MPU listener: $e');
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      body: Consumer<AppProvider>(
        builder: (context, provider, child) {
          return RefreshIndicator(
            onRefresh: () async => await provider.loadSamples(refresh: true),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildConnectionBanner(provider),
                  const SizedBox(height: 8),

                  // MPU status (safe if provider missing)
                  Builder(builder: (ctx) {
                    final mpu = Provider.of<MpuProvider?>(ctx, listen: true);
                    if (mpu == null) {
                      return Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            Icon(Icons.info,
                                size: 16, color: Colors.grey.shade700),
                            const SizedBox(width: 8),
                            Text('MPU: unavailable',
                                style: TextStyle(
                                    color: Colors.grey.shade800,
                                    fontWeight: FontWeight.w600)),
                          ]),
                        ),
                      );
                    }

                    // normalize impact to int safely
                    final numericImpact =
                        int.tryParse(mpu.impact.toString()) ?? 0;
                    final isSafe = numericImpact == 0;
                    return Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: isSafe
                              ? Colors.green.shade50
                              : Colors.red.shade50,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                              color: isSafe
                                  ? Colors.green.shade200
                                  : Colors.red.shade200),
                        ),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          Icon(isSafe ? Icons.check_circle : Icons.error,
                              size: 16,
                              color: isSafe
                                  ? Colors.green.shade700
                                  : Colors.red.shade700),
                          const SizedBox(width: 8),
                          Text(isSafe ? 'MPU: OK' : 'MPU: Obstruction',
                              style: TextStyle(
                                  color: isSafe
                                      ? Colors.green.shade800
                                      : Colors.red.shade800,
                                  fontWeight: FontWeight.w600)),
                        ]),
                      ),
                    );
                  }),

                  const SizedBox(height: 20),
                  Text('Statistics',
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio:
                        1.4, // Increased from 1.3 to prevent overflow
                    children: [
                      StatCard(
                          title: 'Total Samples',
                          value: provider.totalCount.toString(),
                          icon: Icons.science,
                          color: Colors.blue),
                      StatCard(
                          title: 'Avg Grain Size',
                          value:
                              '${provider.globalAvgGrainSize.toStringAsFixed(2)} mm',
                          icon: Icons.grain,
                          color: Colors.green),
                      StatCard(
                          title: 'Dataset D-50',
                          value: '${provider.datasetD50.toStringAsFixed(2)} mm',
                          icon: Icons.show_chart,
                          color: Colors.orange),
                      StatCard(
                          title: 'Dataset D-70',
                          value: '${provider.datasetD70.toStringAsFixed(2)} mm',
                          icon: Icons.trending_up,
                          color: Colors.purple),
                    ],
                  ),

                  const SizedBox(height: 24),

                  Consumer<RunProvider>(builder: (context, runProvider, child) {
                    final currentRun = runProvider.currentRun;
                    LatLng? pointA = runProvider.pointA;
                    LatLng? pointB = runProvider.pointB;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Real-Time Bot Tracking',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 12),
                        Container(
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                  color: Colors.green.shade300, width: 2),
                              boxShadow: [
                                BoxShadow(
                                    color:
                                        Colors.green.shade200.withOpacity(0.3),
                                    blurRadius: 8)
                              ]),
                          clipBehavior: Clip.antiAlias,
                          child: SizedBox(
                            height: 400,
                            // Only load map if there's an active run
                            child: currentRun != null
                                ? VisualHistoryMapWidget(
                                    runId: currentRun.id,
                                    pointA: pointA,
                                    pointB: pointB,
                                    isLiveTracking: true)
                                : Center(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.map_outlined,
                                            size: 64, color: Colors.grey[400]),
                                        const SizedBox(height: 16),
                                        Text(
                                          'No active run',
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.grey[600],
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          'Start a run from Connect tab to see live tracking',
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: Colors.grey[500],
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                      ],
                                    ),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
                    );
                  }),

                  const SizedBox(height: 24),
                  if (!provider.isDemoMode) ...[
                    Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Recent Alerts',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(fontWeight: FontWeight.bold)),
                          if (provider.recentAlerts.isNotEmpty)
                            TextButton.icon(
                                onPressed: () {
                                  _showAllEvents(context, provider);
                                },
                                icon: const Icon(Icons.list, size: 18),
                                label: const Text('View All')),
                        ]),
                    const SizedBox(height: 12),
                    EventList(events: provider.recentAlerts.take(5).toList()),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildConnectionBanner(AppProvider provider) {
    final isConnected = provider.isConnected;
    final isDemoMode = provider.isDemoMode;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDemoMode
            ? Colors.amber.shade100
            : (isConnected ? Colors.green.shade100 : Colors.red.shade100),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: isDemoMode
                ? Colors.amber.shade300
                : (isConnected ? Colors.green.shade300 : Colors.red.shade300),
            width: 1.5),
      ),
      child: Row(children: [
        Icon(
            isDemoMode
                ? Icons.science
                : (isConnected ? Icons.cloud_done : Icons.cloud_off),
            color: isDemoMode
                ? Colors.amber.shade700
                : (isConnected ? Colors.green.shade700 : Colors.red.shade700),
            size: 28),
        const SizedBox(width: 12),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(
              isDemoMode
                  ? 'Demo Mode Active'
                  : (isConnected
                      ? 'Connected to Supabase'
                      : 'Offline - No Connection'),
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: isDemoMode
                      ? Colors.amber.shade900
                      : (isConnected
                          ? Colors.green.shade900
                          : Colors.red.shade900))),
          const SizedBox(height: 4),
          Text(
              isDemoMode
                  ? 'Generating samples every 7 seconds'
                  : (isConnected
                      ? 'Real-time data synchronization enabled'
                      : 'Enable Demo Mode in Connect tab'),
              style: TextStyle(
                  fontSize: 13,
                  color: isDemoMode
                      ? Colors.amber.shade800
                      : (isConnected
                          ? Colors.green.shade800
                          : Colors.red.shade800))),
        ])),
      ]),
    );
  }

  void _showAllEvents(BuildContext context, AppProvider provider) {
    showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
        builder: (context) => DraggableScrollableSheet(
            initialChildSize: 0.7,
            minChildSize: 0.5,
            maxChildSize: 0.95,
            expand: false,
            builder: (context, scrollController) => Column(children: [
                  Container(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('All Alerts',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(fontWeight: FontWeight.bold)),
                            IconButton(
                                onPressed: () => Navigator.pop(context),
                                icon: const Icon(Icons.close))
                          ])),
                  Expanded(
                      child: EventList(
                          events: provider.recentAlerts,
                          scrollController: scrollController)),
                ])));
  }
}
