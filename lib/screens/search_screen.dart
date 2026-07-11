import 'dart:async';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../models/product.dart';
import '../widget/product_card.dart';
import '../services/api_service.dart';
import 'detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  String _query = "";
  List<Product> _searchResults = [];
  bool _isLoading = false;
  Timer? _debounce;

  // Filter states
  String _sortBy = "Popular"; // Popular, Price Low, Price High, Rating
  bool _isGrid = true; // grid <-> list toggle

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onSearch(String val) async {
    if (_debounce?.isActive ?? false) {
      _debounce!.cancel();
    }

    if (val.trim().isEmpty) {
      setState(() {
        _query = "";
        _searchResults = [];
        _isLoading = false;
      });
      return;
    }

    setState(() {
      _query = val;
      _isLoading = true;
    });

    _debounce = Timer(const Duration(milliseconds: 220), () async {
      final results = await ApiService.searchProducts(val);

      if (mounted) {
        setState(() {
          _searchResults = results;
          _isLoading = false;
        });
      }
    });
  }

  void _applySort() {
    setState(() {
      switch (_sortBy) {
        case "Price Low":
          _searchResults.sort((a, b) => a.price.compareTo(b.price));
          break;
        case "Price High":
          _searchResults.sort((a, b) => b.price.compareTo(a.price));
          break;
        case "Rating":
          _searchResults.sort((a, b) => b.rating.compareTo(a.rating));
          break;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.scaffold,
        elevation: 0,
        foregroundColor: AppColors.primary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Search",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        centerTitle: true,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search bar + filter button
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 46,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: AppColors.lightGrey,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.search, color: AppColors.grey),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _controller,
                            autofocus: true,
                            decoration: const InputDecoration(
                              hintText: "Search products...",
                              hintStyle: TextStyle(color: AppColors.grey),
                              border: InputBorder.none,
                            ),
                            onChanged: _onSearch,
                          ),
                        ),
                        if (_query.isNotEmpty)
                          GestureDetector(
                            onTap: () {
                              _debounce?.cancel();
                              setState(() {
                                _controller.clear();
                                _query = "";
                                _searchResults = [];
                                _isLoading = false;
                              });
                            },
                            child: const Icon(
                              Icons.close,
                              color: AppColors.grey,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                // Filter button
                GestureDetector(
                  onTap: _openFilterSheet,
                  child: Container(
                    height: 46,
                    width: 46,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.tune, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // Result count + grid/list toggle
          if (_query.isNotEmpty && !_isLoading)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Text(
                    "${_searchResults.length} results found",
                    style: const TextStyle(color: AppColors.grey, fontSize: 13),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => setState(() => _isGrid = true),
                    child: Icon(
                      Icons.grid_view_rounded,
                      color: _isGrid ? AppColors.primary : AppColors.grey,
                    ),
                  ),
                  const SizedBox(width: 14),
                  GestureDetector(
                    onTap: () => setState(() => _isGrid = false),
                    child: Icon(
                      Icons.view_list_rounded,
                      color: !_isGrid ? AppColors.primary : AppColors.grey,
                    ),
                  ),
                ],
              ),
            ),

          const SizedBox(height: 8),

          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _query.isEmpty
                ? const Center(
                    child: Text(
                      "Search for anything",
                      style: TextStyle(color: AppColors.grey),
                    ),
                  )
                : _searchResults.isEmpty
                ? const Center(
                    child: Text(
                      "No products found",
                      style: TextStyle(color: AppColors.grey),
                    ),
                  )
                : (_isGrid ? _gridView() : _listView()),
          ),
        ],
      ),
    );
  }

  // GRID layout
  Widget _gridView() {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _searchResults.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.52,
      ),
      itemBuilder: (_, i) => ProductCard(product: _searchResults[i]),
    );
  }

  // LIST layout
  Widget _listView() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _searchResults.length,
      itemBuilder: (_, i) {
        final p = _searchResults[i];
        return GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => DetailScreen(product: p)),
          ),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.network(
                    p.image,
                    width: 90,
                    height: 90,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        const Icon(Icons.image_not_supported_outlined),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(p.brand, style: const TextStyle(fontSize: 12)),
                          const Spacer(),
                          const Icon(
                            Icons.star,
                            color: AppColors.star,
                            size: 14,
                          ),
                          Text(
                            " ${p.rating} (${p.reviews})",
                            style: const TextStyle(fontSize: 11),
                          ),
                        ],
                      ),
                      Text(
                        p.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Text(
                            "₹${p.price}",
                            style: const TextStyle(
                              color: AppColors.priceRed,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            "₹${p.oldPrice.toStringAsFixed(2)}",
                            style: const TextStyle(
                              decoration: TextDecoration.lineThrough,
                              color: AppColors.grey,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            "-${p.discount}%",
                            style: const TextStyle(
                              color: AppColors.priceRed,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // FILTER bottom sheet (sort options)
  void _openFilterSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setSheet) {
            final options = ["Popular", "Price Low", "Price High", "Rating"];
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Sort By",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  ...options.map((opt) {
                    return RadioListTile<String>(
                      contentPadding: EdgeInsets.zero,
                      activeColor: AppColors.primary,
                      title: Text(opt),
                      value: opt,
                      groupValue: _sortBy,
                      onChanged: (v) {
                        setSheet(() => _sortBy = v!);
                        _applySort();
                      },
                    );
                  }),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        "APPLY",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
