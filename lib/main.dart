import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'gateway_provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'dart:math' as math;

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => GatewayProvider()),
      ],
      child: const TSenseApp(),
    ),
  );
}

const bgColor = Color(0xFF1B2431);
const sidebarColor = Color(0xFF151D27);
const cardColor = Color(0xFF232C3A);
const accentColor = Color(0xFF38BFA7);

class TSenseApp extends StatelessWidget {
  const TSenseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'T-Sense Gateway',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      darkTheme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: bgColor,
        primaryColor: accentColor,
      ),
      home: const DashboardScreen(),
    );
  }
}

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth > 800) {
            return const DesktopLayout();
          } else {
            return const MobileLayout();
          }
        },
      ),
    );
  }
}

class DesktopLayout extends StatelessWidget {
  const DesktopLayout({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
           width: 250,
           color: sidebarColor,
           child: Column(
              children: [
                const SizedBox(height: 24),
                _buildSidebarItem(Icons.dashboard, "Dashboard", true, null),
                _buildSidebarItem(Icons.devices, "Devices", false, null),
                _buildSidebarItem(Icons.notifications_none, "Alerts", false, null),
                _buildSidebarItem(Icons.settings, "Settings", false, () => _showSettingsModal(context)),
              ],
           )
         ),
        Expanded(
          child: Column(
            children: [
              Container(
                height: 70,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                   children: [
                      IconButton(icon: const Icon(Icons.menu, color: Colors.grey), onPressed: (){}),
                      Row(
                        children: const [
                          Icon(Icons.notifications_none, color: Colors.grey),
                          SizedBox(width: 16),
                          Text("User", style: TextStyle(color: Colors.grey)),
                          SizedBox(width: 8),
                          CircleAvatar(radius: 16, backgroundColor: Colors.grey, child: Icon(Icons.person, color: Colors.white, size: 20)),
                        ]
                      )
                   ],
                ),
              ),
              Expanded(
                child: Padding(
                   padding: const EdgeInsets.all(24.0),
                   child: Row(
                     crossAxisAlignment: CrossAxisAlignment.start,
                     children: [
                       Expanded(
                         flex: 4,
                         child: Column(
                           children: [
                             const Expanded(flex: 3, child: GaugeCard()),
                             const SizedBox(height: 16),
                             const StatusCard(),
                           ],
                         ),
                       ),
                       const SizedBox(width: 24),
                       const Expanded(
                         flex: 6,
                         child: TrendCard(),
                       ),
                     ],
                   ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSidebarItem(IconData icon, String label, bool isActive, VoidCallback? onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        decoration: BoxDecoration(
          color: isActive ? Colors.white.withOpacity(0.05) : Colors.transparent,
          border: isActive ? const Border(left: BorderSide(color: accentColor, width: 4)) : null,
        ),
        child: Row(
          children: [
            Icon(icon, color: isActive ? accentColor : Colors.grey, size: 20),
            const SizedBox(width: 16),
            Text(label, style: TextStyle(color: isActive ? Colors.white : Colors.grey, fontWeight: isActive ? FontWeight.bold : FontWeight.normal)),
          ],
        )
      )
    );
  }
}

class MobileLayout extends StatelessWidget {
   const MobileLayout({super.key});

   @override
   Widget build(BuildContext context) {
      return Scaffold(
         appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            title: const Text("T-SENSE", style: TextStyle(color: Colors.white)),
            centerTitle: true,
            actions: [
               IconButton(icon: const Icon(Icons.settings), onPressed: () => _showSettingsModal(context))
            ],
         ),
         body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
               children: [
                  const Expanded(
                     flex: 4,
                     child: SimpleTempCard(),
                  ),
                  const SizedBox(height: 16),
                  const MobileStatusBanner(),
                  const SizedBox(height: 16),
                  const Expanded(
                     flex: 5,
                     child: TrendCard(),
                  ),
               ],
            ),
         ),
         bottomNavigationBar: BottomNavigationBar(
            backgroundColor: sidebarColor,
            selectedItemColor: accentColor,
            unselectedItemColor: Colors.grey,
            items: const [
               BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
               BottomNavigationBarItem(icon: Icon(Icons.history), label: "History"),
               BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
            ],
         ),
      );
   }
}

class GaugeCard extends StatelessWidget {
  const GaugeCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<GatewayProvider>(builder: (context, gateway, child) {
       String tempStr = gateway.currentData?.temperature.toStringAsFixed(1) ?? '--.-';
       double tempVal = gateway.currentData?.temperature ?? 0;
       double progress = (tempVal.clamp(0, 50)) / 50.0;
       return Container(
          decoration: BoxDecoration(
             color: cardColor,
             borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
             mainAxisAlignment: MainAxisAlignment.center,
             children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: CustomPaint(
                       painter: GaugePainter(progress: progress, color: accentColor),
                       child: Center(
                          child: Text("$tempStr°C", style: const TextStyle(fontSize: 42, fontWeight: FontWeight.bold, color: Colors.white)),
                       )
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.only(bottom: 24.0),
                  child: Text("CURRENT TEMPERATURE", style: TextStyle(color: Colors.grey, letterSpacing: 1.2, fontSize: 12, fontWeight: FontWeight.w500)),
                )
             ],
          )
       );
    });
  }
}

