import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/screens/admin_panel/admin.dart';
import 'package:flutter_application_1/screens/auth_ui/register.dart';
import 'package:flutter_application_1/screens/user_panel/home.dart';
import 'package:flutter_application_1/utils/app_constant.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_keyboard_visibility/flutter_keyboard_visibility.dart';
import 'package:get/get.dart';





class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override 
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {

 TextEditingController email =TextEditingController();
  TextEditingController password =TextEditingController();
   final FirebaseAuth auth = FirebaseAuth.instance;
   final db = FirebaseFirestore.instance;
   bool _isObscure = true; 

  @override
  Widget build(BuildContext context) {
    return KeyboardVisibilityBuilder(
      builder: (context, isKeyboardVisible) {
        return Scaffold(
          backgroundColor: Colors.black,
         appBar: AppBar(
        title: Text("Login", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold,fontFamily: 'abc')),
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Color.fromARGB(255, 2, 63, 4),Colors.black, Color.fromARGB(255, 2, 63, 4)],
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

          body:
           Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.black, Color.fromARGB(255, 2, 63, 4),Colors.black], 
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
          child:SingleChildScrollView(
            child: Container(
              child: Column(
                children: [
                  isKeyboardVisible ? Text('welcome to my app'):Container(
                  child:Image.asset('assets/laptop.jpg.jpeg'),
              color: AppConstant.bgcolor,
            
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Container(
                      child:TextFormField(
                        controller: email,
                       cursorColor:Colors.green,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          hintText: "enter your email",
                          prefixIcon:Icon(Icons.email,color:Colors.white),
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
    ),),
    style: TextStyle(color: Colors.white, fontSize: 16), 
                    
                      )
                    ),
                  ),
                    Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Container(
                      child:TextFormField(
                        controller: password,
                       cursorColor:Colors.green,
                        keyboardType: TextInputType.emailAddress,
                        obscureText: _isObscure,
                        decoration: InputDecoration(
                          hintText: "Enter your password",
                          prefixIcon:Icon(Icons.password,color: Colors.white),
                          suffixIcon: IconButton(
                         icon: Icon(_isObscure ? Icons.visibility_off : Icons.visibility,
                         color: Colors.white),
                          onPressed: () {
                       setState(() {
                       _isObscure = !_isObscure; 
                          });
                           },),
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
    ), ),
     style: TextStyle(color: Colors.white, fontSize: 16), 
                    
                      )
                    ),
                  ),
                  Container(
                    alignment: Alignment.topRight,
                    child: Text("forget password"),
                  ),
                  Container(
                    width: Get.width/3.5,
                    height: Get.height/12,
                    decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.black, Color.fromARGB(255, 2, 63, 4)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                    child: TextButton.icon(onPressed: () async {

                        if(email.text.isEmpty || password.text.isEmpty){
                        Get.snackbar("Error","fill it ",
                        backgroundColor:AppConstant.button,
                        colorText: AppConstant.textcolor);
                      }
                      else{
                        try{
                          EasyLoading.show(status: 'loading...');
                          UserCredential userCredential = await auth.signInWithEmailAndPassword(email:email.text,password: password.text);
                          final QuerySnapshot userdata = await db.collection('Users').where('uId', isEqualTo:
                          userCredential.user!.uid).get();
                          if(userdata.docs.first['isadmin'] == true){

                            Get.to(adminscreen());
                          }
                          else{

                          Get.snackbar("succes", "login with firebase",
                          backgroundColor: AppConstant.button,
                          colorText: AppConstant.textcolor,
                          snackPosition: SnackPosition.BOTTOM
                          );
                          EasyLoading.dismiss();
                          Get.to(HomeScreen());
                        }}
                        catch(e){
                          EasyLoading.dismiss();
                          Get.snackbar("Error", "Error: $e", backgroundColor: Colors.red, colorText: Colors.white);
                        }
                      }
                    }, label:Text("Login",style:TextStyle(color: AppConstant.textcolor)),
                    )),
                    Container(
                      child: TextButton(onPressed: (){
                         Get.to(RegisterScreen());
                      }, child: Text( "Don't have an account? Sign Up",
                            style: TextStyle(color: AppConstant.textcolor),)),
                    )
                ],
              ),
            ),
          )
        ),);
      },
    );
  }
}
