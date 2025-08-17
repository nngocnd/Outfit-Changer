import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'bloc/outfit_bloc.dart';
import 'services/api_service.dart';
import 'home_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Cung cấp BLoC cho toàn bộ ứng dụng
    return BlocProvider(
      create: (context) => OutfitBloc(
        ApiService('https://614f8e5d2c96.ngrok-free.app/'),
      ),
      child: MaterialApp(
        title: 'Outfit Changer',
        theme: ThemeData(primarySwatch: Colors.blue),
        debugShowCheckedModeBanner: false, 
        home: const HomeScreen(),
      ),
    );
  }
}