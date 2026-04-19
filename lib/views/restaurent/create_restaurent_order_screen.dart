import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/views/restaurent/restaurent_order_screen.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/utils/constant.dart';
import '../../core/utils/helpers.dart';
import '../../models/restaurant/restaurant_details_model.dart';
import '../../providers/food/best_selling_food_provider.dart';
import '../../providers/food_category/food_category_provider.dart';
import '../../providers/restaurant/restaurant_details_provider.dart';
import '../../widgets/filterdropdown/filter_dropdown.dart';
import '../../widgets/restaurant/bestseller_card.dart';
import '../../widgets/restaurant/category_card.dart';
import '../menu/menu_screen.dart';
import 'food/category_details.dart';

class CreateRestaurantOrderScreen extends StatefulWidget {
  final bool fromRestaurantDashboard;
  final bool fromAdminDashboard;
  final bool isfromnavbar;

  const CreateRestaurantOrderScreen({
    super.key,
    this.fromRestaurantDashboard = false,
    this.fromAdminDashboard = false,
    this.isfromnavbar = false,
  });

  @override
  State<CreateRestaurantOrderScreen> createState() =>
      _CreateRestaurantOrderScreenState();
}

class _CreateRestaurantOrderScreenState
    extends State<CreateRestaurantOrderScreen> {
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final restaurantProvider = Provider.of<RestaurantDetailsProvider>(
        context,
        listen: false,
      );
      final foodCategoryProvider = Provider.of<FoodCategoryProvider>(
        context,
        listen: false,
      );
      final bestSellingProvider = Provider.of<BestSellingFoodProvider>(
        context,
        listen: false,
      );
      bool success = await restaurantProvider.fetchAllAndSelectFirst(
        context: context,
      );
      restaurantProvider.fetchAllRestaurantDetails(context: context).then((
        success,
      ) async {
        if (success && restaurantProvider.restaurants.isNotEmpty) {
          final first = restaurantProvider.restaurants.last;
          restaurantProvider.setSelectedRestaurantId(first.restaurantId);

          final prefs = await SharedPreferences.getInstance();
          await prefs.setInt('restaurant_id', first.restaurantId);

          foodCategoryProvider.setRestaurantIds([first.restaurantId]);
          await foodCategoryProvider.fetchAllFoodCategories();
          await bestSellingProvider.fetchBestSellingFoodItems(
            restaurantId: first.restaurantId,
          );
        } else {
          await foodCategoryProvider.fetchAllFoodCategories();
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (!didPop) {
          widget.isfromnavbar == true
              ? Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => RestaurantOrdersScreen(),
                  ),
                )
              : Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => MenuScreen()),
                );
        }
      },
      child:
          Consumer3<
            RestaurantDetailsProvider,
            FoodCategoryProvider,
            BestSellingFoodProvider
          >(
            builder:
                (
                  context,
                  restaurantProvider,
                  foodCategoryProvider,
                  bestSellingProvider,
                  child,
                ) {
                  return ResponsiveBuilder(
                    builder: (context, sizingInfo) {
                      final isTablet =
                          sizingInfo.deviceScreenType ==
                          DeviceScreenType.tablet;

                      return Scaffold(
                        backgroundColor: Color(0xffE2E9E2),
                        floatingActionButton: LiveFloatingButton(
                          onTap: () {
                            pushFast(
                              context,
                              RestaurantOrdersScreen(isFromCreate: true),
                              ms: 100,
                              useRootNavigator: true,
                            );
                          },
                          isTablet: isTablet,
                        ),
                        floatingActionButtonLocation:
                            FloatingActionButtonLocation.endFloat,
                        body: Column(
                          children: [
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 0.w),
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  Container(
                                    height: isTablet ? 260.h : 240.h,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.only(
                                        bottomLeft: Radius.circular(21.r),
                                        bottomRight: Radius.circular(21.r),
                                      ),
                                      image: const DecorationImage(
                                        image: AssetImage(
                                          'assets/images/order.png',
                                        ),
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                  widget.fromRestaurantDashboard ||
                                          widget.fromAdminDashboard
                                      ? Positioned(
                                          top: 10.h,
                                          left: 15.w,
                                          right: 12.w,
                                          bottom: 130.h,
                                          child: Row(
                                            children: [
                                              IconButton(
                                                padding: EdgeInsets.zero,
                                                icon: Image.asset(
                                                  "assets/images/menu.png",
                                                  width: isTablet ? 24.w : 34.w,
                                                  height: isTablet
                                                      ? 24.w
                                                      : 34.w,
                                                  fit: BoxFit.contain,
                                                ),
                                                onPressed: () {
                                                  pushFast(
                                                    context,
                                                    MenuScreen(),
                                                    ms: 100,
                                                    useRootNavigator: true,
                                                  );
                                                },
                                              ),
                                            ],
                                          ),
                                        )
                                      : Positioned(
                                          top: 25.h,
                                          left: 15.w,
                                          right: 12.w,
                                          bottom: 180.h,
                                          child: Row(
                                            children: [
                                              Container(
                                                height: isTablet ? 24.h : 30.h,
                                                width: isTablet ? 24.w : 29.w,
                                                decoration: BoxDecoration(
                                                  color: Color(0xffFFFFFF),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                        5.r,
                                                      ),
                                                ),
                                                child: IconButton(
                                                  padding: EdgeInsets.only(
                                                    left: isTablet ? 4.w : 6.w,
                                                  ),
                                                  icon: Icon(
                                                    Icons.arrow_back_ios,
                                                    size: isTablet
                                                        ? 8.sp
                                                        : 14.sp,
                                                  ),
                                                  onPressed: () =>
                                                      widget.isfromnavbar ==
                                                          true
                                                      ? Navigator.push(
                                                          context,
                                                          MaterialPageRoute(
                                                            builder: (context) =>
                                                                RestaurantOrdersScreen(),
                                                          ),
                                                        )
                                                      : Navigator.push(
                                                          context,
                                                          MaterialPageRoute(
                                                            builder: (context) =>
                                                                MenuScreen(),
                                                          ),
                                                        ),
                                                ),
                                              ),
                                              // Expanded(
                                              //   child: Center(
                                              //     child: Text(
                                              //       'Restaurant Orders',
                                              //       style: TextStyle(
                                              //         fontSize: isTablet ? 12.sp : 14.sp,
                                              //         fontWeight: FontWeight.w800,
                                              //         color: Colors.black87,
                                              //       ),
                                              //     ),
                                              //   ),
                                              // ),
                                              SizedBox(width: 44.w),
                                            ],
                                          ),
                                        ),
                                ],
                              ),
                            ),
                            SizedBox(height: 8.h),
                            Expanded(
                              child: Padding(
                                padding: EdgeInsets.symmetric(horizontal: 8.w),
                                child: _buildContent(
                                  restaurantProvider,
                                  foodCategoryProvider,
                                  bestSellingProvider,
                                  isTablet,
                                ),
                              ),
                            ),
                            SizedBox(height: 8.h),
                          ],
                        ),
                      );
                    },
                  );
                },
          ),
    );
  }

  Future<void> _onRestaurantSelected(String v) async {
    final restaurantProvider = Provider.of<RestaurantDetailsProvider>(
      context,
      listen: false,
    );
    final foodCategoryProvider = Provider.of<FoodCategoryProvider>(
      context,
      listen: false,
    );
    final bestSellingProvider = Provider.of<BestSellingFoodProvider>(
      context,
      listen: false,
    );

    final restaurants = restaurantProvider.restaurants;
    RestaurantDetailsModel? match;

    try {
      match = restaurants.firstWhere((r) => r.restaurantName == v);
    } catch (_) {
      match = null;
    }

    final prefs = await SharedPreferences.getInstance();

    if (match != null && match.restaurantId != 0) {
      restaurantProvider.setSelectedRestaurantId(match.restaurantId);
      await prefs.setInt('restaurant_id', match.restaurantId);

      foodCategoryProvider.setRestaurantIds([match.restaurantId]);
      await Future.wait([
        foodCategoryProvider.fetchAllFoodCategories(),
        bestSellingProvider.fetchBestSellingFoodItems(
          restaurantId: match.restaurantId,
        ),
      ]);
    } else {
      restaurantProvider.setSelectedRestaurantId(null);
      await prefs.remove('restaurant_id');

      foodCategoryProvider.setRestaurantIds([]);
      await Future.wait([
        foodCategoryProvider.fetchAllFoodCategories(),
        bestSellingProvider.fetchBestSellingFoodItems(restaurantId: null),
      ]);
    }
  }

  Widget _buildContent(
    RestaurantDetailsProvider restaurantProvider,
    FoodCategoryProvider foodCategoryProvider,
    BestSellingFoodProvider bestSellingProvider,
    bool isTablet,
  ) {
    final activeCategories = foodCategoryProvider.foodCategories
        .where((category) => category.status == true)
        .toList();

    if (restaurantProvider.isLoading ||
        foodCategoryProvider.isLoading ||
        bestSellingProvider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final restaurants = restaurantProvider.restaurants;
    final names = restaurants
        .where((stautus) => stautus.status == true)
        .map((r) => r.restaurantName)
        .toList();
    final hasRestaurants = names.isNotEmpty;
    final dropdownItems = hasRestaurants ? names : const ['No restaurants'];
    String currentValue;
    if (restaurantProvider.selectedRestaurantId != null) {
      RestaurantDetailsModel? sel;
      try {
        sel = restaurants.firstWhere(
          (r) => r.restaurantId == restaurantProvider.selectedRestaurantId,
        );
      } catch (_) {
        sel = null;
      }
      if (sel != null && sel.restaurantId != 0) {
        currentValue = sel.restaurantName;
      } else {
        currentValue = dropdownItems.first;
      }
    } else {
      currentValue = dropdownItems.first;
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 8.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Food Category 😋',
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 14.sp,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(
                width: MediaQuery.of(context).size.width * 0.35,
                child: FilterDropdown(
                  isTablet: isTablet,
                  items: dropdownItems,
                  currentValue: currentValue,
                  onChanged: (v) {
                    _onRestaurantSelected(v);
                  },
                  dropdownWidth: MediaQuery.of(context).size.width * 0.35,
                ),
              ),
            ],
          ),
          SizedBox(height: 1.h),
          Padding(
            padding: EdgeInsets.fromLTRB(8.w, 2.h, 8.w, 0),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12.r),
              ),
              padding: EdgeInsets.all(9.w),
              margin: EdgeInsets.symmetric(vertical: 9.h),
              child: SizedBox(
                height: isTablet ? 220.h : 168.h,
                child: activeCategories.isEmpty
                    ? Center(
                        child: Text(
                          'No active food categories available',
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 14.sp,
                            color: Colors.grey,
                          ),
                        ),
                      )
                    : GridView.builder(
                        padding: EdgeInsets.zero,
                        scrollDirection: Axis.horizontal,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 4.h,
                          crossAxisSpacing: 8.w,
                          childAspectRatio: isTablet ? 1.2 : 1.0,
                        ),
                        itemCount: activeCategories.length,
                        itemBuilder: (context, index) {
                          final category = activeCategories[index];
                          return CategoryCard(
                            image: '${BaseUrl.imageUrl}${category.imageUrl}',
                            label: category.foodCategoryName,
                            isTablet: isTablet,
                            isNetworkImage: true,
                            onTap: () async {
                              pushFast(
                                context,
                                CategoryDetails(
                                  isfromnavbar: widget.isfromnavbar,
                                  categoryId: category.foodCategoryId,
                                  categoryName: category.foodCategoryName,
                                ),
                                ms: 100,
                                useRootNavigator: true,
                              );
                            },
                          );
                        },
                      ),
              ),
            ),
          ),
          SizedBox(height: 8.h),
          Padding(
            padding: EdgeInsets.fromLTRB(8.w, 2.h, 8.w, 0),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8.r),
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFC9E9C0), Color(0xFFFFFFFF)],
                ),
              ),
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 5.h,
                    ),
                    child: Row(
                      children: [
                        Text(
                          'Bestseller',
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 14.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildBestSellerContent(
                    bestSellingProvider,
                    isTablet,
                    widget.isfromnavbar,
                  ),
                  SizedBox(height: 13.h),
                ],
              ),
            ),
          ),
          SizedBox(height: 12.h),
        ],
      ),
    );
  }
}

