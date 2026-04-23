import 'dart:convert';
import 'dart:typed_data';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'wishlist_screen.dart';
import 'cart_screen.dart';
import 'buy_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CustomerProductDetail extends StatefulWidget {
  final Map<String, dynamic> data;

  const CustomerProductDetail({super.key, required this.data});

  @override
  State<CustomerProductDetail> createState() =>
      _CustomerProductDetailState();
}

class _CustomerProductDetailState
    extends State<CustomerProductDetail> {

  String? resultImage;
  bool isLoading = false;

  final picker = ImagePicker();
  final String baseUrl = "http://10.0.2.2:5000";

  Future<void> tryOn() async {
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;

    File userFile = File(picked.path);

    setState(() {
      isLoading = true;
      resultImage = null;
    });

    try {
      final userBytes = await userFile.readAsBytes();
      String userBase64 = base64Encode(userBytes);

      String clothBase64 =
          widget.data["image"]?.toString() ?? "";

      final response = await http.post(
        Uri.parse("$baseUrl/tryon"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "user_image": userBase64,
          "cloth_image": clothBase64
        }),
      );

      final data = jsonDecode(response.body);

      setState(() {
        resultImage = data["result_url"];
        isLoading = false;
      });

    } catch (e) {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {

    var data = widget.data;

    String name = data["name"]?.toString() ?? "";
    String price = data["price"]?.toString() ?? "";
    String brand = data["brand"]?.toString() ?? "";
    String color = data["color"]?.toString() ?? "";
    String type = data["type"]?.toString() ?? "";

    String base64Image = data["image"]?.toString() ?? "";

    Uint8List? imageBytes;
    try {
      imageBytes =
      base64Image.isNotEmpty ? base64Decode(base64Image) : null;
    } catch (e) {}

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),

      appBar: AppBar(
        title: const Text("Product"),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF4A55A2), Color(0xFF7F8CFB)],
            ),
          ),
        ),
        actions: const [
          Icon(Icons.favorite_border),
          SizedBox(width: 10),
          Icon(Icons.shopping_cart),
          SizedBox(width: 10),
        ],
      ),

      body: SingleChildScrollView(
        child: Column(
          children: [

            // 🖼 IMAGE
            Container(
              margin: const EdgeInsets.all(12),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: imageBytes != null
                    ? Image.memory(
                  imageBytes,
                  height: 300,
                  width: double.infinity,
                  fit: BoxFit.cover,
                )
                    : const SizedBox(height: 300),
              ),
            ),

            // 🔥 ICON BUTTONS (FIXED)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment:
                MainAxisAlignment.spaceEvenly,
                children: [
                  IconButton(
                    icon: const Icon(Icons.favorite, color: Colors.pink),
                    onPressed: () async {
                      try {
                        String uid = FirebaseAuth.instance.currentUser!.uid;

                        await FirebaseFirestore.instance.collection("wishlist").add({
                          "userId": uid,
                          "name": widget.data["name"]?.toString(),
                          "price": widget.data["price"]?.toString(),
                          "image": widget.data["image"],
                          "createdAt": DateTime.now(),
                        });

                        // ✅ ALWAYS NAVIGATE
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const WishlistScreen(),
                          ),
                        );

                      } catch (e) {
                        print("Wishlist Error: $e");

                        // 🔥 STILL NAVIGATE (IMPORTANT)
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const WishlistScreen(),
                          ),
                        );
                      }
                    },
                  ),

                  IconButton(
                    icon: const Icon(Icons.shopping_cart, color: Colors.orange),
                    onPressed: () async {
                      try {
                        String uid = FirebaseAuth.instance.currentUser!.uid;

                        await FirebaseFirestore.instance.collection("cart").add({
                          "userId": uid,
                          "name": widget.data["name"]?.toString(),
                          "price": widget.data["price"]?.toString(),
                          "image": widget.data["image"],
                          "createdAt": DateTime.now(),
                        });

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const CartScreen(),
                          ),
                        );

                      } catch (e) {
                        print("Cart Error: $e");

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const CartScreen(),
                          ),
                        );
                      }
                    },
                  ),

                  IconButton(
                    icon: const Icon(Icons.flash_on, color: Colors.green),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BuyScreen(data: widget.data),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            // 📦 DETAILS
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Text(name,
                      style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold)),

                  const SizedBox(height: 10),

                  Text("₹ $price",
                      style: const TextStyle(
                          color: Colors.green,
                          fontSize: 22,
                          fontWeight: FontWeight.bold)),

                  const SizedBox(height: 10),

                  Row(
                    children: [
                      _chip("Brand", brand),
                      const SizedBox(width: 10),
                      _chip("Color", color),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 15),

            // 🔥 TRY ON
            ElevatedButton(
              onPressed: tryOn,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                minimumSize: const Size.fromHeight(50),
              ),
              child: const Text("Virtual Try-On"),
            ),

            const SizedBox(height: 10),

            if (isLoading)
              const CircularProgressIndicator(),

            if (resultImage != null)
              Padding(
                padding: const EdgeInsets.all(10),
                child: Image.network(resultImage!),
              ),

            const SizedBox(height: 20),

            // 🔥 RELATED PRODUCTS TITLE
            const Padding(
              padding: EdgeInsets.all(12),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Related Products",
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold),
                ),
              ),
            ),

            // 🔥 RELATED PRODUCTS LIST
            SizedBox(
              height: 180,
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection("products")
                    .where("type", isEqualTo: type)
                    .snapshots(),
                builder: (context, snapshot) {

                  if (!snapshot.hasData) {
                    return const Center(
                        child: CircularProgressIndicator());
                  }

                  var filtered = snapshot.data!.docs.where((doc) {
                    var d = doc.data() as Map<String, dynamic>;

                    return !(d["name"] == name &&
                        d["image"] == base64Image);
                  }).toList();

                  if (filtered.isEmpty) {
                    return const Center(
                        child: Text("No related products"));
                  }

                  return ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {

                      var doc = filtered[index];
                      var d = doc.data() as Map<String, dynamic>;

                      Uint8List? imgBytes;
                      try {
                        imgBytes =
                            base64Decode(d["image"] ?? "");
                      } catch (e) {}

                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  CustomerProductDetail(
                                      data: d),
                            ),
                          );
                        },
                        child: Container(
                          width: 140,
                          margin: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius:
                            BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black12,
                                blurRadius: 4,
                              )
                            ],
                          ),
                          child: Column(
                            children: [
                              Expanded(
                                child: imgBytes != null
                                    ? ClipRRect(
                                  borderRadius:
                                  const BorderRadius.vertical(
                                      top:
                                      Radius.circular(
                                          12)),
                                  child: Image.memory(
                                    imgBytes,
                                    fit: BoxFit.cover,
                                    width:
                                    double.infinity,
                                  ),
                                )
                                    : const Icon(Icons.image),
                              ),
                              Padding(
                                padding:
                                const EdgeInsets.all(5),
                                child: Text(
                                  d["name"] ?? "",
                                  maxLines: 1,
                                  overflow: TextOverflow
                                      .ellipsis,
                                ),
                              )
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _iconButton(IconData icon, Color color) {
    return CircleAvatar(
      backgroundColor: Colors.white,
      radius: 24,
      child: Icon(icon, color: color),
    );
  }

  Widget _chip(String title, String value) {
    return Container(
      padding:
      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text("$title: $value"),
    );
  }
}