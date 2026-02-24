import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_application_1/screens/user_panel/appbar.dart';
import 'package:flutter_application_1/screens/user_panel/bottom.dart';

class OrderListScreen extends StatefulWidget {
  const OrderListScreen({Key? key}) : super(key: key);

  @override
  _OrderListScreenState createState() => _OrderListScreenState();
}

class _OrderListScreenState extends State<OrderListScreen> {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final User? _user = FirebaseAuth.instance.currentUser;

  // Fetch orders for the logged-in user
  Future<List<Map<String, dynamic>>> _fetchOrders() async {
    if (_user == null) return [];

    // Fetch orders where userId is the current user's ID
    QuerySnapshot querySnapshot = await _db
        .collection('orders')
      
        .get();

    return querySnapshot.docs.map((doc) {
      return {
        'id': doc.id,
        'userId': doc['userId'],
        'products': List<Map<String, dynamic>>.from(doc['producct']),
        'totalPrice': doc['totalPrice'],
        'address': doc['address'],
        'city': doc['city'],
        'postalCode': doc['postalCode'],
        'orderDate': (doc['orderDate'] as Timestamp).toDate(),
        'status': doc['status'],
      };
    }).toList();
  }

  // Update order status in Firestore
  Future<void> _updateOrderStatus(String orderId, String newStatus) async {
    try {
      await _db.collection('orders').doc(orderId).update({
        'status': newStatus,
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Order status updated to $newStatus')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update status')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 5, 45, 5),
      appBar: appbar(),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _fetchOrders(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error fetching orders.'));
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text('No orders found.'));
          }

          List<Map<String, dynamic>> orders = snapshot.data!;

          return ListView.builder(
            itemCount: orders.length,
            itemBuilder: (context, index) {
              var order = orders[index];

              return Card(
                margin: EdgeInsets.all(8.0),
                child: ListTile(
                  title: Text('Order #${order['id']}'),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Total Price: \$${order['totalPrice']}'),
                      Text('Status: ${order['status']}'),
                      SizedBox(height: 8),
                      // Show the list of products in this order
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: order['products']
                            .map<Widget>((product) {
                              return Text('${product['productId']} - \$${product['price']}');
                            })
                            .toList(),
                      ),
                    ],
                  ),
                  isThreeLine: true,
                  onTap: () {
                    // Optionally, you can show more details or navigate to a detailed page
                  },
                  trailing: order['status'] == 'pending'
                      ? PopupMenuButton<String>(
                          onSelected: (newStatus) {
                            _updateOrderStatus(order['id'], newStatus);
                          },
                          itemBuilder: (context) {
                            return [
                              PopupMenuItem<String>(
                                value: 'dispatch',
                                child: Text('Dispatch'),
                              ),
                              PopupMenuItem<String>(
                                value: 'cancel',
                                child: Text('Cancel'),
                              ),
                            ];
                          },
                        )
                      : SizedBox.shrink(), // Hide menu if status is not 'pending'
                ),
              );
            },
          );
        },
      ),
      bottomNavigationBar: bottom(),
    );
  }
}
