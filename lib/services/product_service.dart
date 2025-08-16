import '../models/product.dart';

class ProductService {
  final List<Product> _products = [];

  Future<List<Product>> fetchProducts() async {
    // Dummy data for now
    return _products;
  }

  List<Product> listAll() {
    return _products;
  }

  Future<void> add(Product product) async {
    _products.add(product);
  }
}
