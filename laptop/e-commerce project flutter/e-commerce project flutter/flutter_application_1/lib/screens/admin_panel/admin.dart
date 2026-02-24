import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/screens/admin_panel/draw.dart';
import 'package:flutter_application_1/utils/app_constant.dart';

class adminscreen extends StatelessWidget {
  const adminscreen({super.key});

  // Function to get the count of documents in a collection
  Future<int> getCollectionCount(String collectionName) async {
    // Get the collection from Firestore
    QuerySnapshot snapshot = await FirebaseFirestore.instance.collection(collectionName).get();
    return snapshot.docs.length;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstant.button,
      appBar: AppBar(
        backgroundColor: AppConstant.bgcolor,
        title: Center(
          child: Text(
            'Admin',
            style: TextStyle(
              color: AppConstant.textcolor,
              fontFamily: 'abc',
            ),
          ),
        ),
      ),
      drawer: draw(), // Your custom drawer widget
      body: FutureBuilder(
        // Fetch data asynchronously
        future: Future.wait([
          getCollectionCount('orders'),
          getCollectionCount('category'),
          getCollectionCount('producct'),
        ]),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator()); // Show loading spinner while fetching data
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (snapshot.hasData) {
            // When the data is fetched successfully
            var orderCount = snapshot.data![0];
            var categoryCount = snapshot.data![1];
            var productCount = snapshot.data![2];

            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Admin Dashboard',
                    style: TextStyle(
                      color: AppConstant.textcolor,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Order Count Card
                      _buildCountCard('Orders', orderCount),
                      // Category Count Card
                      _buildCountCard('Categories', categoryCount),
                    ],
                  ),
                  SizedBox(height: 20),
                  // Product Count Card
                  _buildCountCard('Products', productCount),
                ],
              ),
            );
          } else {
            return Center(child: Text('No data available'));
          }
        },
      ),
    );
  }

  // Widget to create a count card
  Widget _buildCountCard(String title, int count) {
    return Card(
      color: AppConstant.bgcolor,
      elevation: 5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              style: TextStyle(
                color: AppConstant.textcolor,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 10),
            Text(
              '$count',
              style: TextStyle(
                color: AppConstant.textcolor,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
