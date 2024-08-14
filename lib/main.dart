import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'Screens/loginPage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
      options: const FirebaseOptions(
          apiKey:  "AIzaSyDjGC1iSVWuJLoKHpcScV-Iw4p-RM-uDe8",
          appId: "1:1027977751981:android:b002b62e2d14845dd28524",
          projectId:   "quiz-app-dd6c7",
          storageBucket:  "quiz-app-dd6c7.appspot.com",
          messagingSenderId: '')
  );
  runApp(const MyApp());
}
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(

        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: LoginScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

