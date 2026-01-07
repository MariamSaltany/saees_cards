class QRCardModel {
  final String cardNumber;
  final String uuid;
  final String expiry;
  final String cardType;
  final String rawData;

  QRCardModel({
    required this.cardNumber,
    required this.uuid,
    required this.expiry,
    required this.cardType,
    required this.rawData,
  });
}
