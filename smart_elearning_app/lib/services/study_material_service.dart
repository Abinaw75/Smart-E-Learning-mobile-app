import 'package:cloud_firestore/cloud_firestore.dart';

class StudyMaterialService {
  static const String collectionName = 'study_material_files';
  static const String metadataDocumentId = '_collection_metadata';

  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static Future<void> createStudyMaterial({
    required String title,
    required String description,
    required String department,
    required String fileName,
    required String fileType,
    required int fileSize,
    required String fileUrl,
    String? storagePath,
    String? storageBucket,
  }) async {
    final docRef = _firestore.collection(collectionName).doc();

    await docRef.set({
      'id': docRef.id,
      'title': title,
      'description': description,
      'department': department,
      'fileName': fileName,
      'fileType': fileType.toUpperCase(),
      'fileSize': fileSize,
      'url': fileUrl,
      'storagePath': storagePath,
      'storageBucket': storageBucket,
      'downloadCount': 0,
      'viewCount': 0,
      'isActive': true,
      'uploadedAt': FieldValue.serverTimestamp(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  static Future<int> getStudyMaterialCount() async {
    final primary = await _firestore.collection(collectionName).get();
    if (primary.size > 0) {
      return primary.docs.where((doc) => doc.id != metadataDocumentId).length;
    }

    // Backward compatibility for existing records.
    final legacy = await _firestore.collection('studyMaterials').get();
    return legacy.size;
  }
}
