import 'package:flutter/material.dart';
import 'add_clothes_screen.dart';
import 'inventory_screen.dart';
import 'sales_screen.dart';
import 'trending_screen.dart';
import 'profile_screen.dart';
import 'analytics_screen.dart';
import 'tryon_preview_screen.dart';

class ShopkeeperDashboard extends StatelessWidget {
  const ShopkeeperDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),

      body: Column(
        children: [

          // 🔥 TOP HEADER
          Container(
            padding: const EdgeInsets.only(top: 50, left: 20, right: 20, bottom: 20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF4A55A2), Color(0xFF7895CB)],
              ),
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(25),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [

                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      "Dashboard",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      "Manage your store",
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),

                // 👤 PROFILE
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ProfileScreen(),
                      ),
                    );
                  },
                  child: const CircleAvatar(
                    radius: 22,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.person, color: Colors.black),
                  ),
                )
              ],
            ),
          ),

          const SizedBox(height: 20),

          // 🔥 GRID
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 15,
                mainAxisSpacing: 15,
                children: [

                  _card(context, "Add Clothes", Icons.add_box, Colors.blue, const AddClothesScreen()),
                  _card(context, "Inventory", Icons.inventory, Colors.green, const InventoryScreen()),
                  _card(context, "Sales", Icons.attach_money, Colors.purple, const SalesScreen()),
                  _card(context, "Trending", Icons.trending_up, Colors.red, const TrendingScreen()),

                  // 🆕 NEW FEATURES
                  _card(context, "Analytics", Icons.bar_chart, Colors.teal, const AnalyticsScreen()),
                  _card(context, "Try-On Preview", Icons.auto_awesome, Colors.orange, const TryOnPreviewScreen()),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _card(BuildContext context, String title, IconData icon, Color color, Widget screen) {
    return GestureDetector(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 10,
              spreadRadius: 3,
            )
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              backgroundColor: color.withOpacity(0.1),
              radius: 28,
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w600),
            )
          ],
        ),
      ),
    );
  }
}