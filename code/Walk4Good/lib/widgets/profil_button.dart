import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import '../screens/profile_screen.dart';
import '../style/spacings.dart';

class ProfilButton extends StatefulWidget {
  final String imgName; // Ajout du paramètre imgName
  const ProfilButton({Key? key, required this.imgName}) : super(key: key);

  @override
  _ProfilButtonState createState() => _ProfilButtonState();
}

class _ProfilButtonState extends State<ProfilButton> {

  //Connection à la base de donnée pour Load l'image
  final Reference _storage = FirebaseStorage.instance.ref();

  late final Future<String> _imageUrl = getImageUrl(widget.imgName);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const ProfileScreen()),
      ),
      child: Container(
        padding: const EdgeInsets.all(kSpacingXS),
        child: FutureBuilder<String>(
          future: _imageUrl,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.done) {
              return Image(
                image: NetworkImage(snapshot.data!),
                width: kHorizontalPaddingXL,
                height: kVerticalPaddingXL,
              );
            } else {
              return const CircularProgressIndicator();
            }
          },
        ),
      ),
    );
  }

  Future<String> getImageUrl(String imgUrl) async {
    String downloadURL = await _storage.child(imgUrl).getDownloadURL();
    return downloadURL;
  }
}
