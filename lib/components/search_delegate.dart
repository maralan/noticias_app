import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../helpers/post_provider.dart';
import '../helpers/favorites_provider.dart';
import '../screens/detail_screen.dart';

class NewsSearchDelegate extends SearchDelegate {

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () {
          query = "";
        },
      )
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        close(context, null);
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return _buildResults(context);
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return _buildResults(context);
  }

  Widget _buildResults(BuildContext context) {
    final postProvider = Provider.of<PostProvider>(context);
    final favProvider = Provider.of<FavoritesProvider>(context);

    final results = postProvider.posts.where((post) {
      return post.title.toLowerCase().contains(query.toLowerCase());
    }).toList();

    if (results.isEmpty) {
      return const Center(child: Text("No se encontraron resultados"));
    }

    return ListView.builder(
      itemCount: results.length,
      itemBuilder: (context, index) {
        final post = results[index];
        final isFav = favProvider.isFavorite(post.id);

        return ListTile(
          title: Text(post.title),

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
        );
      },
    );
  }
}