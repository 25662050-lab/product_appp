import 'package:flutter/material.dart';

import 'ProductDetail.dart';
import 'data/supabase_connection.dart';
import 'models/product.dart';

class ListSanphamSP extends StatefulWidget {
  const ListSanphamSP({super.key});

  @override
  State<ListSanphamSP> createState() => _ListSanphamSPState();
}

class _ListSanphamSPState extends State<ListSanphamSP> {
  static const _pageSize = 8;

  final _supabase = SupabaseConnection();
  final _scrollController = ScrollController();
  late Future<ProductPage> _productsFuture;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _productsFuture = _loadProducts();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _supabase.close();
    super.dispose();
  }

  Future<ProductPage> _loadProducts() =>
      _supabase.fetchProducts(page: _currentPage, pageSize: _pageSize);

  void _reload() {
    setState(() {
      _currentPage = 0;
      _productsFuture = _loadProducts();
    });
  }

  void _changePage(int page) {
    setState(() {
      _currentPage = page;
      _productsFuture = _loadProducts();
    });
    if (_scrollController.hasClients) _scrollController.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Danh sách sản phẩm'),
        actions: [
          IconButton(
            onPressed: _reload,
            tooltip: 'Tải lại',
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<ProductPage>(
        future: _productsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Không thể tải danh sách sản phẩm.'),
                    const SizedBox(height: 8),
                    Text('${snapshot.error}', textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _reload,
                      child: const Text('Thử lại'),
                    ),
                  ],
                ),
              ),
            );
          }

          final productPage = snapshot.data!;
          if (productPage.totalCount == 0) {
            return const Center(child: Text('Không có sản phẩm.'));
          }

          final pageCount = (productPage.totalCount / _pageSize).ceil();
          return Column(
            children: [
              Expanded(
                child: Scrollbar(
                  controller: _scrollController,
                  thumbVisibility: true,
                  child: GridView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(12),
                    itemCount: productPage.products.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.68,
                        ),
                    itemBuilder: (context, index) {
                      final product = productPage.products[index];
                      return _ProductCard(
                        product: product,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => ProductDetail(product: product),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              SafeArea(
                top: false,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      onPressed: _currentPage > 0
                          ? () => _changePage(_currentPage - 1)
                          : null,
                      tooltip: 'Trang trước',
                      icon: const Icon(Icons.chevron_left),
                    ),
                    Text('Trang ${_currentPage + 1} / $pageCount'),
                    IconButton(
                      onPressed: _currentPage < pageCount - 1
                          ? () => _changePage(_currentPage + 1)
                          : null,
                      tooltip: 'Trang tiếp',
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.product, required this.onTap});

  final Product product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Center(
                  child: product.image == null || product.image!.isEmpty
                      ? const Icon(Icons.image_not_supported_outlined, size: 40)
                      : Image.network(
                          product.image!,
                          fit: BoxFit.contain,
                          webHtmlElementStrategy:
                              WebHtmlElementStrategy.fallback,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(
                                Icons.image_not_supported_outlined,
                                size: 40,
                              ),
                        ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                product.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              Text(
                product.category ?? 'Chưa phân loại',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 4),
              Text(
                product.price == null
                    ? 'Liên hệ'
                    : '${product.price!.toStringAsFixed(2)} đ',
                style: const TextStyle(
                  color: Colors.indigo,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
