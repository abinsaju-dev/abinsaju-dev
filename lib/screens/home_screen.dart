import 'package:flutter/material.dart';

import '../models/product.dart';
import '../services/api_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  final ApiService apiService = ApiService();

  List<Product> products = [];
  List<Product> filteredProducts = [];

  bool isLoading = true;
  String? errorMessage;

  final TextEditingController searchController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchProducts();
  }

  // Fetch products
  Future<void> fetchProducts() async {

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {

      final result = await apiService.fetchProducts();

      if (!mounted) return;

      setState(() {
        products = result;
        filteredProducts = result;
        isLoading = false;
      });

    } catch (e) {

      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = 'Unable to load products.';
      });

    }
  }

  // Search functionality
  void searchProducts(String query) {

    setState(() {

      filteredProducts = products.where((product) {

        return product.title
            .toLowerCase()
            .contains(query.toLowerCase());

      }).toList();

    });
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: const Color(0xFFF5F6FA),

      appBar: AppBar(

        title: const Text(
          'Product Store',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),

        centerTitle: true,

        backgroundColor: const Color(0xFF3949AB),

        elevation: 0,

      ),

      body: Column(

        children: [

          // Search Bar
          Container(

            color: const Color(0xFF3949AB),

            padding: const EdgeInsets.fromLTRB(
              16, 5, 16, 20,
            ),

            child: TextField(

              controller: searchController,

              onChanged: searchProducts,

              decoration: InputDecoration(

                hintText: 'Search products...',

                prefixIcon: const Icon(Icons.search),

                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    searchController.clear();
                    searchProducts('');
                  },
                ),

                filled: true,

                fillColor: Colors.white,

                contentPadding:
                    const EdgeInsets.symmetric(vertical: 15),

                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),

              ),

            ),
          ),

          // Product Count
          Padding(

            padding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 15,
            ),

            child: Row(

              mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,

              children: [

                const Text(
                  'All Products',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                if (!isLoading && errorMessage == null)

                  Text(
                    '${filteredProducts.length} items',
                    style: const TextStyle(
                      color: Colors.grey,
                    ),
                  ),

              ],
            ),
          ),

          // Main Content
          Expanded(

            child: isLoading

                ? const Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFF3949AB),
                    ),
                  )

                : errorMessage != null

                    ? Center(

                        child: Column(

                          mainAxisAlignment:
                              MainAxisAlignment.center,

                          children: [

                            const Icon(
                              Icons.cloud_off,
                              size: 65,
                              color: Colors.grey,
                            ),

                            const SizedBox(height: 15),

                            Text(
                              errorMessage!,
                              style: const TextStyle(
                                fontSize: 16,
                              ),
                            ),

                            const SizedBox(height: 15),

                            ElevatedButton.icon(

                              onPressed: fetchProducts,

                              icon: const Icon(Icons.refresh),

                              label: const Text('Retry'),

                            ),

                          ],
                        ),
                      )

                    : filteredProducts.isEmpty

                        ? const Center(
                            child: Text(
                              'No products found',
                              style: TextStyle(fontSize: 16),
                            ),
                          )

                        : ListView.builder(

                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                            ),

                            itemCount: filteredProducts.length,

                            itemBuilder: (context, index) {

                              final product =
                                  filteredProducts[index];

                              return ProductCard(
                                product: product,
                              );

                            },
                          ),
          ),

        ],
      ),
    );
  }
}

// Product Card Widget
class ProductCard extends StatelessWidget {

  final Product product;

  const ProductCard({
    super.key,
    required this.product,
  });

  @override
  Widget build(BuildContext context) {

    return Container(

      margin: const EdgeInsets.only(bottom: 15),

      decoration: BoxDecoration(

        color: Colors.white,

        borderRadius: BorderRadius.circular(15),

        boxShadow: [

          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),

        ],
      ),

      child: Padding(

        padding: const EdgeInsets.all(12),

        child: Row(

          children: [

            // Product Image
            Container(

              height: 115,
              width: 105,

              padding: const EdgeInsets.all(10),

              decoration: BoxDecoration(
                color: const Color(0xFFF5F6FA),
                borderRadius: BorderRadius.circular(12),
              ),

              child: Image.network(

                product.image,

                fit: BoxFit.contain,

                loadingBuilder:
                    (context, child, loadingProgress) {

                  if (loadingProgress == null) {
                    return child;
                  }

                  return const Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  );
                },

                errorBuilder: (context, error, stackTrace) {

                  return const Icon(
                    Icons.image_not_supported,
                    size: 35,
                    color: Colors.grey,
                  );

                },
              ),
            ),

            const SizedBox(width: 15),

            // Product Details
            Expanded(

              child: Column(

                crossAxisAlignment: CrossAxisAlignment.start,

                children: [

                  Text(

                    product.category.toUpperCase(),

                    style: const TextStyle(
                      color: Colors.indigo,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),

                  ),

                  const SizedBox(height: 6),

                  Text(

                    product.title,

                    maxLines: 2,

                    overflow: TextOverflow.ellipsis,

                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),

                  ),

                  const SizedBox(height: 10),

                  Text(

                    '\$${product.price.toStringAsFixed(2)}',

                    style: const TextStyle(
                      color: Color(0xFF3949AB),
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),

                  ),

                ],
              ),
            ),

          ],
        ),
      ),
    );
  }
}