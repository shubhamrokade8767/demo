import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProductDetailScreen extends StatefulWidget {
  final String docId;
  final Map<String, dynamic> data;

  const ProductDetailScreen({
    super.key,
    required this.docId,
    required this.data,
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {

  // ✅ REMOVE LATE (IMPORTANT)
  TextEditingController nameController = TextEditingController();
  TextEditingController priceController = TextEditingController();
  TextEditingController buyingPriceController = TextEditingController();

  TextEditingController brandController = TextEditingController();
  TextEditingController discountController = TextEditingController();
  TextEditingController patternController = TextEditingController();
  TextEditingController colorController = TextEditingController();
  TextEditingController materialController = TextEditingController();
  TextEditingController quantityController = TextEditingController();
  TextEditingController descriptionController = TextEditingController();

  String type = "Shirt";
  int profit = 0;

  @override
  void initState() {
    super.initState();

    var d = widget.data;

    // ✅ SAFE CONVERSION (VERY IMPORTANT)
    nameController.text = d["name"]?.toString() ?? "";
    priceController.text = d["price"]?.toString() ?? "";
    buyingPriceController.text = d["buyingPrice"]?.toString() ?? "";

    brandController.text = d["brand"]?.toString() ?? "";
    discountController.text = d["discount"]?.toString() ?? "";
    patternController.text = d["pattern"]?.toString() ?? "";
    colorController.text = d["color"]?.toString() ?? "";
    materialController.text = d["material"]?.toString() ?? "";
    quantityController.text = d["quantity"]?.toString() ?? "";
    descriptionController.text = d["description"]?.toString() ?? "";

    type = d["type"]?.toString() ?? "Shirt";

    calculateProfit();

    priceController.addListener(calculateProfit);
    buyingPriceController.addListener(calculateProfit);
  }

  void calculateProfit() {
    int price = int.tryParse(priceController.text) ?? 0;
    int buying = int.tryParse(buyingPriceController.text) ?? 0;

    setState(() {
      profit = price - buying;
    });
  }

  Future<void> updateProduct() async {
    await FirebaseFirestore.instance
        .collection("products")
        .doc(widget.docId)
        .update({
      "name": nameController.text,
      "price": int.tryParse(priceController.text) ?? 0,
      "buyingPrice": int.tryParse(buyingPriceController.text) ?? 0,
      "profit": profit,

      "brand": brandController.text,
      "discount": discountController.text,
      "pattern": patternController.text,
      "color": colorController.text,
      "material": materialController.text,
      "quantity": int.tryParse(quantityController.text) ?? 0,
      "description": descriptionController.text,
      "type": type,
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Updated Successfully")),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    priceController.dispose();
    buyingPriceController.dispose();
    brandController.dispose();
    discountController.dispose();
    patternController.dispose();
    colorController.dispose();
    materialController.dispose();
    quantityController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    String base64Image = widget.data["image"]?.toString() ?? "";

    Uint8List? imageBytes;
    try {
      imageBytes =
      base64Image.isNotEmpty ? base64Decode(base64Image) : null;
    } catch (e) {}

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),

      appBar: AppBar(
        title: const Text("Product Details"),
        backgroundColor: const Color(0xFF2B2D42),
      ),

      body: SingleChildScrollView(
        child: Column(
          children: [

            // IMAGE
            imageBytes != null
                ? ClipRRect(
              borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(25)),
              child: Image.memory(
                imageBytes,
                width: double.infinity,
                height: 250,
                fit: BoxFit.cover,
              ),
            )
                : Container(
              height: 250,
              color: Colors.grey[300],
              child: const Icon(Icons.image, size: 100),
            ),

            const SizedBox(height: 20),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                    )
                  ],
                ),
                child: Column(
                  children: [

                    _field(nameController, "Product Name"),
                    _field(priceController, "Selling Price"),
                    _field(buyingPriceController, "Buying Price"),

                    // PROFIT
                    Container(
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: profit >= 0
                            ? Colors.green.withOpacity(0.1)
                            : Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("Profit"),
                          Text(
                            "₹ $profit",
                            style: TextStyle(
                              color: profit >= 0
                                  ? Colors.green
                                  : Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          )
                        ],
                      ),
                    ),

                    _field(quantityController, "Quantity"),
                    _field(brandController, "Brand"),
                    _field(discountController, "Discount"),
                    _field(patternController, "Pattern"),
                    _field(colorController, "Color"),
                    _field(materialController, "Material"),

                    DropdownButtonFormField<String>(
                      value: type,
                      decoration: const InputDecoration(
                        labelText: "Type",
                        border: OutlineInputBorder(),
                      ),
                      items: ["Shirt", "Pant", "T-shirt", "Jacket"]
                          .map((e) => DropdownMenuItem(
                          value: e, child: Text(e)))
                          .toList(),
                      onChanged: (val) {
                        setState(() {
                          type = val!;
                        });
                      },
                    ),

                    const SizedBox(height: 15),

                    TextField(
                      controller: descriptionController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: "Description",
                        border: OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(height: 20),

                    ElevatedButton(
                      onPressed: updateProduct,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4A55A2),
                        minimumSize: const Size.fromHeight(50),
                      ),
                      child: const Text("Update Product"),
                    )
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _field(TextEditingController c, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: c,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }
}