class MandiPriceModel {
  final int id;
  final String state;
  final String district;
  final String market;
  final String commodity;
  final String? variety;
  final double minPrice;
  final double maxPrice;
  final double modalPrice;
  final DateTime priceDate;

  MandiPriceModel({
    required this.id,
    required this.state,
    required this.district,
    required this.market,
    required this.commodity,
    this.variety,
    required this.minPrice,
    required this.maxPrice,
    required this.modalPrice,
    required this.priceDate,
  });

  factory MandiPriceModel.fromJson(Map<String, dynamic> json) => MandiPriceModel(
        id: json['id'] as int,
        state: json['state'] as String,
        district: json['district'] as String,
        market: json['market'] as String,
        commodity: json['commodity'] as String,
        variety: json['variety'] as String?,
        minPrice: double.parse(json['min_price'].toString()),
        maxPrice: double.parse(json['max_price'].toString()),
        modalPrice: double.parse(json['modal_price'].toString()),
        priceDate: DateTime.parse(json['price_date'] as String),
      );
}
