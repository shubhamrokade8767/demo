import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    String uid = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),

      appBar: AppBar(
        title: const Text("My Orders 📦"),
        centerTitle: true,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF4A55A2), Color(0xFF7F8CFB)],
            ),
          ),
        ),
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("orders")
            .where("userId", isEqualTo: uid)
            .snapshots(),

        builder: (context, snapshot) {

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }

          var docs = snapshot.data?.docs ?? [];

          if (docs.isEmpty) {
            return const Center(
              child: Text("No Orders Yet 😔"),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: docs.length,
            itemBuilder: (context, index) {

              var d = docs[index];
              var data = d.data() as Map<String, dynamic>;

              String name = data["name"]?.toString() ?? "";
              String price = data["price"]?.toString() ?? "";
              String status = data["status"]?.toString() ?? "pending";
              String imageBase64 = data["image"]?.toString() ?? "";

              Uint8List? img;
              try {
                img = base64Decode(imageBase64);
              } catch (e) {}

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(color: Colors.black12, blurRadius: 5)
                  ],
                ),
                child: Row(
                  children: [

                    // 🖼 IMAGE
                    ClipRRect(
                      borderRadius: const BorderRadius.horizontal(
                          left: Radius.circular(14)),
                      child: img != null
                          ? Image.memory(
                        img,
                        width: 100,
                        height: 100,
                        fit: BoxFit.cover,
                      )
                          : const SizedBox(
                        width: 100,
                        height: 100,
                        child: Icon(Icons.image),
                      ),
                    ),

                    // 📦 DETAILS
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [

                            Text(name,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16)),

                            const SizedBox(height: 5),

                            Text("₹ $price",
                                style: const TextStyle(
                                    color: Colors.green,
                                    fontWeight: FontWeight.bold)),

                            const SizedBox(height: 8),

                            Row(
                              children: [
                                Icon(
                                  status == "pending"
                                      ? Icons.access_time
                                      : Icons.check_circle,
                                  color: status == "pending"
                                      ? Colors.orange
                                      : Colors.green,
                                  size: 18,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  status.toUpperCase(),
                                  style: TextStyle(
                                    color: status == "pending"
                                        ? Colors.orange
                                        : Colors.green,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            )
                          ],
                        ),
                      ),
                    )
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}