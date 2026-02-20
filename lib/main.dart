import 'package:flutter/material.dart';
import 'dart:async'; // Auto-Hunger Timer

//Tomachi Egere

void main() {
  runApp(MaterialApp(
    home: DigitalPetApp(),
  ));
}

class DigitalPetApp extends StatefulWidget {
  const DigitalPetApp({super.key});

  @override
  _DigitalPetAppState createState() => _DigitalPetAppState();
}

class _DigitalPetAppState extends State<DigitalPetApp> {
  String petName = "Your Pet";
  int happinessLevel = 50;
  int hungerLevel = 50;

  // Energy Level Logic
  int _energyLevel = 100;

  // Name Customization
  final TextEditingController _nameController = TextEditingController();

  // Auto-Hunger Timer
  Timer? _hungerTimer;

  // Win/Loss Logic - track time happiness > 80
  Timer? _winTimer;
  int _happySeconds = 0;
  bool _gameOver = false;
  bool _gameWon = false;

  // Activity Selection
  String _selectedActivity = 'Run';
  final List<String> _activities = ['Run', 'Sleep', 'Dance', 'Swim'];

  @override
  void initState() {
    super.initState();

    // Auto-Hunger Timer: increase hunger every 30 seconds
    _hungerTimer = Timer.periodic(Duration(seconds: 30), (timer) {
      if (!_gameOver && !_gameWon) {
        setState(() {
          _updateHunger();
        });
      }
    });

    // Win/Loss Logic: track happiness > 80 for 3 minutes (180 seconds)
    _winTimer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (_gameOver || _gameWon) return;
      setState(() {
        if (happinessLevel > 80) {
          _happySeconds++;
          if (_happySeconds >= 180) {
            _gameWon = true;
            _showWinDialog();
          }
        } else {
          _happySeconds = 0; // reset if happiness drops
        }

        // Loss condition: hunger == 100 AND happiness <= 10
        if (hungerLevel >= 100 && happinessLevel <= 10) {
          _gameOver = true;
          _showGameOverDialog();
        }
      });
    });
  }

  @override
  void dispose() {
    _hungerTimer?.cancel();
    _winTimer?.cancel();
    _nameController.dispose();
    super.dispose();
  }

  // Win/Loss Logic - show win dialog
  void _showWinDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: Text('You Win!'),
        content: Text('Your pet has been happy for 3 minutes!'),
        actions: [
          TextButton(
            onPressed: () { Navigator.pop(context); _resetGame(); },
            child: Text('Play Again'),
          ),
        ],
      ),
    );
  }

  // Win/Loss Logic - show game over dialog
  void _showGameOverDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: Text('Game Over'),
        content: Text('Your pet is starving and miserable!'),
        actions: [
          TextButton(
            onPressed: () { Navigator.pop(context); _resetGame(); },
            child: Text('Try Again'),
          ),
        ],
      ),
    );
  }

  void _resetGame() {
    setState(() {
      happinessLevel = 50;
      hungerLevel = 50;
      _energyLevel = 100;
      _happySeconds = 0;
      _gameOver = false;
      _gameWon = false;
    });
  }

  void _playWithPet() {
    setState(() {
      happinessLevel += 10;
      _updateHunger();
      _energyLevel = (_energyLevel - 10).clamp(0, 100);
    });
  }

  void _feedPet() {
    setState(() {
      hungerLevel -= 10;
      _updateHappiness();
    });
  }

  void _updateHappiness() {
    if (hungerLevel < 30) {
      happinessLevel -= 20;
    } else {
      happinessLevel += 10;
    }
  }

  void _updateHunger() {
    setState(() {
      hungerLevel += 5;
      if (hungerLevel > 100) {
        hungerLevel = 100;
        happinessLevel -= 20;
      }
    });
  }

  void _doActivity() {
    setState(() {
      switch (_selectedActivity) {
        case 'Run':
          happinessLevel = (happinessLevel + 8).clamp(0, 100);
          _energyLevel = (_energyLevel - 20).clamp(0, 100); 
          _updateHunger();
          break;
        case 'Sleep':
          _energyLevel = (_energyLevel + 30).clamp(0, 100); 
          happinessLevel = (happinessLevel + 5).clamp(0, 100);
          break;
        case 'Dance':
          happinessLevel = (happinessLevel + 15).clamp(0, 100);
          _energyLevel = (_energyLevel - 15).clamp(0, 100); 
          _updateHunger();
          break;
        case 'Swim':
          happinessLevel = (happinessLevel + 10).clamp(0, 100);
          _energyLevel = (_energyLevel - 10).clamp(0, 100); 
          _updateHunger();
          break;
      }
    });
  }

  // Dynamic color change: color based on happiness level
 Color _moodColor(double happinessLevel) {
  if (happinessLevel > 70) {
    return Colors.green;
  } else if (happinessLevel >= 30) {
    return Colors.yellow;
  } else {
    return Colors.red;
  }
}

  // Mood Indicator: return mood text and emoji
  String _getMoodText() {
    if (happinessLevel > 70) return 'Happy';
    if (happinessLevel >= 30) return 'Neutral';
    return 'Unhappy';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Digital Pet'),
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[

              // Name Customization: text field and button to set pet name
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32.0),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _nameController,
                        decoration: InputDecoration(
                          labelText: 'Enter pet name',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () {
                        // Name Customization: update pet name on button press
                        if (_nameController.text.trim().isNotEmpty) {
                          setState(() {
                            petName = _nameController.text.trim();
                          });
                          _nameController.clear();
                        }
                      },
                      child: Text('Set Name'),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 16.0),
              
              // In your build method:
              ColorFiltered(
                colorFilter: ColorFilter.mode(
                  _moodColor(happinessLevel.toDouble()),
                  BlendMode.modulate,
                ),
                child: Image.asset('assets/pet_image.png'),
              ),

              SizedBox(height: 8.0),

              // Mood Indicator: display mood text and emoji
              Text(
                _getMoodText(),
                style: TextStyle(fontSize: 22.0, fontWeight: FontWeight.bold),
              ),

              SizedBox(height: 8.0),

              // Win/Loss Logic: show happy time progress toward win
              Text(
                'Happy time: ${_happySeconds}s / 180s',
                style: TextStyle(fontSize: 14.0, color: Colors.grey),
              ),

              SizedBox(height: 8.0),

              Text('Name: $petName', style: TextStyle(fontSize: 20.0)),
              SizedBox(height: 16.0),
              Text('Happiness Level: $happinessLevel', style: TextStyle(fontSize: 20.0)),
              SizedBox(height: 16.0),
              Text('Hunger Level: $hungerLevel', style: TextStyle(fontSize: 20.0)),
              SizedBox(height: 8.0),

              // Energy Level Logic: display current energy level
              Text('Energy Level: $_energyLevel', style: TextStyle(fontSize: 20.0)),

              SizedBox(height: 32.0),

              ElevatedButton(
              onPressed: _playWithPet,
              child: Text('Play with Your Pet'),
            ),
            SizedBox(height: 16.0),
            ElevatedButton(
              onPressed: _feedPet,
              child: Text('Feed Your Pet'),
            ),

              SizedBox(height: 24.0),

              // Activity Selection: dropdown menu for specific activities
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    DropdownButton<String>(
                      value: _selectedActivity,
                      items: _activities.map((activity) {
                        return DropdownMenuItem(
                          value: activity,
                          child: Text(activity),
                        );
                      }).toList(),
                      onChanged: (value) {
                        // Activity Selection: update selected activity
                        setState(() { _selectedActivity = value!; });
                      },
                    ),
                    SizedBox(width: 16),
                    ElevatedButton(
                      onPressed: _gameOver || _gameWon ? null : _doActivity,
                      child: Text('Do Activity'),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 16.0),
            ],
          ),
        ),
      ),
    );
  }
}