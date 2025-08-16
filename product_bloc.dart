import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/product.dart';
import '../services/product_service.dart';

// --- Events ---
abstract class ProductEvent {}

class LoadProducts extends ProductEvent {}

// --- States ---
abstract class ProductState {
  final List<Product> products;

  ProductState({required this.products});
}

class ProductLoading extends ProductState {
  ProductLoading() : super(products: []);
}

class ProductLoaded extends ProductState {
  ProductLoaded({required List<Product> products}) : super(products: products);
}

class ProductError extends ProductState {
  final String message;

  ProductError({required this.message}) : super(products: []);
}

// --- BLoC ---
class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final ProductService productService;

  ProductBloc({required this.productService}) : super(ProductLoading()) {
    on<LoadProducts>((event, emit) async {
      emit(ProductLoading());
      try {
        final products = await productService.fetchProducts();
        emit(ProductLoaded(products: products));
      } catch (e) {
        emit(ProductError(message: 'Failed to load products: $e'));
      }
    });
    // Initial load
    add(LoadProducts());
  }
}
