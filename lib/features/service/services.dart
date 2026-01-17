import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:http/http.dart' as http;
import 'package:image_gallery_saver/image_gallery_saver.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

class PaintServices {
  final ImagePicker _picker = ImagePicker();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<QuerySnapshot<Map<String, dynamic>>> projectsStream(String userId) {
    return _firestore
        .collection('projects')
        .where('userId', isEqualTo: userId)
        .orderBy('updatedAt', descending: true)
        .snapshots();
  }

  Future<Uint8List?> pickImageBytes(ImageSource source) async {
    final file = await _picker.pickImage(source: source, imageQuality: 90);
    if (file == null) {
      return null;
    }

    return file.readAsBytes();
  }

  Future<Uint8List?> capturePng(GlobalKey boundaryKey) async {
    final context = boundaryKey.currentContext;
    if (context == null) {
      return null;
    }

    final boundary = context.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) {
      return null;
    }

    final image = await boundary.toImage(pixelRatio: 3);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    return bytes?.buffer.asUint8List();
  }

  Future<bool> saveImageToGallery(Uint8List bytes) async {
    try {
      final result = await ImageGallerySaver.saveImage(
        bytes,
        quality: 95,
        name: 'для теста аезакми${DateTime.now().millisecondsSinceEpoch}',
      );

      if (result is bool) {
        return result;
      }

      if (result is Map && result['isSuccess'] == true) {
        return true;
      }

      return false;
    } catch (_) {
      return false;
    }
  }

  Future<Uint8List?> downloadImageBytes(String url) async {
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return response.bodyBytes;
      }
    } catch (_) {}
    return null;
  }

  Future<String> uploadImage(Uint8List bytes) async {
    final tempDir = await getTemporaryDirectory();
    final file = File(
      '${tempDir.path}/img_${DateTime.now().millisecondsSinceEpoch}.png',
    );
    await file.writeAsBytes(bytes);

    final request = http.MultipartRequest(
      'POST',
      Uri.parse('https://freeimage.host/api/1/upload'),
    );

    request.fields['key'] = '6d207e02198a847aa98d0a2a901485a5';

    request.files.add(
      await http.MultipartFile.fromPath('source', file.path),
    );

    final response = await request.send();
    final body = await response.stream.bytesToString();

    if (response.statusCode != 200) {
      throw Exception('Upload failed: $body');
    }

    final json = jsonDecode(body);
    return json['image']['url'];
  }


  Future<String> saveProject({
    required String userId,
    required String imageUrl,
    String? projectId,
  }) async {
    final data = {
      'userId': userId,
      'imageUrl': imageUrl,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    if (projectId == null) {
      data['createdAt'] = FieldValue.serverTimestamp();
      final doc = await _firestore.collection('projects').add(data);
      return doc.id;
    }

    await _firestore.collection('projects').doc(projectId).update(data);
    return projectId;
  }
}
