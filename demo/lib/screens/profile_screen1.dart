import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {

  final nameController = TextEditingController();
  final mobileController = TextEditingController();

  String email = "";
  String base64Image = "";
  bool isLoading = true;

  File? imageFile;
  final picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    loadData();
  }

  // 🔥 LOAD USER DATA
  Future<void> loadData() async {
    try {
      String uid = FirebaseAuth.instance.currentUser!.uid;

      var doc = await FirebaseFirestore.instance
          .collection("users")
          .doc(uid)
          .get();

      if (doc.exists) {
        var data = doc.data()!;

        setState(() {
          nameController.text = data["name"] ?? "";
          mobileController.text = data["mobile"] ?? "";
          email = data["email"] ?? "";
          base64Image = data["profileImage"] ?? "";
        });
      }
    } catch (e) {
      print("Error: $e");
    }

    setState(() {
      isLoading = false;
    });
  }

  // 📸 PICK IMAGE
  Future<void> pickImage() async {
    final picked = await picker.pickImage(source: ImageSource.gallery);

    if (picked != null) {
      setState(() {
        imageFile = File(picked.path);
      });
    }
  }

  // 🔥 UPDATE PROFILE
  Future<void> updateProfile() async {
    String uid = FirebaseAuth.instance.currentUser!.uid;

    String imageBase64 = base64Image;

    if (imageFile != null) {
      final bytes = await imageFile!.readAsBytes();
      imageBase64 = base64Encode(bytes);
    }

    await FirebaseFirestore.instance.collection("users").doc(uid).update({
      "name": nameController.text,
      "mobile": mobileController.text,
      "profileImage": imageBase64,
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Profile Updated ✅")),
    );
  }

  // 🚪 LOGOUT
  void logout() async {
    await FirebaseAuth.instance.signOut();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {

    Uint8List? imageBytes;
    try {
      imageBytes = base64Image.isNotEmpty
          ? base64Decode(base64Image)
          : null;
    } catch (e) {}

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),

      appBar: AppBar(
        title: const Text("My Profile 👤"),
        centerTitle: true,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF4A55A2), Color(0xFF7F8CFB)],
            ),
          ),
        ),
      ),

      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            // 👤 PROFILE IMAGE
            Stack(
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.grey[300],
                  backgroundImage: imageFile != null
                      ? FileImage(imageFile!)
                      : (imageBytes != null
                      ? MemoryImage(imageBytes)
                      : null) as ImageProvider?,
                  child: imageBytes == null && imageFile == null
                      ? const Icon(Icons.person, size: 50)
                      : null,
                ),

                Positioned(
                  bottom: 0,
                  right: 0,
                  child: GestureDetector(
                    onTap: pickImage,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        color: Colors.orange,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.camera_alt,
                          color: Colors.white, size: 18),
                    ),
                  ),
                )
              ],
            ),

            const SizedBox(height: 20),

            // 🧾 FORM CARD
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(color: Colors.black12, blurRadius: 5)
                ],
              ),
              child: Column(
                children: [

                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: "Name",
                      prefixIcon: Icon(Icons.person),
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 15),

                  TextField(
                    controller: mobileController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: "Mobile",
                      prefixIcon: Icon(Icons.phone),
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 15),

                  TextField(
                    readOnly: true,
                    decoration: InputDecoration(
                      labelText: "Email",
                      prefixIcon: const Icon(Icons.email),
                      border: const OutlineInputBorder(),
                      hintText: email,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // 🔥 UPDATE BUTTON
                  ElevatedButton(
                    onPressed: updateProfile,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      minimumSize: const Size.fromHeight(50),
                    ),
                    child: const Text("Update Profile"),
                  ),

                  const SizedBox(height: 10),

                  // 🚪 LOGOUT
                  OutlinedButton(
                    onPressed: logout,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(50),
                    ),
                    child: const Text("Logout"),
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}