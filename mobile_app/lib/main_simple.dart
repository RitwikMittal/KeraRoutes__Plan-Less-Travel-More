// mobile_app/lib/main_simple.dart
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

import 'core/services/api_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize API service
  await ApiService.initialize();
  
  runApp(const SimpleTestApp());
}

class SimpleTestApp extends StatelessWidget {
  const SimpleTestApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KeraRoutes Simple Test',
      theme: ThemeData(
        primarySwatch: Colors.green,
      ),
      home: const SimpleTestScreen(),
    );
  }
}

class SimpleTestScreen extends StatefulWidget {
  const SimpleTestScreen({Key? key}) : super(key: key);

  @override
  State<SimpleTestScreen> createState() => _SimpleTestScreenState();
}

class _SimpleTestScreenState extends State<SimpleTestScreen> {
  String _apiStatus = 'Testing...';

  @override
  void initState() {
    super.initState();
    _testApiConnection();
  }

  Future<void> _testApiConnection() async {
    try {
      // Test API connection
      final response = await ApiService.testConnection();
      setState(() {
        _apiStatus = 'API Connected: $response';
      });
    } catch (e) {
      setState(() {
        _apiStatus = 'API Error: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('KeraRoutes API Test'),
        backgroundColor: Colors.green,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'API Status:',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(_apiStatus),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _testApiConnection,
              child: const Text('Test API Again'),
            ),
            const SizedBox(height: 20),
            Text(
              'Platform: ${kIsWeb ? "Web" : "Mobile"}',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            Text(
              'API Base URL: ${ApiService.baseUrl}',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}
