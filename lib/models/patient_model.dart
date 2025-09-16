class PatientModel {
  final String? id;
  final String name;
  final String executive;
  final String payment;
  final String phone;
  final String address;
  final String totalAmount;
  final String discountAmount;
  final String advanceAmount;
  final String balanceAmount;
  final String dateNdTime;
  final String male;
  final String female;
  final String branch;
  final String treatments;

  PatientModel({
    this.id,
    required this.name,
    required this.executive,
    required this.payment,
    required this.phone,
    required this.address,
    required this.totalAmount,
    required this.discountAmount,
    required this.advanceAmount,
    required this.balanceAmount,
    required this.dateNdTime,
    required this.male,
    required this.female,
    required this.branch,
    required this.treatments,
  });

  factory PatientModel.fromJson(Map<String, dynamic> json) {
    return PatientModel(
      id: json['id']?.toString(),
      name: json['name']?.toString() ?? '',
      executive: json['executive']?.toString() ?? '',
      payment: json['payment']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      totalAmount: json['total_amount']?.toString() ?? '',
      discountAmount: json['discount_amount']?.toString() ?? '',
      advanceAmount: json['advance_amount']?.toString() ?? '',
      balanceAmount: json['balance_amount']?.toString() ?? '',
      dateNdTime: json['date_nd_time']?.toString() ?? '',
      male: json['male']?.toString() ?? '',
      female: json['female']?.toString() ?? '',
      branch: json['branch']?.toString() ?? '',
      treatments: json['treatments']?.toString() ?? '',
    );
  }

  Map<String, String> toFormData() {
    return {
      if (id != null && id!.isNotEmpty) 'id': id!,
      'name': name,
      'excecutive': executive,
      'payment': payment,
      'phone': phone,
      'address': address,
      'total_amount': totalAmount,
      'discount_amount': discountAmount,
      'advance_amount': advanceAmount,
      'balance_amount': balanceAmount,
      'date_nd_time': dateNdTime,
      'male': male,
      'female': female,
      'branch': branch,
      'treatments': treatments,
    };
  }
}
