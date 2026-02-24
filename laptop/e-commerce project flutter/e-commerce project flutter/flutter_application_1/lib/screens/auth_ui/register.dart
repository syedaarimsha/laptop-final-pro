import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_application_1/utils/app_constant.dart';
import 'package:get/get.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_keyboard_visibility/flutter_keyboard_visibility.dart';
import 'login.dart';

class RegisterScreen extends StatefulWidget {
  @override
  _RegisterScreenState createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  TextEditingController nameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController contactController = TextEditingController();

  final FirebaseAuth auth = FirebaseAuth.instance;
  final FirebaseFirestore db = FirebaseFirestore.instance;

  @override
  Widget build(BuildContext context) {
    return KeyboardVisibilityBuilder(
      builder: (context, isKeyboardVisible) {
        return Scaffold(
          backgroundColor:const Color.fromARGB(255, 1, 19, 1),
          appBar: PreferredSize(
            preferredSize: Size.fromHeight(80), 
            child: AppBar(
              elevation: 0, 
              flexibleSpace: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.black, Color.fromARGB(255, 2, 63, 4)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),
              title: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(height: 40), 
                  Text(
                    'Create Account',
                    style: TextStyle(
                      color: AppConstant.textcolor,
                      fontWeight: FontWeight.bold,
                      fontSize: 20, 
                    ),
                  ),
                ],
              ),
              centerTitle: true, 
            ),
          ),
          body: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.black, Color.fromARGB(255, 2, 63, 4),Colors.black],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (!isKeyboardVisible)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center, 
                        children: [
                          Icon(Icons.account_circle, size: 20, color: Colors.white),
                          SizedBox(width: 10),
                          Icon(Icons.facebook_outlined, size: 20, color: Colors.white),
                          SizedBox(width: 10), 
                          Icon(Icons.email, size: 20, color: Colors.white)
                        ],
                      ),
                    SizedBox(height: 20),
                    _buildTextField(nameController, "Enter your Name", Icons.person),
                    _buildTextField(emailController, "Enter your Email", Icons.email),
                    _buildTextField(passwordController, "Enter your Password", Icons.lock, isPassword: true),
                    _buildTextField(contactController, "Enter your phone", Icons.phone),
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
                      onPressed: _signUp,
                      child: Ink(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.black, Color.fromARGB(255, 2, 63, 4)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                          child: Text("SIGN UP", style: TextStyle(color: Colors.white)),
                        ),
                      ),
                    ),
                    SizedBox(height: 10),
                    TextButton(
                      onPressed: () => Get.to(LoginScreen()),
                      child: Text("Already have an account? Login", style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint, IconData icon, {bool isPassword = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextField(
        controller: controller,
        cursorColor:Colors.green,
        obscureText: isPassword,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: Colors.white70), 
          prefixIcon: Icon(icon, color: Colors.white), 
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
         color:Color.fromARGB(255, 6, 88, 9),
        width: 3,
      ),
    ),
        ),
        style: TextStyle(color: Colors.white, fontSize: 16), 
      ),
    );
  }

  void _signUp() async {
    if (nameController.text.isEmpty || emailController.text.isEmpty || passwordController.text.isEmpty || contactController.text.isEmpty) {
      Get.snackbar("Error", "Please fill in all fields", backgroundColor: Colors.red, colorText: Colors.white);
      return;
    }
    try {
      EasyLoading.show(status: 'Signing up...');
      UserCredential userCredential = await auth.createUserWithEmailAndPassword(
        email: emailController.text,
        password: passwordController.text,
      );
      await db.collection('Users').doc(userCredential.user!.uid).set({
        'uId': userCredential.user!.uid,
        'username': nameController.text,
        'email': emailController.text,
        'isadmin': false,
        'contact': contactController.text
      });
      EasyLoading.dismiss();
      Get.off(LoginScreen());
    } catch (e) {
      EasyLoading.dismiss();
      Get.snackbar("Error", "Error: $e", backgroundColor: Colors.red, colorText: Colors.white);
    }
  }
}
