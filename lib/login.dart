import 'dart:convert'; // For decoding JSON responses from the backend
import 'package:flutter/material.dart'; // Flutter UI framework
import 'package:http/http.dart' as http; // For making HTTP requests
import 'config.dart'; // Backend URL

import 'game.dart'; // Game page to navigate to after successful login

void main() {
  runApp(MyApp()); // Entry point of the application
}

// The root of the application
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Login App', // App title
      theme: ThemeData(
        primaryColor: Colors.blueAccent, // Define a consistent theme color
        fontFamily: 'Roboto', // Define a default font
      ),
      home: LoginPage(), // Start with the login page
    );
  }
}

// The login page widget
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // Text controllers to manage the email and password input fields
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

  // Function to handle the login process
  Future<void> login() async {
    // Validate inputs before making the HTTP request
    if (!validateInputs()) return;

    try {
      // Make an HTTP POST request to the backend
      final response = await http.post(
        Uri.parse('$apiBaseUrl/login.php'),
        body: {
          'email': emailController.text.trim(),
          'password': passwordController.text.trim(),
        },
      );

      if (response.statusCode == 200) {
        // Parse the backend response
        final data = json.decode(response.body);

        if (data['status'] == 'success') {
          // Navigate to the game page on successful login
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => GamePage(userId: data['user_id'])),
          );
        } else {
          // Show an error message returned by the backend
          showError(data['message']);
        }
      } else {
        // Handle server errors
        showError('Server error: ${response.statusCode}');
      }
    } catch (e) {
      // Handle network errors or unexpected exceptions
      showError('An error occurred. Please try again later.');
    }
  }

  // Validate the email and password inputs
  bool validateInputs() {
    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(emailController.text.trim())) {
      showError('Invalid email format.');
      return false;
    }
    if (passwordController.text.trim().isEmpty) {
      showError('Password cannot be empty.');
      return false;
    }
    return true;
  }

  // Display error messages as SnackBars
  void showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: Colors.red,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // Set a clean white background
      appBar: AppBar(
        title: const Text(
          'Login',
          style: TextStyle(color: Colors.white), // App bar title style
        ),
        centerTitle: true, // Center the app bar title
        elevation: 0, // Remove the app bar shadow
        backgroundColor: Colors.blueAccent, // App bar background color
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0), // Add padding to the content
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, // Align items to the start
          children: [
            // Welcome text
            const Text(
              'Welcome Back!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.blueAccent,
              ),
            ),
            const SizedBox(height: 10), // Add spacing between elements
            Text(
              'Please enter your login details to continue.',
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
            const SizedBox(height: 30),

            // Email input field
            _buildInputField(
              controller: emailController,
              label: 'Email Address',
              icon: Icons.email,
            ),
            const SizedBox(height: 20),

            // Password input field
            _buildInputField(
              controller: passwordController,
              label: 'Password',
              icon: Icons.lock,
              isPassword: true,
            ),
            const SizedBox(height: 30),

            // Login button
            Center(
              child: ElevatedButton(
                onPressed: login,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent, // Button color
                  padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 30), // Button padding
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20), // Rounded corners
                  ),
                  textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                child: Text('Login'),
              ),
            ),  
            const SizedBox(height: 20),

            // Forgot password link
            Center(
              child: TextButton(
                onPressed: () {
                  showError('Forgot password functionality not implemented yet.');
                },
                child: const Text(
                  'Forgot Password?',
                  style: TextStyle(color: Colors.blueAccent),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Reusable function to create styled input fields
  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool isPassword = false,
  }) {
    return TextField(
      controller: controller, // Connect the input field to its controller
      obscureText: isPassword, // Hide text for password fields
      decoration: InputDecoration(
        labelText: label, // Label for the input field
        prefixIcon: Icon(icon, color: Colors.blueAccent), // Add an icon
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10), // Rounded corners
        ),
      ),
    );
  }
}
import 'dart:convert'; // For decoding JSON responses from the backend
import 'package:flutter/material.dart'; // Flutter UI framework
import 'package:http/http.dart' as http; // For making HTTP requests

