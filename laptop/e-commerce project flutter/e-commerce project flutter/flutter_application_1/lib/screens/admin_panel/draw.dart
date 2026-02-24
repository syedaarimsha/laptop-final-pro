import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/screens/admin_panel/catageri.dart';
import 'package:flutter_application_1/screens/admin_panel/productt.dart';
import 'package:flutter_application_1/screens/admin_panel/showorder.dart';
import 'package:flutter_application_1/screens/admin_panel/showproduct.dart';
import 'package:flutter_application_1/screens/auth_ui/login.dart';
import 'package:flutter_application_1/utils/app_constant.dart';
import 'package:get/get.dart';

class draw extends StatefulWidget {
  const draw({super.key});

  @override
  State<draw> createState() => _DrawState();
}

class _DrawState extends State<draw> {
  User? user = FirebaseAuth.instance.currentUser;
  final db = FirebaseFirestore.instance;
  Map<String, dynamic>? userdata;
  bool isLoading = true; // Track loading state

  @override
  void initState() {
    super.initState();
    fetchUserData();
  }

  // Function to fetch user data
  Future<void> fetchUserData() async {
    try {
      QuerySnapshot querySnapshot = await db.collection('Users').where('uId', isEqualTo: user!.uid).get();

      if (querySnapshot.docs.isNotEmpty) {
        setState(() {
          userdata = querySnapshot.docs.first.data() as Map<String, dynamic>;
          isLoading = false; // Set loading to false once data is fetched
        });
      } else {
        // Handle case where user data is not found
        setState(() {
          isLoading = false;
        });
      }
    } catch (e) {
      print("Error fetching user data: $e");
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.black, Color.fromARGB(255, 2, 63, 4), Colors.black], // Gradient Colors
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: const BorderRadius.only(
            bottomRight: Radius.circular(100),
            topRight: Radius.circular(100),
          ),
        ),
        child: Wrap(
          runSpacing: 5,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: isLoading
                  ? Center(child: CircularProgressIndicator()) // Show loader while fetching data
                  : ListTile(
                      textColor: AppConstant.textcolor,
                      title: Text(userdata!['username']),
                      subtitle: Text(userdata!['email']),
                      leading: CircleAvatar(
                        backgroundColor: AppConstant.textcolor,
                        child: Text(userdata!['username'][0]),
                      ),
                    ),
            ),
            Divider(
              thickness: 2.5,
              color: Colors.white,
            ),
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: ListTile(
                textColor: AppConstant.textcolor,
                title: Text('Home'),
                leading: Icon(Icons.home, color: AppConstant.textcolor),
                trailing: Icon(Icons.arrow_forward),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: ListTile(
                onTap: () => Get.to(cruds()),
                textColor: AppConstant.textcolor,
                title: Text('Category'),
                leading: Icon(Icons.shop, color: AppConstant.textcolor),
                trailing: Icon(Icons.arrow_forward),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: ListTile(
                textColor: AppConstant.textcolor,
                onTap: () {
                  Get.to(productinsert());
                },
                title: Text('Product'),
                leading: Icon(Icons.shopping_bag, color: AppConstant.textcolor),
                trailing: Icon(Icons.arrow_forward),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: ListTile(
                textColor: AppConstant.textcolor,
                onTap: () {
                  Get.to(ProductListScreen());
                },
                title: Text('Show Product'),
                leading: Icon(Icons.shopping_bag, color: AppConstant.textcolor),
                trailing: Icon(Icons.arrow_forward),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: ListTile(
                textColor: AppConstant.textcolor,
                onTap: () {
                  Get.to(OrderListScreen());
                },
                title: Text('Show Order'),
                leading: Icon(Icons.receipt_long, color: AppConstant.textcolor),
                trailing: Icon(Icons.arrow_forward),
              ),
            ),
              Padding(
              padding: const EdgeInsets.only(top: 10),
              child: ListTile(
                textColor: AppConstant.textcolor,
                onTap: () {
                  Get.to(LoginScreen());
                },
                title: Text('Logout'),
                leading: Icon(Icons.receipt_long, color: AppConstant.textcolor),
                trailing: Icon(Icons.account_balance),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
