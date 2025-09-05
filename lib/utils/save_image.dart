import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:msf/utils/save_image.dart' as ImageGallerySaver;
import 'package:permission_handler/permission_handler.dart';

Future<void> saveImage(
  GlobalKey globalKey,
  String name,
  BuildContext context,
) async {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: const [
          Center(child: CircularProgressIndicator()),
          SizedBox(height: 16),
          Text("Processing image..."),
        ],
      ),
    ),
  );

  try {
    final RenderRepaintBoundary boundary =
        globalKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final ui.Image image = await boundary.toImage(pixelRatio: 3);
    final ByteData? byteData = await image.toByteData(
      format: ui.ImageByteFormat.png,
    );


    // Request Photos permission
    PermissionStatus status = await Permission.photosAddOnly.request();

    if (status.isGranted && !Platform.isIOS) {
      // Android gallery save works fine
      await ImageGallerySaver.saveImage(
        globalKey,
        "${name}_${DateTime.now().millisecondsSinceEpoch}",
        context,
      );
      print("Saved to gallery (Android)");
    } else if (status.isGranted && Platform.isIOS && !Platform.isMacOS) {
      // Real iPhone/iPad
      await ImageGallerySaver.saveImage(
        globalKey,
        "${name}_${DateTime.now().millisecondsSinceEpoch}",
        context,
      );
      print("Saved to Photos (iOS device)");
    }
    // else {
    // final Uint8List pngBytes = byteData!.buffer.asUint8List();
    //   // Fallback: Save locally when running on iOS Simulator or if permission denied
    //   final directory = await getApplicationDocumentsDirectory();
    //   final filePath = "${directory.path}/$name.png";
    //   final file = File(filePath);
    //   await file.writeAsBytes(pngBytes);
    //   print("Saved to local storage instead: $filePath");
    //   ScaffoldMessenger.of(context).showSnackBar(
    //     SnackBar(
    //       content: Text("Saved locally at $filePath (simulator fallback)"),
    //     ),
    //   );
    // }
  } catch (e) {
    print("Error while saving image: $e");
  } finally {
    Navigator.pop(context); // close dialog
  }
}
