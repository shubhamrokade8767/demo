import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'product_detail_screen.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {

  String searchText = "";
  String selectedType = "All";
  String sortType = "none";
  int limit = 6;
  bool isDark = false;

  void deleteProduct(String docId) async {
    await FirebaseFirestore.instance
        .collection("products")
        .doc(docId)
        .delete();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Product Deleted")),
    );
  }

  @override
  Widget build(BuildContext context) {
    String uid = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      backgroundColor:
      isDark ? const Color(0xFF121212) : const Color(0xFFF4F6FA),

      body: Column(
        children: [

          // 🔥 HEADER
          Container(
            padding: const EdgeInsets.only(
                top: 50, left: 16, right: 16, bottom: 20),
            decoration: BoxDecoration(
              gradient: isDark
                  ? const LinearGradient(
                colors: [Color(0xFF000000), Color(0xFF1F1F1F)],
              )
                  : const LinearGradient(
                colors: [Color(0xFF2B2D42), Color(0xFF5C6BC0)],
              ),
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(30),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // TOP BAR
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "My Inventory",
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold),
                    ),

                    Row(
                      children: [

                        // SORT MENU
                        PopupMenuButton<String>(
                          icon:
                          const Icon(Icons.sort, color: Colors.white),
                          onSelected: (value) {
                            setState(() {
                              sortType = value;
                            });
                          },
                          itemBuilder: (context) => const [
                            PopupMenuItem(
                                value: "none", child: Text("Default")),
                            PopupMenuItem(
                                value: "low",
                                child: Text("Price Low → High")),
                            PopupMenuItem(
                                value: "high",
                                child: Text("Price High → Low")),
                          ],
                        ),

                        // THEME TOGGLE
                        IconButton(
                          icon: Icon(
                            isDark
                                ? Icons.dark_mode
                                : Icons.light_mode,
                            color: Colors.white,
                          ),
                          onPressed: () {
                            setState(() {
                              isDark = !isDark;
                            });
                          },
                        ),
                      ],
                    )
                  ],
                ),

                const SizedBox(height: 15),

                // SEARCH
                Container(
                  decoration: BoxDecoration(
                    color: isDark ? Colors.grey[900] : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: TextField(
                    style: TextStyle(
                        color:
                        isDark ? Colors.white : Colors.black),
                    onChanged: (val) {
                      setState(() {
                        searchText = val.toLowerCase();
                      });
                    },
                    decoration: InputDecoration(
                      hintText: "Search products...",
                      prefixIcon: Icon(Icons.search,
                          color: isDark
                              ? Colors.white
                              : Colors.black),
                      border: InputBorder.none,
                      contentPadding:
                      const EdgeInsets.all(14),
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                // CATEGORY FILTER
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: ["All", "Shirt", "Pant", "T-shirt", "Jacket"]
                        .map((type) => GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedType = type;
                        });
                      },
                      child: Container(
                        margin:
                        const EdgeInsets.only(right: 10),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 15),
                        decoration: BoxDecoration(
                          color: selectedType == type
                              ? Colors.white
                              : Colors.white24,
                          borderRadius:
                          BorderRadius.circular(20),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          type,
                          style: TextStyle(
                            color: selectedType == type
                                ? Colors.black
                                : Colors.white,
                          ),
                        ),
                      ),
                    ))
                        .toList(),
                  ),
                ),
              ],
            ),
          ),

          // 🔥 PRODUCT LIST
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection("products")
                  .where("shopId", isEqualTo: uid)
                  .orderBy("createdAt", descending: true)
                  .limit(limit)
                  .snapshots(),
              builder: (context, snapshot) {

                if (!snapshot.hasData) {
                  return const Center(
                      child: CircularProgressIndicator());
                }

                var docs = snapshot.data!.docs;

                // 🔍 FILTER
                docs = docs.where((doc) {
                  var data =
                  doc.data() as Map<String, dynamic>;

                  String name =
                  (data["name"] ?? "")
                      .toString()
                      .toLowerCase();

                  String type =
                      data["type"]?.toString() ?? "";

                  return name.contains(searchText) &&
                      (selectedType == "All" ||
                          type == selectedType);
                }).toList();

                // 🔽 SORT (SAFE)
                if (sortType == "low") {
                  docs.sort((a, b) {
                    int p1 = int.tryParse(
                        a["price"].toString()) ??
                        0;
                    int p2 = int.tryParse(
                        b["price"].toString()) ??
                        0;
                    return p1.compareTo(p2);
                  });
                } else if (sortType == "high") {
                  docs.sort((a, b) {
                    int p1 = int.tryParse(
                        a["price"].toString()) ??
                        0;
                    int p2 = int.tryParse(
                        b["price"].toString()) ??
                        0;
                    return p2.compareTo(p1);
                  });
                }

                if (docs.isEmpty) {
                  return const Center(
                      child: Text("No Products Found"));
                }

                return NotificationListener<ScrollNotification>(
                  onNotification: (scrollInfo) {
                    if (scrollInfo.metrics.pixels ==
                        scrollInfo.metrics.maxScrollExtent) {
                      setState(() {
                        limit += 6;
                      });
                    }
                    return true;
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.all(14),
                    itemCount: docs.length,
                    itemBuilder: (context, index) {

                      var doc = docs[index];
                      String docId = doc.id;

                      var data =
                      doc.data() as Map<String, dynamic>;

                      // ✅ SAFE DATA
                      String name =
                          data["name"]?.toString() ?? "";
                      String price =
                          data["price"]?.toString() ?? "";
                      String brand =
                          data["brand"]?.toString() ?? "";
                      String base64Image =
                          data["image"]?.toString() ?? "";

                      int quantity = int.tryParse(
                          data["quantity"]
                              ?.toString() ??
                              "0") ??
                          0;

                      Uint8List? imageBytes;
                      try {
                        imageBytes = base64Image.isNotEmpty
                            ? base64Decode(base64Image)
                            : null;
                      } catch (e) {}

                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  ProductDetailScreen(
                                    docId: docId,
                                    data: data,
                                  ),
                            ),
                          );
                        },
                        child: Container(
                          margin:
                          const EdgeInsets.only(bottom: 18),
                          decoration: BoxDecoration(
                            color: isDark
                                ? Colors.grey[900]
                                : Colors.white,
                            borderRadius:
                            BorderRadius.circular(18),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black
                                    .withOpacity(0.06),
                                blurRadius: 12,
                              )
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [

                              // IMAGE
                              Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius:
                                    const BorderRadius
                                        .vertical(
                                        top: Radius
                                            .circular(18)),
                                    child: imageBytes != null
                                        ? Image.memory(
                                      imageBytes,
                                      width: double
                                          .infinity,
                                      height: 200,
                                      fit: BoxFit.cover,
                                    )
                                        : Container(
                                      height: 200,
                                      color: Colors.grey,
                                    ),
                                  ),

                                  // 🔥 LOW STOCK
                                  if (quantity <= 3)
                                    Positioned(
                                      left: 10,
                                      bottom: 10,
                                      child: Container(
                                        padding:
                                        const EdgeInsets
                                            .symmetric(
                                            horizontal: 10,
                                            vertical: 5),
                                        decoration:
                                        BoxDecoration(
                                          color: Colors.red,
                                          borderRadius:
                                          BorderRadius
                                              .circular(
                                              10),
                                        ),
                                        child: Text(
                                          "🔥 Only $quantity left",
                                          style:
                                          const TextStyle(
                                              color: Colors
                                                  .white,
                                              fontSize: 12),
                                        ),
                                      ),
                                    ),

                                  // DELETE
                                  Positioned(
                                    top: 10,
                                    right: 10,
                                    child: GestureDetector(
                                      onTap: () =>
                                          deleteProduct(
                                              docId),
                                      child: Container(
                                        padding:
                                        const EdgeInsets
                                            .all(6),
                                        decoration:
                                        BoxDecoration(
                                          color: Colors.red,
                                          borderRadius:
                                          BorderRadius
                                              .circular(
                                              10),
                                        ),
                                        child: const Icon(
                                            Icons.delete,
                                            color:
                                            Colors.white,
                                            size: 18),
                                      ),
                                    ),
                                  )
                                ],
                              ),

                              // DETAILS
                              Padding(
                                padding:
                                const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,
                                  children: [
                                    Text(name,
                                        style:
                                        const TextStyle(
                                            fontSize: 17,
                                            fontWeight:
                                            FontWeight
                                                .bold)),

                                    const SizedBox(height: 4),

                                    Text(brand,
                                        style:
                                        const TextStyle(
                                            color:
                                            Colors.grey)),

                                    const SizedBox(height: 8),

                                    Row(
                                      mainAxisAlignment:
                                      MainAxisAlignment
                                          .spaceBetween,
                                      children: [
                                        Text(
                                          "₹ $price",
                                          style:
                                          const TextStyle(
                                              color: Colors
                                                  .green,
                                              fontWeight:
                                              FontWeight
                                                  .bold,
                                              fontSize:
                                              18),
                                        ),
                                      ],
                                    )
                                  ],
                                ),
                              )
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          )
        ],
      ),
    );
  }
}