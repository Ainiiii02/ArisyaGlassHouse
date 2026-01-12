class BookingModel {
  final String venueTitle;
  final String eventName;
  final String eventType;
  final DateTime bookingDate;
  final String bookingSlot;
  final double depositPaid;
  final String paymentMethod;

  BookingModel({
    required this.venueTitle,
    required this.eventName,
    required this.eventType,
    required this.bookingDate,
    required this.bookingSlot,
    required this.depositPaid,
    required this.paymentMethod,
  });

  Map<String, dynamic> toMap() {
    return {
      "venueTitle": venueTitle,
      "eventName": eventName,
      "eventType": eventType,
      "bookingDate": bookingDate.toIso8601String(),
      "bookingSlot": bookingSlot,
      "depositPaid": depositPaid,
      "paymentMethod": paymentMethod,
      "createdAt": DateTime.now().toIso8601String(),
    };
  }

  factory BookingModel.fromMap(Map<String, dynamic> map) {
    return BookingModel(
      venueTitle: map["venueTitle"] ?? "",
      eventName: map["eventName"] ?? "",
      eventType: map["eventType"] ?? "",
      bookingDate: DateTime.parse(map["bookingDate"]),
      bookingSlot: map["bookingSlot"] ?? "",
      depositPaid: (map["depositPaid"] ?? 0).toDouble(),
      paymentMethod: map["paymentMethod"] ?? "",
    );
  }
}
