import 'package:codiant/dto/furniture_dto.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CartState {
  final List<Product> items;
  final String? lastAddedName;

  CartState({required this.items, this.lastAddedName});

  CartState copyWith({List<Product>? items, String? lastAddedName}) {
    return CartState(
      items: items ?? this.items,
      lastAddedName: lastAddedName,
    );
  }
}

class CartCubit extends Cubit<CartState> {
  CartCubit() : super(CartState(items: []));

  void addToCart(Product product) {
    final updated = List<Product>.from(state.items)..add(product);
    emit(CartState(items: updated, lastAddedName: product.title));
    Future.delayed(const Duration(seconds: 2), () {
      if (!isClosed) {
        emit(CartState(items: state.items, lastAddedName: null));
      }
    });
  }

  int get count => state.items.length;
}