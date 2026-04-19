class ItemListModel {
  final String message;
  final ItemListData data;

  ItemListModel({required this.message, required this.data});

  factory ItemListModel.fromJson(Map<String, dynamic> json) {
    return ItemListModel(
      message: json['message'] ?? '',
      data: ItemListData.fromJson(json['data'] ?? {}),
    );
  }
}

class ItemListData {
  final List<Item> items;
  final Pagination pagination;

  ItemListData({required this.items, required this.pagination});

  factory ItemListData.fromJson(Map<String, dynamic> json) {
    return ItemListData(
      items: (json['items'] as List? ?? [])
          .map((item) => Item.fromJson(item))
          .toList(),
      pagination: Pagination.fromJson(json['pagination'] ?? {}),
    );
  }
}

class Item {
  final int itemId;
  final String itemName;
  final String itemType;
  final int measurementId;
  final String measurementName;
  final double purchaseRate;
  final double openingStock;
  final String description;
  final String itemImage;
  final String itemCode;
  final String hsnCode;
  final int? taxId;
  final String taxName;
  final double? gstpercentage;
  final double taxAmount;
  final int? minimumStockLevel;
  final bool status;
  final DateTime createdDate;
  final DateTime? updatedDate;
  final List<TimeLine> timeLine;

  Item({
    required this.itemId,
    required this.itemName,
    required this.itemType,
    required this.measurementId,
    required this.measurementName,
    required this.purchaseRate,
    required this.openingStock,
    required this.description,
    required this.itemImage,
    required this.itemCode,
    required this.hsnCode,
    required this.taxId,
    required this.taxName,
    required this.gstpercentage,
    required this.taxAmount,
    required this.minimumStockLevel,
    required this.status,
    required this.createdDate,
    required this.updatedDate,
    required this.timeLine,
  });

  factory Item.fromJson(Map<String, dynamic> json) {
    return Item(
      itemId: json['itemId'] ?? 0,
      itemName: json['itemName'] ?? '',
      itemType: json['itemType'] ?? '',
      measurementId: json['measurementId'] ?? 0,
      measurementName: json['measurementName'] ?? '',
      purchaseRate: (json['purchaseRate'] ?? 0.0).toDouble(),
      openingStock: (json['openingStock'] ?? 0.0).toDouble(),
      description: json['description'] ?? 'No Description',
      itemImage: json['itemImage'] ?? '',
      itemCode: json['itemCode'] ?? '',
      hsnCode: json['hsnCode'] ?? '',
      taxId: json['taxId'],
      taxName: json['taxName'] ?? '',
      gstpercentage: json['gstpercentage'] != null
          ? (json['gstpercentage'] as num?)?.toDouble()
          : null,
      taxAmount: (json['taxAmount'] ?? 0.0).toDouble(),
      minimumStockLevel: json['minimumStockLevel'],
      status: json['status'] ?? false,
      createdDate: DateTime.parse(
        json['createdDate'] ?? DateTime.now().toIso8601String(),
      ),
      updatedDate: json['updatedDate'] != null
          ? DateTime.parse(json['updatedDate'])
          : null,
      timeLine: (json['timeLine'] as List? ?? [])
          .map(
            (timeline) =>
                TimeLine.fromJson(timeline as Map<String, dynamic>? ?? {}),
          )
          .toList(),
    );
  }
}

class TimeLine {
  final int itemId;
  final String itemName;
  final int measurementId;
  final String measurementName;
  final String transcationType;
  final double quantity;
  final double unitCost;
  final DateTime date;

  TimeLine({
    required this.itemId,
    required this.itemName,
    required this.measurementId,
    required this.measurementName,
    required this.transcationType,
    required this.quantity,
    required this.unitCost,
    required this.date,
  });

  factory TimeLine.fromJson(Map<String, dynamic> json) {
    return TimeLine(
      itemId: json['itemId'] ?? 0,
      itemName: json['itemName'] ?? '',
      measurementId: json['measurementId'] ?? 0,
      measurementName: json['measurementName'] ?? '',
      transcationType: json['transcationType'] ?? '',
      quantity: (json['quantity'] ?? 0.0).toDouble(),
      unitCost: (json['unitCost'] ?? 0.0).toDouble(),
      date: DateTime.parse(json['date'] ?? DateTime.now().toIso8601String()),
    );
  }
}

class Pagination {
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  Pagination({
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory Pagination.fromJson(Map<String, dynamic> json) {
    return Pagination(
      total: json['total'] ?? 0,
      page: json['page'] ?? 1,
      limit: json['limit'] ?? 10,
      totalPages: json['totalPages'] ?? 1,
    );
  }
}
