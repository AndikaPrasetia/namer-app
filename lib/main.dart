import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'models/app_state.dart';
import 'screen/home.dart';

// fungsi ini hanya memberi tahu Flutter untuk
// menjalankan aplikasi yang ditentukan pada MyApp.
void main() {
  runApp(const MyApp());
}

// Kode pada MyApp menyusun keseluruhan aplikasi.
// Kode ini membuat status seluruh aplikasi,
// memberi nama aplikasi, menentukan tema visual,
// dan mengatur widget "home"—titik awal aplikasi Anda.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // Widget adalah elemen tempat Anda membangun setiap aplikasi Flutter.
  @override
  Widget build(BuildContext context) {
    // Status/State dibuat dan disediakan untuk seluruh aplikasi-
    // menggunakan ChangeNotifierProvider. Hal ini memungkinkan widget-
    // mana pun pada aplikasi untuk mendapatkan status.

    // MyAppState disediakan untuk seluruh widget dalam aplikasi
    // menggunakan ChangeNotifierProvider. Hal ini memungkinkan widget mana pun
    // yang berada di dalam subtree ini (yaitu seluruh aplikasi) untuk mengakses status.
    return ChangeNotifierProvider(
      create: (context) => MyAppState(),
      child: MaterialApp(
        title: 'Namer App',
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.greenAccent),
        ),
        home: const MyHomePage(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

