import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/app_state.dart';

class HistoryListView extends StatefulWidget {
  const HistoryListView({Key? key}) : super(key: key);

  @override
  State<HistoryListView> createState() => _HistoryListViewState();
}

class _HistoryListViewState extends State<HistoryListView> {
  /// 🔑 GLOBAL KEY: Kunci untuk mengontrol AnimatedList dari luar widget
  /// - Memungkinkan MyAppState memanggil animasi insert item
  /// - Key ini di-pass ke MyAppState agar bisa diakses dari getNext()
  final _key = GlobalKey();

  /// 🎨 MASKING GRADIENT: Efek fade out di bagian atas list
  /// - Gradient dari transparent → opaque black
  /// - Stops [0.0, 0.5]: Transparent di top 0%, hitam di 50%
  /// - BlendMode.dstIn: Aplikasikan opacity gradient ke konten
  static const Gradient _maskingGradient = LinearGradient(
    colors: [Colors.transparent, Colors.black], // 🌈 Transparan → Hitam
    stops: [0.0, 0.5],                         // 📏 0% transparan, 50% hitam
    begin: Alignment.topCenter,                 // 🎯 Mulai dari atas
    end: Alignment.bottomCenter,                // ⬇️ Berakhir di tengah
  );

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<MyAppState>();

    // 🔗 CONNECT KEY: Berikan GlobalKey ke appState untuk koordinasi animasi
    // - MyAppState.getNext() akan gunakan key ini untuk trigger animasi
    appState.historyListKey = _key;

    return ShaderMask(
      // 🎭 SHADER MASK: Terapkan gradient sebagai mask transparansi
      shaderCallback: (bounds) => _maskingGradient.createShader(bounds),

      // 🎨 BLEND MODE: Gunakan opacity gradient untuk fade effect
      // - dstIn: Ambil opacity dari shader, terapkan ke destination (AnimatedList)
      // - Efek: Item di atas semakin transparan, suggest ada konten lanjutan
      blendMode: BlendMode.dstIn,

      child: AnimatedList(
        key: _key, // 🔑 Key yang sama untuk koordinasi dengan MyAppState

        // 🔄 REVERSE: Tampilkan item terbaru di atas (history[0] di top)
        // - Default: false (item baru di bawah), true (item baru di atas)
        reverse: true,

        // 📐 PADDING: Ruang 100px di atas untuk efek masking
        padding: const EdgeInsets.only(top: 100),

        // 📊 INITIAL ITEM COUNT: Jumlah item saat pertama render
        initialItemCount: appState.history.length,

        // 🏗️ ITEM BUILDER: Build setiap item dengan animasi
        itemBuilder: (context, index, animation) {
          final pair = appState.history[index]; // 📝 Ambil WordPair dari history

          return SizeTransition(
            // 🎬 SIZE ANIMATION: Animasi perubahan size saat item dimasukkan
            // - animation: Controller yang mengatur progression animasi
            // - sizeFactor: Mengontrol scale animasi (0 → 1)
            sizeFactor: animation,

            child: Center(
              child: TextButton.icon(
                onPressed: () {
                  // ♥️ TOGGLE FAVORITE: Jadikan/tambah item history ke favorites
                  appState.toggleFavorite(pair);
                },

                // 🎯 CONDITIONAL ICON: Tampilkan icon favorit jika sudah difavoritkan
                icon: appState.favorites.contains(pair)
                    ? const Icon(Icons.favorite, size: 12) // ❤️ Sudah favorit
                    : const SizedBox(),                    // 🔘 Placeholder kosong

                label: Text(
                  pair.asLowerCase, // 📝 Tampilkan word pair dalam lowercase
                  semanticsLabel: pair.asPascalCase, // ♿ Accessibility label
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
