import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nico_candi/data/candi_data.dart';
import 'package:nico_candi/providers/favorite_provider.dart';
import 'package:nico_candi/widgets/item_card.dart';

class FavoriteScreen extends StatefulWidget {
  const FavoriteScreen({super.key});

  @override
  State<FavoriteScreen> createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends State<FavoriteScreen> {
  @override
  Widget build(BuildContext context) {
    // watch: daftar ikut diperbarui saat favorit berubah
    final favorites = context.watch<FavoriteProvider>();
    final favoriteCandis =
        candiList.where((candi) => favorites.isFavorite(candi.name)).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorit'),
        centerTitle: true,
      ),
      body: favoriteCandis.isEmpty
          ? const Center(child: Text('Belum ada candi favorit.'))
          : GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
              ),
              padding: const EdgeInsets.all(8),
              itemCount: favoriteCandis.length,
              itemBuilder: (context, index) {
                return ItemCard(candi: favoriteCandis[index]);
              },
            ),
    );
  }
}