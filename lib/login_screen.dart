import 'package:flutter/material.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';
import 'task_screen.dart';
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _emailController = TextEditingController();
  
  bool isLoginMode = true; // Toggle between Login and Sign Up
  bool isLoading = false;

  void showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: Colors.red,
    ));
  }

  void showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: Colors.green,
    ));
  }

  Future<void> authenticate() async {
    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();
    final email = _emailController.text.trim();

    if (username.isEmpty || password.isEmpty || (!isLoginMode && email.isEmpty)) {
      showError("Please fill in all fields");
      return;
    }

    setState(() => isLoading = true);

    if (isLoginMode) {
      // --- LOGIN LOGIC ---
      final user = ParseUser(username, password, null);
      var response = await user.login();

      // This is the crucial fix for Flutter Web:
      // Ensure the widget is still active before doing ANY UI updates.
      if (!mounted) return; 

      if (response.success) {
        // 1. Show the success message
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Logged in successfully!"), backgroundColor: Colors.green)
        );
        
        // 2. Force the navigation instantly
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const TaskScreen()),
        );
      } else {
        showError(response.error!.message);
        setState(() => isLoading = false);
      }
    } else {
      // --- SIGN UP LOGIC ---
      if (!email.endsWith('@bits.edu')) {
        showError("You must use a valid student email ID (@bits.edu)");
        setState(() => isLoading = false);
        return;
      }

      final user = ParseUser(username, password, email);
      var response = await user.signUp();

      if (!mounted) return; 

      if (response.success) {
        showSuccess("Registered successfully! You can now log in.");
        setState(() {
          isLoginMode = true; // Switch back to login view
          isLoading = false;
        });
      } else {
        showError(response.error!.message);
        setState(() => isLoading = false);
      }
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(isLoginMode ? "Student Login" : "Student Register")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: _usernameController,
              decoration: const InputDecoration(labelText: "Username"),
            ),
            const SizedBox(height: 10),
            if (!isLoginMode) ...[
              TextField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: "Student Email ID"),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 10),
            ],
            TextField(
              controller: _passwordController,
              decoration: const InputDecoration(labelText: "Password"),
              obscureText: true,
            ),
            const SizedBox(height: 20),
            isLoading
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: authenticate,
                    child: Text(isLoginMode ? "Login" : "Register"),
                  ),
            TextButton(
              onPressed: () {
                setState(() {
                  isLoginMode = !isLoginMode;
                });
              },
              child: Text(isLoginMode
                  ? "Don't have an account? Register"
                  : "Already have an account? Login"),
            )
          ],
        ),
      ),
    );
  }
}