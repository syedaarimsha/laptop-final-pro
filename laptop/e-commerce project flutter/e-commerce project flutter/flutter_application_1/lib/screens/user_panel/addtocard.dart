import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/screens/user_panel/appbar.dart';
import 'package:flutter_application_1/screens/user_panel/bottom.dart';
import 'package:flutter_application_1/utils/app_constant.dart';

class AddToCartPage extends StatefulWidget {
  const AddToCartPage({Key? key}) : super(key: key);

  @override
  State<AddToCartPage> createState() => _AddToCartPageState();
}

class _AddToCartPageState extends State<AddToCartPage> {
  late Future<List<Map<String, dynamic>>> _cartProducts;
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _postalCodeController = TextEditingController();

  Future<List<Map<String, dynamic>>> _getCartProducts() async {
    var user = FirebaseAuth.instance.currentUser;
    if (user == null) return [];

    var cartSnapshot = await FirebaseFirestore.instance
        .collection('cart')
        .where('userId', isEqualTo: user.uid)
        .get();

    List<Map<String, dynamic>> cartProducts = [];
    for (var cartItem in cartSnapshot.docs) {
      var productId = cartItem['productId'];

      var productSnapshot = await FirebaseFirestore.instance
          .collection('producct') // Updated collection name
          .doc(productId)
          .get();

      if (productSnapshot.exists) {
        var productData = productSnapshot.data();
        cartProducts.add({
          'cartId': cartItem.id,
          'productId': productId,
          'name': productData?['name'],
          'price': productData?['price'],
          'image': productData?['image'], // base64 image
          'description': productData?['description'],
        });
      }
    }
    return cartProducts;
  }

  Future<void> _removeFromCart(String cartId) async {
    var user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await FirebaseFirestore.instance.collection('cart').doc(cartId).delete();
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Item removed from cart')));

    setState(() {
      _cartProducts = _getCartProducts();
    });
  }

  Future<void> _placeOrder(List<Map<String, dynamic>> cartProducts) async {
    var user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    String address = _addressController.text.trim();
    String city = _cityController.text.trim();
    String postalCode = _postalCodeController.text.trim();

    if (address.isEmpty || city.isEmpty || postalCode.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Please fill in all details.')));
      return;
    }

    var order = {
      'userId': user.uid,
      'producct': cartProducts.map((product) {
        return {
          'productId': product['productId'],
          'price': product['price'],
        };
      }).toList(),
      'totalPrice': cartProducts.fold(0, (total, product) {
        return total + int.parse((product['price'] ?? '0').replaceAll(',', ''));
      }),
      'address': address,
      'city': city,
      'postalCode': postalCode,
      'orderDate': Timestamp.now(),
      'status' : 'pending'
    };

    await FirebaseFirestore.instance.collection('orders').add(order);

    for (var product in cartProducts) {
      await FirebaseFirestore.instance.collection('cart').doc(product['cartId']).delete();
    }

    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Order placed successfully')));

    setState(() {
      _cartProducts = _getCartProducts();
    });

    Navigator.pop(context);
  }

  void _showAddressForm(List<Map<String, dynamic>> cartProducts) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color.fromARGB(255, 2, 63, 4), Colors.black],
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Enter Shipping Address', style: TextStyle(color: AppConstant.textcolor)),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextField(
                  controller: _addressController,
                  decoration: const InputDecoration(
                    labelText: 'Address',
                    contentPadding: EdgeInsets.only(top: 4.0),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(10.0),
                        bottomRight: Radius.circular(10.0),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(
                        color: Color.fromARGB(255, 2, 63, 4),
                        width: 3,
                      ),
                    ),
                  ),
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextField(
                  controller: _cityController,
                  decoration: const InputDecoration(
                    labelText: 'City',
                    contentPadding: EdgeInsets.only(top: 4.0),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(10.0),
                        bottomRight: Radius.circular(10.0),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(
                        color: Color.fromARGB(255, 2, 63, 4),
                        width: 3,
                      ),
                    ),
                  ),
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextField(
                  controller: _postalCodeController,
                  decoration: const InputDecoration(
                    labelText: 'Postal Code',
                    contentPadding: EdgeInsets.only(top: 4.0),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(10.0),
                        bottomRight: Radius.circular(10.0),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(
                        color: Color.fromARGB(255, 2, 63, 4),
                        width: 3,
                      ),
                    ),
                  ),
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  padding: EdgeInsets.zero,
                  shadowColor: Colors.transparent,
                ),
                child: Ink(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.black, Color.fromARGB(255, 2, 63, 4), Colors.black],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                    child: Text("Place Order", style: TextStyle(color: Colors.white)),
                  ),
                ),
                onPressed: () => _placeOrder(cartProducts),
              )
            ],
          ),
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    _cartProducts = _getCartProducts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstant.bgcolor,
      appBar:appbar(),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color.fromARGB(255, 2, 63, 4), Colors.black],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: FutureBuilder<List<Map<String, dynamic>>>(
          future: _cartProducts,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            }
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(child: Text('No items in the cart.'));
            }

            var cartProducts = snapshot.data!;
            double totalPrice = cartProducts.fold(0, (total, product) {
              return total + int.parse((product['price'] ?? '0').replaceAll(',', ''));
            });

            return Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: cartProducts.length,
                    itemBuilder: (context, index) {
                      var product = cartProducts[index];

                      return Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Card(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                          margin: EdgeInsets.only(bottom: 15),
                          elevation: 8,
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [Color.fromARGB(255, 2, 63, 4), Colors.black],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(25),
                            ),
                            child: ListTile(
                              leading: product['image'] != null
                                  ? Image.memory(
                                      base64Decode(product['image'] ?? ''),
                                      width: 50,
                                      height: 50,
                                      fit: BoxFit.cover,
                                    )
                                  : const Icon(Icons.image_not_supported, size: 50),
                              title: Text(product['name'], style: const TextStyle(fontWeight: FontWeight.bold, color: AppConstant.textcolor)),
                              subtitle: Text('\$${product['price']}', style: const TextStyle(fontWeight: FontWeight.bold, color: AppConstant.textcolor)),
                              trailing: IconButton(
                                icon: const Icon(Icons.remove_shopping_cart, color: AppConstant.textcolor),
                                onPressed: () => _removeFromCart(product['cartId']),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Total: \$${totalPrice.toStringAsFixed(2)}', style: const TextStyle(fontSize: 18, color: Color.fromARGB(255, 50, 192, 55))),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          padding: EdgeInsets.zero,
                          shadowColor: Colors.transparent,
                        ),
                        child: Ink(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Colors.black, Color.fromARGB(255, 2, 63, 4), Colors.black],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                            child: Text("Place Order", style: TextStyle(color: Colors.white)),
                          ),
                        ),
                        onPressed: () => _showAddressForm(cartProducts),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
      bottomNavigationBar: bottom(),
    );
  }
}
