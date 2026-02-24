import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_application_1/screens/auth_ui/welcome.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';


void main(){
  runApp(GetMaterialApp
  (home:MyWidget()));
}
class MyWidget extends StatefulWidget {
  const MyWidget({super.key});

  @override
  
  State<MyWidget> createState() => _MyWidgetState();
}
class _MyWidgetState extends State<MyWidget> {
 @override
void initState() {
    super.initState();
   
    Timer(Duration(seconds: 5), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => Welcomescreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color.fromARGB(255, 12, 12, 12), 
      body: 
      Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Lottie.asset('assets/splash.json'), 
            Text(
              'LaptopHarbor',
              style: TextStyle(
                  fontFamily: 'abc',
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold),

             
          
            ),
          ],
        ),
      ),
    );
  }
}
