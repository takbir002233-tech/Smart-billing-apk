import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smart_billing_flutter/models/models.dart';
import 'package:smart_billing_flutter/services/storage_service.dart';
import 'package:smart_billing_flutter/services/pdf_service.dart';

class ElectricScreen extends StatefulWidget {
  final String selectedMonth;
  final VoidCallback onBack;

  const ElectricScreen({
    super.key,
    required this.selectedMonth,
    required this.onBack,
  });

  @override
  State<ElectricScreen> createState() => _ElectricScreenState();
}

class _ElectricScreenState extends State<ElectricScreen> {
  String searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final list = StorageService.electricData[widget.selectedMonth] ?? [];
    final filtered = list.where((e) {
      if (searchQuery.isEmpty) return true;
      return e.roomNo.contains(searchQuery) ||
          e.tenantName.toLowerCase().contains(searchQuery.toLowerCase());
    }).toList();

    double totalUnits = 0, totalAmount = 0, totalPaid = 0, totalDue = 0;
    for (var e in list) {
      totalUnits += e.usedUnits;
      totalAmount += e.totalBill;
      if (e.status == 'paid') {
        totalPaid += e.totalBill;
      } else {
        totalDue += e.totalBill;
      }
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
                    foregroundColor: const Color(0xFF1E3A8A),
                    side: const BorderSide(color: Color(0xFF2563EB)),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  ),
                  icon: const Icon(Icons.arrow_back, size: 16),
                  label: Text("প্রধান মেন্যু", style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.bold)),
                ),
                ElevatedButton.icon(
                  onPressed: () => _openElectricModal(null),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1E3A8A),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  icon: const Icon(Icons.add, size: 16),
                  label: Text("➕ নতুন বিদ্যুৎ এন্ট্রি", style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),

          // 4-Metric Header Box
          Container(
            margin: const EdgeInsets.all(10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFF2563EB), width: 1.5),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("সর্বমোট ব্যবহৃত রিডিংঃ ${StorageService.toBn(totalUnits)} ইউনিট", style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.bold, fontSize: 12, color: const Color(0xFF1E3A8A))),
                    Text("সর্বমোট টাকাঃ ৳${StorageService.toBnInt(totalAmount)}", style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.bold, fontSize: 12, color: const Color(0xFF059669))),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("মোট আদায়ঃ ৳${StorageService.toBnInt(totalPaid)}", style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.bold, fontSize: 12, color: const Color(0xFF15803D))),
                    Text("মোট বকেয়াঃ ৳${StorageService.toBnInt(totalDue)}", style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.bold, fontSize: 12, color: const Color(0xFFDC2626))),
                  ],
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

          // List View
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Text(
                      "কোনো বিদ্যুৎ বিল ডাটা পাওয়া যায়নি।\nউপরে '+ নতুন বিদ্যুৎ এন্ট্রি' বাটনে চাপ দিন।",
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
                          border: Border.all(color: isPaid ? const Color(0xFFA7F3D0) : const Color(0xFFBFDBFE), width: 1.5),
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
                                        color: const Color(0xFFEFF6FF),
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(color: const Color(0xFF2563EB)),
                                      ),
                                      child: Text("রুম ${item.roomNo}", style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.bold, fontSize: 12, color: const Color(0xFF1E3A8A))),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(item.tenantName, style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.bold, fontSize: 13)),
                                  ],
                                ),
                                Text("তাংঃ ${item.date}", style: GoogleFonts.hindSiliguri(fontSize: 11, color: const Color(0xFF64748B))),
                              ],
                            ),
                            const Divider(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text("বর্তমানঃ ${StorageService.toBn(item.currReading)}", style: GoogleFonts.hindSiliguri(fontSize: 11, fontWeight: FontWeight.bold)),
                                Text("সাবেকঃ ${StorageService.toBn(item.prevReading)}", style: GoogleFonts.hindSiliguri(fontSize: 11, color: const Color(0xFF64748B))),
                                Text("ব্যবহৃতঃ ${StorageService.toBn(item.usedUnits)} ইউ.", style: GoogleFonts.hindSiliguri(fontSize: 11, fontWeight: FontWeight.bold, color: const Color(0xFF2563EB))),
                                Text("৳${StorageService.toBnInt(item.totalBill)}", style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.bold, fontSize: 13, color: const Color(0xFF059669))),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFDC2626),
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    minimumSize: Size.zero,
                                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  icon: const Icon(Icons.receipt_long, size: 13),
                                  label: Text("📄 রশিদ", style: GoogleFonts.hindSiliguri(fontSize: 11, fontWeight: FontWeight.bold)),
                                  onPressed: () => _openReceiptViewer(item),
                                ),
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
                                      onPressed: () => _openElectricModal(item),
                                      child: Text("✏️ এডিট", style: GoogleFonts.hindSiliguri(fontSize: 11, fontWeight: FontWeight.bold, color: const Color(0xFF2563EB))),
                                    ),
                                    const SizedBox(width: 4),
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline, color: Colors.red, size: 18),
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(),
                                      onPressed: () => _deleteElectric(item.id),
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

  void _openReceiptViewer(ElectricModel item) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        contentPadding: const EdgeInsets.all(12),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("🧾 বিদ্যুৎ বিল রশিদ মেমো", style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.bold, fontSize: 14)),
            IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(ctx)),
          ],
        ),
        content: SingleChildScrollView(
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.red.shade900, width: 2),
              color: Colors.white,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: Text(StorageService.settings.receiptBismillah, style: GoogleFonts.hindSiliguri(fontSize: 11, fontWeight: FontWeight.bold))),
                const SizedBox(height: 4),
                Center(
                  child: Text(
                    "${StorageService.settings.houseName} এর বিদ্যুৎ বিল রশিদ",
                    textAlign: TextAlign.center,
                    style: GoogleFonts.hindSiliguri(fontSize: 14, fontWeight: FontWeight.w800, color: Colors.red.shade800),
                  ),
                ),
                Center(child: Text("মোবাইলঃ ${StorageService.settings.phoneNumbers}", style: GoogleFonts.hindSiliguri(fontSize: 10, color: Colors.blue.shade900))),
                const Divider(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("নামঃ ${item.tenantName}", style: GoogleFonts.hindSiliguri(fontSize: 11, fontWeight: FontWeight.bold)),
                    Text("রুমঃ ${item.roomNo}", style: GoogleFonts.hindSiliguri(fontSize: 11, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("বর্তমান রিডিংঃ ${StorageService.toBn(item.currReading)}", style: GoogleFonts.hindSiliguri(fontSize: 11)),
                    Text("সাবেক রিডিংঃ ${StorageService.toBn(item.prevReading)}", style: GoogleFonts.hindSiliguri(fontSize: 11)),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("ব্যবহৃতঃ ${StorageService.toBn(item.usedUnits)} ইউ.", style: GoogleFonts.hindSiliguri(fontSize: 11, fontWeight: FontWeight.bold)),
                    Text("মোট বিলঃ ৳${StorageService.toBnInt(item.totalBill)}", style: GoogleFonts.hindSiliguri(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.blue.shade900)),
                  ],
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.all(6),
                  color: Colors.red.shade50,
                  child: Text(StorageService.settings.receiptNotice, style: GoogleFonts.hindSiliguri(fontSize: 8.5, color: Colors.red.shade900)),
                ),
              ],
            ),
          ),
        ),
        actions: [
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade700, foregroundColor: Colors.white),
            icon: const Icon(Icons.picture_as_pdf, size: 14),
            label: Text("📥 PDF / প্রিন্ট", style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.bold)),
            onPressed: () {
              Navigator.pop(ctx);
              PdfService.printReceipt(item, widget.selectedMonth);
            },
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF25D366), foregroundColor: Colors.white),
            icon: const Icon(Icons.share, size: 14),
            label: Text("WhatsApp", style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.bold)),
            onPressed: () {
              Navigator.pop(ctx);
              PdfService.shareWhatsApp(item, widget.selectedMonth);
            },
          ),
        ],
      ),
    );
  }

  void _deleteElectric(String id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text("নিশ্চিতকরণ", style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.bold)),
        content: Text("আপনি কি নিশ্চিতভাবে এই বিদ্যুৎ ডাটা মুছে ফেলতে চান?", style: GoogleFonts.hindSiliguri()),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text("না", style: GoogleFonts.hindSiliguri())),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              setState(() {
                StorageService.electricData[widget.selectedMonth]?.removeWhere((x) => x.id == id);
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

  void _openElectricModal(ElectricModel? item) {
    final isEdit = item != null;
    final roomCtrl = TextEditingController(text: isEdit ? item.roomNo : '');
    final nameCtrl = TextEditingController(text: isEdit ? item.tenantName : '');
    final currCtrl = TextEditingController(text: isEdit ? item.currReading.toString() : '');
    final prevCtrl = TextEditingController(text: isEdit ? item.prevReading.toString() : '0');
    final dateCtrl = TextEditingController(text: isEdit ? item.date : StorageService.getTodayDateStr());
    String status = isEdit ? item.status : 'unpaid';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          double c = double.tryParse(currCtrl.text) ?? 0;
          double p = double.tryParse(prevCtrl.text) ?? 0;
          double u = (c - p) > 0 ? (c - p) : 0;
          double b = u * (item?.unitRate ?? StorageService.settings.unitRate);

          return AlertDialog(
            title: Text(isEdit ? "✏️ বিদ্যুৎ রিডিং এডিট" : "➕ নতুন বিদ্যুৎ রিডিং যোগ", style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.bold)),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(controller: roomCtrl, decoration: const InputDecoration(labelText: "রুম নং *")),
                  TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: "ভাড়াটিয়ার নাম")),
                  TextField(
                    controller: currCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: "বর্তমান রিডিং *"),
                    onChanged: (_) => setModalState(() {}),
                  ),
                  TextField(
                    controller: prevCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: "সাবেক রিডিং *"),
                    onChanged: (_) => setModalState(() {}),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(8),
                    color: Colors.blue.shade50,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("ব্যবহৃতঃ ${StorageService.toBn(u)} ইউ.", style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.bold)),
                        Text("বিলঃ ৳${StorageService.toBnInt(b)}", style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.bold, color: Colors.green.shade800)),
                      ],
                    ),
                  ),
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
                    _deleteElectric(item.id);
                  },
                  child: Text("🗑️ মুছে ফেলুন", style: GoogleFonts.hindSiliguri(color: Colors.red)),
                ),
              TextButton(onPressed: () => Navigator.pop(ctx), child: Text("বাতিল", style: GoogleFonts.hindSiliguri())),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1E3A8A)),
                onPressed: () {
                  if (roomCtrl.text.isEmpty) return;
                  setState(() {
                    if (!StorageService.electricData.containsKey(widget.selectedMonth)) {
                      StorageService.electricData[widget.selectedMonth] = [];
                    }
                    if (isEdit) {
                      item.roomNo = roomCtrl.text.trim();
                      item.tenantName = nameCtrl.text.trim();
                      item.currReading = c;
                      item.prevReading = p;
                      item.usedUnits = u;
                      item.totalBill = b;
                      item.status = status;
                    } else {
                      StorageService.electricData[widget.selectedMonth]!.add(
                        ElectricModel(
                          id: 'elec_${DateTime.now().millisecondsSinceEpoch}',
                          roomNo: roomCtrl.text.trim(),
                          tenantName: nameCtrl.text.trim(),
                          date: dateCtrl.text.trim(),
                          prevReading: p,
                          currReading: c,
                          usedUnits: u,
                          unitRate: StorageService.settings.unitRate,
                          totalBill: b,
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
          );
        },
      ),
    );
  }
}
