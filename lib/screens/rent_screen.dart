import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smart_billing_flutter/models/models.dart';
import 'package:smart_billing_flutter/services/storage_service.dart';

class RentScreen extends StatefulWidget {
  final String selectedMonth;
  final VoidCallback onBack;

  const RentScreen({
    super.key,
    required this.selectedMonth,
    required this.onBack,
  });

  @override
  State<RentScreen> createState() => _RentScreenState();
}

class _RentScreenState extends State<RentScreen> {
  String searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final list = StorageService.rentData[widget.selectedMonth] ?? [];
    final filtered = list.where((r) {
      if (searchQuery.isEmpty) return true;
      return r.roomNo.contains(searchQuery) ||
          r.tenantName.toLowerCase().contains(searchQuery.toLowerCase());
    }).toList();

    double totalRent = 0;
    int paidCount = 0;
    for (var r in list) {
      totalRent += r.rentHouseAmount;
      if (r.status == 'paid') paidCount++;
    }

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
                    foregroundColor: const Color(0xFF065F46),
                    side: const BorderSide(color: Color(0xFF059669)),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  ),
                  icon: const Icon(Icons.arrow_back, size: 16),
                  label: Text("প্রধান মেন্যু", style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.bold)),
                ),
                ElevatedButton.icon(
                  onPressed: () => _openRentModal(null),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF059669),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  icon: const Icon(Icons.add, size: 16),
                  label: Text("➕ নতুন ভাড়া এন্ট্রি", style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),

          // Header Stats Box
          Container(
            margin: const EdgeInsets.all(10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFECFDF5),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFF059669), width: 1.5),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("মোট দাবিঃ ৳${StorageService.toBnInt(totalRent)}", style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.bold, fontSize: 13, color: const Color(0xFF065F46))),
                    Text("আদায় হয়েছেঃ ${StorageService.toBnInt(paidCount)} টি রুম", style: GoogleFonts.hindSiliguri(fontSize: 11, color: const Color(0xFF059669))),
                  ],
                ),
                Text(
                  "১. বাসা ভাড়ার খতিয়ান",
                  style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.w800, fontSize: 14, color: const Color(0xFF065F46)),
                ),
              ],
            ),
          ),

          // Search Field
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: TextField(
              decoration: InputDecoration(
                hintText: "রুম নং বা ভাড়াটিয়ার নাম দিয়ে খুঁজুন...",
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

          // Table / List View
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Text(
                      "কোনো বাসা ভাড়ার ডাটা পাওয়া যায়নি।\nউপরে '+ নতুন ভাড়া এন্ট্রি' বাটনে চাপ দিন।",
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
                      final isPaid = item.status == 'paid';
                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: isPaid ? const Color(0xFFA7F3D0) : const Color(0xFFFECACA), width: 1.5),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFECFDF5),
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(color: const Color(0xFF059669)),
                                      ),
                                      child: Text("রুম ${item.roomNo}", style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.bold, fontSize: 12, color: const Color(0xFF065F46))),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(item.tenantName, style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.bold, fontSize: 13)),
                                  ],
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: isPaid ? const Color(0xFFDCFCE7) : const Color(0xFFFEE2E2),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    isPaid ? "✓ Paid" : "⚠️ Unpaid",
                                    style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.bold, fontSize: 11, color: isPaid ? const Color(0xFF15803D) : const Color(0xFFB91C1C)),
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 14),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text("ভাড়াঃ ৳${StorageService.toBnInt(item.rentHouseAmount)}", style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.bold, fontSize: 13, color: const Color(0xFF059669))),
                                Text("তারিখঃ ${item.rentPaymentDate.isNotEmpty ? item.rentPaymentDate : '-'}", style: GoogleFonts.hindSiliguri(fontSize: 11, color: const Color(0xFF64748B))),
                                Row(
                                  children: [
                                    OutlinedButton(
                                      style: OutlinedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                        minimumSize: Size.zero,
                                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                        side: const BorderSide(color: Color(0xFFBFDBFE)),
                                        backgroundColor: const Color(0xFFEFF6FF),
                                      ),
                                      onPressed: () => _openRentModal(item),
                                      child: Text("✏️ এডিট", style: GoogleFonts.hindSiliguri(fontSize: 11, fontWeight: FontWeight.bold, color: const Color(0xFF2563EB))),
                                    ),
                                    const SizedBox(width: 4),
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline, color: Colors.red, size: 18),
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(),
                                      onPressed: () => _deleteRent(item.id),
                                    ),
                                  ],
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

  void _deleteRent(String id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text("নিশ্চিতকরণ", style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.bold)),
        content: Text("আপনি কি নিশ্চিতভাবে এই বাসা ভাড়া এন্ট্রি মুছে ফেলতে চান?", style: GoogleFonts.hindSiliguri()),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text("না", style: GoogleFonts.hindSiliguri())),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              setState(() {
                StorageService.rentData[widget.selectedMonth]?.removeWhere((x) => x.id == id);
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

  void _openRentModal(RentModel? item) {
    final isEdit = item != null;
    final roomCtrl = TextEditingController(text: isEdit ? item.roomNo : '');
    final nameCtrl = TextEditingController(text: isEdit ? item.tenantName : '');
    final amountCtrl = TextEditingController(text: isEdit ? item.rentHouseAmount.toString() : '');
    final dateCtrl = TextEditingController(text: isEdit ? item.rentPaymentDate : StorageService.getTodayDateStr());
    String status = isEdit ? item.status : 'unpaid';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => AlertDialog(
          title: Text(isEdit ? "✏️ বাসা ভাড়া এডিট" : "➕ নতুন বাসা ভাড়া যোগ", style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.bold)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: roomCtrl,
                  decoration: const InputDecoration(labelText: "রুম নং *"),
                ),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: "ভাড়াটিয়ার নাম"),
                ),
                TextField(
                  controller: amountCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: "ভাড়ার টাকা *"),
                ),
                TextField(
                  controller: dateCtrl,
                  decoration: const InputDecoration(labelText: "পরিশোধের তারিখ"),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: status,
                  decoration: const InputDecoration(labelText: "স্ট্যাটাস"),
                  items: const [
                    DropdownMenuItem(value: 'unpaid', child: Text("বকেয়া (Unpaid)")),
                    DropdownMenuItem(value: 'paid', child: Text("পরিশোধিত (Paid)")),
                  ],
                  onChanged: (v) => setModalState(() => status = v ?? 'unpaid'),
                ),
              ],
            ),
          ),
          actions: [
            if (isEdit)
              TextButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  _deleteRent(item.id);
                },
                child: Text("🗑️ মুছে ফেলুন", style: GoogleFonts.hindSiliguri(color: Colors.red)),
              ),
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text("বাতিল", style: GoogleFonts.hindSiliguri())),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF059669)),
              onPressed: () {
                if (roomCtrl.text.isEmpty) return;
                setState(() {
                  if (!StorageService.rentData.containsKey(widget.selectedMonth)) {
                    StorageService.rentData[widget.selectedMonth] = [];
                  }
                  if (isEdit) {
                    item.roomNo = roomCtrl.text.trim();
                    item.tenantName = nameCtrl.text.trim();
                    item.rentHouseAmount = double.tryParse(amountCtrl.text) ?? 0;
                    item.rentPaymentDate = dateCtrl.text.trim();
                    item.status = status;
                  } else {
                    StorageService.rentData[widget.selectedMonth]!.add(
                      RentModel(
                        id: 'rent_${DateTime.now().millisecondsSinceEpoch}',
                        roomNo: roomCtrl.text.trim(),
                        tenantName: nameCtrl.text.trim(),
                        month: widget.selectedMonth,
                        rentPaymentDate: dateCtrl.text.trim(),
                        rentHouseAmount: double.tryParse(amountCtrl.text) ?? 0,
                        status: status,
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
