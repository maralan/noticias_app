import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_html/flutter_html.dart';

import '../helpers/post_provider.dart';
import '../helpers/favorites_provider.dart';
import 'detail_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final postProvider = Provider.of<PostProvider>(context);
    final favProvider = Provider.of<FavoritesProvider>(context);

    // Filtrar solo favoritos
    final favoritePosts = postProvider.posts
        .where((post) => favProvider.isFavorite(post.id))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Favoritos"),
      ),
      body: favoritePosts.isEmpty
          ? const Center(child: Text("No tienes favoritos"))
          : ListView.builder(
              itemCount: favoritePosts.length,
              itemBuilder: (context, index) {
                final post = favoritePosts[index];
                final isFav = favProvider.isFavorite(post.id);

                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  child: ListTile(
                    title: Text(post.title),
                    subtitle: Html(data: post.excerpt),

                    trailing: IconButton(
                      icon: Icon(
                        isFav ? Icons.favorite : Icons.favorite_border,
                        color: isFav ? Colors.red : null,
                      ),
                      onPressed: () {
                        favProvider.toggleFavorite(post.id);
                      },
                    ),

                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DetailScreen(post: post),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}