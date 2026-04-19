import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../../providers/cart/cart_provider.dart';
import '../../models/food/food_item_model.dart';

class ItemListSection extends StatelessWidget {
  final List<CartItem> cartItems;

  const ItemListSection({super.key, required this.cartItems});

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.of(context).size.width > 600;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Heading
        Text(
          'Items Added',
          style: GoogleFonts.inter(
            fontSize: isTablet ? 8.sp : 14.sp,
            fontWeight: FontWeight.w500,
            height: 1.0,
            color: Colors.black,
          ),
        ),
        SizedBox(height: 8.h),

        // Items box
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(10.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8.r),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0D000000),
                blurRadius: 66,
                offset: Offset(0, 4),
              ),
            ],
            border: const Border(
              bottom: BorderSide(color: Color(0xFFE6E6E6), width: 1),
            ),
          ),
          child: cartItems.isEmpty
              ? Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 20.h),
              child: Text(
                'No items added',
                style: GoogleFonts.inter(
                  fontSize: isTablet ? 8.sp : 14.sp,
                  color: Colors.grey,
                ),
              ),
            ),
          )
              : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ...cartItems.map(
                    (cartItem) => Column(
                  children: [
                    _ItemRow(cartItem: cartItem),
                    if (cartItems.indexOf(cartItem) !=
                        cartItems.length - 1)
                      SizedBox(height: 12.h),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ItemRow extends StatelessWidget {
  final CartItem cartItem;

  const _ItemRow({required this.cartItem});

  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    final isTablet = MediaQuery.of(context).size.width > 600;

    // Use placeholder icons based on food type or name
    final String iconPath = _getIconForFoodItem(cartItem.foodItem);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Image.asset(
              iconPath,
              width: isTablet ? 11.w : 15.w,
              height: isTablet ? 11.w : 15.w,
              fit: BoxFit.contain,
            ),
            SizedBox(width: 6.w),
            // product name expands
            Expanded(
              child: Row(
                children: [
                  Text(
                    cartItem.itemName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      fontSize: isTablet ? 7.sp : 13.sp,
                      fontWeight: FontWeight.w500,
                      height: 1.0,
                      color: Colors.black,
                    ),
                  ),
                  if (cartItem.foodItem.discountPercentage != null && cartItem.foodItem.discountPercentage > 0)
                    Align(
                      alignment: Alignment.topRight,
                      child: Container(
                        margin: EdgeInsets.all(isTablet ? 2.r : 4.r),
                        padding: EdgeInsets.symmetric(
                          horizontal: isTablet ? 4.w : 6.w,
                          vertical: isTablet ? 1.h : 2.h,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                        child: Text(
                          '${cartItem.foodItem.discountPercentage!.toStringAsFixed(0)}% OFF',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: isTablet ? 6.sp : 8.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(width: 10.w),
            _SquareButton.minus(
              onPressed: () {
                cartProvider.removeItem(cartItem.foodItem);
              },
            ),
            SizedBox(width: 7.w),
            _QtyNumber(text: cartItem.quantity.toString().padLeft(2, '0')),
            SizedBox(width: 7.w),
            _SquareButton.plus(
              onPressed: () {
                cartProvider.addItem(cartItem.foodItem);
              },
            ),
          ],
        ),
        // price
        Padding(
          padding: EdgeInsets.only(left: 21.w, top: 6.h),
          child: Text(
            '₹ ${cartItem.discountPrice.toStringAsFixed(2)}',
            style: GoogleFonts.inter(
              fontSize: isTablet ? 8.sp : 14.sp,
              fontWeight: FontWeight.w600,
              height: 1.0,
              color: const Color(0xFF00AA5B),
            ),
          ),
        ),
      ],
    );
  }

  String _getIconForFoodItem(FoodItem foodItem) {
    // Simple logic to determine icon based on food name or type
    final name = foodItem.foodName.toLowerCase();
    if (name.contains('capsicum') || name.contains('vegetable')) {
      return 'assets/images/green.png';
    } else if (name.contains('meat') || name.contains('chicken')) {
      return 'assets/images/red.png';
    } else {
      return 'assets/images/green.png'; // default
    }
  }
}

class _QtyNumber extends StatelessWidget {
  const _QtyNumber({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.of(context).size.width > 600;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      child: Text(
        text,
        style: GoogleFonts.inter(
          fontSize: isTablet ? 7.sp : 12.sp,
          fontWeight: FontWeight.w500,
          height: 1.0,
          color: Colors.black,
        ),
      ),
    );
  }
}

class _SquareButton extends StatelessWidget {
  final VoidCallback onPressed;
  final Widget child;

  const _SquareButton({required this.onPressed, required this.child});

  factory _SquareButton.minus({required VoidCallback onPressed}) {
    return _SquareButton(
      onPressed: onPressed,
      child: SizedBox(
        width: 6.3.w,
        height: 1.82.h,
        child: const DecoratedBox(
          decoration: BoxDecoration(color: Colors.black),
        ),
      ),
    );
  }

  factory _SquareButton.plus({required VoidCallback onPressed}) {
    return _SquareButton(
      onPressed: onPressed,
      child: SizedBox(
        width: 11.67.w,
        height: 11.67.w,
        child: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 1.82.w,
              height: 11.67.w,
              child: const DecoratedBox(
                decoration: BoxDecoration(color: Colors.black),
              ),
            ),
            SizedBox(
              width: 11.67.w,
              height: 1.82.h,
              child: const DecoratedBox(
                decoration: BoxDecoration(color: Colors.black),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.of(context).size.width > 600;
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: isTablet ? 14.w : 25.w,
        height: isTablet ? 14.w : 25.w,
        padding: EdgeInsets.all(isTablet ? 2.w : 4.w),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(4.r),
          border: Border.all(color: const Color(0xFFE3E3E3), width: 1),
          color: Colors.white,
        ),
        alignment: Alignment.center,
        child: FittedBox(child: child),
      ),
    );
  }
}