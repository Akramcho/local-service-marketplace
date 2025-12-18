
import 'dart:typed_data'; // Add this import
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:servicespot/main.dart';


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}

class ProfilePicture extends StatefulWidget {

  const ProfilePicture({super.key});

  @override
  State<ProfilePicture> createState() => _ProfilePictureState();
}

class _ProfilePictureState extends State<ProfilePicture> {
  Uint8List? pickedImage ;
  StorageService storage = StorageService();
  @override
  void initState(){
    super.initState();
    getProfilePicture();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onProfileTapped,
      child: Container(
        height: 100,
        width: 100,
        decoration: BoxDecoration(
          color: Color (0xFF848588) ,
          shape: BoxShape.circle,
          image: pickedImage!=null ? DecorationImage(
            fit: BoxFit.cover ,
            image: Image.memory(
              pickedImage! ,
              fit: BoxFit.cover,
            ).image ,
          )
              :null,
        ),

        child: Icon(
            Icons.person_2_sharp,
          color: Color (0xFF0B0C11),
          size: 40,
        ),
      ),
    );
  }

  Future<void> onProfileTapped()async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image == null) return ;
    await storage.UploadFile("1.jpg", image);
    final imageBytes = await image.readAsBytes();
    setState(() => pickedImage = imageBytes);
  }

  Future<void> getProfilePicture()async {
   final imageBytes = await storage.getFile("1.jpg");
   if (imageBytes == null) return ;
   setState(() =>pickedImage = imageBytes);
  }

}
class StorageService{
  StorageService() : ref = FirebaseStorage.instance.ref();
  final Reference ref;

  Future<void> UploadFile(String filename , XFile file) async {
    try{
      final imageRef = ref.child(filename);
      final imageBytes = await file.readAsBytes();
      await imageRef.putData(imageBytes);
    }
    catch(e) {
      print('cannot upload file !');
    }
  }

  Future<Uint8List?> getFile(String filename ) async {
    try{
      final imageRef = ref.child(filename);
      return imageRef.getData();
    }
    catch(e) {
      print('cannot get file !');
    }
  }

}