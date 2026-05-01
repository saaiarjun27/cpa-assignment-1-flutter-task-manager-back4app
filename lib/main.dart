import 'package:flutter/material.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';
import 'login_screen.dart';
import 'task_screen.dart';
void main() async {
  // Required so Flutter can interact with native code before runApp
  WidgetsFlutterBinding.ensureInitialized();

  // Paste your keys from Back4App here
  const keyApplicationId = String.fromEnvironment('BACK4APP_APP_ID');
  const keyClientKey = String.fromEnvironment('BACK4APP_CLIENT_KEY');
  const keyParseServerUrl = 'https://parseapi.back4app.com';

  await Parse().initialize(keyApplicationId, keyParseServerUrl,
  clientKey: keyClientKey, autoSendSessionId: true);

  // Check if session exists before starting the app
  final bool isLoggedIn = await hasUserLogged();

  runApp(MyApp(isLoggedIn: isLoggedIn));
}

Future<bool> hasUserLogged() async {
  ParseUser? currentUser = await ParseUser.currentUser() as ParseUser?;
  return currentUser != null;
}

class MyApp extends StatelessWidget {
  final bool isLoggedIn;
  
  // Require the login status in the constructor
  const MyApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Task Manager',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      // Route dynamically based on session!
      home: isLoggedIn ? const TaskScreen() : const LoginScreen(), 
    );
  }
}