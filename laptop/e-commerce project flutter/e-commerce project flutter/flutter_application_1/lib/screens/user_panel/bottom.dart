import 'package:flutter/material.dart';
import 'package:flutter_application_1/screens/user_panel/addtocard.dart';

import 'home.dart';
import 'order.dart';


class bottom extends StatefulWidget {
  const bottom({super.key});

  @override
  State<bottom> createState() => _bottomState();
}

class _bottomState extends State<bottom> {
 

  
  @override

  Widget build(BuildContext context) {
    return    Container(
        decoration: BoxDecoration(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              spreadRadius: 5,
              blurRadius: 10,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
          child: BottomNavigationBar(
            backgroundColor: Colors.green.shade900,
                  items: [
          BottomNavigationBarItem(
            icon:IconButton(onPressed: (){
 Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => HomeScreen()),
            );
            }, icon: Icon(Icons.home_filled)),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon:IconButton(onPressed: (){
 Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => AddToCartPage()),
            );
            }, icon: Icon(Icons.shopping_bag_rounded)),
            label: 'YOUR CART',
          ),
          BottomNavigationBarItem(
            icon: IconButton(onPressed: (){
 Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => OrderListScreen()),
            );
            }, icon: Icon(Icons.receipt_rounded)),
            label: 'your ORDER',
          ),
        ],
            
            selectedItemColor: Colors.white,
            unselectedItemColor: Colors.white70,
            showUnselectedLabels: true,
            type: BottomNavigationBarType.fixed,
          ),));
  }
}