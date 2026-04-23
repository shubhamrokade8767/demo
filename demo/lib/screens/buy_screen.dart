import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class BuyScreen extends StatefulWidget {
  final Map<String, dynamic> data;

  const BuyScreen({super.key, required this.data});

  @override
  State<BuyScreen> createState() => _BuyScreenState();
}

class _BuyScreenState extends State<BuyScreen> {

  final addressController = TextEditingController();
  final mobileController = TextEditingController();
  final upiController = TextEditingController();

  String paymentMethod = "COD";

  bool isLoading = false; // ✅ LOADER

  Future<void> placeOrder() async {

    if (addressController.text.isEmpty ||
        mobileController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Fill all details")),
      );
      return;
    }

    try {
      setState(() {
        isLoading = true;
      });

      var user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        throw Exception("User not logged in");
      }

      String uid = user.uid;

      print("🔥 START ORDER");

      await FirebaseFirestore.instance
          .collection("orders")
          .add({
        "userId": uid,
        "shopId": widget.data["shopId"] ?? "unknown",
        "name": widget.data["name"],
        "price": widget.data["price"],
        "image": widget.data["image"],
        "address": addressController.text,
        "mobile": mobileController.text,
        "paymentMethod": paymentMethod,
        "upiId": paymentMethod == "UPI" ? upiController.text : "",
        "status": "pending",
        "createdAt": DateTime.now(),
      }).timeout(const Duration(seconds: 20));

      print("✅ ORDER STORED");

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Order Placed ✅")),
      );

      Navigator.pop(context);

    } catch (e) {
      print("❌ ERROR: $e");

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );

    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {

    Uint8List img = base64Decode(widget.data["image"]);
    String name = widget.data["name"]?.toString() ?? "";
    String price = widget.data["price"]?.toString() ?? "";

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),

      appBar: AppBar(
        title: const Text("Checkout 💳"),
        centerTitle: true,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF4A55A2), Color(0xFF7F8CFB)],
            ),
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // 🖼 PRODUCT CARD
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: Colors.white,
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6)],
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.horizontal(
                        left: Radius.circular(16)),
                    child: Image.memory(
                      img,
                      width: 120,
                      height: 120,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(name,
                              style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          Text("₹ $price",
                              style: const TextStyle(
                                  color: Colors.green,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  )
                ],
              ),
            ),

            const SizedBox(height: 20),

            // 📍 ADDRESS
            const Text("Delivery Address",
                style: TextStyle(fontWeight: FontWeight.bold)),

            const SizedBox(height: 10),

            TextField(
              controller: addressController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: "Enter full address",
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),

            const SizedBox(height: 15),

            // 📱 MOBILE
            TextField(
              controller: mobileController,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: "Mobile Number",
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),

            const SizedBox(height: 20),

            // 💳 PAYMENT METHOD
            const Text("Payment Method",
                style: TextStyle(fontWeight: FontWeight.bold)),

            Row(
              children: [
                Radio(
                  value: "COD",
                  groupValue: paymentMethod,
                  onChanged: (value) {
                    setState(() {
                      paymentMethod = value!;
                    });
                  },
                ),
                const Text("Cash on Delivery"),

                Radio(
                  value: "UPI",
                  groupValue: paymentMethod,
                  onChanged: (value) {
                    setState(() {
                      paymentMethod = value!;
                    });
                  },
                ),
                const Text("UPI"),
              ],
            ),

            if (paymentMethod == "UPI")
              TextField(
                controller: upiController,
                decoration: InputDecoration(
                  labelText: "Enter UPI ID",
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),

            const SizedBox(height: 20),

            // 💰 SUMMARY
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: Colors.white,
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6)],
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Product Price"),
                      Text("₹ $price"),
                    ],
                  ),
                  const Divider(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Total",
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      Text("₹ $price",
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.green)),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            // 🚀 BUTTON WITH LOADER
            ElevatedButton(
              onPressed: isLoading ? null : placeOrder,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                minimumSize: const Size.fromHeight(55),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("Place Order"),
            )
          ],
        ),
      ),
    );
  }
}