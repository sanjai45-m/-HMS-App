import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../providers/cart/cart_provider.dart';

class BillDetailsSection extends StatelessWidget {
  final double subtotal;
  final double total;
  final List<CartItem> cartItems;
  final Map<String, double> taxBreakdown;
  final double totalTax;

  const BillDetailsSection({
    super.key,
    required this.subtotal,
    required this.total,
    required this.cartItems,
    required this.taxBreakdown,
    required this.totalTax,
  });

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.of(context).size.width > 600;

    // Calculate total from subtotal + all taxes
    final calculatedTotal = subtotal + taxBreakdown.values.fold(0.0, (sum, tax) => sum + tax);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 🔹 Heading
        Text(
          'Bill Details',
          style: GoogleFonts.inter(
            fontSize: isTablet ? 8.sp : 14.sp,
            fontWeight: FontWeight.w500,
            height: 1.0,
            color: Colors.black,
          ),
        ),
        SizedBox(height: 10.h),
        // 🔹 Card container
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(12.w),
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
          child: Column(
            children: [
              // List all cart items
              ...cartItems.expand(
                    (cartItem) => [
                  _billRow(
                    '${cartItem.quantity}x ${cartItem.itemName}',
                    '₹ ${cartItem.discountPrice.toStringAsFixed(2)}',
                    isTablet,
                  ),
                  SizedBox(height: 8.h),
                ],
              ),



              // Tax breakdown
              if (taxBreakdown.isNotEmpty) ...[
                ...taxBreakdown.entries.map(
                      (entry) => Padding(
                    padding: EdgeInsets.only(bottom: 4.h),
                    child: _billRow(entry.key, '₹ ${entry.value.toStringAsFixed(2)}',isTablet),
                  ),
                ),
                SizedBox(height: 8.h),
              ],
              // Subtotal
              _billRow('Subtotal', '₹ ${subtotal.toStringAsFixed(2)}', isTablet),

              // 🔹 Dashed divider
              Padding(
                padding: EdgeInsets.symmetric(vertical: 10.h),
                child: CustomPaint(
                  size: Size(double.infinity, 1.h),
                  painter: _DashedLinePainter(),
                ),
              ),

              // 🔹 Total Row
              Padding(
                padding: EdgeInsets.only(top: 4.h),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total',
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 14.sp,
                        fontWeight: FontWeight.w700,
                        height: 1.0,
                        color: Colors.black,
                      ),
                    ),
                    Text(
                      '₹ ${subtotal.toStringAsFixed(2)}',
                      style: GoogleFonts.inter(
                        fontSize: isTablet ? 8.sp : 14.sp,
                        fontWeight: FontWeight.w700,
                        height: 1.0,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _billRow(String name, String price, bool isTablet) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            name,
            style: GoogleFonts.inter(
              fontSize: isTablet ? 7.sp : 13.sp,
              fontWeight: FontWeight.w400,
              height: 1.2,
              color: Colors.black,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Text(
          price,
          style: GoogleFonts.inter(
            fontSize: isTablet ? 7.sp : 12.sp,
            fontWeight: FontWeight.w400,
            height: 1.2,
            color: Colors.black,
          ),
        ),
      ],
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFE7E7E7)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    const dash = 10.0;
    const gap = 10.0;
    double x = 0;
    while (x < size.width) {
      canvas.drawLine(Offset(x, 0), Offset(x + dash, 0), paint);
      x += dash + gap;
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}