import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smart_billing_flutter/models/models.dart';
import 'package:smart_billing_flutter/services/storage_service.dart';
import 'package:smart_billing_flutter/screens/rent_screen.dart';
import 'package:smart_billing_flutter/screens/electric_screen.dart';
import 'package:smart_billing_flutter/screens/ledger_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String selectedMonth = StorageService.getCurrentYearMonth();
  int _currentIndex = 0;

  void _shiftMonth(int offset) {
    final parts = selectedMonth.split('-');
    int y = int.parse(parts[0]);
    int m = int.parse(parts[1]);
    final d = DateTime(y, m + offset, 1);
    setState(() {
      selectedMonth = '${d.year}-${d.month.toString().padLeft(2, '0')}';
      if (!StorageService.electricData.containsKey(selectedMonth)) {
        StorageService.electricData[selectedMonth] = [];
      }
      if (!StorageService.rentData.containsKey(selectedMonth)) {
        StorageService.rentData[selectedMonth] = [];
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E3A8A),
        elevation: 2,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              StorageService.settings.houseName,
              style: GoogleFonts.hindSiliguri(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            Text(
              "স্মার্ট বিলিং ও খতিয়ান সিস্টেম (Flutter Native)",
              style: GoogleFonts.hindSiliguri(
                fontSize: 10,
                color: const Color(0xFF93C5FD),
              ),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white.withOpacity(0.15),
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              icon: const Icon(Icons.cloud_outlined, size: 16),
              label: Text(
                StorageService.activeGmail.isNotEmpty
                    ? StorageService.activeGmail.split('@')[0]
                    : 'Gmail ব্যাকআপ',
                style: GoogleFonts.hindSiliguri(fontSize: 11, fontWeight: FontWeight.bold),
              ),
              onPressed: () => _showGmailBackupDialog(),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(42),
          child: Container(
            color: const Color(0xFF1E1B4B),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left, color: Colors.white, size: 20),
                  onPressed: () => _shiftMonth(-1),
                ),
                Row(
                  children: [
                    const Icon(Icons.calendar_month, color: Colors.amber, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      StorageService.formatBnMonthYear(selectedMonth),
                      style: GoogleFonts.hindSiliguri(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right, color: Colors.white, size: 20),
                  onPressed: () => _shiftMonth(1),
                ),
              ],
            ),
          ),
        ),
      ),
      body: _buildCurrentPage(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: const Color(0xFF1E3A8A),
        unselectedItemColor: const Color(0xFF64748B),
        selectedLabelStyle: GoogleFonts.hindSiliguri(fontWeight: FontWeight.bold, fontSize: 11),
        unselectedLabelStyle: GoogleFonts.hindSiliguri(fontWeight: FontWeight.w600, fontSize: 11),
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        elevation: 8,
        onTap: (idx) {
          setState(() {
            _currentIndex = idx;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard_rounded), label: 'হোম'),
          BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'বাসা ভাড়া'),
          BottomNavigationBarItem(icon: Icon(Icons.electric_bolt_rounded), label: 'বিদ্যুৎ বিল'),
          BottomNavigationBarItem(icon: Icon(Icons.book_rounded), label: 'আয়-ব্যয়'),
        ],
      ),
    );
  }

  Widget _buildCurrentPage() {
    if (_currentIndex == 1) {
      return RentScreen(
        selectedMonth: selectedMonth,
        onBack: () => setState(() => _currentIndex = 0),
      );
    } else if (_currentIndex == 2) {
      return ElectricScreen(
        selectedMonth: selectedMonth,
        onBack: () => setState(() => _currentIndex = 0),
      );
    } else if (_currentIndex == 3) {
      return LedgerScreen(
        selectedMonth: selectedMonth,
        onBack: () => setState(() => _currentIndex = 0),
      );
    }
    return _buildHomeDashboard();
  }

  Widget _buildHomeDashboard() {
    final elecList = StorageService.electricData[selectedMonth] ?? [];
    double elecUnits = 0, elecAmount = 0, elecPaid = 0, elecDue = 0;
    for (var e in elecList) {
      elecUnits += e.usedUnits;
      elecAmount += e.totalBill;
      if (e.status == 'paid') {
        elecPaid += e.totalBill;
      } else {
        elecDue += e.totalBill;
      }
    }

    final rentList = StorageService.rentData[selectedMonth] ?? [];
    double rentAmount = 0, rentPaid = 0, rentDue = 0;
    for (var r in rentList) {
      rentAmount += r.rentHouseAmount;
      if (r.status == 'paid') {
        rentPaid += r.rentHouseAmount;
      } else {
        rentDue += r.rentHouseAmount;
      }
    }

    final ledgerList = StorageService.ledgerData.where((l) => l.month == selectedMonth).toList();
    double cashIn = 0, cashOut = 0, bankIn = 0, bankOut = 0;
    for (var l in ledgerList) {
      if (l.type == 'cash_in') cashIn += l.amount;
      if (l.type == 'cash_out') cashOut += l.amount;
      if (l.type == 'bank_in') bankIn += l.amount;
      if (l.type == 'bank_out') bankOut += l.amount;
    }
    double totalIn = cashIn + bankIn;
    double totalOut = cashOut + bankOut;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Welcome Banner
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFCBD5E1)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "স্বাগতম! হিসাব দেখতে নিচের যেকোনো অপশনে চাপ দিন:",
                  style: GoogleFonts.hindSiliguri(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1E3A8A),
                  ),
                ),
                Text(
                  "১. বাসা ভাড়া, ২. বিদ্যুৎ বিল, ৩. মোট আয়-ব্যয়ের হিসাব দেখতে সংশ্লিষ্ট মেন্যুতে যান।",
                  style: GoogleFonts.hindSiliguri(
                    fontSize: 11,
                    color: const Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Card 1: ১. বাসা ভাড়ার হিসাব
          _buildMenuCard(
            title: "১. বাসা ভাড়ার হিসাব",
            subtitle: "রুম নং, ভাড়াটিয়ার নাম, ভাড়ার টাকা ও Paid/Unpaid",
            icon: Icons.home_work_rounded,
            iconColor: const Color(0xFF059669),
            iconBg: const Color(0xFFECFDF5),
            borderColor: const Color(0xFF059669),
            stats: [
              "মোট রুম: ${StorageService.toBnInt(rentList.length)} টি",
              "মোট দাবি: ৳${StorageService.toBnInt(rentAmount)}",
              "আদায়: ৳${StorageService.toBnInt(rentPaid)}",
              "বকেয়া: ৳${StorageService.toBnInt(rentDue)}",
            ],
            onTap: () => setState(() => _currentIndex = 1),
          ),
          const SizedBox(height: 12),

          // Card 2: ২. বিদ্যুৎ বিল এর হিসাব
          _buildMenuCard(
            title: "২. বিদ্যুৎ এর হিসাব",
            subtitle: "বর্তমান রিডিং, সাবেক রিডিং, ব্যবহৃত ইউনিট, এডিট ও রশিদ",
            icon: Icons.bolt_rounded,
            iconColor: const Color(0xFF2563EB),
            iconBg: const Color(0xFFEFF6FF),
            borderColor: const Color(0xFF2563EB),
            stats: [
              "সর্বমোট রিডিং: ${StorageService.toBn(elecUnits)} ইউনিট",
              "মোট টাকা: ৳${StorageService.toBnInt(elecAmount)}",
              "আদায়: ৳${StorageService.toBnInt(elecPaid)}",
              "বকেয়া: ৳${StorageService.toBnInt(elecDue)}",
            ],
            onTap: () => setState(() => _currentIndex = 2),
          ),
          const SizedBox(height: 12),

          // Card 3: ৩. মোট আয় - ব্যয় হিসাব
          _buildMenuCard(
            title: "৩. মোট আয় - ব্যয় হিসাব",
            subtitle: "তারিখ, বিবরণ, ক্যাশ আয়/ব্যয় ও ব্যাংক আয়/ব্যয় খতিয়ান",
            icon: Icons.menu_book_rounded,
            iconColor: const Color(0xFF7C3AED),
            iconBg: const Color(0xFFFAF5FF),
            borderColor: const Color(0xFF7C3AED),
            stats: [
              "মোট আয়: ৳${StorageService.toBnInt(totalIn)}",
              "মোট ব্যয়: ৳${StorageService.toBnInt(totalOut)}",
              "ক্যাশ উদ্বৃত্ত: ৳${StorageService.toBnInt(cashIn - cashOut)}",
              "নেট ব্যালেন্স: ৳${StorageService.toBnInt(totalIn - totalOut)}",
            ],
            onTap: () => setState(() => _currentIndex = 3),
          ),
          const SizedBox(height: 14),

          // Quick Add Card
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFCBD5E1)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "⚡ দ্রুত নতুন ডাটা যোগ করুন (Quick Add):",
                  style: GoogleFonts.hindSiliguri(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1E3A8A),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF059669),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        icon: const Icon(Icons.add, size: 14),
                        label: Text("ভাড়া যোগ", style: GoogleFonts.hindSiliguri(fontSize: 11, fontWeight: FontWeight.bold)),
                        onPressed: () => setState(() => _currentIndex = 1),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1E3A8A),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        icon: const Icon(Icons.add, size: 14),
                        label: Text("বিদ্যুৎ যোগ", style: GoogleFonts.hindSiliguri(fontSize: 11, fontWeight: FontWeight.bold)),
                        onPressed: () => setState(() => _currentIndex = 2),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF7C3AED),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        icon: const Icon(Icons.add, size: 14),
                        label: Text("আয়/ব্যয়", style: GoogleFonts.hindSiliguri(fontSize: 11, fontWeight: FontWeight.bold)),
                        onPressed: () => setState(() => _currentIndex = 3),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required Color borderColor,
    required List<String> stats,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: borderColor, width: 2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.hindSiliguri(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                  Text(
                    subtitle,
                    style: GoogleFonts.hindSiliguri(
                      fontSize: 11,
                      color: const Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      childAspectRatio: 5,
                      physics: const NeverScrollableScrollPhysics(),
                      children: stats.map((s) => Text(
                        s,
                        style: GoogleFonts.hindSiliguri(fontSize: 11, fontWeight: FontWeight.w600),
                      )).toList(),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Color(0xFF94A3B8)),
          ],
        ),
      ),
    );
  }

  void _showGmailBackupDialog() {
    final emailCtrl = TextEditingController(text: StorageService.activeGmail);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text("☁️ Gmail ক্লাউড ব্যাকআপ", style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("Gmail আইডি লিখুন:", style: GoogleFonts.hindSiliguri(fontSize: 12)),
            TextField(
              controller: emailCtrl,
              decoration: const InputDecoration(hintText: "example@gmail.com"),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text("বাতিল", style: GoogleFonts.hindSiliguri()),
          ),
          ElevatedButton(
            onPressed: () {
              if (emailCtrl.text.isNotEmpty) {
                setState(() {
                  StorageService.activeGmail = emailCtrl.text.trim();
                });
                StorageService.save();
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("✅ ব্যাকআপ সম্পন্ন হয়েছে!")),
                );
              }
            },
            child: Text("সেভ করুন", style: GoogleFonts.hindSiliguri()),
          ),
        ],
      ),
    );
  }
}
