import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/food/food_item_model.dart';
import '../../models/food/food_order_model.dart';
import '../restaurant/dining_establishment_provider.dart';

class CartItem {
  final FoodItem foodItem;
  int quantity;

  CartItem({required this.foodItem, required this.quantity});
  double get discountPrice => foodItem.discountedPrice * quantity;

  double get totalPrice => foodItem.priceAfterTax * quantity;

  double get unitPrice => foodItem.priceAfterTax;

  String get itemName => foodItem.foodName;
}

class CartProvider with ChangeNotifier {
  final List<CartItem> _items = [];
  final DiningEstablishmentRepository _establishmentRepository;

  CartProvider(this._establishmentRepository);

  List<CartItem> get items => _items;

  int get totalItems {
    return _items.fold(0, (sum, item) => sum + item.quantity);
  }

  double get totalPrice {
    return _items.fold(0.0, (sum, item) => sum + item.totalPrice);
  }

  double get subtotal {
    return _items.fold(0.0,
      (sum, item) => sum + (item.unitPrice * item.quantity),
    );
  }

  void addItem(FoodItem foodItem) {
    if (foodItem.quantity == 0) {
      print("Cannot add out-of-stock item: ${foodItem.foodName}");
      return;
    }

    final existingIndex = _items.indexWhere(
      (item) => item.foodItem.foodBeverageId == foodItem.foodBeverageId,
    );

    if (existingIndex >= 0) {
      if (_items[existingIndex].quantity < foodItem.quantity) {
        _items[existingIndex].quantity++;
      } else {
        print("Maximum quantity reached for: ${foodItem.foodName}");
      }
    } else {
      _items.add(CartItem(foodItem: foodItem, quantity: 1));
    }
    notifyListeners();
  }

  void removeItem(FoodItem foodItem) {
    final existingIndex = _items.indexWhere(
      (item) => item.foodItem.foodBeverageId == foodItem.foodBeverageId,
    );

    if (existingIndex >= 0) {
      if (_items[existingIndex].quantity > 1) {
        _items[existingIndex].quantity--;
      } else {
        _items.removeAt(existingIndex);
      }
      notifyListeners();
    }
  }

  void removeItemCompletely(FoodItem foodItem) {
    _items.removeWhere(
      (item) => item.foodItem.foodBeverageId == foodItem.foodBeverageId,
    );
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }

  bool isItemInCart(FoodItem foodItem) {
    return _items.any(
      (item) => item.foodItem.foodBeverageId == foodItem.foodBeverageId,
    );
  }

  int getItemQuantity(FoodItem foodItem) {
    final existingIndex = _items.indexWhere(
      (item) => item.foodItem.foodBeverageId == foodItem.foodBeverageId,
    );
    return existingIndex >= 0 ? _items[existingIndex].quantity : 0;
  }

  List<CartItem> get groupedItems => _items;

  FoodDetail createFoodDetailFromCartItem(CartItem cartItem) {
    final foodItem = cartItem.foodItem;

    final List<TaxDetail> taxDetails = [];

    for (final taxMapping in foodItem.taxMappings) {
      if (taxMapping.isActive) {
        final taxAmount =
            ((foodItem.discountedPrice == null? foodItem.price : foodItem.discountedPrice) * taxMapping.percentage / 100) *
            cartItem.quantity;
        taxDetails.add(
          TaxDetail(
            taxId: taxMapping.taxId,
            taxPercentage: taxMapping.percentage,
            taxAmount: taxAmount,
          ),
        );
      }
    }

    for (final serviceTax in foodItem.serviceTaxMappings) {
      if (serviceTax.isActive) {
        final taxAmount =
            (foodItem.servicePrice * serviceTax.percentage / 100) *
            cartItem.quantity;
        taxDetails.add(
          TaxDetail(
            taxId: serviceTax.taxId,
            taxPercentage: serviceTax.percentage,
            taxAmount: taxAmount,
          ),
        );
      }
    }

    return FoodDetail(
      foodBeverageId: foodItem.foodBeverageId,
      quantity: cartItem.quantity,
      price: foodItem.price,
      discountPercentage: foodItem.discountPercentage,
      discountedPrice: foodItem.discountedPrice,
      taxDetails: taxDetails,
    );
  }

