import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:photo_view/photo_view.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';
import '../models/sample.dart';
import '../widgets/grain_charts_section.dart';

class SampleDetailScreen extends StatelessWidget {
  final Sample sample;

  const SampleDetailScreen({super.key, required this.sample});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Sample ${sample.id}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () => _shareSample(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Full HD Image with Zoom
            _buildImageSection(context),

            // Sample Information
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Sample ID and Timestamp
                  _buildInfoHeader(context),
                  const SizedBox(height: 20),

                  // Metrics Panel
                  _buildMetricsPanel(context),
                  const SizedBox(height: 20),

                  // Location Information
                  _buildLocationInfo(context),
                  const SizedBox(height: 20),

                  // Grain Charts Section
                  GrainChartsSection(
                    avg: sample.avgGrainSize,
                    d50: sample.d50,
                    d70: sample.d70,
                  ),
                  const SizedBox(height: 20),

                  // Google Maps
                  _buildMapSection(context),
                  const SizedBox(height: 20),

                  // Action Buttons
                  _buildActionButtons(context),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageSection(BuildContext context) {
    return GestureDetector(
      onTap: () => _showFullScreenImage(context),
      child: Hero(
        tag: 'sample_${sample.id}',
        child: Container(
          height: 300,
          width: double.infinity,
          color: Colors.grey[200],
          child: sample.imageUrl.isNotEmpty
              ? CachedNetworkImage(
                  imageUrl: sample.imageUrl,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => const Center(
                    child: CircularProgressIndicator(),
                  ),
                  errorWidget: (context, url, error) => const Center(
                    child: Icon(Icons.error, size: 50, color: Colors.grey),
                  ),
                )
              : const Center(
                  child: Icon(Icons.image_not_supported,
                      size: 80, color: Colors.grey),
                ),
        ),
      ),
    );
  }

  Widget _buildInfoHeader(BuildContext context) {
    final dateFormat = DateFormat('MMM dd, yyyy • hh:mm a');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Sample ID',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          sample.id,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Icon(Icons.access_time, size: 16, color: Colors.grey[600]),
            const SizedBox(width: 6),
            Text(
              dateFormat.format(sample.timestamp),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[700],
                  ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMetricsPanel(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.blue.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.grain, color: Colors.blue.shade700),
                const SizedBox(width: 8),
                Text(
                  'Grain Analysis Metrics',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.blue.shade900,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildMetricItem(
                    context,
                    'Avg Size',
                    '${sample.avgGrainSize.toStringAsFixed(2)} mm',
                    Colors.blue,
                  ),
                ),
                Expanded(
                  child: _buildMetricItem(
                    context,
                    'D-50',
                    '${sample.d50.toStringAsFixed(2)} mm',
                    Colors.green,
                  ),
                ),
                Expanded(
                  child: _buildMetricItem(
                    context,
                    'D-70',
                    '${sample.d70.toStringAsFixed(2)} mm',
                    Colors.orange,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricItem(
      BuildContext context, String label, String value, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey[700],
                fontWeight: FontWeight.w500,
              ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: color.withOpacity(0.3)),
          ),
          child: Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
          ),
        ),
      ],
    );
  }

  Widget _buildLocationInfo(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.location_on, color: Colors.red),
                const SizedBox(width: 8),
                Text(
                  'Location Information',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildLocationRow(
                context, 'Location', sample.location, Icons.place),
            const SizedBox(height: 12),
            _buildLocationRow(
              context,
              'Coordinates',
              '${sample.latitude.toStringAsFixed(4)}, ${sample.longitude.toStringAsFixed(4)}',
              Icons.gps_fixed,
            ),
            const SizedBox(height: 12),
            _buildLocationRow(
              context,
              'Altitude',
              '${sample.altitude.toStringAsFixed(1)} m',
              Icons.terrain,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationRow(
      BuildContext context, String label, String value, IconData icon) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Colors.grey[600]),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey[600],
                    ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMapSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Map View',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            height: 250,
            child: GoogleMap(
              initialCameraPosition: CameraPosition(
                target: LatLng(sample.latitude, sample.longitude),
                zoom: 14,
              ),
              markers: {
                Marker(
                  markerId: MarkerId(sample.id),
                  position: LatLng(sample.latitude, sample.longitude),
                  infoWindow: InfoWindow(
                    title: sample.id,
                    snippet: sample.location,
                  ),
                ),
              },
              zoomControlsEnabled: false,
              myLocationButtonEnabled: false,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _downloadImage(context),
            icon: const Icon(Icons.download),
            label: const Text('Download'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => _shareSample(context),
            icon: const Icon(Icons.share),
            label: const Text('Share'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
      ],
    );
  }

  void _showFullScreenImage(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
          ),
          body: PhotoView(
            imageProvider: CachedNetworkImageProvider(sample.imageUrl),
            minScale: PhotoViewComputedScale.contained,
            maxScale: PhotoViewComputedScale.covered * 3,
            heroAttributes: PhotoViewHeroAttributes(tag: 'sample_${sample.id}'),
          ),
        ),
      ),
    );
  }

  void _downloadImage(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Download functionality not implemented'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _shareSample(BuildContext context) {
    final text = '''
Sample: ${sample.id}
Location: ${sample.location}
Avg Grain Size: ${sample.avgGrainSize.toStringAsFixed(2)} mm
D-50: ${sample.d50.toStringAsFixed(2)} mm
D-70: ${sample.d70.toStringAsFixed(2)} mm
Coordinates: ${sample.latitude.toStringAsFixed(4)}, ${sample.longitude.toStringAsFixed(4)}
    ''';

    Share.share(text, subject: 'OnlySands Sample ${sample.id}');
  }
}
