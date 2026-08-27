// Models for Smart Billing System

class ElectricModel {
  String id;
  String roomNo;
  String tenantName;
  String date;
  double prevReading;
  double currReading;
  double usedUnits;
  double unitRate;
  double totalBill;
  String status; // 'paid' or 'unpaid'

  ElectricModel({
    required this.id,
    required this.roomNo,
    required this.tenantName,
    required this.date,
    required this.prevReading,
    required this.currReading,
    required this.usedUnits,
    required this.unitRate,
    required this.totalBill,
    required this.status,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'roomNo': roomNo,
    'tenantName': tenantName,
    'date': date,
    'prevReading': prevReading,
    'currReading': currReading,
    'usedUnits': usedUnits,
    'unitRate': unitRate,
    'totalBill': totalBill,
    'status': status,
  };

  factory ElectricModel.fromJson(Map<String, dynamic> json) => ElectricModel(
    id: json['id'] ?? '',
    roomNo: json['roomNo'] ?? '',
    tenantName: json['tenantName'] ?? '',
    date: json['date'] ?? '',
    prevReading: (json['prevReading'] as num?)?.toDouble() ?? 0.0,
    currReading: (json['currReading'] as num?)?.toDouble() ?? 0.0,
    usedUnits: (json['usedUnits'] as num?)?.toDouble() ?? 0.0,
    unitRate: (json['unitRate'] as num?)?.toDouble() ?? 8.5,
    totalBill: (json['totalBill'] as num?)?.toDouble() ?? 0.0,
    status: json['status'] ?? 'unpaid',
  );
}

class RentModel {
  String id;
  String roomNo;
  String tenantName;
  String month;
  String rentPaymentDate;
  double rentHouseAmount;
  String status; // 'paid' or 'unpaid'

  RentModel({
    required this.id,
    required this.roomNo,
    required this.tenantName,
    required this.month,
    required this.rentPaymentDate,
    required this.rentHouseAmount,
    required this.status,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'roomNo': roomNo,
    'tenantName': tenantName,
    'month': month,
    'rentPaymentDate': rentPaymentDate,
    'rentHouseAmount': rentHouseAmount,
    'status': status,
  };

  factory RentModel.fromJson(Map<String, dynamic> json) => RentModel(
    id: json['id'] ?? '',
    roomNo: json['roomNo'] ?? '',
    tenantName: json['tenantName'] ?? '',
    month: json['month'] ?? '',
    rentPaymentDate: json['rentPaymentDate'] ?? '',
    rentHouseAmount: (json['rentHouseAmount'] as num?)?.toDouble() ?? 0.0,
    status: json['status'] ?? 'unpaid',
  );
}

class LedgerModel {
  String id;
  String date;
  String month;
  String type; // 'cash_in', 'cash_out', 'bank_in', 'bank_out'
  String description;
  double amount;

  LedgerModel({
    required this.id,
    required this.date,
    required this.month,
    required this.type,
    required this.description,
    required this.amount,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'date': date,
    'month': month,
    'type': type,
    'description': description,
    'amount': amount,
  };

  factory LedgerModel.fromJson(Map<String, dynamic> json) => LedgerModel(
    id: json['id'] ?? '',
    date: json['date'] ?? '',
    month: json['month'] ?? '',
    type: json['type'] ?? 'cash_in',
    description: json['description'] ?? '',
    amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
  );
}

class AppSettingsModel {
  String houseName;
  String phoneNumbers;
  String receiptBismillah;
  String receiptCopyBadge;
  String receiptNotice;
  String receiptQuote;
  String signLeft;
  String signRight;
  double unitRate;
  int dueDateDay;

  AppSettingsModel({
    this.houseName = 'সম্রাট শাহজাহান টাওয়ার',
    this.phoneNumbers = '01614-055666, 01774-151202, 01980-000712',
    this.receiptBismillah = 'বিসমিল্লাহির রাহমানির রাহিম',
    this.receiptCopyBadge = 'ভাড়াটিয়া কপি',
    this.receiptNotice = '* বিল পরিশোধের শেষ তারিখ ১০ তারিখ। ১০ তারিখের মধ্যে পরিশোধ করিতে না পারিলে ১০ তারিখের পর ১০% জরিমানাসহ পরিশোধ করিতে হইবে। অন্যথায় ১৫ তারিখের পর সংযোগ বিচ্ছিন্ন করা হইবে। পুনরায় সংযোগ নিতে হলে সংযোগ ফি দিতে হবে। * কোন প্রকার জেঃ ও বিঃ লাইনে চুরি ধরা পড়িলে কর্তৃপক্ষের সিদ্ধান্ত মেনে নিতে হবে।',
    this.receiptQuote = '"মানুষের বিবেকই সবচাইতে বড় আদালত"',
    this.signLeft = 'ভাড়াটিয়ার স্বাক্ষর',
    this.signRight = 'আদায়কারীর স্বাক্ষর',
    this.unitRate = 8.5,
    this.dueDateDay = 10,
  });

  Map<String, dynamic> toJson() => {
    'houseName': houseName,
    'phoneNumbers': phoneNumbers,
    'receiptBismillah': receiptBismillah,
    'receiptCopyBadge': receiptCopyBadge,
    'receiptNotice': receiptNotice,
    'receiptQuote': receiptQuote,
    'signLeft': signLeft,
    'signRight': signRight,
    'unitRate': unitRate,
    'dueDateDay': dueDateDay,
  };

  factory AppSettingsModel.fromJson(Map<String, dynamic> json) => AppSettingsModel(
    houseName: json['houseName'] ?? 'সম্রাট শাহজাহান টাওয়ার',
    phoneNumbers: json['phoneNumbers'] ?? '01614-055666',
    receiptBismillah: json['receiptBismillah'] ?? 'বিসমিল্লাহির রাহমানির রাহিম',
    receiptCopyBadge: json['receiptCopyBadge'] ?? 'ভাড়াটিয়া কপি',
    receiptNotice: json['receiptNotice'] ?? '',
    receiptQuote: json['receiptQuote'] ?? '',
    signLeft: json['signLeft'] ?? 'ভাড়াটিয়ার স্বাক্ষর',
    signRight: json['signRight'] ?? 'আদায়কারীর স্বাক্ষর',
    unitRate: (json['unitRate'] as num?)?.toDouble() ?? 8.5,
    dueDateDay: json['dueDateDay'] ?? 10,
  );
}
