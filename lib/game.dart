import 'dart:convert'; // For encoding/decoding JSON
import 'package:flutter/material.dart'; // For Flutter UI components
import 'dart:math'; // For generating random numbers
import 'package:http/http.dart' as http; // For HTTP requests
import 'config.dart'; // Backend URL

class GamePage extends StatefulWidget {
  final String userId; // User ID passed from the login page

  const GamePage({Key? key, required this.userId}) : super(key: key);

  @override
  _GamePageState createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  // Variables to manage game state
  String selectedOperation = 'Addition'; // Default operation
  String selectedLevel = 'Level 1'; // Default level
  String equationText = ''; // Generated math equation
  int correctAnswer = 0; // Correct answer for the equation
  TextEditingController answerController = TextEditingController(); // User input controller
  String message = ''; // Feedback message for the user
  int equationCount = 0; // Count of equations shown to the user
  bool answerChecked = false; // Whether the user's answer has been checked

  @override
  void initState() {
    super.initState();
    generateEquation(); // Generate the first equation on page load
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Math Game - User: ${widget.userId}'), // Display user ID in the title
        backgroundColor: Colors.blueAccent,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blueAccent, Colors.white], // Background gradient
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Text(
                'Challenge Yourself!',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 20),

              // Dropdown for selecting level
              _buildDropdown(
                label: 'Select Level',
                value: selectedLevel,
                items: ['Level 1', 'Level 2'],
                onChanged: (String? newValue) {
                  setState(() {
                    selectedLevel = newValue!;
                    generateEquation(); // Regenerate equation on level change
                  });
                },
              ),
              const SizedBox(height: 20),

              // Dropdown for selecting operation
              _buildDropdown(
                label: 'Select Operation',
                value: selectedOperation,
                items: ['Addition', 'Multiplication', 'Division'],
                onChanged: (String? newValue) {
                  setState(() {
                    selectedOperation = newValue!;
                    generateEquation(); // Regenerate equation on operation change
                  });
                },
              ),
              const SizedBox(height: 30),

              // Display the generated equation
              Text(
                equationText,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),

              // Input field for the user's answer
              TextField(
                controller: answerController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Your Answer',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Check Answer button
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    checkAnswer(); // Check the user's answer
                    answerChecked = true;
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 30),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                child: const Text('Check Answer'),
              ),
              const SizedBox(height: 10),

              // Next Equation button
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    nextEquation(); // Move to the next equation
                    answerChecked = false;
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 30),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                child: const Text('Next'),
              ),
              const SizedBox(height: 20),

              // Feedback message
              Text(
                message,
                style: TextStyle(
                  fontSize: 18,
                  color: answerChecked && message.contains('Correct')
                      ? Colors.green
                      : Colors.red,
                ),
              ),
              const SizedBox(height: 30),

              // View Score button
              ElevatedButton(
                onPressed: viewScore,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 30),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                child: const Text('View Score'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Generate a math equation based on the selected level and operation
  void generateEquation() {
    Random random = Random();
    int operand1 = random.nextInt(10);
    int operand2 = random.nextInt(10);

    if (selectedLevel == 'Level 1') {
      correctAnswer = operand1 + operand2;
      equationText = '$operand1 + $operand2 = ?';
    } else {
      int operand3 = random.nextInt(10);
      correctAnswer = operand1 + operand2 + operand3;
      equationText = '$operand1 + $operand2 + $operand3 = ?';
    }
  }

  // Check the user's answer and send data to the backend
  void checkAnswer() async {
    int userAnswer = int.tryParse(answerController.text.trim()) ?? 0;

    // Prepare data to send to the backend
    Map<String, dynamic> requestData = {
      'userId': widget.userId,
      'equation': equationText,
      'userAnswer': userAnswer.toString(),
      'correct': userAnswer == correctAnswer,
    };

    try {
      final response = await http.post(
        Uri.parse('$apiBaseUrl/save_question.php'),
        body: json.encode(requestData),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        if (responseData['status'] == 'success') {
          message = 'Correct!';
        } else {
          message = 'Failed to save result.';
        }
      } else {
        message = 'Server error: ${response.statusCode}';
      }
    } catch (e) {
      message = 'An error occurred. Please try again.';
    }

    setState(() {});
  }

  // Generate the next equation
  void nextEquation() {
    if (equationCount < 15) {
      equationCount++;
      generateEquation();
      answerController.clear(); // Clear the input field
      message = ''; // Reset feedback message
    } else {
      message = 'You have completed all the equations!';
    }
  }

  // Show a dialog with the score summary
  void viewScore() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Score Summary'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Total Equations Completed: $equationCount'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  // Reusable widget for dropdown menus
  Widget _buildDropdown({
    required String label,
    required String value,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        DropdownButton<String>(
          value: value,
          isExpanded: true,
          onChanged: onChanged,
          items: items.map<DropdownMenuItem<String>>((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Text(value),
            );
          }).toList(),
        ),
      ],
    );
  }
}
import 'dart:convert'; // For encoding/decoding JSON
import 'package:flutter/material.dart'; // For Flutter UI components
import 'dart:math'; // For generating random numbers
import 'package:http/http.dart' as http; // For HTTP requests

