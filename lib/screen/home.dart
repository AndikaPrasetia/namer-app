import 'package:flutter/material.dart';
import 'favorite.dart';
import 'generator.dart';


class MyHomePage extends StatefulWidget {
  // tanpa constructor ini dart akan memberikan warning:
  //  Constructors for public widgets should have a named 'key' parameter.
  // setelah di berikan constructor tambahkan const ketika memanggilnya:
  // home: const MyHomePage(),
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  var selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    // menetapkan layar untuk page, berdasarkan nilai saat ini pada [selectedIndex]
    Widget page;
    switch (selectedIndex) {
      case 0:
        page = const GeneratorPage();
        break;
      case 1:
        page = const FavoritesPage();
        break;
      // jika index bukan 0 dan 1
      default:
        throw UnimplementedError('no widget for $selectedIndex');
    }

    // 🎨 COLOR SCHEME: Akses tema warna aplikasi sekali untuk efisiensi
    final colorScheme = Theme.of(context).colorScheme;

    // 🎯 MAIN AREA: Widget reusable untuk area konten utama
    // - ColoredBox: Container dengan warna background konsisten
    // - AnimatedSwitcher: Animasi transisi halus saat ganti halaman
    // - Duration 200ms: Transisi cepat dan responsive
    var mainArea = ColoredBox(
      color: colorScheme.surfaceVariant, // Warna background dari tema
      child: AnimatedSwitcher(
        duration:
            const Duration(milliseconds: 200), // ⏱ Durasi animasi transisi
        child: page, // 🎯 Halaman aktif (GeneratorPage/FavoritesPage)
      ),
    );

    return Scaffold(
      // 🎯 LAYOUTBUILDER: Widget yang responsive terhadap ukuran parent
      // - Membangun UI berdasarkan constraints (batasan ukuran) yang diberikan parent
      // - constraints berisi maxWidth/maxHeight yang tersedia untuk widget ini
      body: LayoutBuilder(
        // 📏 CONSTRAINTS: Object yang berinfo ukuran maksimal yang tersedia
        // - constraints.maxWidth = lebar maksimal yang bisa digunakan
        // - constraints.maxHeight = tinggi maksimal yang bisa digunakan
        // - Di sini kita gunakan maxWidth untuk menentukan extended NavigationRail
        builder: (context, constraints) {
          // 📱 RESPONSIVE BREAKPOINT:
          // - < 450px: Mobile layout dengan BottomNavigationBar
          // - >= 450px: Desktop/Tablet layout dengan NavigationRail
          if (constraints.maxWidth < 450) {
            // 📱 MOBILE LAYOUT: Bottom navigation bar
            return Column(
              children: [
                Expanded(child: mainArea), // 🎯 Area konten utama
                // SafeArea = Widget yang membuat child-nya aman dari notch/area-
                // yang tidak bisa diakses di perangkat
                SafeArea(
                  child: BottomNavigationBar(
                    // elevation: 0,
                    items: const [
                      // Daftar menu navigasi yang tersedia
                      // Item menu pertama
                      BottomNavigationBarItem(
                        icon: Icon(Icons.home), // 🏠 Icon menu Home
                        label: 'Home',
                      ),
                      // Item menu kedua
                      BottomNavigationBarItem(
                        icon: Icon(Icons.favorite), // ❤️ Icon menu Favorit
                        label: 'Favorites',
                      ),
                    ],
                    currentIndex: selectedIndex,
                    onTap: (value) {
                      setState(() {
                        selectedIndex = value; // 🔄 Update menu aktif
                      });
                    },
                  ),
                )
              ],
            );
          } else {
            // 💻 DESKTOP LAYOUT: Navigation rail sidebar
            return Row(
              children: [
                SafeArea(
                  child: NavigationRail(
                    extended: constraints.maxWidth >=
                        600, // 🔄 Extended mode untuk layar lebar
                    destinations: const [
                      NavigationRailDestination(
                        icon: Icon(Icons.home),
                        label: Text('Home'),
                      ),
                      NavigationRailDestination(
                        icon: Icon(Icons.favorite),
                        label: Text('Favorites'),
                      ),
                    ],
                    selectedIndex: selectedIndex,
                    // Saat callback onDestinationSelected dipanggil,
                    // sebagai ganti hanya mencetak nilai baru ke konsol,
                    // Anda menetapkan nilai tersebut ke selectedIndex di dalam-
                    // panggilan setState(). Panggilan ini mirip dengan metode-
                    // notifyListeners() yang digunakan sebelumnya—metode ini-
                    // memastikan bahwa UI selalu diupdate.
                    onDestinationSelected: (value) {
                      setState(() {
                        selectedIndex = value; // 🔄 Update menu aktif
                      });
                    },
                  ),
                ),
                // Expanded = Widget yang mengisi semua ruang kosong di dalam parent
                Expanded(child: mainArea), // 🎯 Area konten utama
              ],
            );
          }
        },
      ),
    );
  }
}

// MyHomePage diekstrak ke dalam widget baru, GeneratorPage.
// Satu-satunya bagian dari widget MyHomePage lama yang tidak
// diekstrak adalah Scaffold.

