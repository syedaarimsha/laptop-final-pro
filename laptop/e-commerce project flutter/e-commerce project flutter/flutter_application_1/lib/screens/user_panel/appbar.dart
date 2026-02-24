import 'package:flutter/material.dart';
import 'package:flutter_application_1/screens/auth_ui/login.dart';
import 'package:flutter_application_1/screens/user_panel/profileupdate.dart';
import 'package:flutter_application_1/utils/app_constant.dart';
import 'package:get/get.dart';

// Change appbar class to extend PreferredSizeWidget
class appbar extends StatefulWidget implements PreferredSizeWidget {
  const appbar({super.key});

  @override
  _appbarState createState() => _appbarState();

  // Define preferred size for AppBar
  @override
  Size get preferredSize => Size.fromHeight(kToolbarHeight); // Default height of AppBar
}

class _appbarState extends State<appbar> {
  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(
        "App_LaptopHarbor",
        style: TextStyle(
          color: AppConstant.textcolor,
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
      ),
      actions: [
        // Profile Icon
        IconButton(
          onPressed: () {
            Get.to(UpdateProfilePage()); // Navigate to Profile Page
          },
          icon: Icon(Icons.account_circle, color: AppConstant.textcolor),
        ),
        // Logout Button
        IconButton(
          onPressed: () {
            // Logout Logic (You can add your logout functionality here)
            Get.offAll(LoginScreen()); // Navigate to Login Page after logout
          },
          icon: Icon(Icons.exit_to_app, color: AppConstant.textcolor),
        ),
      ],
      flexibleSpace: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.black,
              Color.fromARGB(255, 2, 63, 4),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
      ),
      elevation: 0, // Remove the shadow
      centerTitle: true, // Center the title
    );
  }
}