import 'game.dart'; // Game page to navigate to after successful login

void main() {
  runApp(MyApp()); // Entry point of the application
}

// The root of the application
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Login App', // App title
      theme: ThemeData(
        primaryColor: Colors.blueAccent, // Define a consistent theme color
        fontFamily: 'Roboto', // Define a default font
      ),
      home: LoginPage(), // Start with the login page
    );
  }
}

// The login page widget
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // Text controllers to manage the email and password input fields
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

  // Function to handle the login process
  Future<void> login() async {
    // Validate inputs before making the HTTP request
    if (!validateInputs()) return;

    try {
      // Make an HTTP POST request to the backend
      final response = await http.post(
        Uri.parse('https://localhost/math game1/backend/login.php'), // Replace with your backend URL
        body: {
          'email': emailController.text.trim(),
          'password': passwordController.text.trim(),
        },
      );

      if (response.statusCode == 200) {
        // Parse the backend response
        final data = json.decode(response.body);

        if (data['status'] == 'success') {
          // Navigate to the game page on successful login
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => GamePage(userId: data['user_id'])),
          );
        } else {
          // Show an error message returned by the backend
          showError(data['message']);
        }
      } else {
        // Handle server errors
        showError('Server error: ${response.statusCode}');
      }
    } catch (e) {
      // Handle network errors or unexpected exceptions
      showError('An error occurred. Please try again later.');
    }
  }

  // Validate the email and password inputs
  bool validateInputs() {
    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(emailController.text.trim())) {
      showError('Invalid email format.');
      return false;
    }
    if (passwordController.text.trim().isEmpty) {
      showError('Password cannot be empty.');
      return false;
    }
    return true;
  }

  // Display error messages as SnackBars
  void showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: Colors.red,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // Set a clean white background
      appBar: AppBar(
        title: const Text(
          'Login',
          style: TextStyle(color: Colors.white), // App bar title style
        ),
        centerTitle: true, // Center the app bar title
        elevation: 0, // Remove the app bar shadow
        backgroundColor: Colors.blueAccent, // App bar background color
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0), // Add padding to the content
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, // Align items to the start
          children: [
            // Welcome text
            const Text(
              'Welcome Back!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.blueAccent,
              ),
            ),
            const SizedBox(height: 10), // Add spacing between elements
            Text(
              'Please enter your login details to continue.',
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
            const SizedBox(height: 30),

            // Email input field
            _buildInputField(
              controller: emailController,
              label: 'Email Address',
              icon: Icons.email,
            ),
            const SizedBox(height: 20),

            // Password input field
            _buildInputField(
              controller: passwordController,
              label: 'Password',
              icon: Icons.lock,
              isPassword: true,
            ),
            const SizedBox(height: 30),

            // Login button
            Center(
              child: ElevatedButton(
                onPressed: login,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent, // Button color
                  padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 30), // Button padding
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20), // Rounded corners
                  ),
                  textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                child: Text('Login'),
              ),
            ),  
            const SizedBox(height: 20),

            // Forgot password link
            Center(
              child: TextButton(
                onPressed: () {
                  showError('Forgot password functionality not implemented yet.');
                },
                child: const Text(
                  'Forgot Password?',
                  style: TextStyle(color: Colors.blueAccent),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Reusable function to create styled input fields
  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool isPassword = false,
  }) {
    return TextField(
      controller: controller, // Connect the input field to its controller
      obscureText: isPassword, // Hide text for password fields
      decoration: InputDecoration(
        labelText: label, // Label for the input field
        prefixIcon: Icon(icon, color: Colors.blueAccent), // Add an icon
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10), // Rounded corners
        ),
      ),
    );
  }
}
