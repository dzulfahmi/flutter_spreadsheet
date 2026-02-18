import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_barcode_scanner/flutter_barcode_scanner.dart';

class PostData extends StatefulWidget {
  @override
  _PostDataState createState() => _PostDataState();
}

class _PostDataState extends State<PostData> {
  final TextEditingController _kodeController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _catatanController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _userController = TextEditingController();

  Future<void> scanBarcode() async {
    String barcodeScanRes;
    try {
      barcodeScanRes = await FlutterBarcodeScanner.scanBarcode(
          "#ff6666", "Batal", true, ScanMode.BARCODE);
      if (barcodeScanRes != "-1") {
        setState(() {
          _kodeController.text = barcodeScanRes;
        });
      }
    } catch (e) {
      barcodeScanRes = "Gagal scan barcode";
    }
  }

  Future<void> submitData() async {
    final url = "https://script.google.com/macros/s/AKfycbzxD6tKVMG4QEZ1abF5KlYv7nteGU6vTZepH5VlO3qYjqh_VHfDE8V3orFax4qgBNtpXA/exec"; // Ganti dengan URL Web App Google Apps Script

    final response = await http.post(
      Uri.parse(url),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "kode": _kodeController.text,
        "name": _nameController.text,
        "catatan": _catatanController.text,
        "email": _emailController.text,
        "user": _userController.text,
        "tanggal": DateTime.now().toIso8601String(),
      }),
    );

    if (response.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Data berhasil dikirim!")),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gagal mengirim data!")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Form Submit ke Spreadsheet")),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _kodeController,
                    decoration: InputDecoration(labelText: "Kode"),
                    readOnly: true,
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.qr_code_scanner),
                  onPressed: scanBarcode,
                ),
              ],
            ),
            TextField(controller: _nameController, decoration: InputDecoration(labelText: "Nama")),
            TextField(controller: _catatanController, decoration: InputDecoration(labelText: "Catatan")),
            TextField(controller: _emailController, decoration: InputDecoration(labelText: "Email")),
            TextField(controller: _userController, decoration: InputDecoration(labelText: "User")),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: submitData,
              child: Text("Kirim Data"),
            ),
          ],
        ),
      ),
    );
  }
}