Widget _buildBestSellerContent(
  BestSellingFoodProvider provider,
  bool isTablet,
  bool isfromnavbar,
) {
  if (provider.errorMessage != null) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 20.h),
      child: Column(
        children: [
          Text(
            'Error loading bestsellers: ${provider.errorMessage}',
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 12.sp,
              color: Colors.red,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8.h),
          ElevatedButton(
            onPressed: () => provider.fetchBestSellingFoodItems(),
            child: Text(
              'Retry',
              style: TextStyle(fontSize: isTablet ? 7.sp : 10.sp),
            ),
          ),
        ],
      ),
    );
  }

  if (provider.bestSellingFoods.isEmpty) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 20.h),
      child: Text(
        'No bestsellers available',
        style: TextStyle(fontSize: isTablet ? 8.sp : 12.sp, color: Colors.grey),
      ),
    );
  }
  return Padding(
    padding: const EdgeInsets.all(4.0),
    child: SizedBox(
      height: isTablet ? 220.h : 145.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: provider.bestSellingFoods.length,
        separatorBuilder: (_, __) => SizedBox(width: 4.w),
        itemBuilder: (context, index) {
          final foodItem = provider.bestSellingFoods[index];
          return BestsellerCard(
            title: foodItem.foodName,
            //subtitle: 'Sold: ${foodItem.totalSold} • ${foodItem.sellingPercentage}%',
            price: foodItem.priceAfterTax,
            originalPrice: foodItem.hasDiscount ? foodItem.price : null,
            discountPercentage: foodItem.hasDiscount
                ? foodItem.discountPercentage
                : null,
            image: 'assets/images/bestseller.png',
            isTablet: isTablet,
            imagePath: foodItem.imageUrl ?? '',
            onTap: () {
              pushFast(
                context,
                CategoryDetails(
                  categoryId: foodItem.categoryId,
                  categoryName: foodItem.categoryName,
                  isfromnavbar: isfromnavbar,
                ),
                ms: 100,
                useRootNavigator: true,
              );
            },
          );
        },
      ),
    ),
  );
}

