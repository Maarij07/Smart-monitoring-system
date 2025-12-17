import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'splash_screen.dart';

void main() {
  runApp(const SmartEnvironmentMonitorApp());
}

class SmartEnvironmentMonitorApp extends StatefulWidget {
  const SmartEnvironmentMonitorApp({super.key});

  @override
  State<SmartEnvironmentMonitorApp> createState() => _SmartEnvironmentMonitorAppState();
}

class _SmartEnvironmentMonitorAppState extends State<SmartEnvironmentMonitorApp> {
  bool _showSplash = true;

  void _onSplashFinished() {
    setState(() {
      _showSplash = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Environment Monitor',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF5F5F5),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
      ),
      home: _showSplash 
        ? SplashScreen(onSplashFinished: _onSplashFinished)
        : const SmartEnvironmentMonitor(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class SmartEnvironmentMonitor extends StatefulWidget {
  const SmartEnvironmentMonitor({super.key});

  @override
  State<SmartEnvironmentMonitor> createState() => _SmartEnvironmentMonitorState();
}

class _SmartEnvironmentMonitorState extends State<SmartEnvironmentMonitor> {
  // Connection state simulation
  ConnectionState _connectionState = ConnectionState.connecting;
  
  // Data for the chart
  List<FlSpot> _temperatureData = [];
  List<FlSpot> _humidityData = [];
  int _dataPointIndex = 0;
  
  // LED state
  bool _ledState = false;
  
  // Timer for simulating data updates
  late Timer _dataTimer;
  late Timer _connectionTimer;

  @override
  void initState() {
    super.initState();
    _initializeSimulation();
  }

  void _initializeSimulation() {
    // Simulate connection state changes
    _connectionTimer = Timer(const Duration(seconds: 2), () {
      setState(() {
        _connectionState = ConnectionState.connected;
      });
    });
    
    // Start data simulation
    _dataTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _generateSensorData();
    });
  }

  void _generateSensorData() {
    setState(() {
      double temperature;
      double humidity;
      
      // Generate more consistent temperature data with smaller fluctuations
      if (_temperatureData.isEmpty) {
        // Initial temperature between 22-24°C
        temperature = 22 + Random().nextDouble() * 2;
      } else {
        // Small fluctuations around the last value (±0.5°C)
        double lastTemp = _temperatureData.last.y;
        double change = (Random().nextDouble() - 0.5) * 1.0; // ±0.5°C change
        temperature = lastTemp + change;
        
        // Keep within reasonable bounds (20-26°C)
        if (temperature < 20) temperature = 20;
        if (temperature > 26) temperature = 26;
      }
      
      // Generate more consistent humidity data
      if (_humidityData.isEmpty) {
        // Initial humidity between 40-50%
        humidity = 40 + Random().nextDouble() * 10;
      } else {
        // Small fluctuations around the last value (±2%)
        double lastHumidity = _humidityData.last.y;
        double change = (Random().nextDouble() - 0.5) * 4.0; // ±2% change
        humidity = lastHumidity + change;
        
        // Keep within reasonable bounds (35-60%)
        if (humidity < 35) humidity = 35;
        if (humidity > 60) humidity = 60;
      }
      
      // Add new data points
      _temperatureData.add(FlSpot(_dataPointIndex.toDouble(), temperature));
      _humidityData.add(FlSpot(_dataPointIndex.toDouble(), humidity));
      
      // Maintain only the last 20 data points
      if (_temperatureData.length > 20) {
        _temperatureData.removeAt(0);
        _humidityData.removeAt(0);
        
        // Adjust x values to maintain continuity
        for (int i = 0; i < _temperatureData.length; i++) {
          _temperatureData[i] = FlSpot(i.toDouble(), _temperatureData[i].y);
          _humidityData[i] = FlSpot(i.toDouble(), _humidityData[i].y);
        }
      }
      
      _dataPointIndex++;
    });
  }

  void _simulateDisconnect() {
    setState(() {
      _connectionState = ConnectionState.disconnected;
    });
    
    // Simulate reconnect after 3 seconds
    Future.delayed(const Duration(seconds: 3), () {
      setState(() {
        _connectionState = ConnectionState.connecting;
      });
      
      Future.delayed(const Duration(seconds: 2), () {
        setState(() {
          _connectionState = ConnectionState.connected;
        });
      });
    });
  }

  void _toggleLed() {
    setState(() {
      _ledState = !_ledState;
    });
  }

  @override
  void dispose() {
    _dataTimer.cancel();
    _connectionTimer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Smart Environment Monitor'),
        elevation: 2,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Dashboard header
              const Text(
                'ENVIRONMENT DASHBOARD',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Real-time Monitoring',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 24),
              
              // Connection Status Card
              _buildConnectionStatusCard(),
              
              const SizedBox(height: 20),
              
              // Real-time chart
              _buildChart(),
              
              const SizedBox(height: 20),
              
              // Sensor data cards
              _buildSensorDataCards(),
              
              const SizedBox(height: 20),
              
              // Command Control Section
              _buildCommandControl(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildConnectionStatusCard() {
    IconData icon;
    String statusText;
    Color statusColor;
    
    switch (_connectionState) {
      case ConnectionState.connecting:
        icon = Icons.sync;
        statusText = 'Connecting';
        statusColor = Colors.grey;
        break;
      case ConnectionState.connected:
        icon = Icons.check_circle;
        statusText = 'Connected';
        statusColor = Colors.green;
        break;
      case ConnectionState.disconnected:
        icon = Icons.error;
        statusText = 'Disconnected';
        statusColor = Colors.red;
        break;
      default:
        icon = Icons.help;
        statusText = 'Error';
        statusColor = Colors.orange;
    }
    
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: statusColor, size: 24),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Connection Status',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                statusText,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: statusColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChart() {
    return Container(
      height: 300,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Temperature (°C)',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              Icon(Icons.show_chart, color: Colors.grey),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: LineChart(
              LineChartData(
                lineBarsData: [
                  LineChartBarData(
                    spots: _temperatureData,
                    isCurved: true,
                    color: Colors.black,
                    barWidth: 3,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      color: Colors.black.withOpacity(0.1),
                    ),
                    showingIndicators: List.generate(_temperatureData.length, (index) => index),
                  ),
                ],
                minX: 0,
                maxX: _temperatureData.isNotEmpty 
                    ? max(_temperatureData.last.x, 19) 
                    : 19,
                minY: 18,
                maxY: 30,
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 5,
                  getDrawingHorizontalLine: (value) {
                    return FlLine(
                      color: const Color(0xFFE0E0E0),
                      strokeWidth: 1,
                    );
                  },
                ),
                titlesData: FlTitlesData(
                  show: true,
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      interval: 2,
                      getTitlesWidget: (value, meta) {
                        return Text('${value.toInt()}');
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                      interval: 5,
                      getTitlesWidget: (value, meta) {
                        return Text('${value.toInt()}°');
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(
                  show: false,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSensorDataCards() {
    // Get current temperature and humidity values
    double currentTemp = _temperatureData.isNotEmpty 
        ? _temperatureData.last.y 
        : 0.0;
    double currentHumidity = _humidityData.isNotEmpty 
        ? _humidityData.last.y 
        : 0.0;
    
    return Row(
      children: [
        // Temperature card
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(20),
            margin: const EdgeInsets.only(right: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.thermostat, color: Colors.black, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Temperature',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  '${currentTemp.toStringAsFixed(1)}°C',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Current value',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        ),
        // Humidity card
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(20),
            margin: const EdgeInsets.only(left: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.water_drop, color: Colors.black, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Humidity',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  '${currentHumidity.toStringAsFixed(1)}%',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Current value',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCommandControl() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Device Control',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: _toggleLed,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Toggle LED',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFf5f5f5),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'LED Status:',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.black,
                  ),
                ),
                Text(
                  _ledState ? 'ON' : 'OFF',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: _ledState ? Colors.green : Colors.grey,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Optional disconnect button for testing
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _simulateDisconnect,
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.red),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Simulate Disconnection',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.red,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

enum ConnectionState {
  connecting,
  connected,
  disconnected,
  error,
}