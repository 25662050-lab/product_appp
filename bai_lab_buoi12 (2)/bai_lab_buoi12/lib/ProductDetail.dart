import 'package:flutter/material.dart';

import 'models/product.dart';

class ProductDetail extends StatelessWidget {
  const ProductDetail({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Chi tiết sản phẩm')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (product.image != null && product.image!.isNotEmpty)
              Center(
                child: Image.network(
                  product.image!,
                  height: 260,
                  fit: BoxFit.contain,
                  webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                  errorBuilder: (context, error, stackTrace) => const SizedBox(
                    height: 260,
                    child: Center(
                      child: Icon(Icons.image_not_supported_outlined, size: 56),
                    ),
                  ),
                ),
              )
            else
              const SizedBox(
                height: 260,
                child: Center(
                  child: Icon(Icons.image_not_supported_outlined, size: 56),
                ),
              ),
            const SizedBox(height: 20),
            Text(
              product.title,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              product.price == null
                  ? 'Giá: Liên hệ'
                  : 'Giá: ${product.price!.toStringAsFixed(2)} đ',
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(color: Colors.indigo, fontWeight: FontWeight.bold),
            ),
            if (product.category != null) ...[
              const SizedBox(height: 8),
              Text('Danh mục: ${product.category}'),
            ],
            if (product.ratingRate != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.star, color: Colors.amber),
                  const SizedBox(width: 4),
                  Text(
                    '${product.ratingRate}'
                    '${product.ratingCount == null ? '' : ' (${product.ratingCount} đánh giá)'}',
                  ),
                ],
              ),
            ],
            const SizedBox(height: 16),
            Text(
              product.description?.isNotEmpty == true
                  ? product.description!
                  : 'Chưa có mô tả sản phẩm.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}
