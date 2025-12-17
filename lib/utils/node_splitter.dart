List<Map<String, double>> computeNodes(
  double latA,
  double lngA,
  double latB,
  double lngB,
  int divisions,
) {
  final total = divisions + 1;
  final nodes = <Map<String, double>>[];

  for (int i = 0; i <= total; i++) {
    final t = i / total;
    final lat = latA + (latB - latA) * t;
    final lng = lngA + (lngB - lngA) * t;
    nodes.add({'lat': lat, 'lng': lng});
  }

  return nodes;
}
