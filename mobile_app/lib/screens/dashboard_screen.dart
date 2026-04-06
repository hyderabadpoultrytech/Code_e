import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/dashboard_provider.dart';
import '../widgets/metric_card.dart';
import '../widgets/telemetry_chart.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PoultryGuard Pro'),
        elevation: 0,
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                builder: (BuildContext context) {
                  return Container(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ListTile(
                          leading: const Icon(Icons.refresh),
                          title: const Text('Refresh Data'),
                          onTap: () {
                            Navigator.pop(context);
                            // Assuming provider is in context: 
                            // Provider.of<DashboardProvider>(context, listen: false).refresh();
                          },
                        ),
                        ListTile(
                          leading: const Icon(Icons.info),
                          title: const Text('About PoultryGuard Pro'),
                          onTap: () {
                            Navigator.pop(context);
                          },
                        ),
                        ListTile(
                          leading: const Icon(Icons.close),
                          title: const Text('Close'),
                          onTap: () {
                            Navigator.pop(context);
                          },
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          )
        ],
      ),
      body: Consumer<DashboardProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.devices.isEmpty) {
            return const Center(child: Text("No devices found on the network."));
          }

          final latestTelemetry = provider.currentTelemetry.isNotEmpty ? provider.currentTelemetry.first : null;

          return RefreshIndicator(
            onRefresh: () async {
              // Forced refresh handled implicitly by the provider timer, but user can pull
            },
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Device Selector Header
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardTheme.color,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: provider.selectedDevice?.id,
                        isExpanded: true,
                        dropdownColor: const Color(0xFF1E1E1E),
                        onChanged: (String? newId) {
                          if (newId != null) {
                            final device = provider.devices.firstWhere((d) => d.id == newId);
                            provider.selectDevice(device);
                          }
                        },
                        items: provider.devices.map((device) {
                          return DropdownMenuItem<String>(
                            value: device.id,
                            child: Text(device.name ?? device.id),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // KPI Grid
                  GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 1.1,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      MetricCard(
                        title: 'Temperature',
                        value: latestTelemetry?.temperature.toStringAsFixed(1) ?? '--',
                        unit: '°C',
                        icon: Icons.thermostat,
                        color: Colors.orange,
                      ),
                      MetricCard(
                        title: 'Humidity',
                        value: latestTelemetry?.humidity.toStringAsFixed(1) ?? '--',
                        unit: '%',
                        icon: Icons.water_drop,
                        color: Colors.blueAccent,
                      ),
                      MetricCard(
                        title: 'Ammonia',
                        value: latestTelemetry?.ammoniaPpm.toStringAsFixed(1) ?? '--',
                        unit: 'PPM',
                        icon: Icons.air,
                        color: latestTelemetry != null && latestTelemetry.ammoniaPpm > 20 ? Colors.redAccent : Colors.amber,
                      ),
                      MetricCard(
                        title: 'Flock Stress',
                        value: latestTelemetry?.audioRms.toStringAsFixed(0) ?? '--',
                        unit: 'dB(A)',
                        icon: Icons.graphic_eq,
                        color: Colors.purpleAccent,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Charts
                  TelemetryChart(
                    data: provider.currentTelemetry,
                    title: "Temperature Trend",
                    metricSelector: (t) => t.temperature,
                    chartColor: Colors.orange,
                  ),
                  const SizedBox(height: 16),
                  TelemetryChart(
                    data: provider.currentTelemetry,
                    title: "Ammonia Levels Trend",
                    metricSelector: (t) => t.ammoniaPpm,
                    chartColor: Colors.amber,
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
