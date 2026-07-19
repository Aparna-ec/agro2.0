import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';

// --- Riverpod State & Notifier ---

class MonitorDataState {
  final List<FlSpot> moistureData;
  final List<FlSpot> tempData;
  final List<FlSpot> phData;
  final double currentX;

  MonitorDataState({
    required this.moistureData,
    required this.tempData,
    required this.phData,
    required this.currentX,
  });

  MonitorDataState copyWith({
    List<FlSpot>? moistureData,
    List<FlSpot>? tempData,
    List<FlSpot>? phData,
    double? currentX,
  }) {
    return MonitorDataState(
      moistureData: moistureData ?? this.moistureData,
      tempData: tempData ?? this.tempData,
      phData: phData ?? this.phData,
      currentX: currentX ?? this.currentX,
    );
  }
}

class MonitorDataNotifier extends Notifier<MonitorDataState> {
  Timer? _timer;
  final _random = Random();
  final int _maxPoints = 15;

  @override
  MonitorDataState build() {
    // Clean up timer if provider is disposed
    ref.onDispose(() {
      _timer?.cancel();
    });

    // Generate initial 15 points
    List<FlSpot> moisture = [];
    List<FlSpot> temp = [];
    List<FlSpot> ph = [];
    
    double startX = 0;
    for (int i = 0; i < _maxPoints; i++) {
      moisture.add(FlSpot(startX, _randomDouble(40, 60)));
      temp.add(FlSpot(startX, _randomDouble(20, 30)));
      ph.add(FlSpot(startX, _randomDouble(5.5, 7.0)));
      startX++;
    }

    _startTimer();

    return MonitorDataState(
      moistureData: moisture,
      tempData: temp,
      phData: ph,
      currentX: startX - 1,
    );
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(milliseconds: 1500), (timer) {
      final newX = state.currentX + 1;
      
      final newMoisture = List<FlSpot>.from(state.moistureData)..add(FlSpot(newX, _randomDouble(40, 60)));
      final newTemp = List<FlSpot>.from(state.tempData)..add(FlSpot(newX, _randomDouble(20, 30)));
      final newPh = List<FlSpot>.from(state.phData)..add(FlSpot(newX, _randomDouble(5.5, 7.0)));

      if (newMoisture.length > _maxPoints) newMoisture.removeAt(0);
      if (newTemp.length > _maxPoints) newTemp.removeAt(0);
      if (newPh.length > _maxPoints) newPh.removeAt(0);

      state = state.copyWith(
        moistureData: newMoisture,
        tempData: newTemp,
        phData: newPh,
        currentX: newX,
      );
    });
  }

  double _randomDouble(double min, double max) {
    return min + _random.nextDouble() * (max - min);
  }
}

final monitorDataProvider = NotifierProvider<MonitorDataNotifier, MonitorDataState>(() {
  return MonitorDataNotifier();
});

// --- UI Components ---

class MonitorPage extends ConsumerStatefulWidget {
  const MonitorPage({super.key});

  @override
  ConsumerState<MonitorPage> createState() => _MonitorPageState();
}

class _MonitorPageState extends ConsumerState<MonitorPage> {
  bool _showAlert = true;
  String _selectedZone = 'North Zone (Average)';
  final List<String> _zones = [
    'North Zone (Average)',
    'East Zone (Average)',
    'North Node 1',
    'North Node 2'
  ];

  @override
  Widget build(BuildContext context) {
    // Watch the live data provider
    final monitorState = ref.watch(monitorDataProvider);

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: SafeArea(
        child: Column(
          children: [
            // 1. Critical Alerts Banner
            if (_showAlert)
              Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded, color: Colors.red),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        '⚠️ Critical Alert: North Zone Node 2 moisture dropped below 20%!',
                        style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.red),
                      onPressed: () => setState(() => _showAlert = false),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    )
                  ],
                ),
              ),

            // 2. Drill-Down Dropdown
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.green.shade200),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 4, offset: const Offset(0, 2))
                  ],
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedZone,
                    isExpanded: true,
                    icon: const Icon(Icons.arrow_drop_down, color: Colors.green),
                    items: _zones.map((String zone) {
                      return DropdownMenuItem<String>(
                        value: zone,
                        child: Text(zone, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      if (newValue != null) {
                        setState(() {
                          _selectedZone = newValue;
                        });
                      }
                    },
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // 3. Live Graphs
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                children: [
                  _buildLiveChartCard(
                    title: 'Soil Moisture (%)',
                    color: Colors.teal.shade500,
                    data: monitorState.moistureData,
                    minY: 0,
                    maxY: 100,
                  ),
                  _buildLiveChartCard(
                    title: 'Temperature (°C)',
                    color: Colors.orange.shade600,
                    data: monitorState.tempData,
                    minY: 10,
                    maxY: 40,
                  ),
                  _buildLiveChartCard(
                    title: 'pH Level',
                    color: Colors.green.shade600,
                    data: monitorState.phData,
                    minY: 0,
                    maxY: 14,
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLiveChartCard({
    required String title,
    required Color color,
    required List<FlSpot> data,
    required double minY,
    required double maxY,
  }) {
    // To make it slide, minX and maxX are bound to the data's current window
    final minX = data.first.x;
    final maxX = data.last.x;

    return Card(
      margin: const EdgeInsets.only(bottom: 20),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: Colors.grey.shade800)),
                // Show latest value dynamically
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    data.last.y.toStringAsFixed(1),
                    style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 160,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: true,
                    getDrawingHorizontalLine: (value) => FlLine(color: Colors.grey.withValues(alpha: 0.2), strokeWidth: 1),
                    getDrawingVerticalLine: (value) => FlLine(color: Colors.grey.withValues(alpha: 0.2), strokeWidth: 1),
                  ),
                  titlesData: FlTitlesData(
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)), // Hide X axis for cleaner ticker look
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                        getTitlesWidget: (value, meta) {
                          return Text(value.toInt().toString(), style: TextStyle(color: Colors.grey.shade600, fontSize: 12));
                        },
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  minX: minX,
                  maxX: maxX,
                  minY: minY,
                  maxY: maxY,
                  clipData: const FlClipData.all(), // Prevents line from drawing outside bounds during animation sliding
                  lineBarsData: [
                    LineChartBarData(
                      spots: data,
                      isCurved: true,
                      curveSmoothness: 0.35,
                      color: color,
                      barWidth: 3,
                      isStrokeCapRound: true,
                      dotData: const FlDotData(show: false), // Hide dots for smoother medical-monitor look
                      belowBarData: BarAreaData(
                        show: true,
                        color: color.withValues(alpha: 0.15),
                      ),
                    ),
                  ],
                ),
                duration: const Duration(milliseconds: 300), // Smooth transition duration
                curve: Curves.linear, // Linear curve perfectly matches a continuous sliding ticker
              ),
            ),
          ],
        ),
      ),
    );
  }
}
