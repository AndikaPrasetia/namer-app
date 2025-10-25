import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/app_state.dart';
import '../components/history_list_view.dart';
import '../components/big_card.dart';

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
          const SizedBox(
            height: 100, // Fixed height instead of flex: 3 expanded
            child: HistoryListView(),
          ),

          const SizedBox(height: 10), // spacer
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
        ],
      ),
    );
  }
}