class SimpleTempCard extends StatelessWidget {
  const SimpleTempCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<GatewayProvider>(builder: (context, gateway, child) {
       String tempStr = gateway.currentData?.temperature.toStringAsFixed(1) ?? '--.-';
       return Container(
          width: double.infinity,
          decoration: BoxDecoration(
             color: cardColor,
             borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
             mainAxisAlignment: MainAxisAlignment.center,
             children: [
                Text("$tempStr°C", style: const TextStyle(fontSize: 64, fontWeight: FontWeight.bold, color: Colors.white)),
                const SizedBox(height: 8),
                const Text("Temp. (Celsius)", style: TextStyle(color: Colors.grey, fontSize: 16)),
             ],
          )
       );
    });
  }
}

class StatusCard extends StatelessWidget {
  const StatusCard({super.key});

  @override
  Widget build(BuildContext context) {
   return Consumer<GatewayProvider>(builder: (context, gateway, child) {
      bool isConnected = gateway.state == GatewayState.connected;
      String statusText = isConnected ? "CONNECTED" : "DISCONNECTED";
      Color statusColor = isConnected ? accentColor : Colors.redAccent;
      return GestureDetector(
         onTap: () {
            if (isConnected) gateway.disconnect();
            else gateway.connect();
         },
         child: Container(
            height: 80,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            decoration: BoxDecoration(
               color: cardColor,
               borderRadius: BorderRadius.circular(16)
            ),
            child: Row(
               children: [
                  Container(
                     decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.2),
                        shape: BoxShape.circle,
                     ),
                     padding: const EdgeInsets.all(8),
                     child: Icon(isConnected ? Icons.check : Icons.close, color: statusColor, size: 24),
                  ),
                  const SizedBox(width: 16),
                  Column(
                     mainAxisAlignment: MainAxisAlignment.center,
                     crossAxisAlignment: CrossAxisAlignment.start,
                     children: [
                        const Text("SENSOR STATUS:", style: TextStyle(color: Colors.grey, fontSize: 12)),
                        Text(statusText, style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 16)),
                     ],
                  ),
                  const Spacer(),
                  const Icon(Icons.chevron_right, color: Colors.grey),
               ],
            ),
         ),
      );
   });
  }
}

class MobileStatusBanner extends StatelessWidget {
  const MobileStatusBanner({super.key});

