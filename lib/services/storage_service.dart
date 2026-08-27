import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_billing_flutter/models/models.dart';

class StorageService {
  static const String keyAppState = 'smart_billing_app_state_v3';
  static const String keyGmailList = 'smart_billing_gmail_list_v3';

  static AppSettingsModel settings = AppSettingsModel();
  static Map<String, List<ElectricModel>> electricData = {};
  static Map<String, List<RentModel>> rentData = {};
  static List<LedgerModel> ledgerData = [];
  static List<String> savedGmails = [];
  static String activeGmail = '';

  // Bengali Conversion Helpers
  static const List<String> bnDigits = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];
  static const List<String> bnMonths = [
    'জানুয়ারি', 'ফেব্রুয়ারি', 'মার্চ', 'এপ্রিল', 'মে', 'জুন',
    'জুলাই', 'আগস্ট', 'সেপ্টেম্বর', 'অক্টোবর', 'নভেম্বর', 'ডিসেম্বর'
  ];

  static String toBn(double num) {
    String numStr = num.toStringAsFixed(2).replaceAll(RegExp(r'\.00$'), '');
    return numStr.split('').map((c) {
      int? d = int.tryParse(c);
      return d != null ? bnDigits[d] : c;
    }).join();
  }

  static String toBnInt(num n) {
    String numStr = n.round().toString();
    return numStr.split('').map((c) {
      int? d = int.tryParse(c);
      return d != null ? bnDigits[d] : c;
    }).join();
  }

  static String formatBnMonthYear(String yearMonth) {
    if (!yearMonth.contains('-')) return yearMonth;
    final parts = yearMonth.split('-');
    final y = parts[0];
    final m = int.tryParse(parts[1]) ?? 1;
    final yearBn = y.split('').map((c) {
      int? d = int.tryParse(c);
      return d != null ? bnDigits[d] : c;
    }).join();
    return '${bnMonths[m - 1]} $yearBn';
  }

  static String getCurrentYearMonth() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}';
  }

  static String getTodayDateStr() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(keyAppState);
    if (raw != null) {
      try {
        final Map<String, dynamic> jsonMap = jsonDecode(raw);
        if (jsonMap['settings'] != null) {
          settings = AppSettingsModel.fromJson(jsonMap['settings']);
        }
        if (jsonMap['electric'] != null) {
          final Map<String, dynamic> eMap = jsonMap['electric'];
          electricData = eMap.map((k, v) => MapEntry(
            k,
            (v as List).map((i) => ElectricModel.fromJson(i)).toList(),
          ));
        }
        if (jsonMap['rent'] != null) {
          final Map<String, dynamic> rMap = jsonMap['rent'];
          rentData = rMap.map((k, v) => MapEntry(
            k,
            (v as List).map((i) => RentModel.fromJson(i)).toList(),
          ));
        }
        if (jsonMap['ledger'] != null) {
          ledgerData = (jsonMap['ledger'] as List)
              .map((i) => LedgerModel.fromJson(i))
              .toList();
        }
      } catch (e) {
        loadDemoData();
      }
    } else {
      loadDemoData();
    }

    final gRaw = prefs.getString(keyGmailList);
    if (gRaw != null) {
      savedGmails = List<String>.from(jsonDecode(gRaw));
      if (savedGmails.isNotEmpty) activeGmail = savedGmails.first;
    }
  }

  static Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    final Map<String, dynamic> jsonMap = {
      'settings': settings.toJson(),
      'electric': electricData.map((k, v) => MapEntry(k, v.map((i) => i.toJson()).toList())),
      'rent': rentData.map((k, v) => MapEntry(k, v.map((i) => i.toJson()).toList())),
      'ledger': ledgerData.map((i) => i.toJson()).toList(),
      'updatedAt': DateTime.now().toIso8601String(),
    };
    await prefs.setString(keyAppState, jsonEncode(jsonMap));
  }

  static void loadDemoData() {
    final curM = getCurrentYearMonth();
    final today = getTodayDateStr();

    electricData[curM] = [
      ElectricModel(
        id: 'elec_101',
        roomNo: '১০১',
        tenantName: 'মো: রফিকুল ইসলাম',
        date: today,
        prevReading: 1240,
        currReading: 1320,
        usedUnits: 80,
        unitRate: 8.5,
        totalBill: 680,
        status: 'paid',
      ),
      ElectricModel(
        id: 'elec_102',
        roomNo: '১০২',
        tenantName: 'তানভীর আহমেদ',
        date: today,
        prevReading: 850,
        currReading: 945,
        usedUnits: 95,
        unitRate: 8.5,
        totalBill: 807.5,
        status: 'unpaid',
      ),
      ElectricModel(
        id: 'elec_103',
        roomNo: '১০৩',
        tenantName: 'আব্দুল কাদির',
        date: today,
        prevReading: 2100,
        currReading: 2170,
        usedUnits: 70,
        unitRate: 8.5,
        totalBill: 595,
        status: 'unpaid',
      ),
    ];

    rentData[curM] = [
      RentModel(
        id: 'rent_101',
        roomNo: '১০১',
        tenantName: 'মো: রফিকুল ইসলাম',
        month: curM,
        rentPaymentDate: today,
        rentHouseAmount: 7500,
        status: 'paid',
      ),
      RentModel(
        id: 'rent_102',
        roomNo: '১০২',
        tenantName: 'তানভীর আহমেদ',
        month: curM,
        rentPaymentDate: '',
        rentHouseAmount: 8000,
        status: 'unpaid',
      ),
      RentModel(
        id: 'rent_103',
        roomNo: '১০৩',
        tenantName: 'আব্দুল কাদির',
        month: curM,
        rentPaymentDate: '',
        rentHouseAmount: 6500,
        status: 'unpaid',
      ),
    ];

    ledgerData = [
      LedgerModel(
        id: 'led_1',
        date: today,
        month: curM,
        type: 'cash_in',
        description: 'রুম ১০১ বাড়িভাড়া গ্রহণ',
        amount: 7500,
      ),
      LedgerModel(
        id: 'led_2',
        date: today,
        month: curM,
        type: 'bank_in',
        description: 'রুম ১০১ বিদ্যুৎ বিল (বিকাশ)',
        amount: 680,
      ),
      LedgerModel(
        id: 'led_3',
        date: today,
        month: curM,
        type: 'cash_out',
        description: 'পাম্প মেরামত মিস্ত্রি খরচ',
        amount: 1200,
      ),
      LedgerModel(
        id: 'led_4',
        date: today,
        month: curM,
        type: 'bank_out',
        description: 'বিদ্যুৎ অফিস মেইন বিল প্রদান',
        amount: 4500,
      ),
    ];

    save();
  }

  static void performRollover(String currentMonth, String targetMonth) {
    if (!electricData.containsKey(targetMonth)) electricData[targetMonth] = [];
    if (!rentData.containsKey(targetMonth)) rentData[targetMonth] = [];

    final srcElec = electricData[currentMonth] ?? [];
    final curElecMap = {for (var e in electricData[targetMonth]!) e.roomNo: e};

    for (var item in srcElec) {
      if (!curElecMap.containsKey(item.roomNo)) {
        double newPrev = item.currReading > 0 ? item.currReading : item.prevReading;
        electricData[targetMonth]!.add(ElectricModel(
          id: 'elec_${DateTime.now().millisecondsSinceEpoch}_${item.roomNo}',
          roomNo: item.roomNo,
          tenantName: item.tenantName,
          date: getTodayDateStr(),
          prevReading: newPrev,
          currReading: newPrev,
          usedUnits: 0,
          unitRate: item.unitRate,
          totalBill: 0,
          status: 'unpaid',
        ));
      }
    }

    final srcRent = rentData[currentMonth] ?? [];
    final curRentMap = {for (var r in rentData[targetMonth]!) r.roomNo: r};

    for (var item in srcRent) {
      if (!curRentMap.containsKey(item.roomNo)) {
        rentData[targetMonth]!.add(RentModel(
          id: 'rent_${DateTime.now().millisecondsSinceEpoch}_${item.roomNo}',
          roomNo: item.roomNo,
          tenantName: item.tenantName,
          month: targetMonth,
          rentPaymentDate: '',
          rentHouseAmount: item.rentHouseAmount,
          status: 'unpaid',
        ));
      }
    }

    save();
  }
}
