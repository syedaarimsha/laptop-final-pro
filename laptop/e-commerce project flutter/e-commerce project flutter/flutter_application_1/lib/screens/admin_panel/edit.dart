import 'dart:convert';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/screens/admin_panel/draw.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';


import '../../utils/app_constant.dart';

class EditProductScreen extends StatefulWidget {
  final String productId;
  final Map<String, dynamic> productData;

  const EditProductScreen({
    Key? key,
    required this.productId,
    required this.productData,
  }) : super(key: key);

  @override
  State<EditProductScreen> createState() => _EditProductScreenState();
}

class _EditProductScreenState extends State<EditProductScreen> {
  final db = FirebaseFirestore.instance;
  String? selectcate;
  List<String> categories = [];
  String? base64Image;

  TextEditingController name = TextEditingController();
  TextEditingController price = TextEditingController();
  TextEditingController rating = TextEditingController();
  TextEditingController description = TextEditingController();
  TextEditingController specifications = TextEditingController();

  @override
  void initState() {
    super.initState();
    getCategories();
    name.text = widget.productData['name'];
    price.text = widget.productData['price'];
    rating.text = widget.productData['rating'];
    description.text = widget.productData['description'];
    specifications.text = widget.productData['specifications'];
    selectcate = widget.productData['category'];
    base64Image = widget.productData['image'];
  }

  Future<void> getCategories() async {
    try {
      final snapshot = await db.collection('category').get();
      setState(() {
        categories =
            snapshot.docs.map((doc) => doc['name'].toString()).toList();
      });
    } catch (e) {
      print("Error fetching categories: $e");
    }
  }