  @override
  Widget build(BuildContext context) {
   return Consumer<GatewayProvider>(builder: (context, gateway, child) {
      bool isConnected = gateway.state == GatewayState.connected;
      String statusText = isConnected ? "SENSOR: CONNECTED" : "SENSOR: DISCONNECTED";
      Color sColor = isConnected ? accentColor : Colors.redAccent;
      return GestureDetector(
         onTap: () {
            if (isConnected) gateway.disconnect();
            else gateway.connect();
         },
         child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
            decoration: BoxDecoration(
               color: const Color(0xFF1E353F),
               borderRadius: BorderRadius.circular(16),
               border: Border.all(color: sColor.withOpacity(0.5))
            ),
            child: Row(
               mainAxisAlignment: MainAxisAlignment.center,
               children: [
                  Container(
                     decoration: BoxDecoration(
                        color: sColor,
                        shape: BoxShape.circle,
                     ),
                     padding: const EdgeInsets.all(4),
                     child: Icon(isConnected ? Icons.check : Icons.close, color: Colors.white, size: 16),
                  ),
                  const SizedBox(width: 12),
                  Text(statusText, style: TextStyle(color: sColor, fontWeight: FontWeight.bold, fontSize: 16)),
               ],
            ),
         ),
      );
   });
  }
}

class TrendCard extends StatelessWidget {
  const TrendCard({super.key});

  @override
  Widget build(BuildContext context) {
   return Consumer<GatewayProvider>(builder: (context, gateway, child) {
      List<FlSpot> spots = [];
      if (gateway.history.isNotEmpty) {
         for (int i = 0; i < gateway.history.length; i++) {
            spots.add(FlSpot(i.toDouble(), gateway.history[i].temperature));
         }
      } else {
         spots.add(const FlSpot(0, 0));
      }

      return Container(
         padding: const EdgeInsets.all(24),
         decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(16),
         ),
         child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
               Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                     const Text("24H TREND", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                     Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                           color: bgColor,
                           borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                           children: const [
                              Text("Halt", style: TextStyle(color: Colors.grey, fontSize: 12)),
                              Icon(Icons.keyboard_arrow_down, color: Colors.grey, size: 16),
                           ],
                        ),
                     )
                  ],
               ),
               const SizedBox(height: 24),
               Expanded(
                  child: LineChart(
                     LineChartData(
                        gridData: FlGridData(
                           show: true,
                           drawVerticalLine: false,
                           getDrawingHorizontalLine: (value) => FlLine(color: Colors.white.withOpacity(0.05), strokeWidth: 1),
                        ),
                        titlesData: FlTitlesData(
                           show: true,
                           topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                           rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                           bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                 showTitles: true,
                                 interval: 10,
                                 getTitlesWidget: (value, meta) {
                                    int val = value.toInt();
                                    if (val < 0 || val >= gateway.history.length || val % 10 != 0) {
                                       return const SizedBox.shrink();
                                    }
                                    final ts = gateway.history[val].timestamp;
                                    final hh = ts.hour.toString().padLeft(2, '0');
                                    final mm = ts.minute.toString().padLeft(2, '0');
                                    return Padding(
                                       padding: const EdgeInsets.only(top: 8.0),
                                       child: Text("$hh:$mm", style: const TextStyle(color: Colors.grey, fontSize: 10)),
                                    );
                                 },
                                 reservedSize: 22,
                              ),
                           ),
                           leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                 showTitles: true,
                                 getTitlesWidget: (value, meta) {
                                    return Text("${value.toInt()}°C", style: const TextStyle(color: Colors.grey, fontSize: 10));
                                 },
                                 reservedSize: 32,
                              ),
                           ),
                        ),
                        borderData: FlBorderData(show: false),
                        lineBarsData: [
                           LineChartBarData(
                              spots: spots,
                              isCurved: true,
                              color: accentColor,
                              barWidth: 3,
                              isStrokeCapRound: true,
                              dotData: const FlDotData(show: false),
                              belowBarData: BarAreaData(
                                 show: true,
                                 gradient: LinearGradient(
                                    colors: [
                                       accentColor.withOpacity(0.3),
                                       accentColor.withOpacity(0.0),
                                    ],
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                 ),
                              ),
                           ),
                        ],
                     ),
                  ),
               ),
            ],
         ),
      );
   });
  }
}

class GaugePainter extends CustomPainter {
  final double progress;
  final Color color;

  GaugePainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    Paint backgroundPaint = Paint()
      ..color = Colors.white.withOpacity(0.05)
      ..strokeWidth = 20
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    Paint progressPaint = Paint()
      ..color = color
      ..strokeWidth = 20
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    Offset center = Offset(size.width / 2, size.height / 2);
    double radius = math.min(size.width / 2, size.height / 2) - 10;

    double startAngle = math.pi * 0.8;
    double sweepAngle = math.pi * 1.4;

    canvas.drawArc(Rect.fromCircle(center: center, radius: radius), startAngle, sweepAngle, false, backgroundPaint);
    canvas.drawArc(Rect.fromCircle(center: center, radius: radius), startAngle, sweepAngle * progress, false, progressPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

void _showSettingsModal(BuildContext context) {
      showModalBottomSheet(
         context: context,
         backgroundColor: const Color(0xFF2D2D2D),
         shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
         builder: (ctx) {
            return Consumer<GatewayProvider>(
               builder: (context, gateway, child) {
                  return Padding(
                     padding: const EdgeInsets.all(24.0),
                     child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                           const Text("Connection Settings", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                           const SizedBox(height: 8),
                           const Text("Select how you want to connect to the ESP32 Gateway.", style: TextStyle(color: Colors.grey, fontSize: 12)),
                           const SizedBox(height: 24),
                           
                           Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                 _buildModeButton(gateway, ConnectionType.simulated, "Simulated", Icons.science),
                                 _buildModeButton(gateway, ConnectionType.wifi, "ESP32 Wi-Fi", Icons.wifi),
                                 _buildModeButton(gateway, ConnectionType.serial, "USB Serial", Icons.usb),
                              ],
                           ),
                           
                           const SizedBox(height: 24),
                           
                           if (gateway.type == ConnectionType.wifi) ...[
                              _IpAddressField(gateway: gateway),
                           ],
                           
                           const SizedBox(height: 24),
                           
                           SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                 style: ElevatedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(vertical: 16),
                                    backgroundColor: accentColor,
                                 ),
                                 onPressed: () {
                                    gateway.connect();
                                    Navigator.pop(context);
                                 },
                                 child: Text(gateway.state == GatewayState.connected ? "RECONNECT" : "CONNECT TO GATEWAY", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                              )
                           )
                        ],
                     ),
                  );
               }
            );
         }
      );
}

class _IpAddressField extends StatefulWidget {
   final GatewayProvider gateway;
   const _IpAddressField({required this.gateway});

   @override
   State<_IpAddressField> createState() => _IpAddressFieldState();
}

class _IpAddressFieldState extends State<_IpAddressField> {
   late final TextEditingController _controller;

   @override
   void initState() {
      super.initState();
      _controller = TextEditingController(text: widget.gateway.ipAddress);
   }

   @override
   void dispose() {
      _controller.dispose();
      super.dispose();
   }

   @override
   Widget build(BuildContext context) {
      return TextField(
         controller: _controller,
         keyboardType: TextInputType.url,
         decoration: const InputDecoration(
            labelText: 'ESP32 SoftAP IP Address',
            border: OutlineInputBorder(),
         ),
         onChanged: (val) => widget.gateway.setIpAddress(val),
      );
   }
}

Widget _buildModeButton(GatewayProvider gateway, ConnectionType type, String label, IconData icon) {
     bool isActive = gateway.type == type;
     return InkWell(
        onTap: () => gateway.setConnectionType(type),
        child: Container(
           padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
           decoration: BoxDecoration(
              color: isActive ? accentColor.withOpacity(0.2) : Colors.transparent,
              border: Border.all(color: isActive ? accentColor : Colors.grey.withOpacity(0.3)),
              borderRadius: BorderRadius.circular(12),
           ),
           child: Column(
              children: [
                 Icon(icon, color: isActive ? accentColor : Colors.grey),
                 const SizedBox(height: 4),
                 Text(label, style: TextStyle(color: isActive ? Colors.white : Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)),
              ],
           ),
        ),
     );
}
