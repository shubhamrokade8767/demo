import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AddClothesScreen extends StatefulWidget {
  const AddClothesScreen({super.key});

  @override
  State<AddClothesScreen> createState() => _AddClothesScreenState();
}

class _AddClothesScreenState extends State<AddClothesScreen> {

  final nameController = TextEditingController();
  final priceController = TextEditingController();
  final brandController = TextEditingController();
  final discountController = TextEditingController();
  final patternController = TextEditingController();
  final colorController = TextEditingController();

  // 🔥 NEW FIELDS
  final materialController = TextEditingController();
  final quantityController = TextEditingController();
  final buyingPriceController = TextEditingController();
  final descriptionController = TextEditingController();

  String type = "Shirt";

  File? imageFile;
  final picker = ImagePicker();

  // 📸 PICK IMAGE
  Future<void> pickImage() async {
    final picked = await picker.pickImage(source: ImageSource.gallery);

    if (picked != null) {
      setState(() {
        imageFile = File(picked.path);
      });
    }
  }

  // 🚀 ADD PRODUCT
  Future<void> addProduct() async {
    if (imageFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Select Image")),
      );
      return;
    }

    final bytes = await imageFile!.readAsBytes();
    String base64Image = base64Encode(bytes);

    String uid = FirebaseAuth.instance.currentUser!.uid;

    await FirebaseFirestore.instance.collection("products").add({
      "shopId": uid,
      "name": nameController.text,
      "price": priceController.text,
      "brand": brandController.text,
      "discount": discountController.text,
      "pattern": patternController.text,
      "color": colorController.text,
      "material": materialController.text,
      "quantity": quantityController.text,
      "buyingPrice": buyingPriceController.text,
      "description": descriptionController.text,
      "type": type,
      "image": base64Image,
      "createdAt": DateTime.now(),
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Product Added")),
    );

    setState(() {
      imageFile = null;
    });
  }

  // 🔥 COMMON FIELD UI
  Widget field(TextEditingController c, String hint, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: c,
        decoration: InputDecoration(
          prefixIcon: Icon(icon),
          hintText: hint,
          filled: true,
          fillColor: Colors.grey.shade100,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),

      body: Column(
        children: [

          // 🔥 HEADER
          Container(
            padding: const EdgeInsets.only(top: 50, left: 20, bottom: 20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF2B2D42), Color(0xFF5C6BC0)],
              ),
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(25),
              ),
            ),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
                const Text(
                  "Add Product",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                )
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [

                  // 📸 IMAGE PICKER
                  GestureDetector(
                    onTap: pickImage,
                    child: Container(
                      height: 180,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.08),
                            blurRadius: 10,
                          )
                        ],
                      ),
                      child: imageFile == null
                          ? const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_a_photo, size: 40),
                          SizedBox(height: 10),
                          Text("Upload Product Image"),
                        ],
                      )
                          : ClipRRect(
                        borderRadius: BorderRadius.circular(15),
                        child: Image.file(imageFile!,
                            fit: BoxFit.cover),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // 🔥 FORM CARD
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [

                        field(nameController, "Product Name", Icons.label),
                        field(priceController, "Selling Price", Icons.currency_rupee),
                        field(buyingPriceController, "Buying Price", Icons.money),
                        field(brandController, "Brand", Icons.branding_watermark),
                        field(colorController, "Color", Icons.color_lens),
                        field(materialController, "Material", Icons.layers),
                        field(patternController, "Pattern", Icons.design_services),
                        field(discountController, "Discount", Icons.percent),
                        field(quantityController, "Quantity", Icons.inventory),
                        field(descriptionController, "Description", Icons.description),

                        const SizedBox(height: 10),

                        // 👕 TYPE
                        DropdownButtonFormField<String>(
                          value: type,
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: Colors.grey.shade100,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          items: ["Shirt", "Pant", "T-shirt", "Jacket"]
                              .map((e) => DropdownMenuItem(
                            value: e,
                            child: Text(e),
                          ))
                              .toList(),
                          onChanged: (val) {
                            setState(() {
                              type = val!;
                            });
                          },
                        ),

                        const SizedBox(height: 25),

                        // 🚀 BUTTON
                        SizedBox(
                          width: double.infinity,
                          height: 55,
                          child: ElevatedButton(
                            onPressed: addProduct,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF4A55A2),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: const Text(
                              "Add Product",
                              style: TextStyle(fontSize: 16),
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}