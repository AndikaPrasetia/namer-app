import 'package:english_words/english_words.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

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
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        ),
        home: const MyHomePage(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

// MyAppState menjelaskan data yang diperlukan oleh aplikasi ini-
// agar berjalan dengan baik.

// Class status memperluas/extends ChangeNotifier,
// artinya ini dapat memberi tahu kode lain tentang perubahannya sendiri.
// Misalnya, jika pasangan kata saat ini berubah, beberapa widget
// dalam aplikasi perlu mengetahuinya.
class MyAppState extends ChangeNotifier {
  var current = WordPair.random();

  // Metode getNext() menetapkan ulang current dengan WordPair acak baru.
  // Metode ini juga memanggil notifyListeners()(metode ChangeNotifier)-
  // yang memastikan bahwa semua orang yang melihat MyAppState diberi tahu.
  void getNext() {
    current = WordPair.random();
    // Memberitahu semua pendengar (widget yang watch) bahwa state telah berubah.
    notifyListeners();
  }

  // 💾 LIST FAVORITES: Menyimpan WordPair yang difavoritkan user
  var favorites = <WordPair>[];

  // ♥️ TOGGLE FAVORITE: Tambah/hapus current word dari favorites
  void toggleFavorite() {
    if (favorites.contains(current)) {
      favorites.remove(current); // 🗑️ Remove if already favorited
    } else {
      favorites.add(current); // ⭐ Add to favorites if not
    }
    notifyListeners(); // 🔄 Trigger UI update
  }
}

class MyHomePage extends StatelessWidget {
  // tanpa constructor ini dart akan memberikan warning:
  //  Constructors for public widgets should have a named 'key' parameter.
  // setelah di berikan constructor tambahkan const ketika memanggilnya:
  // home: const MyHomePage(),
  const MyHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          // SafeArea = Widget yang membuat child-nya aman dari notch/area-
          // yang tidak bisa diakses di perangkat
          SafeArea(
            // NavigationRail = Sidebar navigasi vertikal (seperti di aplikasi Gmail)
            child: NavigationRail(
              extended:
                  // false = Mode mini/compact (hanya icon), true = mode diperlebar (icon + teks)
                  false,
              destinations: const [
                // Daftar menu navigasi yang tersedia
                // Item menu pertama
                NavigationRailDestination(
                  icon: Icon(Icons.home), // 🏠 Icon menu Home
                  label: Text('Home'), // Teks label menu Home
                ),
                // Item menu kedua
                NavigationRailDestination(
                  icon: Icon(Icons.favorite), // ❤️ Icon menu Favorit
                  label: Text('Favorites'), // Teks label menu Favorit
                ),
              ],
              selectedIndex:
                  0, // Index menu yang aktif (0 = Home, 1 = Favorites)
              onDestinationSelected: (value) {
                // Fungsi yang dipanggil saat menu diklik
                print(
                    'selected: $value'); // Menampilkan index menu yang dipilih di console
              },
            ),
          ),
          // Expanded = Widget yang mengisi semua ruang kosong di dalam parent
          Expanded(
            child: Container(
              // Container = Widget serbaguna untuk dekorasi dan layout
              color: Theme.of(context)
                  .colorScheme
                  .primaryContainer, // Warna background mengikuti tema aplikasi
              child: const GeneratorPage(), // Menampilkan halaman/konten utama
            ),
          ),
        ],
      ),
    );
  }
}

class GeneratorPage extends StatelessWidget {
  // tanpa constructor ini dart akan memberikan warning:
  //  Constructors for public widgets should have a named 'key' parameter.
  // setelah di berikan constructor tambahkan const ketika memanggilnya:
  // child: const GeneratorPage(),
  const GeneratorPage({super.key});

