import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/screens/auth_ui/login.dart';
import 'package:flutter_application_1/utils/app_constant.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:video_player/video_player.dart';
import '../user_panel/home.dart';

class Welcomescreen extends StatefulWidget {
  const Welcomescreen({super.key});

  @override
  State<Welcomescreen> createState() => _WelcomescreenState();
}

class _WelcomescreenState extends State<Welcomescreen> {
  final GoogleSignIn googleSignIn = GoogleSignIn();
  final FirebaseAuth auth = FirebaseAuth.instance;
  final db = FirebaseFirestore.instance;

  late VideoPlayerController _controller;

  @override
  void initState() {
    super.initState();
    
    _controller = VideoPlayerController.asset('assets/LAPTOPHUB.mp4')
      ..initialize().then((_) {
        setState(() {});
        _controller.play(); 
      });
  }

  @override
  void dispose() {
    super.dispose();
    _controller.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:Colors.black,
      appBar: AppBar(
        backgroundColor:AppConstant.bgcolor,
        title: Text(AppConstant.appname, style: TextStyle(color: Colors.white)), flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Color.fromARGB(255, 2, 63, 4),Colors.black, Color.fromARGB(255, 2, 63, 4)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),


      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
             _controller.value.isInitialized ?
              Container(
                    width: double.infinity,
                    height: Get.height / 3, 
                    child: AspectRatio(
                      aspectRatio: _controller.value.aspectRatio,
                      child: VideoPlayer(_controller),
                    ),
              )
              : CircularProgressIndicator(),
                  SizedBox(height: 30),
           Padding(
              padding: const EdgeInsets.all(20.0),
              child: Material(
                child: Container(
                  width: Get.width / 1.2,
                  height: Get.height / 12,
                  decoration: BoxDecoration(
                     gradient: LinearGradient(
                colors: [Color.fromARGB(255, 2, 63, 4),Colors.black,Color.fromARGB(255, 2, 63, 4)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20), 
              boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(0.5), 
        blurRadius: 10,
        spreadRadius: 2,
        offset: Offset(4, 4), 
      ),
      BoxShadow(
        color: Colors.green.withOpacity(0.2), 
        blurRadius: 10,
        spreadRadius: 2,
        offset: Offset(-4, -4), 
      ),
    ],
    border: Border.all(
      color: Colors.greenAccent.withOpacity(0.5),
      width: 1.5,
    ),
                  ),
                  child: TextButton.icon(
                    onPressed: () async {
                      try {
                        GoogleSignInAccount? googleSignInAccount;
                        if (kIsWeb) {
                          GoogleAuthProvider googleProvider = GoogleAuthProvider();
                          final UserCredential userCredential = await FirebaseAuth.instance.signInWithPopup(googleProvider);
                          final User? user = userCredential.user;
                          if (user != null) {
                            await db.collection('Users').doc(user.uid).set({
                              'uId': user.uid,
                              'username': user.displayName.toString(),
                              'email': user.email.toString(),
                              'userimage': user.photoURL.toString(),
                              'isadmin': false
                            });
                            Get.to(HomeScreen());
                          }
                        } else {
                          final GoogleSignInAccount? googleSignInAccount = await googleSignIn.signIn();
                          if (googleSignInAccount != null) {
                            final GoogleSignInAuthentication googleSignInAuthentication = await googleSignInAccount.authentication;
                            final AuthCredential credential = GoogleAuthProvider.credential(
                              accessToken: googleSignInAuthentication.accessToken,
                              idToken: googleSignInAuthentication.idToken
                            );
                            final UserCredential userCredential = await auth.signInWithCredential(credential);
                            final User? user = userCredential.user;
                            if (user != null) {
                              await db.collection('Users').doc(user.uid).set({
                                'uId': user.uid,
                                'username': user.displayName.toString(),
                                'email': user.email.toString(),
                                'userimage': user.photoURL.toString(),
                                'isadmin': false
                              });
                              Get.to(HomeScreen());
                            }
                          }
                        }
                      } catch (e) {
                        print(e);
                      }
                    },
                    icon: Image.asset('assets/gg.png',height: 30,),
                    label: Text(
                      "Login with Google",
                      style: TextStyle(color: AppConstant.textcolor,fontSize: 18, fontFamily: 'abc'),
                    ),
                  ),
                ),
              ),
            ),
            Material(
              child: Container(
                  width: Get.width / 1.2,
                  height: Get.height / 12,
                  decoration: BoxDecoration(
                     gradient: LinearGradient(
                colors: [Color.fromARGB(255, 2, 63, 4),Colors.black,Color.fromARGB(255, 2, 63, 4)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20), 
              boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(0.5), 
        blurRadius: 10,
        spreadRadius: 2,
        offset: Offset(4, 4), 
      ),
      BoxShadow(
        color: Colors.green.withOpacity(0.2), 
        blurRadius: 10,
        spreadRadius: 2,
        offset: Offset(-4, -4), 
      ),
    ],
    border: Border.all(
      color: Colors.greenAccent.withOpacity(0.5),
      width: 1.5,
    ),
                  ),
                child: TextButton.icon(
                  onPressed: () {
                    Get.to(LoginScreen());
                  },
                  icon: Icon(
                    Icons.email,
                    size: 30,
                    color: AppConstant.textcolor,
                  ),
                  label: Text(
                    "Login with Email",
                    style: TextStyle(color: AppConstant.textcolor,fontSize: 18, fontFamily: 'abc'),
                  ),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
