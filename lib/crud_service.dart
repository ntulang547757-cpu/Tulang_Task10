

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloudinary_public/cloudinary_public.dart';
import 'package:image_picker/image_picker.dart';

class PickedImage {
  final String url;

  PickedImage({
    required this.url,
  });
}

class CrudService {
  final CollectionReference items =
      FirebaseFirestore.instance.collection('items');

  final CloudinaryPublic _cloudinary = CloudinaryPublic(
    'sa1dqt2h',
    'flutter_notes_presets',
    cache: false,
  );

  final ImagePicker _picker = ImagePicker();

  Future<PickedImage?> pickImageForAddItem() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);

    if (pickedFile == null) return null;

    final response = await _cloudinary.uploadFile(
      CloudinaryFile.fromFile(
        pickedFile.path,
        resourceType: CloudinaryResourceType.Image,
      ),
    );

    return PickedImage(
      url: response.secureUrl,
    );
  }

  // CREATE
  Future<void> addItemWithImage(
    String name,
    int quantity,
    String imageUrl,
  ) async {
    await items.add({
      'name': name,
      'quantity': quantity,
      'image': imageUrl,
      'createdAt': Timestamp.now(),
    });
  }

  // READ
  Stream<QuerySnapshot> getItems() {
    return items.orderBy('createdAt', descending: true).snapshots();
  }

  // UPDATE
  Future<void> updateItem(String id, String name, int quantity) {
    return items.doc(id).update({
      'name': name,
      'quantity': quantity,
    });
  }

  // DELETE
  Future<void> deleteItem(String id) {
    return items.doc(id).delete();
  }
}
