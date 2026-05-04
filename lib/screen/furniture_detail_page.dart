import 'package:codiant/bloc/cubit/cart_cubit.dart';
import 'package:codiant/dto/furniture_dto.dart';
import 'package:codiant/utils/app_colors.dart';
import 'package:codiant/utils/image_carousel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class FurnitureDetailPage extends StatefulWidget {
  final Map<String, dynamic>? params;
  const FurnitureDetailPage({super.key, this.params});

  @override
  State<FurnitureDetailPage> createState() => _FurnitureDetailPageState();
}

class _FurnitureDetailPageState extends State<FurnitureDetailPage> {
  int _selectedImageIndex = 0;
  late final Product product;

  @override
  void initState() {
    super.initState();
    product = widget.params?["product"] as Product;
  }

  @override
  Widget build(BuildContext context) {
    final images = product.images ?? [];
    final thumbnail = product.thumbnail ?? '';
    final displayImages = images.isNotEmpty ? images : [thumbnail];
    final discount = product.discountPercentage;
    final isOutOfStock = product.availabilityStatus == null;
    final isLowStock =
        product.availabilityStatus == AvailabilityStatus.LOW_STOCK;

    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Image Carousel ──
                  ImageCarousel(
                    images: displayImages,
                    fallbackUrl: thumbnail,
                  ),

                  // ── Thumbnails ──
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: displayImages.asMap().entries.map((entry) {
                          final isSelected =
                              entry.key == _selectedImageIndex;
                          return GestureDetector(
                            onTap: () => setState(
                                    () => _selectedImageIndex = entry.key),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              margin: const EdgeInsets.only(right: 8),
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.selectedThumb
                                      : AppColors.unselectedThumb,
                                  width: isSelected ? 2 : 1,
                                ),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(3),
                                child: Image.network(
                                  entry.value,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => const Icon(
                                      Icons.image,
                                      size: 20,
                                      color: AppColors.textSecondary),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Title + Status ──
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                product.title ?? '',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: isOutOfStock
                                    ? AppColors.soldOutBg
                                    : isLowStock
                                    ? AppColors.lowStockBg
                                    : AppColors.inStockBg,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                isOutOfStock
                                    ? 'Out of Stock'
                                    : isLowStock
                                    ? 'Low Stock'
                                    : 'In Stock',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: isOutOfStock
                                      ? AppColors.outOfStockText
                                      : isLowStock
                                      ? AppColors.lowStock
                                      : AppColors.inStock,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),

                        // ── Brand · SKU ──
                        Text(
                          'by ${product.brand ?? 'Unknown'} · SKU: ${product.sku ?? '-'}',
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 6),

                        // ── Description ──
                        if (product.description != null &&
                            product.description!.isNotEmpty) ...[
                          Text(
                            product.description!,
                            style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                                height: 1.5),
                          ),
                          const SizedBox(height: 10),
                        ],

                        // ── Tags ──
                        if (product.tags != null &&
                            product.tags!.isNotEmpty) ...[
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: product.tags!.map((tag) {
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.tagBg,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(tag,
                                    style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.tagText)),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 12),
                        ],

                        // ── Price ──
                        Row(
                          children: [
                            Text(
                              '\$${product.price?.toStringAsFixed(2) ?? '0.00'}',
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            if (discount != null && discount > 0) ...[
                              const SizedBox(width: 10),
                              Text(
                                '\$${_originalPrice(product.price, discount).toStringAsFixed(2)}',
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: AppColors.textSecondary,
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${discount.toStringAsFixed(1)}% off',
                                style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 6),

                        // ── Rating + Stock ──
                        Row(
                          mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                ...List.generate(5, (i) {
                                  final r = product.rating ?? 0;
                                  if (i < r.floor()) {
                                    return const Icon(Icons.star,
                                        color: AppColors.star, size: 16);
                                  } else if (i < r) {
                                    return const Icon(Icons.star_half,
                                        color: AppColors.star, size: 16);
                                  } else {
                                    return const Icon(Icons.star_border,
                                        color: AppColors.star, size: 16);
                                  }
                                }),
                                const SizedBox(width: 6),
                                Text(
                                  '${product.rating ?? 0} · ${product.reviews?.length ?? 0} reviews',
                                  style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary),
                                ),
                              ],
                            ),
                            Text(
                              '${product.stock ?? 0} units left',
                              style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const Divider(color: AppColors.divider),

                        // ── Product Specs ──
                        const Text(
                          'Product specs',
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: _SpecItem(
                                label: 'Dimensions (WxHxD)',
                                value: product.dimensions != null
                                    ? '${product.dimensions!.width} x ${product.dimensions!.height} x ${product.dimensions!.depth}'
                                    : '-',
                              ),
                            ),
                            Expanded(
                              child: _SpecItem(
                                label: 'Weight',
                                value: '${product.weight ?? '-'} kg',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: _SpecItem(
                                label: 'Min. Order Qty',
                                value:
                                '${product.minimumOrderQuantity ?? 1}',
                              ),
                            ),
                            Expanded(
                              child: _SpecItem(
                                label: 'Category',
                                value: product.category?.name ?? '-',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const Divider(color: AppColors.divider),

                        // ── Delivery & Policy ──
                        const Text(
                          'Delivery & policy',
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary),
                        ),
                        const SizedBox(height: 10),
                        if (product.shippingInformation != null)
                          _PolicyRow(
                            icon: Icons.local_shipping_outlined,
                            color: AppColors.policyShipping,
                            text: product.shippingInformation!,
                          ),
                        if (product.warrantyInformation != null)
                          _PolicyRow(
                            icon: Icons.verified_outlined,
                            color: AppColors.policyWarranty,
                            text: product.warrantyInformation!,
                          ),
                        if (product.returnPolicy != null)
                          _PolicyRow(
                            icon: product.returnPolicy!
                                .toLowerCase()
                                .contains('no return')
                                ? Icons.cancel_outlined
                                : Icons.assignment_return_outlined,
                            color: product.returnPolicy!
                                .toLowerCase()
                                .contains('no return')
                                ? AppColors.policyNoReturn
                                : AppColors.policyWarranty,
                            text: product.returnPolicy!,
                          ),
                        const SizedBox(height: 16),
                        const Divider(color: AppColors.divider),

                        // ── Customer Reviews ──
                        const Text(
                          'Customer reviews',
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary),
                        ),
                        const SizedBox(height: 10),
                        if (product.reviews == null ||
                            product.reviews!.isEmpty)
                          const Text('No reviews yet',
                              style: TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textSecondary))
                        else
                          ...product.reviews!
                              .map((r) => _ReviewTile(review: r)),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Add to Cart Button ──
          Container(
            padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.white,
              boxShadow: [
                BoxShadow(
                  color: AppColors.black.withValues(alpha: 0.08),
                  offset: const Offset(0, -2),
                  blurRadius: 8,
                ),
              ],
            ),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: !isOutOfStock
                    ? () => context.read<CartCubit>().addToCart(product)
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.cartBtn,
                  disabledBackgroundColor: AppColors.textSecondary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  !isOutOfStock
                      ? 'Add to cart · \$${product.price?.toStringAsFixed(2) ?? '0.00'}'
                      : 'Out of Stock',
                  style: const TextStyle(
                    color: AppColors.cartBtnText,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  double _originalPrice(double? price, double discount) {
    if (price == null) return 0;
    return price / (1 - discount / 100);
  }
}

// ── Spec Item ─────────────────────────────────────────────────────────────────

class _SpecItem extends StatelessWidget {
  final String label;
  final String value;
  const _SpecItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                fontSize: 11, color: AppColors.textSecondary)),
        const SizedBox(height: 2),
        Text(value,
            style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary)),
      ],
    );
  }
}

// ── Policy Row ────────────────────────────────────────────────────────────────

class _PolicyRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String text;

  const _PolicyRow(
      {required this.icon, required this.color, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text,
                style: const TextStyle(
                    fontSize: 13, color: AppColors.textPrimary)),
          ),
        ],
      ),
    );
  }
}

// ── Review Tile ───────────────────────────────────────────────────────────────

class _ReviewTile extends StatelessWidget {
  final Review review;
  const _ReviewTile({required this.review});

  @override
  Widget build(BuildContext context) {
    final name = review.reviewerName ?? 'Anonymous';
    final initials = name
        .split(' ')
        .take(2)
        .map((e) => e.isNotEmpty ? e[0].toUpperCase() : '')
        .join();
    final colorIndex = name.length % AppColors.avatarColors.length;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.avatarColors[colorIndex],
            child: Text(
              initials,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                Row(
                  children: List.generate(5, (i) {
                    return Icon(
                      i < (review.rating ?? 0)
                          ? Icons.star
                          : Icons.star_border,
                      color: AppColors.star,
                      size: 14,
                    );
                  }),
                ),
                if (review.comment != null)
                  Text(
                    review.comment!,
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textSecondary),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}