import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/product.dart';

class SupabaseConnection {
  SupabaseConnection({http.Client? client}) : _client = client ?? http.Client();

  static const _projectHost = 'ocateixuzulwmrtxseom.supabase.co';
  // static const _anonKey =
  //     'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsIm9jYXRlaXh1enVsd21ydHhzZW9tIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTYyMTYyMTQs'
  //     'ImV4cCI6MjA3MTc5MjIxNH0.w7PLqjLGj4hNNGDh81NwDodEUCCqVSVm_PL0FpYWif8';

  static const _anonKey ='eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9jYXRlaXh1enVsd21ydHhzZW9tIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTYyMTYyMTQsImV4cCI6MjA3MTc5MjIxNH0.w7PLqjLGj4hNNGDh81NwDodEUCCqVSVm_PL0FpYWif8';

//      SUPABASE_URL = "https://ocateixuzulwmrtxseom.supabase.co"
//SUPABASE_KEY = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9jYXRlaXh1enVsd21ydHhzZW9tIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTYyMTYyMTQsImV4cCI6MjA3MTc5MjIxNH0.w7PLqjLGj4hNNGDh81NwDodEUCCqVSVm_PL0FpYWif8"


  final http.Client _client;

  Future<ProductPage> fetchProducts({
    required int page,
    required int pageSize,
  }) async {
    if (page < 0 || pageSize <= 0) {
      throw ArgumentError('Trang phải >= 0 và pageSize phải > 0.');
    }

    final start = page * pageSize;
    final end = start + pageSize - 1;
    final uri = Uri.https(_projectHost, '/rest/v1/product1', {
      'select': '*',
      'order': 'id.asc',
    });

    final response = await _client.get(
      uri,
      headers: {
        'apikey': _anonKey,
        'Authorization': 'Bearer $_anonKey',
        'Range-Unit': 'items',
        'Range': '$start-$end',
        'Prefer': 'count=exact',
      },
    );

    if (response.statusCode != 200 && response.statusCode != 206) {
      throw Exception(
        'Không tải được sản phẩm từ Supabase '
        '(HTTP ${response.statusCode}): ${response.body}',
      );
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException catch (error) {
      throw FormatException('Dữ liệu sản phẩm không hợp lệ: $error');
    }
    if (decoded is! List) {
      throw const FormatException('Dữ liệu sản phẩm không phải danh sách.');
    }

    final products = decoded.map((item) {
      if (item is! Map) {
        throw const FormatException('Một sản phẩm có dữ liệu không hợp lệ.');
      }
      return Product.fromJson(Map<String, dynamic>.from(item));
    }).toList();

    final contentRange = response.headers['content-range'];
    final totalMatch = contentRange == null
        ? null
        : RegExp(r'/(\d+)$').firstMatch(contentRange);
    final totalCount = totalMatch == null
        ? null
        : int.tryParse(totalMatch.group(1)!);
    if (totalCount == null) {
      throw const FormatException(
        'Supabase không trả về tổng số sản phẩm để phân trang.',
      );
    }

    return ProductPage(products: products, totalCount: totalCount);
  }

  void close() => _client.close();
}

class ProductPage {
  const ProductPage({required this.products, required this.totalCount});

  final List<Product> products;
  final int totalCount;
}