  @override
  // Setiap widget menentukan metode build() yang dipanggil secara otomatis-
  // setiap kali kondisi widget berubah agar widget selalu dalam kondisi terbaru.
  Widget build(BuildContext context) {
    // MyHomePage melacak perubahan terhadap status aplikasi-
    // saat ini menggunakan metode watch.
    // Jika MyAppState berubah (karena notifyListeners dipanggil),
    // maka MyHomePage akan rebuild untuk menampilkan state yang baru.
    var appState = context.watch<MyAppState>();
    // [pair] ini meng-assign appState, dan mengakses satu-satunya-
    // property dari class tersebut, [current] (yang merupakan WordPair).
    var pair = appState.current;

    IconData icon;
    // icon logic: jika pair ada di List favorite:
    // icon favorite = fill; jika tidak, icon favorite = border
    if (appState.favorites.contains(pair)) {
      icon = Icons.favorite;
    } else {
      icon = Icons.favorite_border;
    }

    return Center(
      child: Column(
        // widget untuk men-center kan turunan-turunannya
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // BigCard adalah extracted widget dari widget Text
          BigCard(pair: pair), // Text diubah ke class BigCard (refactor)

          const SizedBox(height: 10), // spacer

          Row(
            // Row hanya mengambil ruang horizontal yang diperlukan (selebar children-nya).
            mainAxisSize: MainAxisSize.min,
            children: [
              // button dengan icon
              ElevatedButton.icon(
                onPressed: () {
                  // toggle favorite
                  appState.toggleFavorite();
                },
                icon: Icon(icon),
                label: const Text('Like'),
              ),

              const SizedBox(width: 10), // spacer

              // Next button
              ElevatedButton(
                  onPressed: () {
                    appState
                        .getNext(); // alih-alih print, ubah ke getNext agar word-pair berubah
                  },
                  child: const Text('Next')),
            ],
          )
          // Koma ini tidak harus ada, karena children adalah anggota terakhir
          // (dan juga satu-satunya) dari daftar parameter Column ini.
          // Namun, menggunakan koma di akhir umumnya adalah ide yang bagus:
          // koma di akhir membuat penambahan anggota menjadi mudah.
        ],
      ),
    );
  }
}

// Pada menu Refactor, pilih Extract Widget.
// Tetapkan nama, seperti BigCard, lalu klik Enter.
// Tindakan ini secara otomatis membuat class baru, BigCard,
// di akhir file saat ini. Class tersebut akan terlihat seperti berikut:
class BigCard extends StatelessWidget {
  const BigCard({
    super.key,
    required this.pair,
  });

  final WordPair pair;

  @override
  Widget build(BuildContext context) {
    // 🎨 MENGAMBIL TEMA APLIKASI
    final theme = Theme.of(context);

    // ✨ MENGAMBIL STYLE TEXT BESAR DARI TEMA & UBAH WARNA
    // displayMedium = style untuk text besar penting
    // copyWith(color) = salin style tapi ganti warna
    // ! = yakinin Dart kalau style ini tidak null
    // onPrimary = warna yang kontras dengan primary color
    final style = theme.textTheme.displayMedium!
        .copyWith(color: theme.colorScheme.onPrimary);

    // 🃏 CARD DENGAN WARNA PRIMARY THEME
    return Card(
      color: theme.colorScheme.primary, // Background color dari tema
      child: Padding(
        padding: const EdgeInsets.all(20), // Jarak dalam 20px
        child: Text(
          pair.asLowerCase,
          style: style, // Terapkan style yang sudah dibuat
          semanticsLabel: "${pair.first} ${pair.second}",
        ),
      ),
    );
  }
}

// Alur kode singkat:
// 1. Aplikasi dimulai dengan MyApp yang menyediakan MyAppState.
// 2. MyHomePage menampilkan WordPair saat ini dari MyAppState.
// 3. Ketika tombol "Next" ditekan, memanggil getNext yang mengubah state-
//    dan memicu rebuild MyHomePage, sehingga menampilkan WordPair yang baru.