class Bestseller {
  final String image;
  final String title;
  final String subtitle;
  final double price;

  Bestseller({
    required this.image,
    required this.title,
    required this.subtitle,
    required this.price,
  });
}

class Order {
  final String image;
  final String title;
  final String subtitle;
  final double price;
  final String status;

  Order({
    required this.image,
    required this.title,
    required this.subtitle,
    required this.price,
    required this.status,
  });
}

class Category {
  final String image;
  final String label;

  Category({required this.image, required this.label});
}

final List<Category> _categories = [
  Category(image: 'assets/images/burger.png', label: 'Burgers'),
  Category(image: 'assets/images/burger.png', label: 'Chicken'),
  Category(image: 'assets/images/burger.png', label: 'Bread & Omelette'),
  Category(image: 'assets/images/burger.png', label: 'Maggi'),
  Category(image: 'assets/images/burger.png', label: 'Beverages'),
  Category(image: 'assets/images/burger.png', label: 'Desserts'),
  Category(image: 'assets/images/burger.png', label: 'Milkshakes'),
  Category(image: 'assets/images/burger.png', label: 'Waffles'),
  Category(image: 'assets/images/waffle_circle.png', label: 'Waffles'),
];

final List<Bestseller> _bestsellers = List.generate(
  4,
  (i) => Bestseller(
    image: 'assets/images/bestseller.png',
    title: 'Chicken burger',
    subtitle: '100 gr chicken + tomato + lettuce',
    price: 20.0,
  ),
);

