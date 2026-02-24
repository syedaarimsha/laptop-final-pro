import 'dart:convert';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/screens/admin_panel/draw.dart';
import 'package:flutter_application_1/screens/admin_panel/edit.dart';
import 'package:flutter_application_1/utils/app_constant.dart';

class ProductListScreen extends StatelessWidget {
  final db = FirebaseFirestore.instance;

  Widget _decodeBase64Image(String base64Image) {
    try {
      Uint8List bytes = base64Decode(base64Image);
      return ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.memory(
          bytes,
          fit: BoxFit.cover,
          width: 100,
          height: 100,
        ),
      );
    } catch (e) {
      return Icon(Icons.broken_image, size: 100, color: Colors.redAccent);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text("Product List", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.black, Color.fromARGB(255, 2, 63, 4)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        elevation: 10,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(25)),
        ),
      ),
      drawer:draw(),
      body:
      Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.black, Color.fromARGB(255, 2, 63, 4)], 
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: StreamBuilder<QuerySnapshot>(
        stream: db.collection('producct').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator(color: Color.fromARGB(255, 2, 63, 4)));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Text("No producct found", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w500)),
            );
          }

          final producct = snapshot.data!.docs;
          return ListView.builder(
            itemCount: producct.length,
            padding: EdgeInsets.all(15),
            itemBuilder: (context, index) {
              final product = producct[index];
              return Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                margin: EdgeInsets.only(bottom: 15),
                elevation: 8,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.black, Color.fromARGB(255, 2, 63, 4)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(25),
                  ),
                  padding: EdgeInsets.all(20),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      _decodeBase64Image(product['image']),
                      SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
Text(
                              product['name'],
                              style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                            ),
                            SizedBox(height: 5),
                            Text(
                              product['description'],
                              style: TextStyle(color: Colors.white70, fontSize: 16),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            SizedBox(height: 10),
                            Row(
                              children: [
                                Icon(Icons.star, color: Colors.amber, size: 20),
                                SizedBox(width: 5),
                                Text(
                                  product['rating'],
                                  style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w500),
                                ),                            
                                Spacer(),
                                Container(
                                  padding: EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [Colors.black, Color.fromARGB(255, 2, 63, 4)],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                  child: Text(
                                    "${product['price']}",
                                    style: TextStyle(color:AppConstant.textcolor, fontSize: 16, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Column(
                        children: [
                          IconButton(
                            onPressed: () async {
                              try {
                                await db.collection('producct').doc(product.id).delete();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Product deleted'),
                                    backgroundColor: const Color.fromARGB(255, 137, 65, 60),
                                  ),
                                );
                              } catch (e) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text("Error: $e")),
                                );
                              }
                            },
                            icon: Icon(Icons.delete, color: Colors.redAccent),
                          ),
                         IconButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => EditProductScreen(
                                        productId: product.id,
                                        productData: product.data()
                                            as Map<String, dynamic>,
                                      ),
                                    ),
                                  );
                                },
                                icon: Icon(Icons.edit, color: Colors.white),
                          ),
                        ],
                      )
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    ));
  }
}