  Future<void> pickImage(ImageSource source) async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: source);

    if (image != null) {
      if (kIsWeb) {
        Uint8List webImage = await image.readAsBytes();
        String base64String = base64Encode(webImage);
        setState(() {
          base64Image = base64String;
        });
      } else {
        File mobileImage = File(image.path);
        final bytes = await mobileImage.readAsBytes();
        String base64String = base64Encode(bytes);
        setState(() {
          base64Image = base64String;
        });
      }
    }
  }

  Future<void> updateProduct() async {
    try {
      await db.collection('producct').doc(widget.productId).update({
        'name': name.text,
        'category': selectcate,
        'description': description.text,
        'price': price.text,
        'rating': rating.text,
        'specifications': specifications.text,
        'image': base64Image,
      });
      Get.snackbar("Success", "Product updated successfully",
          backgroundColor: AppConstant.bgcolor,
          colorText: AppConstant.textcolor,
          snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      print("Error updating product: $e");
      Get.snackbar("Error", "Failed to update product",
          backgroundColor: Colors.red,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:AppConstant.button,
      appBar: AppBar(
        title: Text("Add Product", style: TextStyle(color:AppConstant.textcolor)),
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.black, Color.fromARGB(255, 2, 63, 4)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
drawer: draw(),
 body: Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.black, Color.fromARGB(255, 2, 63, 4)], 
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
 child:SingleChildScrollView(
      child:  Column(
           children: [
             Padding(
         padding: const EdgeInsets.all(15.0),
         child: Container(
  padding: const EdgeInsets.symmetric(horizontal: 12),
  decoration: BoxDecoration(
    gradient: LinearGradient(
      colors: [Colors.black ,Color.fromARGB(255, 2, 63, 4),Colors.black],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    borderRadius: BorderRadius.circular(10),
  ),
  child: DropdownButtonFormField<String>(
    value: selectcate,
    hint: const Text(
      "Select Category",
      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
    ),
    dropdownColor: Color.fromARGB(255, 2, 63, 4),
    style: const TextStyle(color: Colors.white, fontSize: 16),
    icon: const Icon(Icons.arrow_drop_down, color: Colors.white), 
    onChanged: (newValue) {
      setState(() {
        selectcate = newValue;
      });
    },
    decoration: const InputDecoration(
                     border: OutlineInputBorder(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(10.0),
                bottomRight: Radius.circular(10.0)
              )
                     ),
                      focusedBorder: OutlineInputBorder(
      borderSide: BorderSide(
         color:Color.fromARGB(255, 6, 88, 9),
        width: 3,
      ),
    ),
       ),
    items: categories.map((category) {
      return DropdownMenuItem<String>(
        value: category,
        child: Text(category, style: const TextStyle(color: Colors.white)),
      );
    }).toList(),
  ),
),

        ),
             Padding(
                   padding: const EdgeInsets.all(15.0),
                   child: Container(
                     child: TextFormField(
              controller: name,
              cursorColor: AppConstant.bgcolor,
                     decoration: InputDecoration(
                     hintText: "product name",
                     prefixIcon: Icon(Icons.shopping_bag, color: AppConstant.textcolor,),
                     contentPadding: EdgeInsets.only(top: 4.0),
                     border: OutlineInputBorder(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(10.0),
                bottomRight: Radius.circular(10.0)
              )
                     ),
                      focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(20),
      borderSide: BorderSide(
        color:Color.fromARGB(255, 2, 63, 4),
        width: 3,
      ),
    ),
                   ),
                   style: TextStyle(color: Colors.white, fontSize: 16), 
                   
                     ),
                   ),
                     ),
                     Padding(
      padding: const EdgeInsets.all(15.0),
      child: Container(
        child: TextFormField(
               controller: price,
          cursorColor: AppConstant.bgcolor,
          keyboardType: TextInputType.name,
      decoration: InputDecoration(
        hintText: "price",
        prefixIcon: Icon(Icons.attach_money_outlined,color: AppConstant.textcolor,),
       contentPadding: EdgeInsets.only(top: 4.0),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(10.0),
            bottomRight: Radius.circular(10.0)
          )
        ),
          focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(20),
      borderSide: BorderSide(
        color:Color.fromARGB(255, 2, 63, 4),
        width: 3,
      ),
    ),
      ),
      style: TextStyle(color: Colors.white, fontSize: 16), 
      ),
      ),
      ),
      Padding(
      padding: const EdgeInsets.all(15.0),
      child: Container(
        child: TextFormField(
               controller: rating,
          cursorColor: AppConstant.bgcolor,
          keyboardType: TextInputType.name,
      decoration: InputDecoration(
        hintText: "rating",
        prefixIcon: Icon(Icons.star_border, color: AppConstant.textcolor,),
       contentPadding: EdgeInsets.only(top: 4.0),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(10.0),
            bottomRight: Radius.circular(10.0)
          )
        ),
          focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(20),
      borderSide: BorderSide(
        color:Color.fromARGB(255, 2, 63, 4),
        width: 3,
      ),
    ),
      ),
      style: TextStyle(color: Colors.white, fontSize: 16), 
      ),
      ),
      ),
        
        Padding(
      padding: const EdgeInsets.all(15.0),
      child: Container(
        child: TextFormField(
              controller: description,
           cursorColor: AppConstant.bgcolor,
          keyboardType: TextInputType.phone,
      decoration: InputDecoration(
        hintText: "description",
        prefixIcon: Icon(Icons.description, color: AppConstant.textcolor,), 
        contentPadding: EdgeInsets.only(top: 4.0),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(10.0),
            bottomRight: Radius.circular(10.0)
          )
        ),  focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(20),
      borderSide: BorderSide(
        color:Color.fromARGB(255, 2, 63, 4),
        width: 3,
      ),
    ),

        ),
        style: TextStyle(color: Colors.white, fontSize: 16), 
        ),
        
        ),
        ),
         Padding(
      padding: const EdgeInsets.all(15.0),
      child: Container(
        child: TextFormField(
      controller: specifications,
      cursorColor: AppConstant.bgcolor,
      keyboardType: TextInputType.name,
      decoration: InputDecoration(
        hintText: "specifications",
        prefixIcon: Icon(Icons.list, color: AppConstant.textcolor,),
        contentPadding: EdgeInsets.only(top: 4.0),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(10.0),
            bottomRight: Radius.circular(10.0)
          )
        ),
          focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(20),
      borderSide: BorderSide(
        color:Color.fromARGB(255, 2, 63, 4),
        width: 3,
      ),
    ),

      ),
      style: TextStyle(color: Colors.white, fontSize: 16), 
      
        ),
      ),
        ),
      
        // Pick Image Button
            Padding(
              padding: const EdgeInsets.all(15.0),
              child: ElevatedButton(
                 style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        padding: EdgeInsets.zero,
                        shadowColor: Colors.transparent,
                      ),
                onPressed: () => pickImage(ImageSource.gallery),
                child: Ink(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.black, Color.fromARGB(255, 2, 63, 4),Colors.black],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
             child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                          child: Text("Pick image", style: TextStyle(color: Colors.white)),
                        ),
            ),
              ),
            ),
            ElevatedButton(
               style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        padding: EdgeInsets.zero,
                        shadowColor: Colors.transparent,
                      ),
              onPressed: updateProduct,
              child: Ink(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color.fromARGB(255, 2, 63, 4),Colors.black, Color.fromARGB(255, 2, 63, 4)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
             child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                          child: Text("Update product", style: TextStyle(color: Colors.white)),
                        ),
            ),
            )
          ],
        ),
      ),
    ));
  }
}
