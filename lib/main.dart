import 'dart:convert'; // For JSON encoding/decoding
import 'login.dart'; // Import the LoginPage widget
import 'package:flutter/material.dart'; // For UI components
import 'package:http/http.dart' as http; // For HTTP requests
import 'config.dart'; // Backend URL

void main() {
  runApp(const MyApp()); // Entry point of the application.
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Registration App', // App title
      theme: ThemeData(
        primaryColor: Colors.blueAccent, // Primary color for the app
        fontFamily: 'Roboto', // Default font for the app
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20), // Rounded button style
            ),
            padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 30), // Padding for buttons
            textStyle: const TextStyle(fontSize: 18), // Text size for buttons
          ),
        ),
      ),
      home: const RegisterPage(), // Start with the registration page
    );
  }
}

// Stateful widget for the Registration Page
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  _RegisterPageState createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  // Text controllers to manage input fields
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  // List to display registered users locally (not persistent)
  final List<Map<String, dynamic>> users = [];

  // Function to handle user registration
  Future<void> register() async {
    // Validate inputs before making a request
    if (!validateInputs()) return;

    try {
      // Make an HTTP POST request to the backend
      final response = await http.post(
        Uri.parse('$apiBaseUrl/register.php'),
        body: {
          'name': nameController.text.trim(),
          'email': emailController.text.trim(),
          'password': passwordController.text.trim(),
        },
      );

      // Handle the response
      if (response.statusCode == 200) {
        Map<String, dynamic> data = json.decode(response.body);

        if (data['status'] == 'success') {
          // Show success message
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Registration successful!'),
            backgroundColor: Colors.green,
          ));

          // Add the new user to the local list
          setState(() {
            users.add({
              'name': nameController.text,
              'email': emailController.text,
            });
          });

          // Clear input fields
          nameController.clear();
          emailController.clear();
          passwordController.clear();
        } else {
          // Show error message from the backend
          showError('Registration failed: ${data['message']}');
        }
      } else {
        // Handle server errors
        showError('Server error: ${response.statusCode}');
      }
    } catch (e) {
      // Handle network or unexpected errors
      showError('An error occurred. Please try again later.');
    }
  }

  // Function to validate input fields
  bool validateInputs() {
    if (nameController.text.trim().isEmpty) {
      showError('Name cannot be empty.');
      return false;
    }
    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+\$').hasMatch(emailController.text.trim())) {
      showError('Invalid email format.');
      return false;
    }
    if (passwordController.text.trim().length < 6) {
      showError('Password must be at least 6 characters long.');
      return false;
    }
    return true; // All validations passed
  }

  // Function to show error messages as SnackBars
  void showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: Colors.red,
    ));
  }

  // Navigate to the Login Page
  void navigateToLoginPage() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // Background color
      appBar: AppBar(
        title: const Text('Register', style: TextStyle(color: Colors.white)),
        centerTitle: true, // Center the title
        elevation: 0, // Remove shadow under the app bar
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0), // Add padding around the content
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, // Align items to the start
          children: [
            // Header text
            const Text(
              'Create your account',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.blueAccent,
              ),
            ),
            const SizedBox(height: 10), // Add spacing
            Text(
              'Let’s get you started by filling in the details below.',
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
            const SizedBox(height: 30),

            // Input field for full name
            _buildInputField(
              controller: nameController,
              label: 'Full Name',
              icon: Icons.person,
            ),
            const SizedBox(height: 20),

            // Input field for email
            _buildInputField(
              controller: emailController,
              label: 'Email Address',
              icon: Icons.email,
            ),
            const SizedBox(height: 20),

            // Input field for password
            _buildInputField(
              controller: passwordController,
              label: 'Password',
              icon: Icons.lock,
              isPassword: true,
            ),
            const SizedBox(height: 30),

            // Register button
            Center(
              child: ElevatedButton(
                onPressed: register,
                child: const Text('Register'),
              ),
            ),
            const SizedBox(height: 20),

            // Login link
            Center(
              child: TextButton(
                onPressed: navigateToLoginPage,
                child: const Text(
                  'Already have an account? Login',
                  style: TextStyle(color: Colors.blueAccent),
                ),
              ),
            ),
            const SizedBox(height: 30),

            // Registered users section
            const Text(
              'Registered Users',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            users.isNotEmpty
                ? ListView.builder(
                    shrinkWrap: true, // Only take up the required space
                    physics: const NeverScrollableScrollPhysics(), // Prevent scrolling
                    itemCount: users.length,
                    itemBuilder: (context, index) {
                      return Card(
                        elevation: 2, // Add shadow
                        margin: const EdgeInsets.symmetric(vertical: 5), // Add vertical spacing
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.blueAccent,
                            child: Text(
                              users[index]['name'][0].toUpperCase(), // Show the first letter of the name
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                          title: Text(users[index]['name']), // Show user name
                          subtitle: Text(users[index]['email']), // Show user email
                        ),
                      );
                    },
                  )
                : Text(
                    'No users registered yet.',
                    style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                  ),
          ],
        ),
      ),
    );
  }

  // Function to build input fields
  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool isPassword = false,
  }) {
    return TextField(
      controller: controller, // Controller for the input field
      obscureText: isPassword, // Hide text for password fields
      decoration: InputDecoration(
        labelText: label, // Label text
        prefixIcon: Icon(icon, color: Colors.blueAccent), // Icon for the input field
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10), // Rounded corners
        ),
      ),
    );
  }
}
import 'dart:convert'; // For JSON encoding/decoding
import 'login.dart'; // Import the LoginPage widget
import 'package:flutter/material.dart'; // For UI components
import 'package:http/http.dart' as http; // For HTTP requests

