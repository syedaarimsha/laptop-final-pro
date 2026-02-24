import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/firebase_options.dart';
import 'package:get/get.dart';
import 'screens/auth_ui/splashscreen.dart';
import 'utils/app_constant.dart';
 Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform
  );
runApp(Mainpg());
}

class Mainpg extends StatelessWidget {
  const Mainpg({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      home: MyWidget()
    );
      
        
      
    
  }
}