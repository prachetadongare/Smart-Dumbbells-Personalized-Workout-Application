import 'package:flutter/material.dart';
import 'package:dumbbells/goal_select.dart'; // ✅ Ensure path is correct

class WeightSelectionPage extends StatefulWidget {
  const WeightSelectionPage({super.key});

  @override
  State<WeightSelectionPage> createState() => _WeightSelectionPageState();
}

class _WeightSelectionPageState extends State<WeightSelectionPage> {
  double _selectedWeight = 54;

  void _onNext() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Weight selected: ${_selectedWeight.toInt()} kg")),
    );

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const GoalSelectionPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // ✅ Dark theme
      body: Stack(
        children: [
          /// Background Image (dimmed)
          Positioned.fill(
            child: Opacity(
              opacity: 0.15,
              child: Image.asset('lib/images/fitness4.jpg', fit: BoxFit.cover),
            ),
          ),

          /// Foreground Content
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// Back Arrow
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),

                  const SizedBox(height: 20),

                  /// Title
                  const Text(
                    "What's your weight?",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "You can always change this later",
                    style: TextStyle(color: Colors.white70, fontSize: 15),
                  ),

                  const SizedBox(height: 60),

                  /// Weight Display
                  Center(
                    child: Text(
                      "${_selectedWeight.toInt()} kg",
                      style: const TextStyle(
                        color: Colors.deepPurpleAccent,
                        fontSize: 54,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),

                  /// Horizontal Slider (styled)
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: Colors.deepPurpleAccent,
                      inactiveTrackColor: Colors.deepPurpleAccent.withValues(
                        alpha: 0.2,
                      ),
                      trackHeight: 5.0,
                      thumbColor: Colors.deepPurpleAccent,
                      overlayColor: Colors.deepPurpleAccent.withValues(
                        alpha: 0.15,
                      ),
                      thumbShape: const RoundSliderThumbShape(
                        enabledThumbRadius: 12.0,
                      ),
                      overlayShape: const RoundSliderOverlayShape(
                        overlayRadius: 24.0,
                      ),
                    ),
                    child: Slider(
                      min: 30,
                      max: 150,
                      divisions: 120,
                      value: _selectedWeight,
                      onChanged: (value) {
                        setState(() {
                          _selectedWeight = value;
                        });
                      },
                    ),
                  ),

                  const Spacer(),

                  /// Floating Next Button
                  ElevatedButton(
                    onPressed: _onNext,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurpleAccent,
                      minimumSize: const Size(double.infinity, 55),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      shadowColor: Colors.deepPurpleAccent.withValues(
                        alpha: .5,
                      ),
                      elevation: 10,
                    ),
                    child: const Text(
                      "Next",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
