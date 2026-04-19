// payroll/food/best_selling_food_model.dart

class BestSellingFoodModel {
  final int foodBeverageId;
  final String foodName;
  final String? imageUrl;
  final int categoryId;
  final String categoryName;
  final double discountPercentage;
  final double price;
  final int totalSold;
  final double sellingPercentage;
  final double priceAfterTax;

  BestSellingFoodModel({
    required this.foodBeverageId,
    required this.foodName,
    this.imageUrl,
    required this.categoryId,
    required this.categoryName,
    required this.discountPercentage,
    required this.price,
    required this.totalSold,
    required this.sellingPercentage,
    required this.priceAfterTax,
  });

  factory BestSellingFoodModel.fromJson(Map<String, dynamic> json) {
    return BestSellingFoodModel(
      foodBeverageId: json['foodBeverageId'] ?? 0,
      foodName: json['foodName'] ?? '',
      imageUrl: json['imageUrl'],
      categoryId: json['categoryId'] ?? 0,
      categoryName: json['categoryName'] ?? '',
      discountPercentage: (json['discountPercentage'] ?? 0.0).toDouble(),
      price: (json['price'] ?? 0.0).toDouble(),
      totalSold: json['totalSold'] ?? 0,
      sellingPercentage: (json['sellingPercentage'] ?? 0.0).toDouble(),
      priceAfterTax: (json['priceAfterTax'] ?? 0.0).toDouble(),
    );
  }

  // Calculate discounted price
  double get discountedPrice {
    if (discountPercentage > 0) {
      return price - (price * discountPercentage / 100);
    }
    return price;
  }

  // Check if item has discount
  bool get hasDiscount => discountPercentage > 0;
}

//[
//     {
//         "foodBeverageId": 4,
//         "foodName": "Rice",
//         "imageUrl": null,
//         "categoryId": 4,
//         "categoryName": "Green (Loose)",
//         "discountPercentage": 0.00,
//         "price": 1000.00,
//         "totalSold": 7,
//         "sellingPercentage": 100
//     },
//     {
//         "foodBeverageId": 5,
//         "foodName": "Chicken Barker",
//         "imageUrl": "FoodImages/c55c037c-b24f-4aa2-8bb4-fc9adc73a564_20251029_100103163.jpg",
//         "categoryId": 6,
//         "categoryName": "Chicken",
//         "discountPercentage": 0.00,
//         "price": 500.00,
//         "totalSold": 0,
//         "sellingPercentage": 0
//     },
//     {
//         "foodBeverageId": 6,
//         "foodName": "Barker",
//         "imageUrl": "FoodImages/c55c037c-b24f-4aa2-8bb4-fc9adc73a564_20251029_100316280.jpg",
//         "categoryId": 6,
//         "categoryName": "Chicken",
//         "discountPercentage": 0.00,
//         "price": 600.00,
//         "totalSold": 0,
//         "sellingPercentage": 0
//     },
//     {
//         "foodBeverageId": 7,
//         "foodName": "Spicy Veggie Pizza",
//         "imageUrl": "FoodImages/image (11)_20251029_100450106.png",
//         "categoryId": 5,
//         "categoryName": "Burgers",
//         "discountPercentage": 0.00,
//         "price": 399.00,
//         "totalSold": 0,
//         "sellingPercentage": 0
//     },
//     {
//         "foodBeverageId": 8,
//         "foodName": "Burger",
//         "imageUrl": "FoodImages/1 (1)_20251029_100616400.png",
//         "categoryId": 4,
//         "categoryName": "Green (Loose)",
//         "discountPercentage": 0.00,
//         "price": 250.00,
//         "totalSold": 0,
//         "sellingPercentage": 0
//     },
//     {
//         "foodBeverageId": 9,
//         "foodName": "Burger chicken",
//         "imageUrl": "FoodImages/image (5)_20251029_111834933.png",
//         "categoryId": 4,
//         "categoryName": "Green (Loose)",
//         "discountPercentage": 0.00,
//         "price": 200.00,
//         "totalSold": 0,
//         "sellingPercentage": 0
//     }
// ]