class LiveFloatingButton extends StatefulWidget {
  final VoidCallback? onTap;
  final bool isTablet;

  const LiveFloatingButton({super.key, this.onTap, required this.isTablet});

  @override
  _LiveFloatingButtonState createState() => _LiveFloatingButtonState();
}

class _LiveFloatingButtonState extends State<LiveFloatingButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (_, __) {
          return CustomPaint(
            painter: LiveBorderPainter(progress: _controller.value),
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: widget.isTablet ? 12.w : 12.w,
                vertical: widget.isTablet ? 6.h : 6.h,
              ),
              decoration: BoxDecoration(
                color: Color(0xFFE54B4B),
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: Colors.red.withOpacity(0.6),
                    blurRadius: 25,
                    spreadRadius: 3,
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Live',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: widget.isTablet ? 8.sp : 14.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(width: 6.w),
                  Image.asset(
                    "assets/images/live.png",
                    height: widget.isTablet ? 12.h : 14.h,
                    width: widget.isTablet ? 12.w : 14.w,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class LiveBorderPainter extends CustomPainter {
  final double progress;

  LiveBorderPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(30));

    final borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    canvas.drawRRect(rrect, borderPaint);

    final path = Path()..addRRect(rrect);
    final metric = path.computeMetrics().first;

    final highlightLength = 50;
    final start = metric.length * progress;
    final end = start + highlightLength;

    final animatedPaint = Paint()
      ..shader = RadialGradient(
        colors: [Colors.white.withOpacity(0.9), Colors.white.withOpacity(0.0)],
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;

    final highlightPath = metric.extractPath(
      start % metric.length,
      end % metric.length,
    );

    canvas.drawPath(highlightPath, animatedPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