class GamePage extends StatefulWidget {
  final String userId; // User ID passed from the login page

  const GamePage({Key? key, required this.userId}) : super(key: key);

  @override
  _GamePageState createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  // Variables to manage game state
  String selectedOperation = 'Addition'; // Default operation
  String selectedLevel = 'Level 1'; // Default level
  String equationText = ''; // Generated math equation
  int correctAnswer = 0; // Correct answer for the equation
  TextEditingController answerController = TextEditingController(); // User input controller
  String message = ''; // Feedback message for the user
  int equationCount = 0; // Count of equations shown to the user
  bool answerChecked = false; // Whether the user's answer has been checked

  @override
  void initState() {
    super.initState();
    generateEquation(); // Generate the first equation on page load
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Math Game - User: ${widget.userId}'), // Display user ID in the title
        backgroundColor: Colors.blueAccent,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blueAccent, Colors.white], // Background gradient
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Text(
                'Challenge Yourself!',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 20),

              // Dropdown for selecting level
              _buildDropdown(
                label: 'Select Level',
                value: selectedLevel,
                items: ['Level 1', 'Level 2'],
                onChanged: (String? newValue) {
                  setState(() {
                    selectedLevel = newValue!;
                    generateEquation(); // Regenerate equation on level change
                  });
                },
              ),
              const SizedBox(height: 20),

              // Dropdown for selecting operation
              _buildDropdown(
                label: 'Select Operation',
                value: selectedOperation,
                items: ['Addition', 'Multiplication', 'Division'],
                onChanged: (String? newValue) {
                  setState(() {
                    selectedOperation = newValue!;
                    generateEquation(); // Regenerate equation on operation change
                  });
                },
              ),
              const SizedBox(height: 30),

              // Display the generated equation
              Text(
                equationText,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),

              // Input field for the user's answer
              TextField(
                controller: answerController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Your Answer',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Check Answer button
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    checkAnswer(); // Check the user's answer
                    answerChecked = true;
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 30),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                child: const Text('Check Answer'),
              ),
              const SizedBox(height: 10),

              // Next Equation button
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    nextEquation(); // Move to the next equation
                    answerChecked = false;
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 30),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                child: const Text('Next'),
              ),
              const SizedBox(height: 20),

              // Feedback message
              Text(
                message,
                style: TextStyle(
                  fontSize: 18,
                  color: answerChecked && message.contains('Correct')
                      ? Colors.green
                      : Colors.red,
                ),
              ),
              const SizedBox(height: 30),

              // View Score button
              ElevatedButton(
                onPressed: viewScore,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 30),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                child: const Text('View Score'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Generate a math equation based on the selected level and operation
  void generateEquation() {
    Random random = Random();
    int operand1 = random.nextInt(10);
    int operand2 = random.nextInt(10);

    if (selectedLevel == 'Level 1') {
      correctAnswer = operand1 + operand2;
      equationText = '$operand1 + $operand2 = ?';
    } else {
      int operand3 = random.nextInt(10);
      correctAnswer = operand1 + operand2 + operand3;
      equationText = '$operand1 + $operand2 + $operand3 = ?';
    }
  }

  // Check the user's answer and send data to the backend
  void checkAnswer() async {
    int userAnswer = int.tryParse(answerController.text.trim()) ?? 0;

    // Prepare data to send to the backend
    Map<String, dynamic> requestData = {
      'userId': widget.userId,
      'equation': equationText,
      'userAnswer': userAnswer.toString(),
      'correct': userAnswer == correctAnswer,
    };

    try {
      final response = await http.post(
        Uri.parse('http://localhost/math game1/backend/save_question.php'), 
        body: json.encode(requestData),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        if (responseData['status'] == 'success') {
          message = 'Correct!';
        } else {
          message = 'Failed to save result.';
        }
      } else {
        message = 'Server error: ${response.statusCode}';
      }
    } catch (e) {
      message = 'An error occurred. Please try again.';
    }

    setState(() {});
  }

  // Generate the next equation
  void nextEquation() {
    if (equationCount < 15) {
      equationCount++;
      generateEquation();
      answerController.clear(); // Clear the input field
      message = ''; // Reset feedback message
    } else {
      message = 'You have completed all the equations!';
    }
  }

  // Show a dialog with the score summary
  void viewScore() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Score Summary'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Total Equations Completed: $equationCount'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  // Reusable widget for dropdown menus
  Widget _buildDropdown({
    required String label,
    required String value,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        DropdownButton<String>(
          value: value,
          isExpanded: true,
          onChanged: onChanged,
          items: items.map<DropdownMenuItem<String>>((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Text(value),
            );
          }).toList(),
        ),
      ],
    );
  }
}