void main() {
  runApp(const MyApp()); // Entry point of the application.
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Registration App', // App title
      theme: ThemeData(
        primaryColor: Colors.blueAccent, // Primary color for the app
        fontFamily: 'Roboto', // Default font for the app
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20), // Rounded button style
            ),
            padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 30), // Padding for buttons
            textStyle: const TextStyle(fontSize: 18), // Text size for buttons
          ),
        ),
      ),
      home: const RegisterPage(), // Start with the registration page
    );
  }
}

// Stateful widget for the Registration Page
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  _RegisterPageState createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  // Text controllers to manage input fields
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  // List to display registered users locally (not persistent)
  final List<Map<String, dynamic>> users = [];

  // Function to handle user registration
  Future<void> register() async {
    // Validate inputs before making a request
    if (!validateInputs()) return;

    try {
      // Make an HTTP POST request to the backend
      final response = await http.post(
        Uri.parse('https://localhost/math game1/backend/register.php'), 
        body: {
          'name': nameController.text.trim(),
          'email': emailController.text.trim(),
          'password': passwordController.text.trim(),
        },
      );

      // Handle the response
      if (response.statusCode == 200) {
        Map<String, dynamic> data = json.decode(response.body);

        if (data['status'] == 'success') {
          // Show success message
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Registration successful!'),
            backgroundColor: Colors.green,
          ));

          // Add the new user to the local list
          setState(() {
            users.add({
              'name': nameController.text,
              'email': emailController.text,
            });
          });

          // Clear input fields
          nameController.clear();
          emailController.clear();
          passwordController.clear();
        } else {
          // Show error message from the backend
          showError('Registration failed: ${data['message']}');
        }
      } else {
        // Handle server errors
        showError('Server error: ${response.statusCode}');
      }
    } catch (e) {
      // Handle network or unexpected errors
      showError('An error occurred. Please try again later.');
    }
  }

  // Function to validate input fields
  bool validateInputs() {
    if (nameController.text.trim().isEmpty) {
      showError('Name cannot be empty.');
      return false;
    }
    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+\$').hasMatch(emailController.text.trim())) {
      showError('Invalid email format.');
      return false;
    }
    if (passwordController.text.trim().length < 6) {
      showError('Password must be at least 6 characters long.');
      return false;
    }
    return true; // All validations passed
  }

  // Function to show error messages as SnackBars
  void showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: Colors.red,
    ));
  }

  // Navigate to the Login Page
  void navigateToLoginPage() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // Background color
      appBar: AppBar(
        title: const Text('Register', style: TextStyle(color: Colors.white)),
        centerTitle: true, // Center the title
        elevation: 0, // Remove shadow under the app bar
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0), // Add padding around the content
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, // Align items to the start
          children: [
            // Header text
            const Text(
              'Create your account',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.blueAccent,
              ),
            ),
            const SizedBox(height: 10), // Add spacing
            Text(
              'Let’s get you started by filling in the details below.',
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
            const SizedBox(height: 30),

            // Input field for full name
            _buildInputField(
              controller: nameController,
              label: 'Full Name',
              icon: Icons.person,
            ),
            const SizedBox(height: 20),

            // Input field for email
            _buildInputField(
              controller: emailController,
              label: 'Email Address',
              icon: Icons.email,
            ),
            const SizedBox(height: 20),

            // Input field for password
            _buildInputField(
              controller: passwordController,
              label: 'Password',
              icon: Icons.lock,
              isPassword: true,
            ),
            const SizedBox(height: 30),

            // Register button
            Center(
              child: ElevatedButton(
                onPressed: register,
                child: const Text('Register'),
              ),
            ),
            const SizedBox(height: 20),

            // Login link
            Center(
              child: TextButton(
                onPressed: navigateToLoginPage,
                child: const Text(
                  'Already have an account? Login',
                  style: TextStyle(color: Colors.blueAccent),
                ),
              ),
            ),
            const SizedBox(height: 30),

            // Registered users section
            const Text(
              'Registered Users',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            users.isNotEmpty
                ? ListView.builder(
                    shrinkWrap: true, // Only take up the required space
                    physics: const NeverScrollableScrollPhysics(), // Prevent scrolling
                    itemCount: users.length,
                    itemBuilder: (context, index) {
                      return Card(
                        elevation: 2, // Add shadow
                        margin: const EdgeInsets.symmetric(vertical: 5), // Add vertical spacing
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.blueAccent,
                            child: Text(
                              users[index]['name'][0].toUpperCase(), // Show the first letter of the name
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                          title: Text(users[index]['name']), // Show user name
                          subtitle: Text(users[index]['email']), // Show user email
                        ),
                      );
                    },
                  )
                : Text(
                    'No users registered yet.',
                    style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                  ),
          ],
        ),
      ),
    );
  }

  // Function to build input fields
  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool isPassword = false,
  }) {
    return TextField(
      controller: controller, // Controller for the input field
      obscureText: isPassword, // Hide text for password fields
      decoration: InputDecoration(
        labelText: label, // Label text
        prefixIcon: Icon(icon, color: Colors.blueAccent), // Icon for the input field
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10), // Rounded corners
        ),
      ),
    );
  }
}
