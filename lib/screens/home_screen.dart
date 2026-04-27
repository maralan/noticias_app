import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_html/flutter_html.dart';

import '../helpers/post_provider.dart';
import '../helpers/favorites_provider.dart';
import '../helpers/category_provider.dart';
import 'detail_screen.dart';
import 'favorites_screen.dart';
import '../components/search_delegate.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      Provider.of<PostProvider>(context, listen: false).getPosts();
      Provider.of<FavoritesProvider>(context, listen: false).loadFavorites();
      Provider.of<CategoryProvider>(context, listen: false).getCategories();
    });
  }

  @override
  Widget build(BuildContext context) {
    final postProvider = Provider.of<PostProvider>(context);
    final favProvider = Provider.of<FavoritesProvider>(context);
    final categoryProvider = Provider.of<CategoryProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Noticias"),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              showSearch(
                context: context,
                delegate: NewsSearchDelegate(),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.favorite),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const FavoritesScreen(),
                ),
              );
            },
          ),
        ],
      ),

      body: Column(
        children: [

          //CATEGORÍAS
          SizedBox(
            height: 50,
            child: categoryProvider.categories.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: categoryProvider.categories.length,
                    itemBuilder: (context, index) {
                      final cat = categoryProvider.categories[index];

                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: ChoiceChip(
                          label: Text(cat.name),
                          selected: categoryProvider.selectedCategoryId == cat.id,
                          onSelected: (_) async {
                            final posts =
                                await categoryProvider.filterByCategory(cat.id);

                            postProvider.posts = posts;
                            postProvider.notifyListeners();
                          },
                        ),
                      );
                    },
                  ),
          ),

          //LISTA
          Expanded(
            child: _buildBody(postProvider, favProvider),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(PostProvider postProvider, FavoritesProvider favProvider) {

    //LOADING
    if (postProvider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    //ERROR
    if (postProvider.error != null) {
      return Center(
        child: Text(postProvider.error!),
      );
    }

    //VACÍO
    if (postProvider.posts.isEmpty) {
      return const Center(
        child: Text("No hay noticias disponibles"),
      );
    }

    //DATA
    return RefreshIndicator(
      onRefresh: () async {
        await postProvider.getPosts();
      },
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: postProvider.posts.length,
        itemBuilder: (context, index) {
          final post = postProvider.posts[index];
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