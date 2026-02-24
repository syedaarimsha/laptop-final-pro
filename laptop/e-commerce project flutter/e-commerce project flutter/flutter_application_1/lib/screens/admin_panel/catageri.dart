import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/utils/app_constant.dart';

Future<void> main(dynamic DefaultFirebaseOptions) async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(MaterialApp(home: cruds()));
}

class cruds extends StatefulWidget {
  const cruds({super.key});

  @override
  State<cruds> createState() => _crudsState();
}

class _crudsState extends State<cruds> {
  final db = FirebaseFirestore.instance;
  String? updateid;
  TextEditingController namecon = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstant.button,
      appBar: AppBar(
        title: Text(
          "Categories List",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.black, Color.fromARGB(255, 2, 63, 4)],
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
      body:Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.black, Color.fromARGB(255, 2, 63, 4),Colors.black],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
       child:Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: namecon,
              cursorColor:Colors.green,
              decoration: InputDecoration(
                labelText: "Category Name",
                labelStyle: TextStyle(color: Colors.white70),
                floatingLabelStyle: TextStyle(color:AppConstant.textcolor),
               contentPadding: EdgeInsets.only(top: 4.0),
                     border: OutlineInputBorder(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(10.0),
                bottomRight: Radius.circular(10.0)
              ),),
         focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(
        color:Color.fromARGB(255, 6, 88, 9),
        width: 3,
      ),
    ),
              ),
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
            const SizedBox(height: 12),
            Container(
          decoration: BoxDecoration(
          gradient: LinearGradient(
         colors: [Colors.black, Color.fromARGB(255, 2, 63, 4),Colors.black],
          begin: Alignment.topLeft,
         end: Alignment.bottomRight,
    ),
    borderRadius: BorderRadius.circular(12), // Rounded corners
  ),
          child:  ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor:Colors.transparent,
                shadowColor: Colors.transparent,
                padding:
                    const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () async {
                if (namecon.text.isNotEmpty) {
                  if (updateid == null) {
                    try {
                      await db.collection('category').add({
                        'name': namecon.text,
                      });
                      namecon.clear(); 
                      setState(() {});
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Data inserted"),
                          backgroundColor: Colors.green,
                        ),
                      );
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text("Error: $e"),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  } else {
                    try {
                      await db.collection('category').doc(updateid).update({
                        'name': namecon.text,
                      });
                       namecon.clear();
                      setState(() {});

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Data updated"),
                          backgroundColor: Colors.green,
                        ),
                      );
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text("Error: $e"),
                          backgroundColor: Colors.red,
                        ),
                      );
                       namecon.clear();
                    }
                  }
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Please fill the form"),
                      backgroundColor: Color.fromARGB(255, 175, 76, 76),
                    ),
                  );
                }
              },
              child: Text("Save Category",style: TextStyle(color:AppConstant.textcolor),),
            ),),
            const SizedBox(height: 10),
            Expanded(
              child: StreamBuilder(
                  stream: db.collection('category').snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return Center(child: CircularProgressIndicator());
                    } else {
                      var documents = snapshot.data!.docs;
                      return ListView.builder(
                          itemCount: documents.length,
                          itemBuilder: (context, index) {
                            var data = documents[index].data();
                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 8, horizontal: 8),
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Colors.black,
                                      Colors.green.shade900,
                                      Colors.black
                                    ], // Gradient colors
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color.fromARGB(255, 34, 91, 36),
                                      blurRadius: 5,
                                      offset: Offset(2, 4),
                                    )
                                  ],
                                ),
                                child: ListTile(
                                  contentPadding: EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 12),
                                  textColor: Colors.white,
                                  title: Text(
                                    data['name'],
                                    style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold),
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        color: Colors.red,
                                        onPressed: () async {
                                          try {
                                            await db
                                                .collection('category')
                                                .doc(documents[index].id)
                                                .delete();

                                            setState(() {});

                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              const SnackBar(
                                                content: Text("Data deleted"),
                                                backgroundColor: Colors.green,
                                              ),
                                            );
                                          } catch (e) {
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              SnackBar(
                                                content: Text("Error: $e"),
                                                backgroundColor: Colors.red,
                                              ),
                                            );
                                          }
                                        },
                                        icon: Icon(Icons.delete_forever),
                                      ),
                                      IconButton(
                                        color: Colors.white,
                                        onPressed: () {
                                          namecon.text = data['name'];
                                          updateid = documents[index].id;
                                        },
                                        icon: Icon(Icons.edit),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          });
                    }
                  }),
            )
          ],
        ),
      ),
    ),);
  }
}
