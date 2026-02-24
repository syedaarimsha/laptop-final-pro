import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/screens/user_panel/appbar.dart';
import 'package:flutter_application_1/screens/user_panel/bottom.dart';
import 'package:flutter_application_1/utils/app_constant.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:google_fonts/google_fonts.dart';

import 'addtocard.dart';



class ProductPage extends StatefulWidget {
  final DocumentSnapshot product;
  const ProductPage({Key? key, required this.product}) : super(key: key);

  @override
  _ProductPageState createState() => _ProductPageState();
}

class _ProductPageState extends State<ProductPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeInAnimation;

  double _scale = 1.0;
  double _userRating = 0.0;
  String _userReview = '';
  TextEditingController _reviewController = TextEditingController();

  List<DocumentSnapshot> _reviews = [];
  Map<String, String> _username = {}; // Store user names by userId

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: Duration(seconds: 1),
      vsync: this,
    )..forward();

    _fadeInAnimation =
        Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeIn,
    ));
    _getProductRating(); // Fetch the product's ratings and reviews
  }

  // Fetch the product's ratings and reviews
  Future<void> _getProductRating() async {
    var productId = widget.product.id;

    // Fetch reviews for this product
    var reviewsSnapshot = await FirebaseFirestore.instance
        .collection('reviews')
        .where('productId', isEqualTo: productId)
        .get();

    setState(() {
      _reviews = reviewsSnapshot.docs;
    });

    // Fetch user names for all reviews
    for (var review in _reviews) {
      var userId = review['userId'];
      if (!_username.containsKey(userId)) {
        var userSnapshot = await FirebaseFirestore.instance
            .collection('users')
            .doc(userId)
            .get();

        if (userSnapshot.exists) {
          setState(() {
            _username[userId] = userSnapshot['name'] ?? 'Anonymous';
          });
        }
      }
    }

    // Calculate the average rating
    if (_reviews.isNotEmpty) {
      double totalRating = 0;
      int reviewCount = _reviews.length;

      _reviews.forEach((doc) {
        totalRating += doc['rating'];
      });

      setState(() {
        _userRating = totalRating / reviewCount; // Calculate average rating
      });
    }
  }

  // Submit the rating and review
  Future<void> _submitReview() async {
    User? user = FirebaseAuth.instance.currentUser;
    var userId = user!.uid;
    var productId = widget.product.id;

    await FirebaseFirestore.instance.collection('reviews').add({
      'userId': userId,
      'productId': productId,
      'rating': _userRating,
      'review': _userReview,
      'timestamp': FieldValue.serverTimestamp(),
    });

    _getProductRating();
    _reviewController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    return Scaffold(
         backgroundColor: Colors.black,
         appBar: appbar(),

      body:  Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.black, Color.fromARGB(255, 2, 63, 4),Colors.black], 
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                // Product Image with animation
                FadeTransition(
                  opacity: _fadeInAnimation,
                  child: Center(
                    child: Container(
                      height: 300,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.5),
                            blurRadius: 10,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.memory(
                          base64Decode(product['image']),
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: 300,
                        ),
                      ),
                    ),
                  ),
                ),

                SizedBox(height: 20),

                // Product Name
                FadeTransition(
                  opacity: _fadeInAnimation,
                  child: Text(
                    product['name'],
                     style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,fontFamily: 'abc',
                      color:AppConstant.textcolor,
                    ),
                  ),
                ),

                SizedBox(height: 10),

                // Product Price
                FadeTransition(
                  opacity: _fadeInAnimation,
                  child: Text("price "
                    '\$${product['price']}',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,fontFamily: 'abc',
                      color:const Color.fromARGB(255, 50, 192, 55),
                    ),
                  ),
                ),

                SizedBox(height: 20),

                // Product Description
                FadeTransition(
                  opacity: _fadeInAnimation,
                  child: Text(
                    product['description'],
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white70,
                      height: 1.6,
                    ),
                  ),
                ),
                    SizedBox(height: 20),

                // Product Description
                FadeTransition(
                  opacity: _fadeInAnimation,
                  child: Text(
                    product['rating'],
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white70,
                      height: 1.6,
                    ),
                  ),
                ),
                    SizedBox(height: 20),

                // Product Description
                FadeTransition(
                  opacity: _fadeInAnimation,
                  child: Text(
                    product['specifications'],
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white70,
                      height: 1.6,
                    ),
                  ),
                ),
                

                SizedBox(height: 20),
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
                            colors: [Colors.black, Color.fromARGB(255, 2, 63, 4),Colors.black],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                          child: Text("Add to card", style: TextStyle(color: Colors.white,
                          fontWeight: FontWeight.bold),
                           ),
                        ),
                      ),
                  onPressed: () async {
                    User? user = FirebaseAuth.instance.currentUser;
                    var userId = user!.uid;
                    var productId = widget.product.id;

                    await FirebaseFirestore.instance.collection('cart').add({
                      'userId': userId,
                      'productId': productId,
                      'timestamp': FieldValue.serverTimestamp(),
                    });
                     
                    // Show success snack bar using GetX
                    Get.snackbar('Added to Cart',
                        'The product has been added to your cart!',
                        snackPosition: SnackPosition.BOTTOM);
                  },
                  
                ),

                // Rating

                SizedBox(height: 20),

                // Review Section (Display Reviews)
                FadeTransition(
                  opacity: _fadeInAnimation,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Reviews:',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 10),
                      _reviews.isEmpty
                          ? Text(
                              'No reviews yet.',
                              style: TextStyle(color: Colors.white70),
                            )
                          : ListView.builder(
                              shrinkWrap: true,
                              itemCount: _reviews.length,
                              itemBuilder: (context, index) {
                                var review = _reviews[index];
                                var userId = review['userId'];

                                return ListTile(
                                  contentPadding:
                                      EdgeInsets.symmetric(vertical: 10),
                                  title: Text(
                                    userId,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  subtitle: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Row(
                                        children: List.generate(5, (starIndex) {
                                          return Icon(
                                            starIndex < review['rating']
                                                ? Icons.star
                                                : Icons.star_border,
                                            color: Colors.yellow[700],
                                            size: 18,
                                          );
                                        }),
                                      ),
                                      SizedBox(height: 5),
                                      Text(
                                        review['review'],
                                        style: TextStyle(color: Colors.white70),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                    ],
                  ),
                ),

                SizedBox(height: 20),

                // Add Review Section
                FadeTransition(
                  opacity: _fadeInAnimation,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Your Rating:',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white,
                        ),
                      ),
                      Row(
                        children: List.generate(5, (index) {
                          return IconButton(
                            icon: Icon(
                              _userRating > index
                                  ? Icons.star
                                  : Icons.star_border,
                              color: Colors.yellow[700],
                            ),
                            onPressed: () {
                              setState(() {
                                _userRating = index + 1.0;
                              });
                            },
                          );
                        }),
                      ),
                      SizedBox(height: 10),
                      Text(
                        'Your Review:',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white,
                        ),
                      ),
                      TextField(
                        controller: _reviewController,
                        style: TextStyle(color: Colors.white),
                        maxLines: 3,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Colors.white24,
                          hintText: 'Write a review...',
                          hintStyle: TextStyle(color: Colors.white70),
                          border: OutlineInputBorder(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(10.0),
                bottomRight: Radius.circular(10.0)
              )
                     ),
                      focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(20),
      borderSide: BorderSide(
         color:Color.fromARGB(255, 6, 88, 9),
        width: 3,
      ),
    ),
    ),
      onChanged: (value) {
     _userReview = value;
     },
    ),
     SizedBox(height: 10),
     ElevatedButton(
      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        padding: EdgeInsets.zero,
                        shadowColor: Colors.transparent,
                      ),
                       child: Ink( decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.black, Color.fromARGB(255, 2, 63, 4),Colors.black],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                          child: Text("Submit Reviws", style: TextStyle(color: Colors.white)),
                        ),
                      ),
                      onPressed: _submitReview,
                        ),
                      ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: bottom(),
    );
  }

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }
}
