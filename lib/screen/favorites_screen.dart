import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../repositories/favorite_repository.dart';
import '../widgets/product_card.dart';
import 'detail_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({Key? key}) : super(key: key);

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen>
    with AutomaticKeepAliveClientMixin {
  final FavoriteRepository _repository = FavoriteRepository();

  List<Product> _favorites = [];
  List<Product> _filteredFavorites = [];

  final TextEditingController _searchController = TextEditingController();
  String? _selectedCategory;
  List<String> _categories = [];

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    final favorites = await _repository.getFavorites();

    setState(() {
      _favorites = favorites;
      _filteredFavorites = favorites;
      _categories = _repository.extractCategories(favorites);
    });
  }

  void _applyFilters() {
    setState(() {
      _filteredFavorites = _repository.filterFavorites(
        _favorites,
        searchQuery: _searchController.text,
        category: _selectedCategory,
      );
    });
  }

  void _onCategorySelected(String? category) {
    setState(() {
      _selectedCategory = category;
    });
    _applyFilters();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadFavorites();
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorites'),
      ),
      body: Column(
        children: [
          if (_favorites.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search favorites...',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                ),
                onChanged: (_) => _applyFilters(),
              ),
            ),

          if (_categories.isNotEmpty)
            SizedBox(
              height: 50,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: const Text('All'),
                      selected: _selectedCategory == null,
                      onSelected: (_) => _onCategorySelected(null),
                    ),
                  ),
                  ..._categories.map((category) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(category),
                        selected: _selectedCategory == category,
                        onSelected: (_) => _onCategorySelected(category),
                      ),
                    );
                  }).toList(),
                ],
              ),
            ),

          // Content
          Expanded(
            child: _favorites.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(
                    Icons.favorite_border,
                    size: 64,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'You have no favorites yet',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            )
                : _filteredFavorites.isEmpty
                ? const Center(
              child: Text('No favorites match your search'),
            )
                : ListView.builder(
              itemCount: _filteredFavorites.length,
              padding: const EdgeInsets.all(16),
              itemBuilder: (context, index) {
                final product = _filteredFavorites[index];
                return ProductCard(
                  product: product,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DetailScreen(
                          productId: product.id,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}