import 'package:codiant/bloc/api_resp_state.dart';
import 'package:codiant/bloc/cubit/cart_cubit.dart';
import 'package:codiant/bloc/cubit/furniture_cubit.dart';
import 'package:codiant/data/repository/furniture_repository.dart';
import 'package:codiant/dto/furniture_dto.dart';
import 'package:codiant/navigation/route_name.dart';
import 'package:codiant/utils/app_colors.dart';
import 'package:codiant/utils/utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class FurnitureListPage extends StatefulWidget {
  const FurnitureListPage({super.key});

  @override
  State<FurnitureListPage> createState() => _FurnitureListPageState();
}

class _FurnitureListPageState extends State<FurnitureListPage> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'All';
  String _searchQuery = '';

  List<Product> _allProducts = [];
  bool _isLoading = true;
  bool _isError = false;

  late final FurnitureCubit _furnitureCubit;

  // API me categories "furniture", "groceries" etc aate hain
  // Hum display ke liye capitalize karenge
  static const List<String> _categories = [
    'All',
    'furniture',
    'groceries',
  ];

  @override
  void initState() {
    super.initState();
    _furnitureCubit = FurnitureCubit(FurnitureRepository());
    _furnitureCubit.getFurnitureList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _furnitureCubit.close();
    super.dispose();
  }

  List<Product> get _filteredProducts {
    return _allProducts.where((p) {
      final cat = p.category?.name ?? '';
      final matchesCategory =
          _selectedCategory == 'All' || cat == _selectedCategory;
      final matchesSearch = _searchQuery.isEmpty ||
          (p.title?.toLowerCase().contains(_searchQuery.toLowerCase()) ??
              false) ||
          (p.brand?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false);
      return matchesCategory && matchesSearch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<FurnitureCubit, ResponseState>(
          bloc: _furnitureCubit,
          listener: (context, state) {
            if (state is ResponseStateLoading) {
              setState(() {
                _isLoading = true;
                _isError = false;
              });
            } else if (state is ResponseStateSuccess<List<Product>>) {
              setState(() {
                _allProducts = state.data;
                _isLoading = false;
              });
            } else if (state is ResponseStateEmpty) {
              setState(() {
                _allProducts = [];
                _isLoading = false;
              });
            } else if (state is ResponseStateError) {
              setState(() {
                _isLoading = false;
                _isError = true;
              });
              Utility().showFlushBar(
                context: context,
                message: state.errorMessage,
                isError: true,
              );
            } else if (state is ResponseStateNoInternet) {
              setState(() {
                _isLoading = false;
                _isError = true;
              });
              Utility().showFlushBar(
                context: context,
                message: state.message,
                isError: true,
              );
            }
          },
        ),
        BlocListener<CartCubit, CartState>(
          listenWhen: (previous, current) =>
          current.lastAddedName != null &&
              previous.lastAddedName != current.lastAddedName,
          listener: (context, state) {
            Utility().showFlushBar(
              context: context,
              message: '"${state.lastAddedName}" added to cart',
              isError: false,
            );
          },
        ),
      ],
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Search bar ──
              Padding(
                padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 40,
                        decoration: BoxDecoration(
                          border: Border.all(color: AppColors.inputBorder),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: TextField(
                          controller: _searchController,
                          onChanged: (v) =>
                              setState(() => _searchQuery = v),
                          style: const TextStyle(
                              fontSize: 14, color: AppColors.textPrimary),
                          decoration: const InputDecoration(
                            hintText: 'Search furniture..',
                            hintStyle: TextStyle(
                                color: AppColors.textHint, fontSize: 14),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(
                                horizontal: 12, vertical: 10),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'Filter',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),

              // ── Category chips ──
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _categories.map((cat) {
                      final isSelected = _selectedCategory == cat;
                      final label =
                      cat == 'All' ? 'All' : _capitalize(cat);
                      return GestureDetector(
                        onTap: () =>
                            setState(() => _selectedCategory = cat),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.only(right: 6),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 7),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.black87
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            label,
                            style: TextStyle(
                              fontSize: 13,
                              color: isSelected
                                  ? AppColors.white
                                  : AppColors.textPrimary,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(height: 8),

              Padding(
                padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: Text(
                  'Showing ${_filteredProducts.length} results',
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.textSecondary),
                ),
              ),

              // ── Body ──
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : _isError
                    ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Something went wrong',
                          style: TextStyle(
                              color: AppColors.textSecondary)),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () =>
                            _furnitureCubit.getFurnitureList(),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
                    : _filteredProducts.isEmpty
                    ? const Center(
                  child: Text('No products found',
                      style: TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary)),
                )
                    : ListView.separated(
                  itemCount: _filteredProducts.length,
                  separatorBuilder: (_, __) => const Divider(
                      height: 1, color: AppColors.divider),
                  itemBuilder: (context, index) {
                    final product = _filteredProducts[index];
                    return _ProductListTile(
                      product: product,
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          RouteName.furnitureDetailPage,
                          arguments: {"product": product},
                        );
                      },
                      onAddToCart: () => context
                          .read<CartCubit>()
                          .addToCart(product),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}

// ── Product List Tile ──────────────────────────────────────────────────────────

class _ProductListTile extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;
  final VoidCallback onAddToCart;

  const _ProductListTile({
    required this.product,
    required this.onTap,
    required this.onAddToCart,
  });

  @override
  Widget build(BuildContext context) {
    final status = product.availabilityStatus;
    final isOutOfStock = status == null; // API me sirf In Stock / Low Stock hai
    final discount = product.discountPercentage;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        color: AppColors.white,
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Image + badge ──
            Stack(
              children: [
                Container(
                  width: 90,
                  height: 90,
                  color: AppColors.imageBg,
                  child: Image.network(
                    product.thumbnail ?? '',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                    const Icon(Icons.image, color: AppColors.textSecondary),
                  ),
                ),
                if (isOutOfStock)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 6, vertical: 2),
                    color: AppColors.soldOutBg,
                    child: const Text('Sold out',
                        style:
                        TextStyle(fontSize: 10, color: AppColors.white)),
                  )
                else if (discount != null && discount > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 6, vertical: 2),
                    color: AppColors.discountBg,
                    child: Text(
                      '${discount.toStringAsFixed(0)}% off',
                      style: const TextStyle(
                          fontSize: 10, color: AppColors.discountText),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 12),

            // ── Details ──
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          product.title ?? '',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      if (!isOutOfStock)
                        const Icon(Icons.favorite_border,
                            color: AppColors.favorite, size: 20),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${product.brand ?? 'Unknown'} · ${product.category?.name ?? ''}',
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 4),
                  _StarRating(
                    rating: product.rating ?? 0,
                    reviewCount: product.reviews?.length ?? 0,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text(
                        '\$${product.price?.toStringAsFixed(2) ?? '0.00'}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      if (discount != null && discount > 0) ...[
                        const SizedBox(width: 6),
                        Text(
                          '\$${_originalPrice(product.price, discount).toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      ],
                      const Spacer(),
                      _StatusAndCartWidget(
                        status: status,
                        onAddToCart: onAddToCart,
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
  }

  double _originalPrice(double? price, double discount) {
    if (price == null) return 0;
    return price / (1 - discount / 100);
  }
}

// ── Status + Cart Button ───────────────────────────────────────────────────────

class _StatusAndCartWidget extends StatelessWidget {
  final AvailabilityStatus? status;
  final VoidCallback onAddToCart;

  const _StatusAndCartWidget(
      {required this.status, required this.onAddToCart});

  @override
  Widget build(BuildContext context) {
    if (status == null) {
      // Out of stock (status null treat as OOS ya alag enum add karo)
      return Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Container(
            padding:
            const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.outOfStockBorder),
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Text('Out of Stock',
                style: TextStyle(
                    fontSize: 11, color: AppColors.outOfStockText)),
          ),
          const SizedBox(height: 4),
          const Text('Notify me',
              style: TextStyle(
                  fontSize: 12, color: AppColors.textSecondary)),
        ],
      );
    }

    final isLow = status == AvailabilityStatus.LOW_STOCK;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Container(
          padding:
          const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: isLow ? AppColors.lowStockBg : AppColors.inStockBg,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            isLow ? 'Low Stock' : 'In Stock',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: isLow ? AppColors.lowStock : AppColors.inStock,
            ),
          ),
        ),
        const SizedBox(height: 4),
        GestureDetector(
          onTap: onAddToCart,
          child: Container(
            padding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.cartBtn,
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Text(
              'Add to cart',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.cartBtnText,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ── Star Rating ───────────────────────────────────────────────────────────────

class _StarRating extends StatelessWidget {
  final double rating;
  final int reviewCount;

  const _StarRating({required this.rating, required this.reviewCount});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ...List.generate(5, (i) {
          if (i < rating.floor()) {
            return const Icon(Icons.star, color: AppColors.star, size: 14);
          } else if (i < rating) {
            return const Icon(Icons.star_half,
                color: AppColors.star, size: 14);
          } else {
            return const Icon(Icons.star_border,
                color: AppColors.star, size: 14);
          }
        }),
        const SizedBox(width: 4),
        Text(
          '$rating · $reviewCount reviews',
          style: const TextStyle(
              fontSize: 11, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}