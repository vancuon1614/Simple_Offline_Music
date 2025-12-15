import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/home_screen.dart';
import 'providers/audio_provider.dart';
import 'providers/playlist_provider.dart'; // <--- QUAN TRỌNG: Phải import dòng này
import 'services/audio_player_service.dart';
import 'services/storage_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Khởi tạo các Service
  final audioPlayerService = AudioPlayerService();
  final storageService = StorageService();

  runApp(
    MultiProvider(
      providers: [
        // 2. Cung cấp AudioProvider (Dùng lại biến service đã tạo ở trên để hết lỗi unused)
        ChangeNotifierProvider(
          create: (_) => AudioProvider(audioPlayerService, storageService),
        ),

        // 3. Cung cấp PlaylistProvider (Thêm mới vào đây)
        ChangeNotifierProvider(create: (_) => PlaylistProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Simple Offline Music',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: const Color(0xFF191414),
        brightness: Brightness.dark,
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
