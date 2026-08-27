import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smart_billing_flutter/models/models.dart';
import 'package:smart_billing_flutter/services/storage_service.dart';

class LedgerScreen extends StatefulWidget {
  final String selectedMonth;
  final VoidCallback onBack;

  const LedgerScreen({
    super.key,
    required this.selectedMonth,
    required this.onBack,
  });

  @override
  State<LedgerScreen> createState() => _LedgerScreenState();
}

class _LedgerScreenState extends State<LedgerScreen> {
  String searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final list = StorageService.ledgerData.where((l) => l.month == widget.selectedMonth).toList();
    final filtered = list.where((l) {
      if (searchQuery.isEmpty) return true;
      return l.description.toLowerCase().contains(searchQuery.toLowerCase()) ||
          l.date.contains(searchQuery);
    }).toList();

    double cashIn = 0, cashOut = 0, bankIn = 0, bankOut = 0;
    for (var l in list) {
      if (l.type == 'cash_in') cashIn += l.amount;
      if (l.type == 'cash_out') cashOut += l.amount;
      if (l.type == 'bank_in') bankIn += l.amount;
      if (l.type == 'bank_out') bankOut += l.amount;
    }
    double totalIn = cashIn + bankIn;
    double totalOut = cashOut + bankOut;
    double netBal = totalIn - totalOut;

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      body: Column(
        children: [
          // Top Navigation & Action Row
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            color: Colors.white,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                OutlinedButton.icon(
                  onPressed: widget.onBack,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF5B21B6),
                    side: const BorderSide(color: Color(0xFF7C3AED)),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  ),
                  icon: const Icon(Icons.arrow_back, size: 16),
                  label: Text("প্রধান মেন্যু", style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.bold)),
                ),
                ElevatedButton.icon(
                  onPressed: () => _openLedgerModal(null),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7C3AED),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  icon: const Icon(Icons.add, size: 16),
                  label: Text("➕ নতুন আয়/ব্যয় যোগ", style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),

          // Header Stats Box (Photo 1 Khata Layout)
          Container(
            margin: const EdgeInsets.all(10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFAF5FF),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFF7C3AED), width: 1.5),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("ব্যাংক আয়ঃ ৳${StorageService.toBnInt(bankIn)}", style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.bold, fontSize: 11, color: const Color(0xFF0369A1))),
                    Text("৩. আয় - ব্যয় খতিয়ান", style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.w800, fontSize: 13, color: const Color(0xFF5B21B6))),
                    Text("ব্যাংক ব্যয়ঃ ৳${StorageService.toBnInt(bankOut)}", style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.bold, fontSize: 11, color: const Color(0xFFC2410C))),
                  ],
                ),
                const Divider(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("মোট আয়ঃ ৳${StorageService.toBnInt(totalIn)}", style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.bold, fontSize: 11, color: const Color(0xFF15803D))),
                    Text("ক্যাশ উদ্বৃত্তঃ ৳${StorageService.toBnInt(cashIn - cashOut)}", style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.bold, fontSize: 11, color: const Color(0xFF059669))),
                    Text("মোট ব্যয়ঃ ৳${StorageService.toBnInt(totalOut)}", style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.bold, fontSize: 11, color: const Color(0xFFB91C1C))),
                  ],
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: const Color(0xFFDDD6FE)),
                  ),
                  child: Text(
                    "সর্বমোট নেট ব্যালেন্সঃ ৳${StorageService.toBnInt(netBal)}",
                    style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.w800, fontSize: 12, color: const Color(0xFF5B21B6)),
                  ),
                ),
              ],
            ),
          ),

          // Search Field
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: TextField(
              decoration: InputDecoration(
                hintText: "বিবরণ বা তারিখ দিয়ে খুঁজুন...",
                hintStyle: GoogleFonts.hindSiliguri(fontSize: 12),
                prefixIcon: const Icon(Icons.search, size: 18),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 12),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
              ),
              onChanged: (v) => setState(() => searchQuery = v.trim()),
            ),
          ),
          const SizedBox(height: 8),

          // List View
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Text(
                      "কোনো আয়-ব্যয়ের ডাটা পাওয়া যায়নি।\nউপরে '+ নতুন আয়/ব্যয় যোগ' বাটনে চাপ দিন।",
                      textAlign: TextAlign.center,
                      style: GoogleFonts.hindSiliguri(color: const Color(0xFF64748B)),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(10),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (ctx, idx) {
                      final item = filtered[idx];
                      String typeName = '';
                      Color typeColor = Colors.black;
                      if (item.type == 'cash_in') {
                        typeName = 'ক্যাশ আয়';
                        typeColor = const Color(0xFF15803D);
                      } else if (item.type == 'cash_out') {
                        typeName = 'ক্যাশ ব্যয়';
                        typeColor = const Color(0xFFB91C1C);
                      } else if (item.type == 'bank_in') {
                        typeName = 'ব্যাংক আয়';
                        typeColor = const Color(0xFF0369A1);
                      } else if (item.type == 'bank_out') {
                        typeName = 'ব্যাংক ব্যয়';
                        typeColor = const Color(0xFFC2410C);
                      }

                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFDDD6FE), width: 1.5),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("তাংঃ ${item.date}", style: GoogleFonts.hindSiliguri(fontSize: 10, color: const Color(0xFF64748B))),
                                Text(item.description, style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.bold, fontSize: 13)),
                                const SizedBox(height: 2),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: typeColor.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(typeName, style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.bold, fontSize: 10, color: typeColor)),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                Text("৳${StorageService.toBnInt(item.amount)}", style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.w800, fontSize: 14, color: typeColor)),
                                const SizedBox(width: 8),
                                OutlinedButton(
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    minimumSize: Size.zero,
                                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                    side: const BorderSide(color: Color(0xFFDDD6FE)),
                                    backgroundColor: const Color(0xFFFAF5FF),
                                  ),
                                  onPressed: () => _openLedgerModal(item),
                                  child: Text("✏️ এডিট", style: GoogleFonts.hindSiliguri(fontSize: 11, fontWeight: FontWeight.bold, color: const Color(0xFF7C3AED))),
                                ),
                                const SizedBox(width: 4),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline, color: Colors.red, size: 18),
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                  onPressed: () => _deleteLedger(item.id),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void _deleteLedger(String id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text("নিশ্চিতকরণ", style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.bold)),
        content: Text("আপনি কি নিশ্চিতভাবে এই খতিয়ান এন্ট্রি মুছে ফেলতে চান?", style: GoogleFonts.hindSiliguri()),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text("না", style: GoogleFonts.hindSiliguri())),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              setState(() {
                StorageService.ledgerData.removeWhere((x) => x.id == id);
              });
              StorageService.save();
              Navigator.pop(ctx);
            },
            child: Text("মুছে ফেলুন", style: GoogleFonts.hindSiliguri(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _openLedgerModal(LedgerModel? item) {
    final isEdit = item != null;
    final descCtrl = TextEditingController(text: isEdit ? item.description : '');
    final amountCtrl = TextEditingController(text: isEdit ? item.amount.toString() : '');
    final dateCtrl = TextEditingController(text: isEdit ? item.date : StorageService.getTodayDateStr());
    String type = isEdit ? item.type : 'cash_in';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => AlertDialog(
          title: Text(isEdit ? "✏️ খতিয়ান এডিট" : "➕ নতুন আয় / ব্যয় যোগ", style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.bold)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: descCtrl, decoration: const InputDecoration(labelText: "বিবরণ *")),
                TextField(
                  controller: amountCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: "টাকার পরিমাণ *"),
                ),
                TextField(controller: dateCtrl, decoration: const InputDecoration(labelText: "তারিখ")),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: type,
                  decoration: const InputDecoration(labelText: "লেনদেনের ধরন"),
                  items: const [
                    DropdownMenuItem(value: 'cash_in', child: Text("ক্যাশ আয় (Cash In)")),
                    DropdownMenuItem(value: 'cash_out', child: Text("ক্যাশ ব্যয় (Cash Out)")),
                    DropdownMenuItem(value: 'bank_in', child: Text("ব্যাংক আয় (Bank In)")),
                    DropdownMenuItem(value: 'bank_out', child: Text("ব্যাংক ব্যয় (Bank Out)")),
                  ],
                  onChanged: (v) => setModalState(() => type = v ?? 'cash_in'),
                ),
              ],
            ),
          ),
          actions: [
            if (isEdit)
              TextButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  _deleteLedger(item.id);
                },
                child: Text("🗑️ মুছে ফেলুন", style: GoogleFonts.hindSiliguri(color: Colors.red)),
              ),
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text("বাতিল", style: GoogleFonts.hindSiliguri())),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF7C3AED)),
              onPressed: () {
                if (descCtrl.text.isEmpty) return;
                setState(() {
                  if (isEdit) {
                    item.description = descCtrl.text.trim();
                    item.amount = double.tryParse(amountCtrl.text) ?? 0;
                    item.date = dateCtrl.text.trim();
                    item.type = type;
                  } else {
                    StorageService.ledgerData.add(
                      LedgerModel(
                        id: 'led_${DateTime.now().millisecondsSinceEpoch}',
                        description: descCtrl.text.trim(),
                        amount: double.tryParse(amountCtrl.text) ?? 0,
                        date: dateCtrl.text.trim(),
                        month: widget.selectedMonth,
                        type: type,
                      ),
                    );
                  }
                });
                StorageService.save();
                Navigator.pop(ctx);
              },
              child: Text("সংরক্ষণ", style: GoogleFonts.hindSiliguri(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}
