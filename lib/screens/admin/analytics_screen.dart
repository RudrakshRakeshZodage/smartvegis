import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../../services/firestore_service.dart';
import '../../models/user_model.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 1200),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('System Overview', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            
            // Real Data Streams
            StreamBuilder<List<UserModel>>(
              stream: Provider.of<FirestoreService>(context, listen: false).getAllUsers(),
              builder: (context, userSnap) {
                final users = userSnap.data ?? [];
                final userCount = users.where((u) => u.role == 'user').length;
                final vendorCount = users.where((u) => u.role == 'vendor').length;
                
                return Row(
                  children: [
                    _buildStatCard('Users', '$userCount', Colors.blue),
                    const SizedBox(width: 16),
                    _buildStatCard('Vendors', '$vendorCount', Colors.orange),
                  ],
                );
              }
            ),
            
            const SizedBox(height: 16),
            
            Row(
              children: [
                _buildStatCard('Orders', '8', Colors.green), // Mock for now
                const SizedBox(width: 16),
                StreamBuilder<List<Map<String, dynamic>>>(
                  stream: Provider.of<FirestoreService>(context, listen: false).getComplaints(),
                  builder: (context, compSnap) {
                    final count = compSnap.data?.length ?? 0;
                    return _buildStatCard('Complaints', '$count', Colors.red);
                  }
                ),
              ],
            ),
            const SizedBox(height: 32),
            
            // Pie Chart Section
            const Text('User Distribution', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            StreamBuilder<List<UserModel>>(
              stream: Provider.of<FirestoreService>(context, listen: false).getAllUsers(),
              builder: (context, userSnap) {
                if (!userSnap.hasData) return const SizedBox(height: 200, child: Center(child: CircularProgressIndicator()));
                
                final users = userSnap.data!;
                final total = users.length;
                if (total == 0) return const Text('No users found');

                final userCount = users.where((u) => u.role == 'user').length;
                final vendorCount = users.where((u) => u.role == 'vendor').length;
                final adminCount = users.where((u) => u.role == 'admin').length;
                
                final userPct = (userCount / total) * 100;
                final vendorPct = (vendorCount / total) * 100;
                final adminPct = (adminCount / total) * 100;

                return Column(
                  children: [
                    SizedBox(
                      height: 200,
                      child: PieChart(
                        PieChartData(
                          sectionsSpace: 0,
                          centerSpaceRadius: 40,
                          sections: [
                            if (userCount > 0)
                              PieChartSectionData(
                                color: Colors.blue, 
                                value: userPct, 
                                title: '${userPct.toStringAsFixed(1)}%', 
                                radius: 50, 
                                titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)
                              ),
                            if (vendorCount > 0)
                              PieChartSectionData(
                                color: Colors.orange, 
                                value: vendorPct, 
                                title: '${vendorPct.toStringAsFixed(1)}%', 
                                radius: 50, 
                                titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)
                              ),
                            if (adminCount > 0)
                              PieChartSectionData(
                                color: Colors.red, 
                                value: adminPct, 
                                title: '${adminPct.toStringAsFixed(1)}%', 
                                radius: 50, 
                                titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildLegendIndicator(Colors.blue, 'Users ($userCount)'),
                        const SizedBox(width: 10),
                        _buildLegendIndicator(Colors.orange, 'Vendors ($vendorCount)'),
                        const SizedBox(width: 10),
                        _buildLegendIndicator(Colors.red, 'Admin ($adminCount)'),
                      ],
                    ),
                  ],
                );
              }
            ),

            const SizedBox(height: 32),
            const Text('Weekly Orders Trend', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            
            // Bar Chart Section
            AspectRatio(
              aspectRatio: 1.5,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: 20,
                  barTouchData: BarTouchData(enabled: false),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (double value, TitleMeta meta) {
                          const style = TextStyle(color: Colors.blueGrey, fontWeight: FontWeight.bold, fontSize: 14);
                          String text;
                          switch (value.toInt()) {
                            case 0: text = 'Mn'; break;
                            case 1: text = 'Tu'; break;
                            case 2: text = 'Wd'; break;
                            case 3: text = 'Th'; break;
                            case 4: text = 'Fr'; break;
                            case 5: text = 'St'; break;
                            case 6: text = 'Sn'; break;
                            default: text = '';
                          }
                          return SideTitleWidget(axisSide: meta.axisSide, child: Text(text, style: style));
                        },
                      ),
                    ),
                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  barGroups: [
                    BarChartGroupData(x: 0, barRods: [BarChartRodData(toY: 8, color: Colors.lightBlue, width: 16)]),
                    BarChartGroupData(x: 1, barRods: [BarChartRodData(toY: 10, color: Colors.lightBlue, width: 16)]),
                    BarChartGroupData(x: 2, barRods: [BarChartRodData(toY: 14, color: Colors.blue, width: 16)]),
                    BarChartGroupData(x: 3, barRods: [BarChartRodData(toY: 15, color: Colors.blue, width: 16)]),
                    BarChartGroupData(x: 4, barRods: [BarChartRodData(toY: 13, color: Colors.blue, width: 16)]),
                    BarChartGroupData(x: 5, barRods: [BarChartRodData(toY: 18, color: Colors.blueAccent, width: 16)]),
                    BarChartGroupData(x: 6, barRods: [BarChartRodData(toY: 12, color: Colors.lightBlue, width: 16)]),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
        ),
      );
  }

  Widget _buildLegendIndicator(Color color, String text) {
      return Row(children: [
          Container(width: 12, height: 12, color: color),
          const SizedBox(width: 4),
          Text(text, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ]);
  }

  Widget _buildStatCard(String title, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}


