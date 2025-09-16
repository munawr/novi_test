// To parse this JSON data, do
//
//     final treatmentModel = treatmentModelFromJson(jsonString);

import 'dart:convert';

TreatmentModel treatmentModelFromJson(String str) =>
    TreatmentModel.fromJson(json.decode(str));

String treatmentModelToJson(TreatmentModel data) => json.encode(data.toJson());

class TreatmentModel {
  bool status;
  String message;
  List<Treatment> treatments;

  TreatmentModel({
    required this.status,
    required this.message,
    required this.treatments,
  });

  factory TreatmentModel.fromJson(Map<String, dynamic> json) => TreatmentModel(
    status: json["status"],
    message: json["message"],
    treatments: List<Treatment>.from(
      json["treatments"].map((x) => Treatment.fromJson(x)),
    ),
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "message": message,
    "treatments": List<dynamic>.from(treatments.map((x) => x.toJson())),
  };
}

class Treatment {
  int id;
  List<TreatmentBranch> branches;
  String name;
  String duration;
  String price;
  bool isActive;
  DateTime createdAt;
  DateTime updatedAt;

  Treatment({
    required this.id,
    required this.branches,
    required this.name,
    required this.duration,
    required this.price,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Treatment.fromJson(Map<String, dynamic> json) => Treatment(
    id: json["id"],
    branches: List<TreatmentBranch>.from(
      json["branches"].map((x) => TreatmentBranch.fromJson(x)),
    ),
    name: json["name"],
    duration: json["duration"],
    price: json["price"],
    isActive: json["is_active"],
    createdAt: DateTime.parse(json["created_at"]),
    updatedAt: DateTime.parse(json["updated_at"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "branches": List<dynamic>.from(branches.map((x) => x.toJson())),
    "name": name,
    "duration": duration,
    "price": price,
    "is_active": isActive,
    "created_at": createdAt.toIso8601String(),
    "updated_at": updatedAt.toIso8601String(),
  };
}

class TreatmentBranch {
  int id;
  String name;
  int patientsCount;
  Location location;
  Phone phone;
  Mail mail;
  Address address;
  String gst;
  bool isActive;

  TreatmentBranch({
    required this.id,
    required this.name,
    required this.patientsCount,
    required this.location,
    required this.phone,
    required this.mail,
    required this.address,
    required this.gst,
    required this.isActive,
  });

  factory TreatmentBranch.fromJson(Map<String, dynamic> json) =>
      TreatmentBranch(
        id: json["id"],
        name: json["name"],
        patientsCount: json["patients_count"],
        location: locationValues.map[json["location"]]!,
        phone: phoneValues.map[json["phone"]]!,
        mail: mailValues.map[json["mail"]]!,
        address: addressValues.map[json["address"]]!,
        gst: json["gst"],
        isActive: json["is_active"],
      );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "patients_count": patientsCount,
    "location": locationValues.reverse[location],
    "phone": phoneValues.reverse[phone],
    "mail": mailValues.reverse[mail],
    "address": addressValues.reverse[address],
    "gst": gst,
    "is_active": isActive,
  };
}

enum Address { KOCHI_KERALA_685565, KOTTAYAM_KERALA_6865636, KOZHIKODE }

final addressValues = EnumValues({
  "Kochi, Kerala-685565": Address.KOCHI_KERALA_685565,
  "Kottayam, Kerala-6865636": Address.KOTTAYAM_KERALA_6865636,
  "Kozhikode": Address.KOZHIKODE,
});

enum Location { KOCHI_KERALA, KOZHIKODE, KUMARAKOM }

final locationValues = EnumValues({
  "Kochi,kerala": Location.KOCHI_KERALA,
  "Kozhikode": Location.KOZHIKODE,
  "Kumarakom": Location.KUMARAKOM,
});

enum Mail { USER123_GMAIL_COM, USER123_GMAIL_COMM }

final mailValues = EnumValues({
  "user123@gmail.com": Mail.USER123_GMAIL_COM,
  "user123@gmail.comm": Mail.USER123_GMAIL_COMM,
});

enum Phone { THE_9846123456, THE_9946331452, THE_99463314529747331452 }

final phoneValues = EnumValues({
  "9846123456": Phone.THE_9846123456,
  "9946331452, ": Phone.THE_9946331452,
  "9946331452,9747331452": Phone.THE_99463314529747331452,
});

class EnumValues<T> {
  Map<String, T> map;
  late Map<T, String> reverseMap;

  EnumValues(this.map);

  Map<T, String> get reverse {
    reverseMap = map.map((k, v) => MapEntry(v, k));
    return reverseMap;
  }
}