  Future<int> _getBranchId() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final restaurantId = prefs.getInt('restaurant_id') ?? 0;

      if (_establishmentRepository.diningEstablishments.isEmpty) {
        await _establishmentRepository.retrieveAllEstablishmentDetails();
      }

      final matchingEstablishment = _establishmentRepository.diningEstablishments.firstWhere(
            (establishment) => establishment.establishmentId == restaurantId,
            orElse: () => _establishmentRepository.diningEstablishments.first,
          );

      return matchingEstablishment.outletId;
    } catch (e) {
      print('Error getting branch ID: $e');
      return 1;
    }
  }

  Future<FoodOrderRequest> createOrderRequest({
    required String guestName,
    required int? BookRoomMapId,
    required String roomNo,
    String table = "",
    String specialRequest = "",
    String source = "Mobile App",
    String mobile = "",
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final restaurantId = prefs.getInt('restaurant_id') ?? 0;

    final branchId = await _getBranchId();
    return FoodOrderRequest(
      branchId: branchId,
      restaurantId: restaurantId,
      source: source,
      mobileNumber: mobile,
      guestName: guestName,
      roomNo: roomNo,
      table: table,
      specialRequest: specialRequest,
      subTotal: subtotal,
      totalPrice: totalPrice,
      foodDetails: _items.map(createFoodDetailFromCartItem).toList(),
      bookingMapId: BookRoomMapId ,
    );

  }

  Map<String, dynamic> getCartSummary() {
    return {
      'totalItems': totalItems,
      'subtotal': subtotal,
      'totalPrice': totalPrice,
      'items': _items.map((item) => {
              'name': item.itemName,
              'quantity': item.quantity,
              'unitPrice': item.unitPrice,
              'totalPrice': item.totalPrice,
            },
          ).toList(),
    };
  }

  bool get isEmpty => _items.isEmpty;

  int getItemCount(int foodBeverageId) {
    final existingIndex = _items.indexWhere(
      (item) => item.foodItem.foodBeverageId == foodBeverageId,
    );
    return existingIndex >= 0 ? _items[existingIndex].quantity : 0;
  }

  void updateQuantity(FoodItem foodItem, int newQuantity) {
    if (newQuantity <= 0) {
      removeItemCompletely(foodItem);
      return;
    }

    final existingIndex = _items.indexWhere(
      (item) => item.foodItem.foodBeverageId == foodItem.foodBeverageId,
    );

    if (existingIndex >= 0) {
      _items[existingIndex].quantity = newQuantity;
    } else {
      _items.add(CartItem(foodItem: foodItem, quantity: newQuantity));
    }
    notifyListeners();
  }

  Map<String, double> get taxBreakdown {
    final taxMap = <String, double>{};

    for (final cartItem in _items) {
      final foodItem = cartItem.foodItem;

      for (final taxMapping in foodItem.taxMappings) {
        if (taxMapping.isActive) {
          final taxName = 'Tax ${taxMapping.percentage}%';
          final taxAmount = ((foodItem.discountedPrice==null?foodItem.price:foodItem.discountedPrice) * taxMapping.percentage / 100) * cartItem.quantity;
          taxMap[taxName] = (taxMap[taxName] ?? 0) + taxAmount;
        }
      }

      for (final serviceTax in foodItem.serviceTaxMappings) {
        if (serviceTax.isActive) {
          final taxName = 'Service Tax ${serviceTax.percentage}%';
          final taxAmount = (foodItem.servicePrice * serviceTax.percentage / 100) * cartItem.quantity;
          taxMap[taxName] = (taxMap[taxName] ?? 0) + taxAmount;
        }
      }
    }

    return taxMap;
  }

  double get totalTaxAmount {
    return taxBreakdown.values.fold(0.0, (sum, tax) => sum + tax);
  }
}