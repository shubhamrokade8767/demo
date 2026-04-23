import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// 🔥 IMPORT SCREENS
import 'customer_product_detail.dart';
import 'wishlist_screen.dart';
import 'cart_screen.dart';
import 'orders_screen.dart';
import 'profile_screen1.dart';


class CustomerDashboard extends StatefulWidget {
  const CustomerDashboard({super.key});

  @override
  State<CustomerDashboard> createState() => _CustomerDashboardState();
}

class _CustomerDashboardState extends State<CustomerDashboard> {

  String searchText = "";
  int currentIndex = 0;

  // 🔥 NAVIGATION FUNCTION
  void onTabTapped(int index) {

    if (index == 0) return; // stay on home

    if (index == 1) {
      Navigator.push(context,
          MaterialPageRoute(builder: (_) => const WishlistScreen()));
    }

    if (index == 2) {
      Navigator.push(context,
          MaterialPageRoute(builder: (_) => const OrdersScreen()));
    }

    if (index == 3) {
      Navigator.push(context,
          MaterialPageRoute(builder: (_) => const CartScreen()));
    }

    if (index == 4) {
      Navigator.push(context,
          MaterialPageRoute(builder: (_) => const ProfileScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),

      body: SafeArea(
        child: Column(
          children: [

            // 🔍 SEARCH BAR + ICONS
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 45,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: TextField(
                        onChanged: (val) {
                          setState(() {
                            searchText = val.toLowerCase();
                          });
                        },
                        decoration: const InputDecoration(
                          hintText: "What are you looking for?",
                          prefixIcon: Icon(Icons.search),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 10),

                  const Icon(Icons.camera_alt),

                  const SizedBox(width: 10),

                  // 🛒 CART ICON
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const CartScreen()),
                      );
                    },
                    child: Stack(
                      children: const [
                        Icon(Icons.shopping_cart),
                        Positioned(
                          right: 0,
                          child: CircleAvatar(
                            radius: 6,
                            backgroundColor: Colors.red,
                          ),
                        )
                      ],
                    ),
                  )
                ],
              ),
            ),

            // 🎯 BANNER
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Colors.redAccent, Colors.orange],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("🔥 Best Seller",
                            style: TextStyle(color: Colors.white)),
                        SizedBox(height: 5),
                        Text(
                          "Discover the perfect shopping journey!",
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white),
                    child: const Text("Shop Now",
                        style: TextStyle(color: Colors.red)),
                  )
                ],
              ),
            ),

            const SizedBox(height: 10),

            // 🧩 CATEGORY GRID
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: GridView.count(
                shrinkWrap: true,
                crossAxisCount: 4,
                physics: const NeverScrollableScrollPhysics(),
                children: const [
                  _CategoryItem(Icons.watch, "Watches"),
                  _CategoryItem(Icons.shopping_bag, "Bags"),
                  _CategoryItem(Icons.brush, "Beauty"),
                  _CategoryItem(Icons.checkroom, "Clothing"),
                  _CategoryItem(Icons.headphones, "Accessories"),
                  _CategoryItem(Icons.directions_run, "Shoes"),
                  _CategoryItem(Icons.more_horiz, "More"),
                ],
              ),
            ),

            const SizedBox(height: 10),

            // 🛍️ TITLE
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text("Recommended",
                      style:
                      TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  Text("See more", style: TextStyle(color: Colors.red))
                ],
              ),
            ),

            const SizedBox(height: 10),

            // 🛍️ PRODUCTS GRID
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection("products")
                    .snapshots(),
                builder: (context, snapshot) {

                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  var docs = snapshot.data!.docs;

                  docs = docs.where((doc) {
                    var data = doc.data() as Map<String, dynamic>;
                    String name =
                        data["name"]?.toString().toLowerCase() ?? "";
                    return name.contains(searchText);
                  }).toList();

                  return GridView.builder(
                    padding: const EdgeInsets.all(10),
                    gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.7,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                    ),
                    itemCount: docs.length,
                    itemBuilder: (context, index) {

                      var data = docs[index].data() as Map<String, dynamic>;

                      String name = data["name"]?.toString() ?? "";
                      String price = data["price"]?.toString() ?? "";
                      String imageBase64 = data["image"]?.toString() ?? "";

                      Uint8List? imageBytes;
                      try {
                        imageBytes = base64Decode(imageBase64);
                      } catch (e) {}

                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  CustomerProductDetail(data: data),
                            ),
                          );
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(color: Colors.black12, blurRadius: 5)
                            ],
                          ),
                          child: Column(
                            children: [
                              imageBytes != null
                                  ? ClipRRect(
                                borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(14)),
                                child: Image.memory(
                                  imageBytes,
                                  height: 140,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                ),
                              )
                                  : Container(height: 140),

                              Padding(
                                padding: const EdgeInsets.all(8),
                                child: Column(
                                  children: [
                                    Text(name,
                                        maxLines: 1,
                                        overflow:
                                        TextOverflow.ellipsis),
                                    const SizedBox(height: 5),
                                    Text("₹ $price",
                                        style: const TextStyle(
                                            color: Colors.green,
                                            fontWeight: FontWeight.bold)),
                                  ],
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
          ],
        ),
      ),

      // 🔥 BOTTOM NAVIGATION
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: onTabTapped,
        selectedItemColor: Colors.red,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.favorite), label: "Wishlist"),
          BottomNavigationBarItem(icon: Icon(Icons.receipt), label: "Orders"),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_cart), label: "Cart"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
        ],
      ),
    );
  }
}

// 🔹 CATEGORY ITEM
class _CategoryItem extends StatelessWidget {
  final IconData icon;
  final String title;

  const _CategoryItem(this.icon, this.title);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        CircleAvatar(
          backgroundColor: Colors.grey[200],
          child: Icon(icon, color: Colors.black),
        ),
        const SizedBox(height: 5),
        Text(title, style: const TextStyle(fontSize: 10))
      ],
    );
  }
}