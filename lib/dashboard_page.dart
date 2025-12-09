import 'package:flutter/material.dart';
import 'ble_scanner_page.dart';
import 'pre_workout.dart';

class WorkoutOptionsPage extends StatelessWidget {
  const WorkoutOptionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // White background
      appBar: AppBar(
        title: const Text('Workout Options'),
        backgroundColor: Colors.deepPurpleAccent,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 🏋️ Dumbbell icon
            const Icon(
              Icons.fitness_center,
              color: Colors.deepPurpleAccent,
              size: 80,
            ),
            const SizedBox(height: 40),

            // 🔹 Pre-Workout Videos Button
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.deepPurpleAccent,
                padding: const EdgeInsets.symmetric(
                  horizontal: 60,
                  vertical: 16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: Colors.deepPurpleAccent),
                ),
              ),
              onPressed: () {
                // TODO: Navigate to Pre-Workout Videos Page
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const PreWorkoutVideosPage(),
                  ),
                );
              },
              child: const Text(
                'Pre-Workout Videos',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),

            const SizedBox(height: 20),

            // 🔹 Connect Dumbbell Button
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.deepPurpleAccent,
                padding: const EdgeInsets.symmetric(
                  horizontal: 60,
                  vertical: 16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: Colors.deepPurpleAccent),
                ),
              ),
              onPressed: () {
                // TODO: Navigate to Bluetooth connection page
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const BleScannerPage(),
                  ),
                );
              },
              child: const Text(
                'Connect Dumbbell',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
