import 'package:pos/core/database/app_database.dart';

class ProductPrice {
  final int orderTypeId;
  final double price;

  ProductPrice({required this.orderTypeId, required this.price});
}

class ProductWithPrice {
  final Product product;
  final int sellingPrice;

  ProductWithPrice({required this.product, required this.sellingPrice});
}
