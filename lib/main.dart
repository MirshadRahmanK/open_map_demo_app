import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:open_map/open_map.dart';

void main() => runApp(const MapDemoApp());

class MapDemoApp extends StatelessWidget {
  const MapDemoApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'open_map demo',
        theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
        home: const MapDemoPage(),
      );
}

class MapDemoPage extends StatefulWidget {
  const MapDemoPage({super.key});
  @override
  State<MapDemoPage> createState() => _MapDemoPageState();
}

class _MapDemoPageState extends State<MapDemoPage> {
  final controller = OpenMapController();
  final london = const LatLng(51.505, -0.09);
  List<LatLng> route = const [];
  bool loadingRoute = false;

  Future<void> loadRoute() async {
    setState(() => loadingRoute = true);
    try {
      final result = await OsrmClient().route([
        london,
        const LatLng(51.515, -0.10),
        const LatLng(51.525, -0.08),
      ]);
      setState(() => route = result.geometry);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('${(result.distanceMeters / 1000).toStringAsFixed(1)} km route loaded'),
        ));
      }
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Route failed: $error')));
    } finally {
      if (mounted) setState(() => loadingRoute = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('open_map demo')),
        body: Stack(
          children: [
            OpenMap(
              controller: controller,
              options: OpenMapOptions(initialCenter: london, initialZoom: 12),
              polylines: route,
              markers: [
                OpenMapMarker(point: london, child: const Icon(Icons.location_pin, color: Colors.red, size: 42)),
                const OpenMapMarker(point: LatLng(51.515, -0.10), child: Icon(Icons.place, color: Colors.blue, size: 36)),
              ],
            ),
            Positioned(
              right: 16,
              top: 16,
              child: Card(
                child: Column(children: [
                  IconButton(icon: const Icon(Icons.add), onPressed: () => controller.setZoom(controller.camera.zoom + 1)),
                  IconButton(icon: const Icon(Icons.remove), onPressed: () => controller.setZoom(controller.camera.zoom - 1)),
                  IconButton(icon: const Icon(Icons.my_location), onPressed: () => controller.move(london, 12)),
                ]),
              ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: loadingRoute ? null : loadRoute,
          icon: loadingRoute ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.alt_route),
          label: Text(loadingRoute ? 'Loading' : 'OSRM route'),
        ),
      );
}
