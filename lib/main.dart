import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppStyles {
  static final ThemeData themeData = ThemeData(
    primarySwatch: Colors.deepPurple,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: const Color(0xFF2C003E),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF4A006E),
      foregroundColor: Colors.white,
      centerTitle: true,
      titleTextStyle: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.2,
      ),
    ),
    cardTheme: CardThemeData(
      color: const Color(0xFF4A006E).withOpacity(0.7),
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF8A2BE2),
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        textStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.deepPurple.withOpacity(0.15),
      labelStyle: TextStyle(color: Colors.purple[100]),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF8A2BE2), width: 2),
      ),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      linearTrackColor: Colors.deepPurple[900],
      circularTrackColor: Colors.deepPurple[900],
    ),
    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: Colors.white),
      titleLarge: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
    ),
    dividerColor: Colors.deepPurple[300]!.withOpacity(0.3),
  );
}

class SemaphoreWidget extends StatelessWidget {
  final Color semaphoreColor;
  final int currentAforo;
  final int maxCapacity;
  final double percentage;

  const SemaphoreWidget({
    super.key,
    required this.semaphoreColor,
    required this.currentAforo,
    required this.maxCapacity,
    required this.percentage,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(
        side: BorderSide(color: semaphoreColor, width: 2),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Aforo: $currentAforo / $maxCapacity',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: percentage,
                      minHeight: 12,
                      backgroundColor: Colors.black26,
                      color: semaphoreColor,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 20),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.3),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  _buildLight(Colors.redAccent, semaphoreColor),
                  const SizedBox(height: 6),
                  _buildLight(Colors.amber, semaphoreColor),
                  const SizedBox(height: 6),
                  _buildLight(Colors.lightGreenAccent, semaphoreColor),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLight(Color lightColor, Color activeColor) {
    return CircleAvatar(
      radius: 12,
      backgroundColor:
          lightColor == activeColor ? activeColor : Colors.grey.withOpacity(0.3),
    );
  }
}

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Control de Aforo',
      theme: AppStyles.themeData,
      home: const AforoControlScreen(),
    );
  }
}

class AforoControlScreen extends StatefulWidget {
  const AforoControlScreen({super.key});

  @override
  State<AforoControlScreen> createState() => _AforoControlScreenState();
}

class _AforoControlScreenState extends State<AforoControlScreen> {
  final TextEditingController _capacityController = TextEditingController();
  final FocusNode _capacityFocusNode = FocusNode();

  int _maxCapacity = 100;
  int _currentAforo = 0;
  final List<Map<String, dynamic>> _history = [];

  @override
  void initState() {
    super.initState();
    _capacityController.text = _maxCapacity.toString();
  }

  @override
  void dispose() {
    _capacityController.dispose();
    _capacityFocusNode.dispose();
    super.dispose();
  }

  void _setCapacity() {
    setState(() {
      _maxCapacity = int.tryParse(_capacityController.text) ?? _maxCapacity;
      if (_currentAforo > _maxCapacity) {
        _currentAforo = _maxCapacity;
      }
    });
    _capacityFocusNode.unfocus();
  }

  void _updateAforo(int change) {
    final newAforo = _currentAforo + change;
    if (newAforo >= 0 && newAforo <= _maxCapacity) {
      setState(() {
        final action = change > 0 ? "Entraron" : "Salieron";
        final value = change > 0 ? "+$change" : "$change";
        _currentAforo = newAforo;
        _history.insert(0, {
          'text': "$action $value → Aforo: $_currentAforo/$_maxCapacity",
          'color': _getSemaphoreColor(),
        });
      });
    }
  }

  void _resetAforo() {
    setState(() {
      _currentAforo = 0;
      _history.insert(0, {
        'text': "Reinicio de aforo → Aforo: 0/$_maxCapacity",
        'color': _getSemaphoreColor(),
      });
    });
  }

  double get _occupancyPercentage =>
      _maxCapacity > 0 ? _currentAforo / _maxCapacity : 0.0;

  Color _getSemaphoreColor() {
    if (_occupancyPercentage >= 0.9) return Colors.redAccent;
    if (_occupancyPercentage >= 0.6) return Colors.amber;
    return Colors.lightGreenAccent;
  }

  @override
  Widget build(BuildContext context) {
    final percentage = _occupancyPercentage;
    final semaphoreColor = _getSemaphoreColor();

    return Scaffold(
      appBar: AppBar(title: const Text('Control de Aforo - Ferry Cozumel')),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                elevation: 0,
                color: Colors.transparent,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.network(
                    'https://www.civitatis.com/f/mexico/playa-del-carmen/ferry-cozumel-589x392.jpg',
                    height: 180,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => SizedBox(
                      height: 180,
                      child: Icon(
                        Icons.broken_image,
                        color: Colors.deepPurple[100],
                        size: 50,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _capacityController,
                          focusNode: _capacityFocusNode,
                          decoration:
                              const InputDecoration(labelText: 'Capacidad Máxima'),
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        onPressed: _setCapacity,
                        child: const Text('Aplicar'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              SemaphoreWidget(
                semaphoreColor: semaphoreColor,
                currentAforo: _currentAforo,
                maxCapacity: _maxCapacity,
                percentage: percentage,
              ),
              const SizedBox(height: 24),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                alignment: WrapAlignment.center,
                children: [
                  ElevatedButton(
                      onPressed: () => _updateAforo(1), child: const Text('+1')),
                  ElevatedButton(
                      onPressed: () => _updateAforo(2), child: const Text('+2')),
                  ElevatedButton(
                      onPressed: () => _updateAforo(5), child: const Text('+5')),
                  ElevatedButton(
                      onPressed: () => _updateAforo(-1), child: const Text('-1')),
                  ElevatedButton(
                      onPressed: () => _updateAforo(-5), child: const Text('-5')),
                  ElevatedButton(
                    onPressed: _resetAforo,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.purple[900],
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Reiniciar Aforo'),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                'Historial de Eventos',
                style: Theme.of(context).textTheme.titleLarge!.copyWith(
                      fontSize: 20,
                      color: Colors.white70,
                    ),
              ),
              const Divider(),
              const SizedBox(height: 8),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _history.length,
                itemBuilder: (context, index) {
                  final item = _history[index];
                  return Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: (item['color'] as Color).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                      border: Border(
                        left: BorderSide(
                          color: item['color'],
                          width: 4,
                        ),
                      ),
                    ),
                    child: Text(
                      item['text'],
                      style: const TextStyle(color: Colors.white70, fontSize: 15),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}