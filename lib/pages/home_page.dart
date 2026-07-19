import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

// --- Models ---
class SensorNode {
  final String id;
  final double latitude;
  final double longitude;
  final bool isWorking;
  // Fractional position on the map (0.0 to 1.0)
  final double mapX;
  final double mapY;

  SensorNode({
    required this.id,
    required this.latitude,
    required this.longitude,
    required this.isWorking,
    required this.mapX,
    required this.mapY,
  });
}

class FarmZone {
  final String name;
  final String crop;
  final List<SensorNode> nodes;

  FarmZone({
    required this.name,
    required this.crop,
    required this.nodes,
  });
}

// --- Hardcoded Data ---
final List<FarmZone> mockZones = [
  FarmZone(
    name: 'North Zone',
    crop: 'Cardamom only',
    nodes: [
      SensorNode(id: 'N-1', latitude: 10.0892, longitude: 77.0597, isWorking: true, mapX: 0.2, mapY: 0.3),
      SensorNode(id: 'N-2', latitude: 10.0894, longitude: 77.0598, isWorking: true, mapX: 0.5, mapY: 0.2),
      SensorNode(id: 'N-3', latitude: 10.0891, longitude: 77.0595, isWorking: false, mapX: 0.7, mapY: 0.6), // Disconnected
      SensorNode(id: 'N-4', latitude: 10.0895, longitude: 77.0599, isWorking: true, mapX: 0.3, mapY: 0.8),
    ],
  ),
  FarmZone(
    name: 'East Zone',
    crop: 'Tomato',
    nodes: [
      SensorNode(id: 'E-1', latitude: 10.0890, longitude: 77.0601, isWorking: true, mapX: 0.4, mapY: 0.4),
      SensorNode(id: 'E-2', latitude: 10.0892, longitude: 77.0603, isWorking: false, mapX: 0.8, mapY: 0.3), // Disconnected
      SensorNode(id: 'E-3', latitude: 10.0888, longitude: 77.0600, isWorking: true, mapX: 0.2, mapY: 0.7),
    ],
  ),
];

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Use state to hold the zones so we can add to them if needed
  List<FarmZone> zones = List.from(mockZones);
  
  String _locationString = "Fetching location...";
  bool _isLoadingLocation = true;

  @override
  void initState() {
    super.initState();
    _fetchLocation();
  }

  Future<void> _fetchLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          _locationString = "Location disabled";
          _isLoadingLocation = false;
        });
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() {
            _locationString = "Permission denied";
            _isLoadingLocation = false;
          });
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() {
          _locationString = "Permission denied forever";
          _isLoadingLocation = false;
        });
        return;
      }

      Position position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.medium);
      
      try {
        List<Placemark> placemarks = await placemarkFromCoordinates(position.latitude, position.longitude);
        if (placemarks.isNotEmpty) {
          final place = placemarks.first;
          setState(() {
            _locationString = "${place.locality ?? place.subAdministrativeArea}, ${place.administrativeArea}";
            _isLoadingLocation = false;
          });
        }
      } catch (e) {
        setState(() {
          _locationString = "Lat: ${position.latitude.toStringAsFixed(2)}, Lon: ${position.longitude.toStringAsFixed(2)}";
          _isLoadingLocation = false;
        });
      }
    } catch (e) {
      setState(() {
        _locationString = "Location error";
        _isLoadingLocation = false;
      });
    }
  }

  void _showAddZoneDialog() {
    final nameController = TextEditingController();
    final cropController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 20, right: 20, top: 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Add New Zone', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Zone Name (e.g., South Zone)', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: cropController,
                decoration: const InputDecoration(labelText: 'Crop Type', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  onPressed: () {
                    if (nameController.text.isNotEmpty && cropController.text.isNotEmpty) {
                      setState(() {
                        zones.add(FarmZone(
                          name: nameController.text,
                          crop: cropController.text,
                          nodes: [], // Empty nodes for a new zone
                        ));
                      });
                      Navigator.pop(context);
                    }
                  },
                  child: const Text('Save Zone'),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Farmer Profile Section (Untouched)
            Row(
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
                  child: Icon(Icons.person, size: 40, color: Theme.of(context).colorScheme.primary),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Ousep', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.location_on, size: 16, color: Colors.grey[600]),
                          const SizedBox(width: 4),
                          if (_isLoadingLocation)
                            const SizedBox(
                              width: 12, height: 12, 
                              child: CircularProgressIndicator(strokeWidth: 2)
                            )
                          else
                            Text(_locationString, style: TextStyle(color: Colors.grey[700], fontSize: 13)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.secondary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Main Crop: Cardamom',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.secondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            
            // Zones Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Zones',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                ElevatedButton.icon(
                  onPressed: _showAddZoneDialog,
                  icon: const Icon(Icons.add_location_alt, size: 18),
                  label: const Text('Add Zone'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade600,
                    foregroundColor: Colors.white,
                    elevation: 3,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Zones List
            ...zones.map((zone) => _buildZoneCard(context, zone)),
          ],
        ),
      ),
    );
  }

  Widget _buildZoneCard(BuildContext context, FarmZone zone) {
    return Card(
      margin: const EdgeInsets.only(bottom: 24),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Zone Title & Crop
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(zone.name, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.green.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Crops: ${zone.crop}',
                    style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Node Diagram (Farm Field)
            Text('Farm Map View', style: TextStyle(color: Colors.grey[600], fontSize: 12, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            _buildNodeDiagram(context, zone.nodes),
            
            const SizedBox(height: 12),
            // Legend
            Row(
              children: [
                _buildLegendItem(Colors.blue, 'Working'),
                const SizedBox(width: 16),
                _buildLegendItem(Colors.red, 'Disconnected'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNodeDiagram(BuildContext context, List<SensorNode> nodes) {
    return Container(
      height: 180,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green.shade200, width: 2),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (nodes.isEmpty) {
            return const Center(child: Text('No nodes deployed', style: TextStyle(color: Colors.grey)));
          }

          return Stack(
            children: nodes.map((node) {
              // Calculate actual pixel positions based on fractional mapX/mapY
              final xPos = node.mapX * (constraints.maxWidth - 20); // 20 is approx node width
              final yPos = node.mapY * (constraints.maxHeight - 20);

              return Positioned(
                left: xPos,
                top: yPos,
                child: Tooltip(
                  message: 'Node: ${node.id}\nLat: ${node.latitude}\nLon: ${node.longitude}',
                  triggerMode: TooltipTriggerMode.tap,
                  padding: const EdgeInsets.all(8),
                  showDuration: const Duration(seconds: 4),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  textStyle: const TextStyle(color: Colors.white, fontSize: 12),
                  child: Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: node.isWorking ? Colors.blue : Colors.red,
                      boxShadow: [
                        BoxShadow(
                          color: (node.isWorking ? Colors.blue : Colors.red).withValues(alpha: 0.4),
                          blurRadius: 6,
                          spreadRadius: 2,
                        )
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[700])),
      ],
    );
  }
}
